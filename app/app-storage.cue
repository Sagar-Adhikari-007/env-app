package app
import (
  a "env.config/spec/app"
  "env.config/kube"
)
app: [string]: {  
  _app: a.#app
  let stg = *_app.storage | {}
  for _,v in stg {
    if v.hostPath == _|_ {
      deploy: (v.volume): kube.#volumeClaim & { 
        #context: {
          name: v.volume
          namespace: _app.namespace
          labels: app: _app.appId
          capacity: v.capacity
        }
      }
    }
    if v.hostPath != _|_ {
      deploy: (v.volume): kube.#volumeClaim & { 
        #context: {
          name: v.volume
          namespace: _app.namespace
          labels: app: _app.appId
          capacity: v.capacity
          storageClassName: "manual"
          volumeName: "\(v.volume)-pv"
        }
      }
      deploy: "\(v.volume)-pv": kube.#persistentVolume & {
        #context: {
          name: "\(v.volume)-pv"
          labels: app: _app.appId
          capacity: v.capacity
          hostPath: v.hostPath
        }
      }
    }
  }
}
