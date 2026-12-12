
# overview

This repository generates Kubernetes application and service deployments.
The Kubernetes definitions are referenced in the `env-config` / `env.config` module.

The input to the files / sub-modules is the *env instance* configuration - see [docs](https://flanders.atlassian.net/wiki/spaces/A/pages/3115221020/Design). This configuration is a YAML file (the package names the file env.yml) which follows the spec defined in `env-config/spec`.

The output is in the form of `steps` to build the package. However, the raw deployment yaml can be generated in a similar manner for direct deployment to a Kubernetes instance. Output can be generated from a *module* (e.g. env-app), *package* (e.g. files in folder `/app` with the same `package` header) or file.

## design

The basic output structure is defined see (below).
```
app: [string]: 
app: [string]: service: [string]: 
# where [string] is a wildcard
```
Files are added to expand on the structure for specific features. E.g. logging, storage, config.

A `context` is built from the input, this is a common model to build Kubernetes objects from. 

## logging

Cue is able to integrate with a variety of formats. The serilog schema is imported into cue to enable a logging profile to be defined.
This named profile is deployed to Kubernetes and services can opt-in to use this profile.


# ci

The `env-app` is a cue module published to the Nexus image repository in the `ardvarc-onboard/env/env-app` repository.
The Azure DevOps pipeline [here](https://flanders.visualstudio.com/ARDVARC%20Onboard/_build?definitionId=191) publishes and tags the repository.


# dependencies

`env-app` refernces cue module env.config in repository `env-config`.

To update dependencies.

The environment variable `CUE_REGISTRY` must be set e.g. 
> CUE_REGISTRY=docker-registry.local:5000/ardvarc-onboard/env+insecure
1. update the `cue.mod/module.cue` file with the updated version
2. run `cue mod tidy` 


# cue

cue is a templating language that can
- defines schemas for validation
- integrate with different formats i.e. import and output 
- generate new output from input

## modules
1. define registry
> export CUE_REGISTRY=docker-registry.local:5000/ardvarc-onboard/env+insecure
> export CUE_REGISTRY=docker-registry.audev.flanderselectric.com:5000/ardvarc-onboard/env+insecure

1. add source to cue module

1. create git tag for version
> git tag -a v0.0.7 -m "cue version v0.0.7"
> git push origin tag v0.0.7

1. publish module to registry 
> cue mod publish v0.0.1

note, publishes files comitted to git

## imports
[cue packages](https://pkg.go.dev/cuelang.org/go/pkg)
Several libraries are available for strings, regexp, os, paths etc.

## 'funtions'
The term 'tx' is used to indicate a function template. The function template will define an `input` and `out` and is called by '&'ing the template with actual values. 

# commands

The followng commands are examples to get started. Refer to docs for more information.

## output
> cue eval -l "#spec:" ~/ws/pkg/env.yml ./pkg/addons/app/app.cue -c --out yaml -e app.ardvarc.service.gpsWebApp

`eval` 
- evaluates / outputs cue from inputs

`-l "#spec:" ~/ws/pkg/env.yml` 
- assign the content of the yaml file to the variable `#spec:`
- where possible all files / packages take the same input (see above) with the same variable
`-c` 
- request only concrete output - variables with prefixes of # and _ are considered definitions / declarations
- without this the definitions are output - but not evaluated
`--out yaml` 
- output format
`-e app.ardvarc.service.gpsWebApp`
- only output the contents of this path

> cue eval ./pkg/addons/app/... -l "#spec:" ~/ws/pkg/env.yml -c --out yaml
- `./pkg/addons/app/...` builds the *package* i.e. all files in the folder with `package app`

## pipe
> cue import "$settings_config" -l '#kvi:' -o - | cue eval "$dep_dir/input/input.cue" -l '#spec:' "$env_config" -c - | cue eval "$dep_dir/output/output.cue" -e out -o "$dep_file" -f -

Cue can be piped. The above example is from the `env-pkg` repository `pkg/package.sh` script. 