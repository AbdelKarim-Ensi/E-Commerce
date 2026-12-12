{{- define "techgear-service.fullname" -}}
{{- .Release.Name | trunc 63 | trimSuffix "-" -}}
{{- end -}}

{{- define "techgear-service.selectorLabels" -}}
app.kubernetes.io/name: {{ include "techgear-service.fullname" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end -}}

{{- define "techgear-service.labels" -}}
helm.sh/chart: {{ .Chart.Name }}-{{ .Chart.Version }}
{{ include "techgear-service.selectorLabels" . }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
{{- end -}}

{{- define "techgear-service.serviceAccountName" -}}
{{- default (include "techgear-service.fullname" .) .Values.serviceAccount.name -}}
{{- end -}}
