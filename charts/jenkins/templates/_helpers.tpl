{{/* vim: set filetype=mustache: */}}
{{/*
Expand the name of the chart.
*/}}
{{- define "jenkins.name" -}}
{{- default .Chart.Name .Values.nameOverride | trunc 63 | trimSuffix "-" -}}
{{- end -}}

{{/*
Expand the label of the chart.
*/}}
{{- define "jenkins.label" -}}
{{- printf "%s-%s" (include "jenkins.name" .) .Chart.Version | replace "+" "_" | trunc 63 | trimSuffix "-" -}}
{{- end -}}

{{/*
Common labels for all Jenkins resources
*/}}
{{- define "jenkins.labels" -}}
"app.kubernetes.io/name": '{{ template "jenkins.name" .}}'
"app.kubernetes.io/managed-by": "{{ .Release.Service }}"
"app.kubernetes.io/instance": "{{ .Release.Name }}"
"app.kubernetes.io/component": "{{ .Values.controller.componentName }}"
{{- if .Values.renderHelmLabels }}
"helm.sh/chart": "{{ template "jenkins.label" .}}"
{{- end }}
{{- with .Values.extraLabels }}
{{- toYaml . | nindent 0 }}
{{- end }}
{{- end -}}

{{/*
Labels for the controller pod template: the common labels without helm.sh/chart, which changes on
every chart version bump and would otherwise restart the controller on a label-only upgrade.
*/}}
{{- define "jenkins.podLabels" -}}
{{- omit (include "jenkins.labels" . | fromYaml) "helm.sh/chart" | toYaml -}}
{{- end -}}

{{/*
sha256sum of the data of a rendered ConfigMap, for checksum/* pod annotations.
The full manifest is not hashed: its metadata.labels carry helm.sh/chart, which changes on every
chart version bump.
*/}}
{{- define "jenkins.configChecksum" -}}
{{- $rendered := include (print .context.Template.BasePath .path) .context | fromYaml -}}
{{- merge (dict) (dig "data" dict $rendered) (dig "stringData" dict $rendered) | toYaml | sha256sum -}}
{{- end -}}

{{/*
Allow the release namespace to be overridden for multi-namespace deployments in combined charts.
*/}}
{{- define "jenkins.namespace" -}}
  {{- if .Values.namespaceOverride -}}
    {{- .Values.namespaceOverride -}}
  {{- else -}}
    {{- .Release.Namespace -}}
  {{- end -}}
{{- end -}}

{{- define "jenkins.agent.namespace" -}}
  {{- if .Values.agent.namespace -}}
    {{- tpl .Values.agent.namespace . -}}
  {{- else -}}
    {{- if .Values.namespaceOverride -}}
      {{- .Values.namespaceOverride -}}
    {{- else -}}
      {{- .Release.Namespace -}}
    {{- end -}}
  {{- end -}}
{{- end -}}


{{/*
Create a default fully qualified app name.
We truncate at 63 chars because some Kubernetes name fields are limited to this (by the DNS naming spec).
If release name contains chart name it will be used as a full name.
*/}}
{{- define "jenkins.fullname" -}}
{{- if .Values.fullnameOverride -}}
{{- .Values.fullnameOverride | trunc 63 | trimSuffix "-" -}}
{{- else -}}
{{- $name := default .Chart.Name .Values.nameOverride -}}
{{- if contains $name .Release.Name -}}
{{- .Release.Name | trunc 63 | trimSuffix "-" -}}
{{- else -}}
{{- printf "%s-%s" .Release.Name $name | trunc 63 | trimSuffix "-" -}}
{{- end -}}
{{- end -}}
{{- end -}}

{{/*
Returns the admin password
https://github.com/helm/charts/issues/5167#issuecomment-619137759
*/}}
{{- define "jenkins.password" -}}
  {{- $password := .Values.controller.admin.password -}}
  {{- /* a numeric password such as 0 is falsy, so check for an unset or empty value instead */}}
  {{- if and (not (kindIs "invalid" $password)) (ne (toString $password) "") -}}
    {{- $password | toString | b64enc | quote }}
  {{- else -}}
    {{- $secret := (lookup "v1" "Secret" (include "jenkins.namespace" .) (include "jenkins.fullname" .)).data -}}
    {{- if $secret -}}
      {{/*
        Reusing current password since secret exists
      */}}
      {{- index $secret ( .Values.controller.admin.passwordKey | default "jenkins-admin-password" ) -}}
    {{- else -}}
      {{/*
          Generate new password
      */}}
      {{- randAlphaNum 22 | b64enc | quote }}
    {{- end -}}
  {{- end -}}
{{- end -}}

{{/*
Returns "true" if persistence.volumes brings its own volume called jenkins-home
*/}}
{{- define "jenkins.hasCustomHomeVolume" -}}
{{- range tpl (toYaml .Values.persistence.volumes) . | fromYamlArray -}}
{{- if eq .name "jenkins-home" -}}true{{- end -}}
{{- end -}}
{{- end -}}

{{/*
Returns the first HTTPRoute hostname that names a host, rendered like in the HTTPRoute,
or nothing. A wildcard such as *.example.com only matches hosts, so it is skipped.
*/}}
{{- define "jenkins.httpRoute.host" -}}
{{- if and .Values.controller.httpRoute.enabled (not .Values.controller.httpRoute.reuseIngressConfiguration) -}}
{{- $host := "" -}}
{{- range .Values.controller.httpRoute.hostnames -}}
{{- /* the same values the HTTPRoute accepts: anything but a map, a list or null, as text */ -}}
{{- if and (not $host) (not (kindIs "invalid" .)) (not (kindIs "map" .)) (not (kindIs "slice" .)) -}}
{{- $candidate := tpl (toString .) $ | trim -}}
{{- if not (hasPrefix "*" $candidate) -}}
{{- $host = $candidate -}}
{{- end -}}
{{- end -}}
{{- end -}}
{{- $host -}}
{{- end -}}
{{- end -}}

