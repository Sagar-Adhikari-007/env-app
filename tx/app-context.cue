package tx

import (
  s "env.config/spec"
  a "env.config/spec/app"
  "env.config/kube"

  u "env.config/utils"
  "list"
)

#context: {

  i="input": {    
    app: a.#app
    svc: a.#service
    spec: s.#spec
  }
  out: kube.#deploy & {

    let ax = #svc & {input: {app: i.app, svc: i.svc}}
    let apx = ax.out

    let #env = i.spec.env
    let nme = "\(apx.appId)-\(apx.svcId)"

    name: nme
    namespace: apx.namespace
    imagePullPolicy: #env.registry.pullPolicy  

    let #im = apx.image   
    let #tx = u.image.#transform & { 
      input: { 
        registry: [*#im.registry | "", #env.registry.hostname]
        repository: *#im.repository | ""
        name: *#im.name | nme
        version: #im.version
      }
    }
    image: #tx.out.full

    port: *apx.port | {}
    
    api: *apx.api | null

    let #vars = [
      { name: "APP_ID", value: apx.appId },
      { name: "SVC_ID", value: apx.svcId },
      { name: "APP_ENV", value: #env.name }, 
      {
        name: "APP_NS"
        valueFrom: fieldRef: fieldPath: "metadata.namespace"
      }
    ]

    envVars: list.Concat([#vars, apx.envVars])

    labels: apx.labels
    if apx.labels.app == _|_ {
      labels: app: nme
    }
    
    labels: "\(#env.name).io/appId": apx.appId
    labels: "\(#env.name).io/svcId": apx.svcId
  }  
 }

