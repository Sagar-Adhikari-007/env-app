package app

import (
  s "env.config/spec"
  a "env.config/spec/app"
  // "env.config/types"
  u "env.config/utils"
  "env.config/kube"
  // "strings"
)

S=#spec: s.#spec

_env: name: string & "env-config"

app: [string]: {  
    // _config: {...}
  _app: a.#app

  // _config: [string]: string

  // let cfg = _config & types.#nodeType
  // let nodes = [for n in cfg.#nodes {      
  //   _k: [...string]
  //   _k: n.k
  //   key: strings.Join(n.k, "__")
  //   value: n.v
  // }]

  deploy: config: kube.#configMap & {
    #context: kube.#meta & {
      name: _env.name
      namespace: _app.namespace
    }
    for k,v in _infra.config {
      data: (k): v
    }   
  }
}

_infra: {  

  config: [string]: string

  // let env = *S.env.config.variables | {}
  // for k,v in env {
  //   config: (k): v
  // }   

  let I = S.infra

  // mssql 
  // if S.infra.mssql != _|_ {
  _sql: {
    let sq = I.mssql

    tmpl: {
      database: string
      name: sq.name
      namespace: sq.namespace      
      credentials: { user: sq.user.name, password: sq.user.password }
      port: sq.port//.mssql.port
      args: "TrustServerCertificate": "True"
    }
  }

  for _,s in *S.resource.sql | {} {       
    let tx = u.sql.#connection & { input: _sql.tmpl & {database: s.database} }
    // _config: Sql: (s.name): ConnectionString: tx.out
    config: "Sql__\(s.name)__ConnectionString": tx.out
  }

  // config store
  for ix,t in S.resource.settings.templates {
    config: "Config__Store__Templates__\(ix)__Parameter": t.parameter
    config: "Config__Store__Templates__\(ix)__Variable": t.variable
  }

  // seq 
  // if S.infra.seq != _|_ {
  _seq: {
    // let sq = I.seq
    conn: I.seq.#serverUrl
    let tx = u.url.#connection & { input: {
      scheme: "http"
      domain: I.seq
      if I.seq.ui.port != 80 { port: I.seq.ui.port }
    }}
    api: tx.out
  }
  // _config: Seq: ConnectionString: _seq.conn
  config: "Seq__ConnectionString": _seq.conn
  // _config: Seq: Api: ConnectionString: _seq.api
  config: "Seq__Api__ConnectionString": _seq.api

  // rmq
  _rmq: {
    let usr = I.rmq.user
    let creds = {user: usr.name, password: usr.password}

    let qp = u.url.#connection & { input: {
      scheme: "amqp", 
      domain: I.rmq
      port: I.rmq.amqp.port.port
      credentials: creds 
    }}
    
    amqp: qp.out

    if I.rmq.mqtt.enabled {
      let qt = u.url.#connection & { input: {
        scheme: "mqtt", 
        domain: I.rmq
        port: I.rmq.mqtt.port.port
        credentials: creds
      }}
      mqtt: qt.out
    }

    if I.rmq.webMqtt.enabled {
      let wqt = u.url.#connection & { input: {
        scheme: "ws", 
        domain: I.rmq
        port: I.rmq.webMqtt.port.port
        credentials: creds
      }}
      ws: wqt.out + "/ws"
    }
  }

  // _config: Broker: Amqp: ConnectionString: _rmq.amqp
  config: "Broker__Amqp__ConnectionString": _rmq.amqp
  if _rmq.mqtt != _|_ {
    // _config: Broker: Mqtt: ConnectionString: _rmq.mqtt
    config: "Broker__Mqtt__ConnectionString": _rmq.mqtt
  }
  if _rmq.ws != _|_ {
    // _config: Broker: WebMqtt: ConnectionString: _rmq.ws
    config: "Broker__WebMqtt__ConnectionString": _rmq.ws
  }
}