{{/*
Returns the Jenkins URL
*/}}
{{- define "jenkins.url" -}}
{{- if .Values.controller.jenkinsUrl }}
  {{- .Values.controller.jenkinsUrl }}
{{- else }}
  {{- if .Values.controller.ingress.hostName }}
    {{- if .Values.controller.ingress.tls }}
      {{- default "https" .Values.controller.jenkinsUrlProtocol }}://{{ tpl .Values.controller.ingress.hostName $ }}{{ default "" .Values.controller.jenkinsUriPrefix }}
    {{- else }}
      {{- default "http" .Values.controller.jenkinsUrlProtocol }}://{{ tpl .Values.controller.ingress.hostName $ }}{{ default "" .Values.controller.jenkinsUriPrefix }}
    {{- end }}
  {{- else if and .Values.controller.route.enabled .Values.controller.route.path }}
      {{- default "https" .Values.controller.jenkinsUrlProtocol }}://{{ .Values.controller.route.path }}{{ default "" .Values.controller.jenkinsUriPrefix }}
  {{- else if include "jenkins.httpRoute.host" . }}
      {{- /* http unless jenkinsUrlProtocol says otherwise, as for an Ingress without TLS */}}
      {{- default "http" .Values.controller.jenkinsUrlProtocol }}://{{ include "jenkins.httpRoute.host" . }}{{ default "" .Values.controller.jenkinsUriPrefix }}
  {{- else }}
      {{- default "http" .Values.controller.jenkinsUrlProtocol }}://{{ template "jenkins.fullname" . }}:{{.Values.controller.servicePort}}{{ default "" .Values.controller.jenkinsUriPrefix }}
  {{- end}}
{{- end}}
{{- end -}}

{{/*
Removes keys with a null value from a map and from the maps nested in it, in place
*/}}
{{- define "jenkins.omitNullValues" -}}
{{- range $key, $value := . }}
{{- if kindIs "invalid" $value }}
{{- $_ := unset $ $key }}
{{- else if kindIs "map" $value }}
{{- include "jenkins.omitNullValues" $value }}
{{- end }}
{{- end }}
{{- end -}}

{{/*
Removes, in place, the empty values (false, 0, "" or []) of the first map of a list where the second map has a map,
and the empty values other than [] where the second map has a list, also in the maps nested in them,
so an empty value cannot replace a whole inherited section or list ([] still clears an inherited list)
*/}}
{{- define "jenkins.omitEmptyValuesOverMaps" -}}
{{- $values := index . 0 }}
{{- $inherited := index . 1 }}
{{- range $key, $value := $values }}
{{- $old := get $inherited $key }}
{{- if kindIs "map" $old }}
{{- if kindIs "map" $value }}
{{- include "jenkins.omitEmptyValuesOverMaps" (list $value $old) }}
{{- else if empty $value }}
{{- $_ := unset $values $key }}
{{- end }}
{{- else if and (kindIs "slice" $old) (not (kindIs "slice" $value)) (empty $value) }}
{{- $_ := unset $values $key }}
{{- end }}
{{- end }}
{{- end -}}

{{/*
Returns the securityRealm the default config uses when controller.JCasC.securityRealm is unset
*/}}
{{- define "jenkins.casc.defaultSecurityRealm" -}}
local:
  allowsSignup: false
  enableCaptcha: false
  users:
  - id: "${chart-admin-username}"
    name: "Jenkins Admin"
    password: "${chart-admin-password}"
{{- end -}}

{{/*
Returns the authorizationStrategy the default config uses when controller.JCasC.authorizationStrategy is unset
*/}}
{{- define "jenkins.casc.defaultAuthorizationStrategy" -}}
loggedInUsersCanDoAnything:
  allowAnonymousRead: false
{{- end -}}

