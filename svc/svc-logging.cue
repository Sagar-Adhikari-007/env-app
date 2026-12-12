package svc

import (
  lg "env.app/logging"
)

app: [string]: service: [string]: {

  _ctx: #context

  let profile = *_ctx.svc.logging.profile | null
  if profile != null && profile != "none" {

    let lp = *lg.profile[profile] | null
    if lp != null {

      let lx = lp.#sx & {input: {appId: _ctx.svc.appId, svcId: _ctx.svc.svcId}}
      _envFrom: logging: {ref: "configMap", name: lp.name}     
      deploy: secret: stringData: lx.out 
    }
  }
}