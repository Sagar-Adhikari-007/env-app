package svc

import (
  s "env.config/spec"

  t "env.config/types"
  "env.config/kube"
  u "env.config/utils"

  "strings"
)

#spec: s.#spec

app: [string]: service: [string]: {
  
  _ctx: #context

  let ext = *_ctx.svc.#ext | null
  if ext != null {

    for n,pts in ext { 

      // service
      let m = kube.#meta & {
        name: n
        namespace: _ctx.app.namespace
        labels: app: _ctx.name 
      }

      deploy: service: kube.#service & { 
        #context: m
        #ports: [for _,sp in pts {sp}]
      }

      let d = [for pn,cp in pts {
        
        // config
        let k = strings.Join([strings.ToTitle(n), strings.ToTitle(pn)], "__")
        let px = #portConfig & {#p: cp.targetPort, #proto: cp.protocol}
        cfg: {key: k, value: px.out}

        // deploy
        port: {
          containerPort: cp.targetPort
          name: cp.name
          protocol: cp.protocol
        }        
      }]

      for v in d {
        deploy: secret: stringData: (v.cfg.key): v.cfg.value
      }
      

      deploy: deployment: spec: template: spec: containers: [{
        ports: [for sp in d { sp.port }]
      }, ...]
    }
  }
}

#portConfig: C={
  #p: t.#port
  #proto: string
  out: string
  _s: strings.ToLower(C.#proto)
  let tx = u.url.#connection & { input: 
    { scheme: _s, domain: t.ip.none, port: C.#p }
  }
  out: tx.out
}