{{/*
Returns configuration as code default config
*/}}
{{- define "jenkins.casc.defaults" -}}
jenkins:
  {{- $configScripts := toYaml .Values.controller.JCasC.configScripts }}
  {{- /* an unset (null) value falls back to the chart default, while an empty string leaves the section out */}}
  {{- $authorizationStrategy := .Values.controller.JCasC.authorizationStrategy }}
  {{- if kindIs "invalid" $authorizationStrategy }}
  {{- $authorizationStrategy = include "jenkins.casc.defaultAuthorizationStrategy" . }}
  {{- end }}
  {{- if and $authorizationStrategy (not (contains "authorizationStrategy:" $configScripts)) }}
  authorizationStrategy:
    {{- tpl $authorizationStrategy . | nindent 4 }}
  {{- end }}
  {{- $securityRealm := .Values.controller.JCasC.securityRealm }}
  {{- if kindIs "invalid" $securityRealm }}
  {{- $securityRealm = include "jenkins.casc.defaultSecurityRealm" . }}
  {{- end }}
  {{- if and $securityRealm (not (contains "securityRealm:" $configScripts)) }}
  securityRealm:
    {{- tpl $securityRealm . | nindent 4 }}
  {{- end }}
  disableRememberMe: {{ .Values.controller.disableRememberMe }}
  {{- if .Values.controller.legacyRemotingSecurityEnabled }}
  remotingSecurity:
    enabled: true
  {{- end }}
  mode: {{ .Values.controller.executorMode }}
  numExecutors: {{ .Values.controller.numExecutors }}
  {{- if not (kindIs "invalid" .Values.controller.customJenkinsLabels) }}
  labelString: "{{ join " " .Values.controller.customJenkinsLabels }}"
  {{- end }}
  {{- if .Values.controller.projectNamingStrategy }}
  {{- if kindIs "string" .Values.controller.projectNamingStrategy }}
  projectNamingStrategy: "{{ .Values.controller.projectNamingStrategy }}"
  {{- else }}
  projectNamingStrategy:
    {{- toYaml .Values.controller.projectNamingStrategy | nindent 4 }}
  {{- end }}
  {{- end }}
  markupFormatter:
    {{- if .Values.controller.enableRawHtmlMarkupFormatter }}
    rawHtml:
      disableSyntaxHighlighting: true
    {{- else }}
    {{- toYaml .Values.controller.markupFormatter | nindent 4 }}
    {{- end }}
  clouds:
  - kubernetes:
      containerCapStr: "{{ .Values.agent.containerCap }}"
      {{- if .Values.agent.garbageCollection.enabled }}
      garbageCollection:
        {{- if .Values.agent.garbageCollection.namespaces }}
        namespaces: |-
          {{- .Values.agent.garbageCollection.namespaces | nindent 10 }}
        {{- end }}
        timeout: "{{ .Values.agent.garbageCollection.timeout }}"
      {{- end }}
      {{- if .Values.agent.jnlpregistry }}
      jnlpregistry: "{{ .Values.agent.jnlpregistry }}"
      {{- end }}
      defaultsProviderTemplate: "{{ .Values.agent.defaultsProviderTemplate }}"
      connectTimeout: "{{ .Values.agent.kubernetesConnectTimeout }}"
      readTimeout: "{{ .Values.agent.kubernetesReadTimeout }}"
      {{- if .Values.agent.directConnection }}
      directConnection: true
      {{- else }}
      {{- if .Values.agent.jenkinsUrl }}
      jenkinsUrl: "{{ tpl .Values.agent.jenkinsUrl . }}"
      {{- else }}
      jenkinsUrl: "http://{{ template "jenkins.fullname" . }}.{{ template "jenkins.namespace" . }}.svc.{{.Values.clusterZone}}:{{.Values.controller.servicePort}}{{ default "" .Values.controller.jenkinsUriPrefix }}"
      {{- end }}
      {{- if not .Values.agent.websocket }}
      {{- if .Values.agent.jenkinsTunnel }}
      jenkinsTunnel: "{{ tpl .Values.agent.jenkinsTunnel . }}"
      {{- else }}
      jenkinsTunnel: "{{ template "jenkins.fullname" . }}-agent.{{ template "jenkins.namespace" . }}.svc.{{.Values.clusterZone}}:{{ .Values.controller.agentListenerPort }}"
      {{- end }}
      {{- else }}
      webSocket: true
      {{- end }}
      {{- end }}
      skipTlsVerify: {{ .Values.agent.skipTlsVerify | default false}}
      usageRestricted: {{ .Values.agent.usageRestricted | default false}}
      {{- if .Values.agent.useJenkinsProxy }}
      useJenkinsProxy: true
      {{- end }}
      activeContainers: {{ .Values.agent.activeContainers }}
      maxRequestsPerHostStr: {{ .Values.agent.maxRequestsPerHostStr | quote }}
      retentionTimeout: {{ .Values.agent.retentionTimeout | quote }}
      waitForPodSec: {{ .Values.agent.waitForPodSec | quote }}
      name: "{{ .Values.controller.cloudName }}"
      {{- with .Values.controller.cloudTraits }}
      traits:
        {{- toYaml . | nindent 8 }}
      {{- end }}
      namespace: "{{ template "jenkins.agent.namespace" . }}"
      restrictedPssSecurityContext: {{ .Values.agent.restrictedPssSecurityContext }}
      serverUrl: "{{ .Values.kubernetesURL }}"
      {{- with .Values.kubernetesServerCertificate }}
      serverCertificate: |-
        {{- . | trim | nindent 8 }}
      {{- end }}
      addMasterProxyEnvVars: {{ .Values.agent.addMasterProxyEnvVars | default false }}
      credentialsId: "{{ .Values.credentialsId }}"
      {{- if .Values.agent.enabled }}
      podLabels:
      - key: "jenkins/{{ .Release.Name }}-{{ .Values.agent.componentName }}"
        value: "true"
      {{- range $key, $val := .Values.agent.podLabels }}
      - key: {{ $key | quote }}
        value: {{ $val | quote }}
      {{- end }}
      templates:
      {{- if not .Values.agent.disableDefaultAgent }}
      {{- include "jenkins.casc.podTemplate" . | nindent 8 }}
      {{- end }}
      {{- if .Values.additionalAgents }}
      {{- /* save .Values.agent */}}
      {{- $agent := .Values.agent }}
      {{- range $name, $additionalAgent := .Values.additionalAgents }}
        {{- /* check the agent's own image before the merge, so the message names this agent and not agent.image */}}
        {{- if kindIs "map" $additionalAgent }}
        {{- if hasKey $additionalAgent "image" }}
        {{- include "jenkins.validateImage" (dict "image" $additionalAgent.image "path" (printf "additionalAgents.%s.image" $name)) }}
        {{- end }}
        {{- end }}
        {{- /* remember values explicitly set to false, 0, "" or [] on this agent; merge would replace them with the values of .Values.agent */}}
        {{- $explicitEmptyValues := dict }}
        {{- range $key, $value := $additionalAgent }}
        {{- if and (not (kindIs "invalid" $value)) (not (kindIs "map" $value)) (empty $value) }}
        {{- $_ := set $explicitEmptyValues $key $value }}
        {{- end }}
        {{- end }}
        {{- /* merge original .Values.agent into a copy of the additional agent to ensure it at least has the default values;
               merging into .Values.additionalAgents itself would give additional clouds that inherit it the values of this agent instead of their own */}}
        {{- $additionalAgent := merge (deepCopy $additionalAgent) $agent }}
        {{- /* restore the explicitly empty values, e.g. privileged: false or runAsUser: 0 */}}
        {{- range $key, $value := $explicitEmptyValues }}
        {{- $_ := set $additionalAgent $key $value }}
        {{- end }}
        {{- /* set .Values.agent to $additionalAgent */}}
        {{- $_ := set $.Values "agent" $additionalAgent }}
        {{- include "jenkins.casc.podTemplate" $ | nindent 8 }}
      {{- end }}
      {{- /* restore .Values.agent */}}
      {{- $_ := set .Values "agent" $agent }}
      {{- end }}
      {{- if .Values.agent.podTemplates }}
      {{- range $key, $val := .Values.agent.podTemplates }}
        {{- tpl $val $ | nindent 8 }}
      {{- end }}
      {{- end }}
      {{- end }}
    {{- if .Values.additionalClouds }}
    {{- /* save root */}}
    {{- $oldRoot := deepCopy $ }}
      {{- range $name, $additionalCloud := .Values.additionalClouds }}
      {{- $newRoot := deepCopy $ }}
      {{- /* clear additionalAgents from the copy if override set to `true` */}}
      {{- if .additionalAgentsOverride }}
      {{- $_ := set $newRoot.Values "additionalAgents" list}}
      {{- end}}
      {{- /* a cloud can clear the inherited cloudTraits and kubernetesServerCertificate with any value, null included */}}
      {{- if and (kindIs "map" $additionalCloud.controller) (hasKey $additionalCloud.controller "cloudTraits") }}
      {{- $_ := set $newRoot.Values.controller "cloudTraits" $additionalCloud.controller.cloudTraits }}
      {{- end }}
      {{- if hasKey $additionalCloud "kubernetesServerCertificate" }}
      {{- $_ := set $newRoot.Values "kubernetesServerCertificate" $additionalCloud.kubernetesServerCertificate }}
      {{- end }}
      {{- /* lay the cloud's values over the inherited ones; unlike merge, mergeOverwrite also applies values set to false, 0, "" or [] */}}
      {{- /* other null values are dropped first, so a key left empty (for example agent: with every line commented out) still inherits */}}
      {{- $cloudValues := deepCopy $additionalCloud }}
      {{- $_ := include "jenkins.omitNullValues" $cloudValues }}
      {{- /* an empty value where the inherited value is a whole section, such as agent.garbageCollection: false, still inherits that section */}}
      {{- $_ := include "jenkins.omitEmptyValuesOverMaps" (list $cloudValues $newRoot.Values) }}
      {{- $_ := mergeOverwrite $newRoot.Values $cloudValues }}
      {{- /* clear additionalClouds from the copy */}}
      {{- $_ := set $newRoot.Values "additionalClouds" list }}
      {{- with $newRoot}}
  - kubernetes:
      containerCapStr: "{{ .Values.agent.containerCap }}"
      {{- if .Values.agent.garbageCollection.enabled }}
      garbageCollection:
        {{- if .Values.agent.garbageCollection.namespaces }}
        namespaces: |-
          {{- .Values.agent.garbageCollection.namespaces | nindent 10 }}
        {{- end }}
        timeout: "{{ .Values.agent.garbageCollection.timeout }}"
      {{- end }}
      {{- if .Values.agent.jnlpregistry }}
      jnlpregistry: "{{ .Values.agent.jnlpregistry }}"
      {{- end }}
      defaultsProviderTemplate: "{{ .Values.agent.defaultsProviderTemplate }}"
      connectTimeout: "{{ .Values.agent.kubernetesConnectTimeout }}"
      readTimeout: "{{ .Values.agent.kubernetesReadTimeout }}"
      {{- if .Values.agent.directConnection }}
      directConnection: true
      {{- else }}
      {{- if .Values.agent.jenkinsUrl }}
      jenkinsUrl: "{{ tpl .Values.agent.jenkinsUrl . }}"
      {{- else }}
      jenkinsUrl: "http://{{ template "jenkins.fullname" . }}.{{ template "jenkins.namespace" . }}.svc.{{.Values.clusterZone}}:{{.Values.controller.servicePort}}{{ default "" .Values.controller.jenkinsUriPrefix }}"
      {{- end }}
      {{- if not .Values.agent.websocket }}
      {{- if .Values.agent.jenkinsTunnel }}
      jenkinsTunnel: "{{ tpl .Values.agent.jenkinsTunnel . }}"
      {{- else }}
      jenkinsTunnel: "{{ template "jenkins.fullname" . }}-agent.{{ template "jenkins.namespace" . }}.svc.{{.Values.clusterZone}}:{{ .Values.controller.agentListenerPort }}"
      {{- end }}
      {{- else }}
      webSocket: true
      {{- end }}
      {{- end }}
      skipTlsVerify: {{ .Values.agent.skipTlsVerify | default false}}
      usageRestricted: {{ .Values.agent.usageRestricted | default false}}
      {{- if .Values.agent.useJenkinsProxy }}
      useJenkinsProxy: true
      {{- end }}
      activeContainers: {{ .Values.agent.activeContainers }}
      maxRequestsPerHostStr: {{ .Values.agent.maxRequestsPerHostStr | quote }}
      retentionTimeout: {{ .Values.agent.retentionTimeout | quote }}
      waitForPodSec: {{ .Values.agent.waitForPodSec | quote }}
      name: {{ $name | quote }}
      {{- with .Values.controller.cloudTraits }}
      traits:
        {{- toYaml . | nindent 8 }}
      {{- end }}
      namespace: "{{ template "jenkins.agent.namespace" . }}"
      restrictedPssSecurityContext: {{ .Values.agent.restrictedPssSecurityContext }}
      serverUrl: "{{ .Values.kubernetesURL }}"
      {{- with .Values.kubernetesServerCertificate }}
      serverCertificate: |-
        {{- . | trim | nindent 8 }}
      {{- end }}
      addMasterProxyEnvVars: {{ .Values.agent.addMasterProxyEnvVars | default false }}
      credentialsId: "{{ .Values.credentialsId }}"
      {{- if .Values.agent.enabled }}
      podLabels:
      - key: "jenkins/{{ .Release.Name }}-{{ .Values.agent.componentName }}"
        value: "true"
      {{- range $key, $val := .Values.agent.podLabels }}
      - key: {{ $key | quote }}
        value: {{ $val | quote }}
      {{- end }}
      templates:
     {{- if not .Values.agent.disableDefaultAgent }}
       {{- include "jenkins.casc.podTemplate" . | nindent 8 }}
     {{- end }}
     {{- if .Values.additionalAgents }}
       {{- /* save .Values.agent */}}
       {{- $agent := .Values.agent }}
       {{- range $name, $additionalAgent := .Values.additionalAgents }}
         {{- /* remember values explicitly set to false, 0, "" or [] on this agent; merge would replace them with the values of .Values.agent */}}
         {{- $explicitEmptyValues := dict }}
         {{- range $key, $value := $additionalAgent }}
         {{- if and (not (kindIs "invalid" $value)) (not (kindIs "map" $value)) (empty $value) }}
         {{- $_ := set $explicitEmptyValues $key $value }}
         {{- end }}
         {{- end }}
         {{- /* merge the agent of this cloud into a copy of the additional agent to ensure it at least has the default values, without changing the values the agent came from */}}
         {{- $additionalAgent := merge (deepCopy $additionalAgent) $agent }}
         {{- /* restore the explicitly empty values, e.g. privileged: false or runAsUser: 0 */}}
         {{- range $key, $value := $explicitEmptyValues }}
         {{- $_ := set $additionalAgent $key $value }}
         {{- end }}
         {{- /* set .Values.agent to $additionalAgent on the copy of this cloud, so the next cloud does not inherit it */}}
         {{- $_ := set $newRoot.Values "agent" $additionalAgent }}
         {{- include "jenkins.casc.podTemplate" $newRoot | nindent 8 }}
       {{- end }}
       {{- /* restore .Values.agent */}}
       {{- $_ := set .Values "agent" $agent }}
     {{- end }}
       {{- with .Values.agent.podTemplates }}
         {{- range $key, $val := . }}
           {{- tpl $val $newRoot | nindent 8 }}
         {{- end }}
       {{- end }}
       {{- end }}
     {{- end }}
     {{- end }}
  {{- /* restore root */}}
  {{- $_ := set $ "Values" $oldRoot.Values }}
  {{- end }}
  slaveAgentPort: {{ .Values.controller.agentListenerPort }}
  {{- if and .Values.controller.csrf.defaultCrumbIssuer.enabled (eq .Chart.AppVersion (index (splitList "-" (include "controller.image.tag" .)) 0)) (lt (atoi (index (splitList "." .Chart.AppVersion) 1)) 543) }}
  crumbIssuer:
    standard:
      excludeClientIPFromCrumb: {{ if .Values.controller.csrf.defaultCrumbIssuer.proxyCompatability }}true{{ else }}false{{- end }}
  {{- end }}
{{- include "jenkins.casc.security" . }}
{{- with .Values.controller.scriptApproval }}
  scriptApproval:
    approvedSignatures:
    {{- range $key, $val := . }}
    - "{{ $val }}"
    {{- end }}
{{- end }}
unclassified:
  location:
    {{- with .Values.controller.jenkinsAdminEmail }}
    adminAddress: {{ . }}
    {{- end }}
    url: {{ template "jenkins.url" . }}
{{- end -}}

