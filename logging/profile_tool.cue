package logging

import (

  t "env.config/types"

  // "tool/file"
  // "tool/exec"
  "tool/cli"

  "strings"
)

_profile: string | *"default" @tag(profile)

profile: [string]: spec: {...}

command: flatten: {

  let prof = *profile[_profile] | {spec: {...}}

  let c = prof.spec & t.#nodeType
  let values = [for n in c.#nodes {
    _k: [...string]
    _k: n.k
    key: strings.Join(_k, "__") 
    value: n.v
  }]

  // out: [string]: string
  // for v in values {
  //   (v.key): v.value
  // }

  let vals = [for v in values {"\(v.key): \(v.value)"}]

  show: cli.Print & { text: strings.Join(vals, "\n") }
}

// #profileData: {
//   i="profile": {...}
//   // i="input": {profile: {...}, tmpl?: {...}} 
//   out: [string]: string

//   // _data: [string]: string
//   let c = i & t.#nodeType
//   let values = [for n in c.#nodes {
//     _k: [...string]
//     _k: n.k
//     key: strings.Join(_k, "__") 
//     value: n.v
//   }]

//   out: { 
//     for v in values {
//       (v.key): v.value
//     }
//   }
// }