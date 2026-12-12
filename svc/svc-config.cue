package svc

import (

  s "env.config/spec"
  t "env.config/types"
  u "env.config/utils"
  
  "env.config/kube"
  
  "strings"

  "encoding/base64"
)

S=#spec: s.#spec

app: [string]: service: [string]: SV = {

  _envFrom: [string]: kube.#envFrom
  
  _ctx: #context
  

  _envFrom: appConfig: {ref: "secret", name: _ctx.name}
  _envFrom: envConfig: {ref: "configMap", name: "env-config"}
  _envFrom: pkgConfig: {ref: "configMap", name: "pkg-config"}
  
  deploy: deployment: spec: template: spec: containers:[{
    envFrom: [for _,ef in SV._envFrom {
      if ef.ref == "secret" {secretRef: name: ef.name}
      if ef.ref == "configMap" {configMapRef: name: ef.name}
    }]
  }, ...] 
}

_etcd: {
  let e = S.infra.etcd
  conn: {scheme: "http", domain: e, port: e.clientPort}
}

app: [string]: service: [string]: {

  _ctx: #context

  let name = _ctx.svc.svcId
  let tx = u.url.#connection & {    
    input: _etcd.conn & {credentials: {user: name, password: base64.Encode(null, name)}}
  }

  deploy: secret: stringData: CONFIG_SERVER: tx.out
  deploy: secret: stringData: Config__Store__ConnectionString: tx.out
  
  if _ctx.svc.config != _|_ {
    let cfg = _ctx.svc.config & t.#nodeType
    let values = [for n in cfg.#nodes {
      _k: [...string]
      _l: n.k
      key: strings.Join(n.k, "__")
      value: n.v
    }]
    for v in values {
      deploy: secret: stringData: (v.key): v.value
    }
  }
}
