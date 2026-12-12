package app

import (
  lg "env.app/logging"

  s "env.config/spec"
  a "env.config/spec/app"
  "env.config/kube"   
)


S=#spec: s.#spec

app: ardvarc: {...}

app: [string]: {  

  _app: a.#app

  for _,l in lg.profile {

    let cx = l.#ax & {input: {infra: S.infra}}

    let meta = kube.#meta & {      
      name: l.name 
      namespace: _app.namespace
    }

    deploy: (l.id): kube.#configMap & { 
      #context: meta
      data: cx.out
    }
  }
}

// #spec: resource: logging: [string]: L = t.#profileSpec & {

//   let tx = l.#profileData & {profile: L.profile}
//   _profile: l.#profile & {
//     id: L.id
//     name: L.name
//     data: tx.out
//   }
// }


// #spec: resource: R = {

//   _profile: [string]: types.#profile
//   let profiles = *R.logging | {...}
//   for _,lp in profiles {

//     let tx = t.#profileData & {input: lp}
//     _profile: (lp.name): { id: lp.id, name: lp.name, data: tx.out }
//   }  
// }