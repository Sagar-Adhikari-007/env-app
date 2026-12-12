package svc
 
import (
  s "env.config/spec"
)
 
 
#spec: s.#spec
 
app: [string]: service: [string]: {
 
  _ctx: #context
 
  let stg  = *_ctx.svc.storage | {}
  let mnts = *_ctx.svc.mount   | {}
 
  if len(stg) > 0 || len(mnts) > 0 {
 
    deploy: deployment: spec: template: spec: containers: [{
      volumeMounts: [
        for _, v in stg {
          name:      "\(v.volume)-data"
          mountPath: v.path
        },
        for _, mnt in mnts {
          name:      mnt.name
          mountPath: mnt.path
        },
      ]
    }, ...]
 
    deploy: deployment: spec: template: spec: volumes: [
      for _, v in stg {
        name: "\(v.volume)-data"
        persistentVolumeClaim: claimName: v.volume
      },
      for _, mnt in mnts {
        name:      mnt.name
        configMap: name: mnt.configMap
      },
    ]
  }
}
