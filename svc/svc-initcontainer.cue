package svc
 
app: [string]: service: [string]: {
  _ctx: #context
 
  let dependsOn = *_ctx.svc.dependsOn | null
 
  if dependsOn != null {
    // Validate that dependsOn is a list and all entries have required fields
    _dependsOnValidation: {
      for i, dep in dependsOn {
        "dep-\(i)-name":        dep.name & string & !=""
        "dep-\(i)-url":         dep.url & string & !=""
        "dep-\(i)-status_code": dep.status_code & string & !=""
      }
    }
 
    deploy: deployment: spec: template: spec: {
      initContainers: [
        for dep in dependsOn {
          let customMessage = *dep.waitMessage | "waiting for \(dep.name)... (checking HTTP response code)"
          let readyMessage = *dep.readyMessage | "\(dep.name) is ready (HTTP \(dep.status_code) OK)"
          let sleepInterval = *dep.sleepInterval | 2
          let timeout = *dep.timeout | null
          let curlExtraArgs = *dep.curlExtraArgs | ""
          let containerImage = *dep.image | "byrnedo/alpine-curl"
          let pullPolicy = *dep.imagePullPolicy | "IfNotPresent"
          // Handle curl extra args
          let _curlArgsWithSpace = {
            if curlExtraArgs != "" {
              value: " \(curlExtraArgs)"
            }
            if curlExtraArgs == "" {
              value: ""
            }
          }
          let curlArgs = _curlArgsWithSpace.value
          // Build shell script based on timeout
          let _scriptBuilder = {
            if timeout != null {
              script: """
                TIMEOUT=\(timeout)
                ELAPSED=0
                until [ "$(curl -s -w '%{http_code}' -o /dev/null\(curlArgs) \(dep.url))" = "\(dep.status_code)" ]; do
                  if [ $ELAPSED -ge $TIMEOUT ]; then
                    echo "Timeout waiting for \(dep.name) after ${TIMEOUT}s"
                    exit 1
                  fi
                  echo "\(customMessage)"
                  sleep \(sleepInterval)
                  ELAPSED=$((ELAPSED + \(sleepInterval)))
                done
                echo "\(readyMessage)"
                """
            }
            if timeout == null {
              script: """
                until [ "$(curl -s -w '%{http_code}' -o /dev/null\(curlArgs) \(dep.url))" = "\(dep.status_code)" ]; do
                  echo "\(customMessage)"
                  sleep \(sleepInterval)
                done
                echo "\(readyMessage)"
                """
            }
          }
          let shellScript = _scriptBuilder.script
 
          {
            name:            "\(dep.name)-healthcheck"
            image:           containerImage
            imagePullPolicy: pullPolicy
            command: [
              "sh",
              "-c",
              shellScript,
            ]
          }
        },
      ]
    }
  }
}
