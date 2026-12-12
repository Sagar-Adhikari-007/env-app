package tx

import (

  a "env.config/spec/app"  
  t "env.config/types"
  "env.config/kube"

  "list"
)

#appOnly: {
  i="app": a.#app  
  out: a.#app
  for k,v in i if k != "service" {
    out: (k): v
  }
}

#svc: {
  i="input": {app: a.#app, svc: a.#service}
  out: #apx
  out: {
    appId: i.app.appId
    svcId: i.svc.svcId

    namespace: i.app.namespace

    image: i.svc.image & { 
      if i.app.imageRepository != _|_ {
        repository: i.app.imageRepository
      } 
    }

    let px = #port & {svc: i.svc}
    if px.port != _|_ {
      port: px.port

      let ax = #api & { input: {svc: i.svc, port: px.port} }
      if ax.api != _|_ {        
        api: ax.api
      }
    }
    
    _al: *i.app.labels | {}
    _sl: *i.svc.labels | {}
    labels: _al & _sl

    envVars: list.Concat([i.app.envVars, i.svc.envVars])
  }  
}

#apx: A = {

  appId: string
  svcId: string

  namespace: string
    
  image: t.#image

  port?: t.#ports
  api?: t.#api

  labels: [string]: string //| *{}
  envVars: [...kube.#envVar] | *[]

  _hasPort: A.port != null
  _hasApi: A.api != _|_
  _v: (_hasPort && _hasApi) || !_hasApi
  #v: _v & true
}

#port: {
  i="svc": a.#service  
  port?: t.#ports

  _p: [
    if i.type == "api" {t.#appPort},
    if i.type == "ui" {t.#uiPort},
    if i.type == "svc" {t.#svcPort},
  ]

  if i.port != _|_ {
    
    if (i.port & int) != _|_ {
      port: [string]: port: i.port 
      port: _p[0] 
    }
    if (i.port & {...}) != _|_ {
      if i.port["external"] != _|_ {
        for n,p in i.svc.port if n != "external" {
          port: (n): p
        }
      }
      if i.port["external"] == _|_ {
        port: i.port
      }
    }    
  }  

  if i.port == _|_ && i.type != "svc" {
    port: _p[0] 
  }
}

#api: {
  i="input": {svc: a.#service, port: t.#ports}
  
  let pth = "/\(i.svc.appId)/\(i.svc.svcId)"
  _a: [
    if i.svc.type == "api" {path: pth, port: "app"},
    if i.svc.type == "ui" {path: pth, port: "ui"},
    if i.svc.type == "svc" {null}
  ]

  if i.svc.api == _|_ && _a[0] != null { 
    api: _a[0] & t.#api 
    #v: bool & true && i.port[_a[0].port] != _|_
  }

  if i.svc.api != _|_ { 

    let sapi = i.svc.api
    
    if _a[0] == null {
      api: sapi
    }
    if _a[0] != null {
      api: path: *sapi.path | _a[0].path
      api: port: *sapi.port | _a[0].port
    }

    #v: bool & true
     if  (sapi.port & string) != _|_ {
      #v: list.Contains([for pn,_ in i.port {pn}], sapi.port)
    }       
    if (sapi.port & int) != _|_ {
      #v: list.Contains([for _,pn in i.port {pn}], sapi.port)
    }       
  }
}