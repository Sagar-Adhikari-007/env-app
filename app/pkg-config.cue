package app

import (
  s "env.config/spec"
  a "env.config/spec/app"
  "env.config/kube"
)

S=#spec: s.#spec

app: [string]: {  
  _app: a.#app

  let config = *S.env.config.variables | {}

  deploy: pkg: kube.#configMap & {
    #context: kube.#meta & {
      name: "pkg-config"
      namespace: _app.namespace
    }
    for k,v in config {
      data: (k): v
    }   
  }
}