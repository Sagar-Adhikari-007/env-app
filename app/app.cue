package app


import (
  // "env.app/tx"
  s "env.config/spec"
  a "env.config/spec/app"
  
)

S=#spec: s.#spec

app: [string]: _app: a.#app

app: [AN=string]: {
  _app: *S.app[AN] | {}

  name: _app.appId
  namespace: _app.namespace

  deploy: [string]: {...}

}

// for an,av in S.app {

//   app: (an): {

//     name: av.appId
//     namespace: av.namespace

//     D=_deploy: [string]: {...}

//     let stg = #storage & {app: av}
//     stg.out

//     let cfg = #envConfig & {input: {app: av, infra: S.infra}}
//     cfg.out

//     let logging = #logging & {input: {app: av, infra: S.infra}}
//     logging.out

//     deploy: [for _,d in D {d}]
//   }
// }