{{/*
Returns a name template to be used for jcasc configmaps, using
suffix passed in at call as index 0
*/}}
{{- define "jenkins.casc.configName" -}}
{{- $name := index . 0 -}}
{{- $root := index . 1 -}}
"{{- include "jenkins.fullname" $root -}}-jenkins-{{ $name }}"
{{- end -}}

{{/*
Returns kubernetes pod template configuration as code
*/}}
{{- define "jenkins.casc.podTemplate" -}}
{{- include "jenkins.validateImage" (dict "image" .Values.agent.image "path" "agent.image") -}}
- name: "{{ .Values.agent.podName }}"
  namespace: "{{ template "jenkins.agent.namespace" . }}"
{{- if .Values.agent.annotations }}
  annotations:
  {{- range $key, $value := .Values.agent.annotations }}
  - key: {{ $key }}
    value: {{ $value | quote }}
  {{- end }}
{{- end }}
  {{- if .Values.agent.agentInjection }}
  agentInjection: true
  {{- end }}
  {{- /* Preserve existing pod template IDs when no label override is set. */}}
  {{- $agentForId := .Values.agent }}
  {{- if not .Values.agent.jenkinsLabelOverride }}
    {{- $agentForId = omit $agentForId "jenkinsLabelOverride" }}
  {{- end }}
  id: {{ sha256sum (toYaml $agentForId) }}
  containers:
  - name: "{{ .Values.agent.sideContainerName }}"
    alwaysPullImage: {{ .Values.agent.alwaysPullImage }}
    args: {{ .Values.agent.args | replace "$" "^$" | quote }}
    {{- with .Values.agent.command }}
    command: {{ . }}
    {{- end }}
    envVars:
      - envVar:
        {{- if .Values.agent.directConnection }}
          key: "JENKINS_DIRECT_CONNECTION"
          {{- if .Values.agent.jenkinsTunnel }}
          value: "{{ tpl .Values.agent.jenkinsTunnel . }}"
          {{- else }}
          value: "{{ template "jenkins.fullname" . }}-agent.{{ template "jenkins.namespace" . }}.svc.{{.Values.clusterZone}}:{{ .Values.controller.agentListenerPort }}"
          {{- end }}
        {{- else }}
          key: "JENKINS_URL"
          {{- if .Values.agent.jenkinsUrl }}
          value: {{ tpl .Values.agent.jenkinsUrl . }}
          {{- else }}
          value: "http://{{ template "jenkins.fullname" . }}.{{ template "jenkins.namespace" . }}.svc.{{.Values.clusterZone}}:{{.Values.controller.servicePort}}{{ default "/" .Values.controller.jenkinsUriPrefix }}"
          {{- end }}
        {{- end }}
    {{- if ne .Values.agent.image.registry "" }}
    image: "{{ tpl .Values.agent.image.registry . }}/{{ tpl .Values.agent.image.repository . }}:{{ tpl .Values.agent.image.tag . }}"
    {{- else }}
    image: "{{ tpl .Values.agent.image.repository . }}:{{ tpl .Values.agent.image.tag . }}"
    {{- end }}
    {{- if .Values.agent.livenessProbe }}
    livenessProbe:
      execArgs: {{.Values.agent.livenessProbe.execArgs | quote}}
      failureThreshold: {{.Values.agent.livenessProbe.failureThreshold}}
      initialDelaySeconds: {{.Values.agent.livenessProbe.initialDelaySeconds}}
      periodSeconds: {{.Values.agent.livenessProbe.periodSeconds}}
      successThreshold: {{.Values.agent.livenessProbe.successThreshold}}
      timeoutSeconds: {{.Values.agent.livenessProbe.timeoutSeconds}}
    {{- end }}
    privileged: "{{- if .Values.agent.privileged }}true{{- else }}false{{- end }}"
    {{- /* setting resources, limits or requests to null removes the chart defaults, so read each map with an empty default */}}
    {{- $agentResources := .Values.agent.resources | default dict }}
    {{- $agentLimits := $agentResources.limits | default dict }}
    {{- $agentRequests := $agentResources.requests | default dict }}
    resourceLimitCpu: {{ $agentLimits.cpu }}
    resourceLimitMemory: {{ $agentLimits.memory }}
    {{- with $agentLimits.ephemeralStorage }}
    resourceLimitEphemeralStorage: {{.}}
    {{- end }}
    resourceRequestCpu: {{ $agentRequests.cpu }}
    resourceRequestMemory: {{ $agentRequests.memory }}
    {{- with $agentRequests.ephemeralStorage }}
    resourceRequestEphemeralStorage: {{.}}
    {{- end }}
    {{- if not (kindIs "invalid" .Values.agent.runAsUser) }}
    runAsUser: {{ .Values.agent.runAsUser }}
    {{- end }}
    {{- if not (kindIs "invalid" .Values.agent.runAsGroup) }}
    runAsGroup: {{ .Values.agent.runAsGroup }}
    {{- end }}
    ttyEnabled: {{ .Values.agent.TTYEnabled }}
    workingDir: {{ .Values.agent.workingDir }}
{{- range $additionalContainers := .Values.agent.additionalContainers }}
  {{- include "jenkins.validateImage" (dict "image" $additionalContainers.image "path" (printf "agent.additionalContainers[%s].image" ($additionalContainers.sideContainerName | toString))) }}
  - name: "{{ $additionalContainers.sideContainerName }}"
    {{- /* default would also replace false, so inherit the agent's value only when the container does not set one */}}
    alwaysPullImage: {{ ternary $.Values.agent.alwaysPullImage $additionalContainers.alwaysPullImage (kindIs "invalid" $additionalContainers.alwaysPullImage) }}
    args: {{ $additionalContainers.args | default "" | replace "$" "^$" | quote }}
    {{- with $additionalContainers.command }}
    command: {{ . }}
    {{- end }}
    envVars:
      - envVar:
          key: "JENKINS_URL"
          {{- if $additionalContainers.jenkinsUrl }}
          {{- /* render templates with the chart context, as for the agent's own jenkinsUrl */}}
          value: {{ tpl $additionalContainers.jenkinsUrl $ | quote }}
          {{- else }}
          value: "http://{{ template "jenkins.fullname" $ }}.{{ template "jenkins.namespace" $ }}.svc.{{ $.Values.clusterZone }}:{{ $.Values.controller.servicePort }}{{ default "/" $.Values.controller.jenkinsUriPrefix }}"
          {{- end }}
    image: "{{ $additionalContainers.image.repository }}:{{ $additionalContainers.image.tag }}"
    {{- if $additionalContainers.livenessProbe }}
    livenessProbe:
      execArgs: {{$additionalContainers.livenessProbe.execArgs | quote}}
      failureThreshold: {{$additionalContainers.livenessProbe.failureThreshold}}
      initialDelaySeconds: {{$additionalContainers.livenessProbe.initialDelaySeconds}}
      periodSeconds: {{$additionalContainers.livenessProbe.periodSeconds}}
      successThreshold: {{$additionalContainers.livenessProbe.successThreshold}}
      timeoutSeconds: {{$additionalContainers.livenessProbe.timeoutSeconds}}
    {{- end }}
    privileged: "{{- if $additionalContainers.privileged }}true{{- else }}false{{- end }}"
    {{- /* a container without resources uses those of the agent it is added to; a missing limits or requests map renders empty, like a missing field in it */}}
    {{- $limits := $agentLimits }}
    {{- $requests := $agentRequests }}
    {{- with $additionalContainers.resources }}
    {{- $limits = .limits | default dict }}
    {{- $requests = .requests | default dict }}
    {{- end }}
    resourceLimitCpu: {{ $limits.cpu }}
    resourceLimitMemory: {{ $limits.memory }}
    {{- with $limits.ephemeralStorage }}
    resourceLimitEphemeralStorage: {{.}}
    {{- end }}
    resourceRequestCpu: {{ $requests.cpu }}
    resourceRequestMemory: {{ $requests.memory }}
    {{- with $requests.ephemeralStorage }}
    resourceRequestEphemeralStorage: {{.}}
    {{- end }}
    {{- if not (kindIs "invalid" $additionalContainers.runAsUser) }}
    runAsUser: {{ $additionalContainers.runAsUser }}
    {{- else if not (kindIs "invalid" $.Values.agent.runAsUser) }}
    runAsUser: {{ $.Values.agent.runAsUser }}
    {{- end }}
    {{- if not (kindIs "invalid" $additionalContainers.runAsGroup) }}
    runAsGroup: {{ $additionalContainers.runAsGroup }}
    {{- else if not (kindIs "invalid" $.Values.agent.runAsGroup) }}
    runAsGroup: {{ $.Values.agent.runAsGroup }}
    {{- end }}
    ttyEnabled: {{ ternary $.Values.agent.TTYEnabled $additionalContainers.TTYEnabled (kindIs "invalid" $additionalContainers.TTYEnabled) }}
    workingDir: {{ $additionalContainers.workingDir | default $.Values.agent.workingDir }}
{{- end }}
{{- if or .Values.agent.envVars .Values.agent.secretEnvVars }}
  envVars:
  {{- range $index, $var := .Values.agent.envVars }}
    - envVar:
        key: {{ $var.name }}
        {{- /* tpl only takes a string; numbers and booleans keep their JSON form, so 20240101 stays 20240101 */}}
        {{- if or (kindIs "bool" $var.value) (kindIs "float64" $var.value) (kindIs "int64" $var.value) (kindIs "int" $var.value) }}
        {{- /* from 2^53 on, a float64 no longer holds every integer: 9007199254740993 is read as 9007199254740992, so the digits cannot be trusted */}}
        {{- if and (kindIs "float64" $var.value) (or (ge $var.value 9007199254740992.0) (le $var.value -9007199254740992.0)) }}
        {{- fail (printf "agent.envVars: the value of %s cannot be written exactly as a number, quote it in the values" $var.name) }}
        {{- end }}
        value: {{ toJson $var.value | quote }}
        {{- else }}
        value: {{ tpl $var.value $ | quote }}
        {{- end }}
  {{- end }}
  {{- range $index, $var := .Values.agent.secretEnvVars }}
    - secretEnvVar:
        key: {{ $var.key }}
        secretName: {{ $var.secretName }}
        secretKey: {{ $var.secretKey }}
        optional: {{ $var.optional | default false }}
  {{- end }}
{{- end }}
  idleMinutes: {{ .Values.agent.idleMinutes }}
  instanceCap: {{ int .Values.agent.instanceCap }}
  {{- if .Values.agent.hostNetworking }}
  hostNetwork: {{ .Values.agent.hostNetworking }}
  {{- end }}
  {{- if .Values.agent.imagePullSecretName }}
  imagePullSecrets:
  - name: {{ .Values.agent.imagePullSecretName }}
  {{- end }}
  {{- with .Values.agent.jenkinsLabelOverride }}
  label: {{ . | quote }}
  {{- else }}
  label: "{{ .Release.Name }}-{{ .Values.agent.componentName }} {{ .Values.agent.customJenkinsLabels  | join " " }}"
  {{- end }}
{{- if .Values.agent.nodeSelector }}
  nodeSelector:
  {{- $local := dict "first" true }}
  {{- range $key, $value := .Values.agent.nodeSelector }}
    {{- if $local.first }} {{ else }},{{ end }}
    {{- $key }}={{ tpl $value $ }}
    {{- $_ := set $local "first" false }}
  {{- end }}
{{- end }}
  nodeUsageMode: {{ quote .Values.agent.nodeUsageMode }}
  podRetention: {{ .Values.agent.podRetention }}
  showRawYaml: {{ .Values.agent.showRawYaml }}
{{- $asaname := default (include "jenkins.serviceAccountAgentName" .) .Values.agent.serviceAccount -}}
{{- if or (.Values.agent.useDefaultServiceAccount) (.Values.agent.serviceAccount) }}
  serviceAccount: "{{ $asaname }}"
{{- end }}
  slaveConnectTimeoutStr: "{{ .Values.agent.connectTimeout }}"
{{- if .Values.agent.volumes }}
  volumes:
  {{- range $index, $volume := .Values.agent.volumes }}
    -{{- if (eq $volume.type "ConfigMap") }} configMapVolume:
     {{- else if (eq $volume.type "EmptyDir") }} emptyDirVolume:
     {{- else if (eq $volume.type "EphemeralVolume") }} genericEphemeralVolume:
     {{- else if (eq $volume.type "HostPath") }} hostPathVolume:
     {{- else if (eq $volume.type "Nfs") }} nfsVolume:
     {{- else if (eq $volume.type "PVC") }} persistentVolumeClaim:
     {{- else if (eq $volume.type "Secret") }} secretVolume:
     {{- else }} {{ $volume.type }}:
     {{- end }}
    {{- range $key, $value := $volume }}
      {{- if not (eq $key "type") }}
        {{ $key }}: {{ if kindIs "string" $value }}{{ tpl $value $ | quote }}{{ else }}{{ $value }}{{ end }}
      {{- end }}
    {{- end }}
  {{- end }}
{{- end }}
{{- if .Values.agent.workspaceVolume }}
  workspaceVolume:
    {{- if (eq .Values.agent.workspaceVolume.type "DynamicPVC") }}
    dynamicPVC:
    {{- else if (eq .Values.agent.workspaceVolume.type "EmptyDir") }}
    emptyDirWorkspaceVolume:
    {{- else if (eq .Values.agent.workspaceVolume.type "EphemeralVolume") }}
    genericEphemeralVolume:
    {{- else if (eq .Values.agent.workspaceVolume.type "HostPath") }}
    hostPathWorkspaceVolume:
    {{- else if (eq .Values.agent.workspaceVolume.type "Nfs") }}
    nfsWorkspaceVolume:
    {{- else if (eq .Values.agent.workspaceVolume.type "PVC") }}
    persistentVolumeClaimWorkspaceVolume:
    {{- else }}
    {{ .Values.agent.workspaceVolume.type }}:
    {{- end }}
  {{- range $key, $value := .Values.agent.workspaceVolume }}
    {{- if not (eq $key "type") }}
      {{ $key }}: {{ if kindIs "string" $value }}{{ tpl $value $ | quote }}{{ else }}{{ $value }}{{ end }}
    {{- end }}
  {{- end }}
{{- end }}
{{- if .Values.agent.yamlTemplate }}
  yaml: |-
    {{- tpl (trim .Values.agent.yamlTemplate) . | nindent 4 }}
{{- end }}
  yamlMergeStrategy: {{ .Values.agent.yamlMergeStrategy }}
  inheritYamlMergeStrategy: {{ .Values.agent.inheritYamlMergeStrategy }}
{{- end -}}

