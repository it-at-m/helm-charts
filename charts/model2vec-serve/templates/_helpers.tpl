{{/* Expand the name of the chart. */}}
{{- define "model2vec-serve.name" -}}
{{- default .Chart.Name .Values.nameOverride | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/* Create a default fully qualified app name. */}}
{{- define "model2vec-serve.fullname" -}}
{{- if .Values.fullnameOverride }}
{{- .Values.fullnameOverride | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- $name := default .Chart.Name .Values.nameOverride }}
{{- if contains $name .Release.Name }}
{{- .Release.Name | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- printf "%s-%s" .Release.Name $name | trunc 63 | trimSuffix "-" }}
{{- end }}
{{- end }}
{{- end }}

{{/* Create chart name and version */}}
{{- define "model2vec-serve.chart" -}}
{{- printf "%s-%s" .Chart.Name .Chart.Version | replace "+" "_" | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/* Common labels */}}
{{- define "model2vec-serve.labels" -}}
helm.sh/chart: {{ include "model2vec-serve.chart" . }}
{{ include "model2vec-serve.selectorLabels" . }}
{{- if .Chart.AppVersion }}
app.kubernetes.io/version: {{ .Chart.AppVersion | quote }}
{{- end }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
{{- end }}

{{/* Selector labels */}}
{{- define "model2vec-serve.selectorLabels" -}}
app.kubernetes.io/name: {{ include "model2vec-serve.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end }}

{{/* Create the name of the service account to use */}}
{{- define "model2vec-serve.serviceAccountName" -}}
{{- if .Values.serviceAccount.create }}
{{- default (include "model2vec-serve.fullname" .) .Values.serviceAccount.name }}
{{- else }}
{{- default "default" .Values.serviceAccount.name }}
{{- end }}
{{- end }}

{{/* Render a probe, omitting `enabled` and defaulting HTTP probes to HTTPS when TLS is enabled */}}
{{- define "model2vec-serve.probe" -}}
{{- $probe := omit .probe "enabled" -}}
{{- if and .root.Values.tls.enabled (hasKey $probe "httpGet") -}}
{{- $httpGet := $probe.httpGet -}}
{{- if not (hasKey $httpGet "scheme") -}}
{{- $httpGet = set (deepCopy $httpGet) "scheme" "HTTPS" -}}
{{- $probe = set (deepCopy $probe) "httpGet" $httpGet -}}
{{- end -}}
{{- end -}}
{{- toYaml $probe -}}
{{- end }}
