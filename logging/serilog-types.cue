package logging


#log: levels: {
    MinimumLevel: {
      Default: "Information"
      Override: Microsoft: "Information"
      Override: System: "Information"
    }
    Properties: ApplicationName: string | *""
  }

#log: sink: console: {
    Using: ["Serilog.Sinks.Console", ...]
    WriteTo: [{
      Name: "Console"
      Args: outputTemplate: "[{Timestamp:HH:mm:ss}{Level:u3}]{Message:lj}{NewLine}{Exception}"
    }, ...]  
  }

#log: sink: seq: {
  // #serverUrl: string
  Using: [_, "Serilog.Sinks.Seq", ...]
  WriteTo: [_, {
    Name: "Seq"
    Args: serverUrl: string | *""
  }, ...]
}