{{- define "jenkins.kubernetes-version" -}}
  {{- if .Values.controller.installPlugins -}}
    {{- range .Values.controller.installPlugins -}}
      {{- if hasPrefix "kubernetes:" . }}
        {{- $split := splitList ":" . }}
        {{- printf "%s" (index $split 1 ) -}}
      {{- end -}}
    {{- end -}}
  {{- end -}}
{{- end -}}

{{- define "jenkins.casc.security" }}
security:
{{- with .Values.controller.JCasC }}
{{- if .security }}
  {{- .security | toYaml | nindent 2 }}
{{- end }}
{{- end }}
{{- end -}}

{{/*
Create the name of the service account to use
*/}}
{{- define "jenkins.serviceAccountName" -}}
{{- if .Values.serviceAccount.create -}}
    {{ default (include "jenkins.fullname" .) .Values.serviceAccount.name }}
{{- else -}}
    {{ default "default" .Values.serviceAccount.name }}
{{- end -}}
{{- end -}}

{{/*
Create the name of the service account for Jenkins agents to use
*/}}
{{- define "jenkins.serviceAccountAgentName" -}}
{{- if .Values.serviceAccountAgent.create -}}
    {{ default (printf "%s-%s" (include "jenkins.fullname" .) "agent") .Values.serviceAccountAgent.name }}
{{- else -}}
    {{ default "default" .Values.serviceAccountAgent.name }}
{{- end -}}
{{- end -}}

