{{- define "admissionController.certificateSecretName" -}}
{{- if (.Values.admissionController.certManager | default dict).enabled -}}
{{ include "admissionController.resourceNamePrefix" . }}-webhook-tls
{{- else -}}
{{ include "admissionController.resourceNamePrefix" . }}-certificate-secret
{{- end -}}
{{- end }}

{{- define "admissionController.certificateName" -}}
{{ include "admissionController.resourceNamePrefix" . }}-webhook
{{- end }}

{{- define "admissionController.certificateHostname" -}}
{{- printf "%s-service.%s.svc" (include "admissionController.resourceNamePrefix" .) (include "namespace" .) -}}
{{- end }}

{{- define "admissionController.containerImage" -}}
{{- print .Values.containerImage.registry "/" .Values.admissionController.containerImage.repository ":" (coalesce .Values.admissionController.containerImage.tag .Values.containerImage.tag | default .Chart.AppVersion)}}
{{- end }}

{{- define "admissionController.globalResourceName" -}}
{{- print "tenable" "-" (include "admissionController.resourceNamePrefix" .root) "-" .name "-" (trunc 8 (sha256sum (print .root.Release.Namespace ":" .root.Release.Name))) }}
{{- end }}

{{- define "admissionController.labels" -}}
app.kubernetes.io/component: admission-controller
{{- end }}

{{- define "admissionController.resourceNamePrefix" -}}
{{- print .Values.resourceNamePrefix "-admission-controller" }}
{{- end }}

{{- define "admissionController.tls" -}}
{{ $serverCaCertificate := genCA (printf "%s-ca" (include "admissionController.resourceNamePrefix" .)) 1095 -}}
{{- $serverCertificateHostname := include "admissionController.certificateHostname" . }}
{{ $serverCertificate := genSignedCert $serverCertificateHostname nil (list $serverCertificateHostname) 1095 $serverCaCertificate -}}
serverCaCertificateBase64: {{ $serverCaCertificate.Cert | b64enc }}
serverCertificateBase64: {{ $serverCertificate.Cert | b64enc }}
serverCertificateKeyBase64: {{ $serverCertificate.Key | b64enc }}
{{- end }}
