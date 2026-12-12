package svc

import (
  "env.app/tx"
  s "env.config/spec"
  a "env.config/spec/app"
  "env.config/kube"
)


S=#spec: s.#spec

app: [string]: service: [string]: _ctx: #context

app: [AN=string]: service: [SN=string]: {

  let cx = #cx & {input: {an: AN, sn: SN}}
  _ctx: cx.out

  name: _ctx.name
  namespace: _ctx.deploy.namespace
  let meta = kube.#meta & {
    name: _ctx.deploy.name
    namespace: _ctx.deploy.namespace
    labels: _ctx.deploy.labels
  }

  deploy: {

    secret: kube.#secret & { #context: meta, stringData: [string]: string }

    deployment: kube.#deployment & { 
      #context: _ctx.deploy
      spec: {
        strategy: {
          type: "Recreate"
        }
        template: spec: {
          terminationGracePeriodSeconds: 5
        }
      }
    }

    // service
    _ports: [for _,p in _ctx.deploy.port {p}]
    _hasPort: bool & len(_ports) > 0
    if _hasPort {
      service: kube.#service & { #context: meta, #ports: _ports }
    }

    // ingress
    if (_ctx.deploy.api != null) {          
      ingress: kube.#ingress & { #context: {
        meta
        ui: _ctx.svc.type == "ui"
        api: {
          port: _ctx.deploy.api.port
          path: _ctx.deploy.api.path 
        }
      }}
    }
  }
}


#cx: {
  i="input": {an: string, sn: string}
  out: #context
  let s_app = *S.app[i.an] | {service: {...}}
  let s_svc = *s_app.service[i.sn] | {...}
  let ctx = tx.#context & {input: {"app": s_app, "svc": s_svc, spec: S}}    
  out: { "app": s_app, "svc": s_svc, deploy: ctx.out }
}

#context: C={
  name: C.deploy.name 
  app: a.#app
  svc: a.#service
  deploy: kube.#deploy    
}