{{/*
Create a full tag name for controller image
*/}}
{{- define "controller.image.tag" -}}
{{- if .Values.controller.image.tagLabel -}}
    {{- default (printf "%s-%s" .Chart.AppVersion .Values.controller.image.tagLabel) .Values.controller.image.tag -}}
{{- else -}}
    {{- default .Chart.AppVersion .Values.controller.image.tag -}}
{{- end -}}
{{- end -}}

{{/*
Join a multi-line controller.javaOpts or controller.jenkinsOpts value into one line,
so it can be rendered inside the JAVA_OPTS or JENKINS_OPTS block scalar.
Trailing line breaks are dropped and every other line break becomes one space.
*/}}
{{- define "controller.oneLineOpts" -}}
{{- regexReplaceAll "\\s*[\r\n]\\s*" (regexReplaceAll "[\r\n]\\s*$" . "") " " -}}
{{- end -}}

{{/*
Create the HTTP port for interacting with the controller
*/}}
{{- define "controller.httpPort" -}}
{{- if .Values.controller.httpsKeyStore.enable -}}
    {{- .Values.controller.httpsKeyStore.httpPort -}}
{{- else -}}
    {{- .Values.controller.targetPort -}}
{{- end -}}
{{- end -}}

{{- define "jenkins.configReloadContainer" -}}
{{- $root := index . 0 -}}
{{- $containerName := index . 1 -}}
{{- $containerType := index . 2 -}}
- name: {{ $containerName }}
  image: "{{ $root.Values.controller.sidecars.configAutoReload.image.registry }}/{{ $root.Values.controller.sidecars.configAutoReload.image.repository }}:{{ $root.Values.controller.sidecars.configAutoReload.image.tag }}"
  imagePullPolicy: {{ $root.Values.controller.sidecars.configAutoReload.imagePullPolicy }}
  {{- if $root.Values.controller.sidecars.configAutoReload.containerSecurityContext }}
  securityContext: {{- toYaml $root.Values.controller.sidecars.configAutoReload.containerSecurityContext | nindent 4 }}
  {{- end }}
  {{- if $root.Values.controller.sidecars.configAutoReload.envFrom }}
  envFrom:
{{ (tpl (toYaml $root.Values.controller.sidecars.configAutoReload.envFrom) $root) | indent 4 }}
  {{- end }}
  env:
    - name: POD_NAME
      valueFrom:
        fieldRef:
          fieldPath: metadata.name
    - name: LABEL
      value: "{{ template "jenkins.fullname" $root }}-jenkins-config"
    - name: HEALTH_PORT
      value: "{{ $root.Values.controller.sidecars.configAutoReload.healthPort }}"
    - name: FOLDER
      value: "{{ $root.Values.controller.sidecars.configAutoReload.folder }}"
    - name: NAMESPACE
      value: '{{ $root.Values.controller.sidecars.configAutoReload.searchNamespace | default (include "jenkins.namespace" $root) }}'
    {{- if eq $containerType "init" }}
    - name: METHOD
      value: "LIST"
    {{- else if $root.Values.controller.sidecars.configAutoReload.sleepTime }}
    - name: METHOD
      value: "SLEEP"
    - name: SLEEP_TIME
      value: "{{ $root.Values.controller.sidecars.configAutoReload.sleepTime }}"
    {{- end }}
    {{- if eq $containerType "sidecar" }}
    {{- $scheme := default "http" $root.Values.controller.sidecars.configAutoReload.scheme | toString }}
    {{- $port := include "controller.httpPort" $root }}
    {{- $keystoreHTTPS := and $root.Values.controller.httpsKeyStore.enable (not $root.Values.controller.overrideArgs) }}
    {{- if and $keystoreHTTPS (eq (lower $scheme) "https") }}
    {{- $port = $root.Values.controller.targetPort }}
    {{- end }}
    - name: REQ_URL
      value: "{{ $scheme }}://localhost:{{ $port }}{{ $root.Values.controller.jenkinsUriPrefix }}/reload-configuration-as-code/?casc-reload-token=$(POD_NAME)"
    - name: REQ_METHOD
      value: "POST"
    - name: REQ_RETRY_CONNECT
      value: "{{ $root.Values.controller.sidecars.configAutoReload.reqRetryConnect }}"
      {{- if $root.Values.controller.sidecars.configAutoReload.skipTlsVerify }}
    - name: REQ_SKIP_TLS_VERIFY
      value: "true"
      {{- end }}
    {{- end }}

    {{- if $root.Values.controller.sidecars.configAutoReload.env }}
    {{- range $envVarItem := $root.Values.controller.sidecars.configAutoReload.env -}}
        {{- if or (ne $containerType "init") (ne .name "METHOD") }}
{{- (tpl (toYaml (list $envVarItem)) $root) | nindent 4 }}
        {{- end -}}
    {{- end -}}
    {{- end }}
    {{- if $root.Values.controller.sidecars.configAutoReload.logging.configuration.override }}
    - name: LOG_CONFIG
      value: "{{ $root.Values.controller.jenkinsHome }}/auto-reload/auto-reload-config.yaml"
    {{- end }}

  resources:
{{ toYaml $root.Values.controller.sidecars.configAutoReload.resources | indent 4 }}
  volumeMounts:
    - name: sc-config-volume
      mountPath: {{ $root.Values.controller.sidecars.configAutoReload.folder | quote }}
    - name: jenkins-home
      mountPath: {{ $root.Values.controller.jenkinsHome }}
      {{- if $root.Values.persistence.subPath }}
      subPath: {{ $root.Values.persistence.subPath }}
      {{- end }}
    - name: tmp-volume
      mountPath: /tmp
    {{- if $root.Values.controller.sidecars.configAutoReload.logging.configuration.override }}
    - name: auto-reload-config
      mountPath: {{ $root.Values.controller.jenkinsHome }}/auto-reload
    - name: auto-reload-config-logs
      mountPath: {{ $root.Values.controller.jenkinsHome }}/auto-reload-logs
    {{- end }}
    {{- if $root.Values.controller.sidecars.configAutoReload.additionalVolumeMounts }}
{{ (tpl (toYaml $root.Values.controller.sidecars.configAutoReload.additionalVolumeMounts) $root) | indent 4 }}
    {{- end }}

