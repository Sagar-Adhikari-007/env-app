package logging


import (
  s "env.config/spec"
)


profile: [string]: #profile
profile: [ID=string]: id: string | *ID

profile: default: {

  name: "log-default"

  #ax: {
    i="input": {infra: s.#spec.infra}

    if i.infra.seq != _|_ {
      let sq = i.infra.seq
      out: Serilog__Using__1: "Serilog.Sinks.Seq"
      out: Serilog__WriteTo__1__Args__serverUrl: sq.#serverUrl
      out: Serilog__WriteTo__1__Name: "Seq"    
    }

    /// __generated
    out: Serilog__Using__0: "Serilog.Sinks.Console"
    out: Serilog__MinimumLevel__Default: "Information"
    out: Serilog__MinimumLevel__Override__Microsoft: "Information"
    out: Serilog__MinimumLevel__Override__System: "Information"
    out: Serilog__WriteTo__0__Name: "Console"
    out: Serilog__WriteTo__0__Args__outputTemplate: "[{Timestamp:HH:mm:ss}{Level:u3}]{Message:lj}{NewLine}{Exception}"
    ///

  }

  #sx: {
    i="input": {appId: string, svcId: string}
    // i="input": {appId: string, svcId: string, spec: s.#spec}
    out: [string]: string
    out: Serilog__Properties__ApplicationName: "\(i.appId)-\(i.svcId)"
  } 

  // spec: {

  //   Serilog: #serilog.#Serilog     
  //   Serilog: #log.levels
  //   Serilog: #log.sink.console
  //   Serilog: #log.sink.seq
  //   // Serilog: Properties: ApplicationName: "{svcId}"
  // }
}


#profile: {
  id: string
  name: string
  // spec: string // filename
  #ax: {input: {infra: s.#spec.infra}, out: [string]: string}  
  #sx: {input: {appId: string, svcId: string}, out: [string]: string}  
  // data: [string]: string
}

// #profile: #spec: {
//   id: string
//   name: string
//   filename: string  
// }

