package logging

import (
	"list"
	"strings"
)

#serilog: {
	// JSON schema ASP.NET Core's appsettings.json file
	@jsonschema(schema="http://json-schema.org/draft-04/schema#")
	@jsonschema(id="https://json.schemastore.org/appsettings.json")
	Logging?: #logging

	{[=~"^(Serilog|serilog)$" & !~"^(Logging)$"]: #Serilog}

	#logLevelThreshold: "Trace" | "Debug" | "Information" | "Warning" | "Error" | "Critical" | "None"

	#logLevel: close({
		[string]: #logLevelThreshold
	})

	#logging: close({
		LogLevel?: #logLevel
		Console?: null | bool | number | string | [...] | {
			LogLevel?: #logLevel

			// Name of the log message formatter to use. Defaults to 'simple'.
			FormatterName?: string | *"simple"

			// formatter options
			//
			// Log message formatter options. Additional properties are
			// available on the options depending on the configured
			// formatter. The formatter is specified by FormatterName.
			FormatterOptions?: {
				// Include scopes when true. Defaults to false.
				IncludeScopes?: bool | *false

				// Format string used to format timestamp in logging messages.
				// Defaults to null.
				TimestampFormat?: string

				// Indication whether or not UTC timezone should be used to for
				// timestamps in logging messages. Defaults to false.
				UseUtcTimestamp?: bool | *false
				...
			}
			LogToStandardErrorThreshold?: #logLevelThreshold
			...
		}
		EventSource?: null | bool | number | string | [...] | {
			LogLevel?: #logLevel
			...
		}
		Debug?: null | bool | number | string | [...] | {
			LogLevel?: #logLevel
			...
		}
		EventLog?: null | bool | number | string | [...] | {
			LogLevel?: #logLevel
			...
		}
		ElmahIo?: null | bool | number | string | [...] | {
			LogLevel?: #logLevel
			...
		}
		ElmahIoBreadcrumbs?: null | bool | number | string | [...] | {
			LogLevel?: #logLevel
			...
		}
		{[!~"^(LogLevel|Console|EventSource|Debug|EventLog|ElmahIo|ElmahIoBreadcrumbs)$"]: {
			LogLevel?: #logLevel, ...
		}}
	})

	#Serilog: {
		close({
			// Schema
			//
			// Pointer to the schema against which this document should be
			// validated.
			$schema?: string

			// List of Auto-discovery of configuration assemblies
			//
			// Using section contains list of assemblies in which
			// configuration methods. Can be required depending of the
			// project type: See:
			// https://github.com/serilog/serilog-settings-configuration#using-section-and-auto-discovery-of-configuration-assemblies
			Using?: list.UniqueItems() & [...#Serilog.#AssemblyReference]
			LevelSwitches?: close({
				{[=~"^(?<SerilogLevelSwitcherName>\\${0,1}[A-Za-z]+[A-Za-z0-9]*)$"]: #Serilog.#SerilogLogEventLevel}
			})
			FilterSwitches?: close({
				{[=~"^(?<SerilogLevelSwitcherName>\\${0,1}[A-Za-z]+[A-Za-z0-9]*)$"]: string}
			})

			// Minimum LogLevel Threshold
			//
			// Minimum LogLevel Threshold. (Support dynamic reload if the
			// underlying IConfigurationProvider supports it)
			MinimumLevel?: matchN(1, [#Serilog.#SerilogLogEventLevel & (string | {
				...
			}), #Serilog.#DetailedMinimumLevel & (string | {
				...
			})])

			// Log events Properties
			//
			// This section defines a static list of key-value pairs that will
			// enrich log events.
			Properties?: close({
				[string]: string
			})

			// Log events Enriches
			//
			// This section defines Enriches that will be applied to log
			// events.
			Enrich?: #Serilog.#MethodCallReference

			// Log events Destructure
			//
			// This section defines Destructure.
			Destructure?: #Serilog.#MethodCallReference

			// Log events filters
			//
			// This section defines filters that will be applied to log
			// events.
			Filter?: #Serilog.#MethodCallReference

			// Configuration for log destination
			//
			// This section configures the sinks that log events will be
			// emitted to.
			WriteTo?: #Serilog.#MethodCallReference

			// Configuration for log destination for auditing
			//
			// This section configures sinks for auditing, instead of regular
			// (safe) logging. Obs: When auditing is used, exceptions from
			// sinks and any intermediate filters propagate back to the
			// caller.
			AuditTo?: #Serilog.#MethodCallReference

			{[=~"^Enrich:((?<EnvironmentVariableName>[a-zA-Z_]\\w*)|(?<ArrayIndex>\\d*))$" & !~"^(\\$schema|Using|LevelSwitches|FilterSwitches|MinimumLevel|Properties|Enrich|Destructure|Filter|WriteTo|AuditTo)$"]: #Serilog.#MethodCallReferenceItem}

			{[=~"^Destructure:((?<EnvironmentVariableName>[a-zA-Z_]\\w*)|(?<ArrayIndex>\\d*))$" & !~"^(\\$schema|Using|LevelSwitches|FilterSwitches|MinimumLevel|Properties|Enrich|Destructure|Filter|WriteTo|AuditTo)$"]: #Serilog.#MethodCallReferenceItem}

			{[=~"^Filter:((?<EnvironmentVariableName>[a-zA-Z_]\\w*)|(?<ArrayIndex>\\d*))$" & !~"^(\\$schema|Using|LevelSwitches|FilterSwitches|MinimumLevel|Properties|Enrich|Destructure|Filter|WriteTo|AuditTo)$"]: #Serilog.#MethodCallReferenceItem}

			{[=~"^WriteTo:((?<EnvironmentVariableName>[a-zA-Z_]\\w*)|(?<ArrayIndex>\\d*))$" & !~"^(\\$schema|Using|LevelSwitches|FilterSwitches|MinimumLevel|Properties|Enrich|Destructure|Filter|WriteTo|AuditTo)$"]: #Serilog.#MethodCallReferenceItem}

			{[=~"^AuditTo:((?<EnvironmentVariableName>[a-zA-Z_]\\w*)|(?<ArrayIndex>\\d*))$" & !~"^(\\$schema|Using|LevelSwitches|FilterSwitches|MinimumLevel|Properties|Enrich|Destructure|Filter|WriteTo|AuditTo)$"]: #Serilog.#MethodCallReferenceItem}
		})

		#SerilogLogEventLevel: "Verbose" | "Debug" | "Information" | "Warning" | "Error" | "Fatal"

		#LoggingLevelSwitch: =~"^(?<SerilogLevelSwitcherName>\\${0,1}[A-Za-z]+[A-Za-z0-9]*)$"

		#SerilogLogLevelThreshold: matchN(>=1, [#Serilog.#SerilogLogEventLevel & string, #Serilog.#LoggingLevelSwitch & string])

		#DetailedMinimumLevel: close({
			Default?:      #Serilog.#SerilogLogLevelThreshold
			ControlledBy?: #Serilog.#LoggingLevelSwitch

			// Logging Source Log level object.
			//
			// Set the Log level threshold or LevelSwitcher reference per
			// Logging Source.
			Override?: close({
				[string]: #Serilog.#SerilogLogLevelThreshold
			})
		})

		#AssemblyReference: strings.MinRunes(1) & =~"^(?<AssemblyName>\\S+)$"

		#ComplexMethodCallReference: close({
			Name!: #Serilog.#CSharpMethodName
			Args?: close({
				{[=~"^(?<CSharpMethodArgumentName>[a-zA-Z_]\\w*)$"]: _}
			})
		})

		#MethodCallReferenceItem: matchN(1, [#Serilog.#CSharpMethodName & (null | string | {
			...
		}), #Serilog.#ComplexMethodCallReference & (null | string | {
			...
		})])

		#MethodCallReference: strings.MinRunes(1) & =~"^(?<CSharpMethodName>[a-zA-Z_]\\w*)$" | list.UniqueItems() & [_, ...] & [...#Serilog.#MethodCallReferenceItem] | close({
			[string]: #Serilog.#MethodCallReferenceItem
		})

		#CSharpMethodName: strings.MinRunes(1) & =~"^(?<CSharpMethodName>[a-zA-Z_]\\w*)$"

		#CSharpMethodArgumentName: strings.MinRunes(1) & =~"^(?<CSharpMethodArgumentName>[a-zA-Z_]\\w*)$"

		#EnvironmentVariableName: strings.MinRunes(1) & =~"^(?<EnvironmentVariableName>[a-zA-Z_]\\w*)$"

		#SerilogLevelSwitcherName: strings.MinRunes(1) & =~"^(?<SerilogLevelSwitcherName>\\${0,1}[A-Za-z]+[A-Za-z0-9]*)$"
	}
	...
}