{{- end -}}

{{- define "controller.replicas" -}}
{{- $replicas := int (default 1 .Values.controller.replicas) -}}
{{- if or (lt $replicas 0) (gt $replicas 1) -}}
{{- fail "controller.replicas must be 0 or 1" -}}
{{- end -}}
{{- .Values.controller.replicas -}}
{{- end -}}

{{- /*
Render a label value as a quoted string. Numbers and booleans use their JSON
form, because quote would write a number such as 20240101 from a values file as
2.0240101e+07. A number that cannot be written exactly that way fails, and
values whose exact text matters, such as 010 or 1.10, have to be quoted in the
values.
*/}}
{{- define "jenkins.labelValue" -}}
{{- if kindIs "string" . -}}
{{- . | quote -}}
{{- else if kindIs "float64" . -}}
{{- $json := toJson . -}}
{{- if or (ge . 9007199254740992.0) (le . -9007199254740992.0) -}}
{{- fail (printf "the label value %s cannot be written exactly as a number, quote it in the values" $json) -}}
{{- end -}}
{{- $json | quote -}}
{{- else if or (kindIs "bool" .) (kindIs "int" .) (kindIs "int64" .) -}}
{{- toJson . | quote -}}
{{- else -}}
{{- fail (printf "a label value must be a string, a number or a boolean, not a %s: %v" (kindOf .) .) -}}
{{- end -}}
{{- end -}}

{{- /*
Fail with the value's own path when an image is not the registry/repository/tag
map the chart expects, which is what happens when a value such as agent.image is
set to the plain string that older versions of the chart took. Without this the
chart fails with "can't evaluate field repository in type interface {}" and a
line of _helpers.tpl, leaving the offending value to be guessed.
Takes a dict with `image`, the value, and `path`, its path in the values.
*/}}
{{- define "jenkins.validateImage" -}}
{{- if kindIs "invalid" .image -}}
{{- fail (printf "`%s` must be a map with `repository` and `tag` keys, but it is not set. Set `%s.repository` and `%s.tag`." .path .path .path) -}}
{{- else if not (kindIs "map" .image) -}}
{{- fail (printf "`%s` must be a map with `repository` and `tag` keys, not a %s. Set `%s.repository` and `%s.tag` instead. Got: %v" .path (kindOf .image) .path .path .image) -}}
{{- end -}}
{{- end -}}
