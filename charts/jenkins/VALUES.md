# Jenkins

## Configuration

The following tables list the configurable parameters of the Jenkins chart and their default values.

## Values

| Key | Type | Description | Default |
|:----|:-----|:---------|:------------|
| [additionalAgents](./values.yaml#L1291) | object | Configure additional | `{}` |
| [additionalClouds](./values.yaml#L1318) | object |  | `{}` |
| [agent.TTYEnabled](./values.yaml#L1196) | bool | Allocate pseudo tty to the side container | `false` |
| [agent.activeContainers](./values.yaml#L1024) | bool | Switch `container` steps (on Linux nodes) to use an active listener over the Remoting channel instead of WebSocket exec via the Kubernetes API server. This flag corresponds to the "Use active containers" flag in kubernetes plugin UI | `true` |
| [agent.addMasterProxyEnvVars](./values.yaml#L993) | bool | Add the environment proxy settings form jenkins controller to the agents. | `false` |
| [agent.additionalContainers](./values.yaml#L1244) | list | Add additional containers to the agents | `[]` |
| [agent.agentInjection](./values.yaml#L1020) | bool | Inject the agent into the pod at runtime instead of running a dedicated jnlp container. This flag corresponds to the "Inject Jenkins agent in agent container" flag of the pod template in kubernetes plugin UI | `false` |
| [agent.alwaysPullImage](./values.yaml#L1089) | bool | Always pull agent container image before build | `false` |
| [agent.annotations](./values.yaml#L1240) | object | Annotations to apply to the pod | `{}` |
| [agent.args](./values.yaml#L1190) | string | Arguments passed to command to execute | `"${computer.jnlpmac} ${computer.name}"` |
| [agent.command](./values.yaml#L1188) | string | Command to execute when side container starts | `nil` |
| [agent.componentName](./values.yaml#L1057) | string |  | `"jenkins-agent"` |
| [agent.connectTimeout](./values.yaml#L1238) | int | Timeout in seconds for an agent to be online | `100` |
| [agent.containerCap](./values.yaml#L1198) | int | Max number of agents to launch for a whole cluster. | `10` |
| [agent.customJenkinsLabels](./values.yaml#L1052) | list | Append Jenkins labels to the agent | `[]` |
| [agent.defaultsProviderTemplate](./values.yaml#L998) | string | The name of the pod template to use for providing default values | `""` |
| [agent.directConnection](./values.yaml#L1060) | bool |  | `false` |
| [agent.disableDefaultAgent](./values.yaml#L1262) | bool | Disable the default Jenkins Agent configuration | `false` |
| [agent.enabled](./values.yaml#L996) | bool | Enable Kubernetes plugin jnlp-agent podTemplate | `true` |
| [agent.envVars](./values.yaml#L1171) | list | Environment variables for the agent Pod | `[]` |
| [agent.garbageCollection.enabled](./values.yaml#L1207) | bool | When enabled, Jenkins will periodically check for orphan pods that have not been touched for the given timeout period and delete them. | `false` |
| [agent.garbageCollection.namespaces](./values.yaml#L1209) | string | Namespaces to look at for garbage collection, in addition to the default namespace defined for the cloud. One namespace per line. | `""` |
| [agent.garbageCollection.timeout](./values.yaml#L1214) | int | Timeout value for orphaned pods | `300` |
| [agent.hostNetworking](./values.yaml#L1068) | bool | Enables the agent to use the host network | `false` |
| [agent.idleMinutes](./values.yaml#L1217) | int | Allows the Pod to remain active for reuse until the configured number of minutes has passed since the last step was executed on it | `0` |
| [agent.image.registry](./values.yaml#L1043) | string | Registry to pull the agent jnlp image from | `""` |
| [agent.image.repository](./values.yaml#L1045) | string | Repository to pull the agent jnlp image from | `"jenkins/inbound-agent"` |
| [agent.image.tag](./values.yaml#L1047) | string | Tag of the image to pull | `"3398.v6017b_7079644-2-jdk25"` |
| [agent.imagePullSecretName](./values.yaml#L1056) | string | Name of the secret to be used to pull the image | `nil` |
| [agent.inheritYamlMergeStrategy](./values.yaml#L1236) | bool | Controls whether the defined yaml merge strategy will be inherited if another defined pod template is configured to inherit from the current one | `false` |
| [agent.instanceCap](./values.yaml#L1200) | int | Max number of agents to launch for this type of agent | `2147483647` |
| [agent.jenkinsLabelOverride](./values.yaml#L1054) | string | Override the entire Jenkins agent label, including the generated label and customJenkinsLabels. Leave empty to use both. | `""` |
| [agent.jenkinsTunnel](./values.yaml#L1014) | string | Overrides the Kubernetes Jenkins tunnel | `nil` |
| [agent.jenkinsUrl](./values.yaml#L1010) | string | Overrides the Kubernetes Jenkins URL | `nil` |
| [agent.jnlpregistry](./values.yaml#L1040) | string | Custom registry used to pull the agent jnlp image from | `nil` |
| [agent.kubernetesConnectTimeout](./values.yaml#L1026) | int | The connection timeout in seconds for connections to Kubernetes API. The minimum value is 5 | `5` |
| [agent.kubernetesReadTimeout](./values.yaml#L1028) | int | The read timeout in seconds for connections to Kubernetes API. The minimum value is 15 | `15` |
| [agent.livenessProbe](./values.yaml#L1079) | object |  | `{}` |
| [agent.maxRequestsPerHostStr](./values.yaml#L1030) | string | The maximum concurrent connections to Kubernetes API | `"32"` |
| [agent.namespace](./values.yaml#L1036) | string | Namespace in which the Kubernetes agents should be launched | `nil` |
| [agent.nodeSelector](./values.yaml#L1182) | object | Node labels for pod assignment | `{}` |
| [agent.nodeUsageMode](./values.yaml#L1050) | string |  | `"NORMAL"` |
| [agent.podLabels](./values.yaml#L1038) | object | Custom Pod labels (an object with `label-key: label-value` pairs) | `{}` |
| [agent.podName](./values.yaml#L1202) | string | Agent Pod base name | `"default"` |
| [agent.podRetention](./values.yaml#L1098) | string |  | `"Never"` |
| [agent.podTemplates](./values.yaml#L1272) | object | Configures extra pod templates for the default kubernetes cloud | `{}` |
| [agent.privileged](./values.yaml#L1062) | bool | Agent privileged container | `false` |
| [agent.resources](./values.yaml#L1070) | object | Resources allocation (Requests and Limits) | `{"limits":{"cpu":"512m","memory":"512Mi"},"requests":{"cpu":"512m","memory":"512Mi"}}` |
| [agent.restrictedPssSecurityContext](./values.yaml#L1095) | bool | Set a restricted securityContext on jnlp containers | `false` |
| [agent.retentionTimeout](./values.yaml#L1032) | int | Time in minutes after which the Kubernetes cloud plugin will clean up an idle worker that has not already terminated | `5` |
| [agent.runAsGroup](./values.yaml#L1066) | string | Configure container group | `nil` |
| [agent.runAsUser](./values.yaml#L1064) | string | Configure container user | `nil` |
| [agent.secretEnvVars](./values.yaml#L1175) | list | Mount a secret as environment variable | `[]` |
| [agent.serviceAccount](./values.yaml#L1006) | string | Override the default service account | `serviceAccountAgent.name` if `agent.useDefaultServiceAccount` is `true` |
| [agent.showRawYaml](./values.yaml#L1102) | bool |  | `true` |
| [agent.sideContainerName](./values.yaml#L1192) | string | Side container name | `"jnlp"` |
| [agent.skipTlsVerify](./values.yaml#L1016) | bool | Disables the verification of the controller certificate on remote connection. This flag correspond to the "Disable https certificate check" flag in kubernetes plugin UI | `false` |
| [agent.usageRestricted](./values.yaml#L1018) | bool | Enable the possibility to restrict the usage of this agent to specific folder. This flag correspond to the "Restrict pipeline support to authorized folders" flag in kubernetes plugin UI | `false` |
| [agent.useDefaultServiceAccount](./values.yaml#L1002) | bool | Use `serviceAccountAgent.name` as the default value for defaults template `serviceAccount` | `true` |
| [agent.useJenkinsProxy](./values.yaml#L1022) | bool | Connect to the Kubernetes API through the proxy configured in Jenkins (Manage Jenkins > System > HTTP Proxy). This flag corresponds to the "Use Jenkins Proxy" flag in kubernetes plugin UI | `false` |
| [agent.volumes](./values.yaml#L1109) | list | Additional volumes | `[]` |
| [agent.waitForPodSec](./values.yaml#L1034) | int | Seconds to wait for pod to be running | `600` |
| [agent.websocket](./values.yaml#L1059) | bool | Enables agent communication via websockets | `false` |
| [agent.workingDir](./values.yaml#L1049) | string | Configure working directory for default agent | `"/home/jenkins/agent"` |
| [agent.workspaceVolume](./values.yaml#L1144) | object | Workspace volume (defaults to EmptyDir) | `{}` |
| [agent.yamlMergeStrategy](./values.yaml#L1234) | string | Defines how the raw yaml field gets merged with yaml definitions from inherited pod templates. Possible values: "merge" or "override" | `"override"` |
| [agent.yamlTemplate](./values.yaml#L1223) | string | The raw yaml of a Pod API Object to merge into the agent spec | `""` |
| [awsSecurityGroupPolicies.enabled](./values.yaml#L1458) | bool |  | `false` |
| [awsSecurityGroupPolicies.policies[0].name](./values.yaml#L1460) | string |  | `""` |
| [awsSecurityGroupPolicies.policies[0].podSelector](./values.yaml#L1462) | object |  | `{}` |
| [awsSecurityGroupPolicies.policies[0].securityGroupIds](./values.yaml#L1461) | list |  | `[]` |
| [checkDeprecation](./values.yaml#L1455) | bool | Checks if any deprecated values are used | `true` |
| [clusterZone](./values.yaml#L21) | string | Override the cluster name for FQDN resolving | `"cluster.local"` |
| [controller.JCasC.authorizationStrategy](./values.yaml#L575) | string | Jenkins Config as Code Authorization Strategy-section | `nil` |
| [controller.JCasC.configMapAnnotations](./values.yaml#L578) | object | Annotations for the JCasC ConfigMap | `{}` |
| [controller.JCasC.configScripts](./values.yaml#L538) | object | List of Jenkins Config as Code scripts | `{}` |
| [controller.JCasC.configUrls](./values.yaml#L535) | list | Remote URLs for configuration files. | `[]` |
| [controller.JCasC.defaultConfig](./values.yaml#L529) | bool | Enables default Jenkins configuration via configuration as code plugin | `true` |
| [controller.JCasC.overwriteConfiguration](./values.yaml#L533) | bool | Whether Jenkins Config as Code should overwrite any existing configuration | `false` |
| [controller.JCasC.security](./values.yaml#L550) | object | Jenkins Config as Code security-section | `{"apiToken":{"creationOfLegacyTokenEnabled":false,"tokenGenerationOnCreationEnabled":false,"usageStatisticsEnabled":true}}` |
| [controller.JCasC.securityRealm](./values.yaml#L567) | string | Jenkins Config as Code Security Realm-section | `nil` |
| [controller.additionalExistingSecrets](./values.yaml#L488) | list | List of additional existing secrets to mount | `[]` |
| [controller.additionalPlugins](./values.yaml#L438) | list | List of plugins to install in addition to those listed in controller.installPlugins | `[]` |
| [controller.additionalSecrets](./values.yaml#L497) | list | List of additional secrets to create and mount | `[]` |
| [controller.admin.createSecret](./values.yaml#L103) | bool | Create secret for admin user | `true` |
| [controller.admin.existingSecret](./values.yaml#L106) | string | The name of an existing secret containing the admin credentials | `""` |
| [controller.admin.password](./values.yaml#L93) | string | Admin password created as a secret if `controller.admin.createSecret` is true | `<random password>` |
| [controller.admin.passwordKey](./values.yaml#L98) | string | The key in the existing admin secret containing the password | `"jenkins-admin-password"` |
| [controller.admin.userKey](./values.yaml#L96) | string | The key in the existing admin secret containing the username | `"jenkins-admin-user"` |
| [controller.admin.username](./values.yaml#L90) | string | Admin username created as a secret if `controller.admin.createSecret` is true | `"admin"` |
| [controller.affinity](./values.yaml#L703) | object | Affinity settings | `{}` |
| [controller.agentListenerEnabled](./values.yaml#L347) | bool | Create Agent listener service | `true` |
| [controller.agentListenerExternalTrafficPolicy](./values.yaml#L357) | string | Traffic Policy of for the agentListener service | `nil` |
| [controller.agentListenerHostPort](./values.yaml#L351) | string | Host port to listen for agents | `nil` |
| [controller.agentListenerLoadBalancerIP](./values.yaml#L387) | string | Static IP for the agentListener LoadBalancer | `nil` |
| [controller.agentListenerLoadBalancerSourceRanges](./values.yaml#L359) | list | Allowed inbound IP for the agentListener service | `["0.0.0.0/0"]` |
| [controller.agentListenerNodePort](./values.yaml#L353) | string | Node port to listen for agents | `nil` |
| [controller.agentListenerPort](./values.yaml#L349) | int | Listening port for agents | `50000` |
| [controller.agentListenerServiceAnnotations](./values.yaml#L382) | object | Annotations for the agentListener service | `{}` |
| [controller.agentListenerServiceType](./values.yaml#L379) | string | Defines how to expose the agentListener service | `"ClusterIP"` |
| [controller.backendconfig.annotations](./values.yaml#L829) | object | backendconfig annotations | `{}` |
| [controller.backendconfig.apiVersion](./values.yaml#L823) | string | backendconfig API version | `"cloud.google.com/v1"` |
| [controller.backendconfig.enabled](./values.yaml#L821) | bool | Enables backendconfig | `false` |
| [controller.backendconfig.labels](./values.yaml#L827) | object | backendconfig labels | `{}` |
| [controller.backendconfig.name](./values.yaml#L825) | string | backendconfig name, the name of the controller Service when empty | `nil` |
| [controller.backendconfig.spec](./values.yaml#L831) | object | backendconfig spec | `{}` |
| [controller.cloudName](./values.yaml#L516) | string | Name of default cloud configuration. | `"kubernetes"` |
| [controller.cloudTraits](./values.yaml#L518) | list | Traits for the chart-generated Kubernetes cloud (for example, `ephemeralContainer`). Additional clouds inherit these unless overridden by `additionalClouds.<name>.controller.cloudTraits`. | `[]` |
| [controller.clusterIP](./values.yaml#L242) | string | k8s service clusterIP. Only used if serviceType is ClusterIP | `nil` |
| [controller.componentName](./values.yaml#L43) | string | Used for label app.kubernetes.io/component | `"jenkins-controller"` |
| [controller.containerEnv](./values.yaml#L168) | list | Environment variables for Jenkins Container | `[]` |
| [controller.containerEnvFrom](./values.yaml#L165) | list | Environment variable sources for Jenkins Container | `[]` |
| [controller.containerSecurityContext](./values.yaml#L222) | object | Allow controlling the securityContext for the jenkins container | `{"allowPrivilegeEscalation":false,"capabilities":{"drop":["ALL"]},"readOnlyRootFilesystem":true,"runAsGroup":1000,"runAsUser":1000,"seccompProfile":{"type":"RuntimeDefault"}}` |
| [controller.csrf.defaultCrumbIssuer.enabled](./values.yaml#L368) | bool | Enable the default CSRF Crumb issuer | `true` |
| [controller.csrf.defaultCrumbIssuer.proxyCompatability](./values.yaml#L370) | bool | Enable proxy compatibility. This setting is ignored if you are not on the current LTS release and will be dropped with the next LTS. | `true` |
| [controller.customInitContainers](./values.yaml#L581) | list | Custom init-container specification in raw-yaml format | `[]` |
| [controller.customJenkinsLabels](./values.yaml#L81) | list | Append Jenkins labels to the controller | `[]` |
| [controller.disableRememberMe](./values.yaml#L72) | bool | Disable use of remember me | `false` |
| [controller.disabledAgentProtocols](./values.yaml#L362) | list | Disabled agent protocols | `["JNLP-connect","JNLP2-connect"]` |
| [controller.dnsConfig](./values.yaml#L727) | object | DNS config for the pod | `{}` |
| [controller.enableRawHtmlMarkupFormatter](./values.yaml#L458) | bool | Enable HTML parsing using OWASP Markup Formatter Plugin (antisamy-markup-formatter) | `false` |
| [controller.enableServiceLinks](./values.yaml#L142) | bool |  | `false` |
| [controller.executorMode](./values.yaml#L78) | string | Sets the executor mode of the Jenkins node. Possible values are "NORMAL" or "EXCLUSIVE" | `"NORMAL"` |
| [controller.existingSecret](./values.yaml#L485) | string |  | `nil` |
| [controller.extraPorts](./values.yaml#L417) | list | Optionally configure other ports to expose in the controller container | `[]` |
| [controller.fsGroup](./values.yaml#L204) | int | Deprecated in favor of `controller.podSecurityContextOverride`. uid that will be used for persistent volume. | `1000` |
| [controller.fsGroupChangePolicy](./values.yaml#L207) | string |  | `"OnRootMismatch"` |
| [controller.googlePodMonitor.enabled](./values.yaml#L916) | bool |  | `false` |
| [controller.googlePodMonitor.scrapeEndpoint](./values.yaml#L919) | string |  | `"/prometheus"` |
| [controller.googlePodMonitor.scrapeInterval](./values.yaml#L917) | string |  | `"60s"` |
| [controller.healthProbes](./values.yaml#L277) | bool | Enable Kubernetes Probes configuration configured in `controller.probes` | `true` |
| [controller.hostAliases](./values.yaml#L868) | list | Allows for adding entries to Pod /etc/hosts | `[]` |
| [controller.hostNetworking](./values.yaml#L83) | bool |  | `false` |
| [controller.httpRoute.annotations](./values.yaml#L861) | object | HTTPRoute annotations | `{}` |
| [controller.httpRoute.apiVersion](./values.yaml#L848) | string |  | `"gateway.networking.k8s.io/v1"` |
| [controller.httpRoute.enabled](./values.yaml#L847) | bool |  | `false` |
| [controller.httpRoute.extraRules](./values.yaml#L859) | list |  | `[]` |
| [controller.httpRoute.filters](./values.yaml#L863) | list | Filters applied to the default HTTPRoute rule | `[]` |
| [controller.httpRoute.hostnames](./values.yaml#L857) | list | Hostnames to use for the http route, only used if reuseIngressConfiguration is false. They can use templates, such as `{{ .Release.Name }}`. | `[]` |
| [controller.httpRoute.kind](./values.yaml#L849) | string |  | `"HTTPRoute"` |
| [controller.httpRoute.parentRefs](./values.yaml#L851) | list |  | `[]` |
| [controller.httpRoute.reuseIngressConfiguration](./values.yaml#L855) | bool |  | `false` |
| [controller.httpRoute.timeouts](./values.yaml#L865) | object | Timeouts applied to the default HTTPRoute rule. Requires Gateway API v1.2+ and controller support | `{}` |
| [controller.httpsKeyStore.disableSecretMount](./values.yaml#L935) | bool |  | `false` |
| [controller.httpsKeyStore.enable](./values.yaml#L926) | bool | Enables HTTPS keystore on jenkins controller | `false` |
| [controller.httpsKeyStore.fileName](./values.yaml#L943) | string | Jenkins keystore filename which will appear under controller.httpsKeyStore.path | `"keystore.jks"` |
| [controller.httpsKeyStore.httpPort](./values.yaml#L939) | int | HTTP Port that Jenkins should listen to along with HTTPS, it also serves as the liveness and readiness probes port. | `8081` |
| [controller.httpsKeyStore.jenkinsHttpsJksPasswordSecretKey](./values.yaml#L934) | string | Name of the key in the secret that contains the JKS password | `"https-jks-password"` |
| [controller.httpsKeyStore.jenkinsHttpsJksPasswordSecretName](./values.yaml#L932) | string | Name of the secret that contains the JKS password, if it is not in the same secret as the JKS file | `""` |
| [controller.httpsKeyStore.jenkinsHttpsJksSecretKey](./values.yaml#L930) | string | Name of the key in the secret that already has SSL keystore | `"jenkins-jks-file"` |
| [controller.httpsKeyStore.jenkinsHttpsJksSecretName](./values.yaml#L928) | string | Name of the secret that already has SSL keystore | `""` |
| [controller.httpsKeyStore.jenkinsKeyStoreBase64Encoded](./values.yaml#L948) | string | Base64 encoded Keystore content. Keystore must be converted to base64 then being pasted here | `nil` |
| [controller.httpsKeyStore.password](./values.yaml#L945) | string | Jenkins keystore password | `"password"` |
| [controller.httpsKeyStore.path](./values.yaml#L941) | string | Path of HTTPS keystore file | `"/var/jenkins_keystore"` |
| [controller.image.pullPolicy](./values.yaml#L56) | string | Controller image pull policy | `"Always"` |
| [controller.image.registry](./values.yaml#L46) | string | Controller image registry | `"docker.io"` |
| [controller.image.repository](./values.yaml#L48) | string | Controller image repository | `"jenkins/jenkins"` |
| [controller.image.tag](./values.yaml#L51) | string | Controller image tag override; i.e., tag: "2.440.1-jdk21" | `nil` |
| [controller.image.tagLabel](./values.yaml#L54) | string | Controller image tag label | `"jdk25"` |
| [controller.imagePullSecretName](./values.yaml#L62) | string | Controller image pull secret | `nil` |
| [controller.ingress.annotations](./values.yaml#L755) | object | Primary Ingress annotations | `{}` |
| [controller.ingress.apiVersion](./values.yaml#L751) | string | Primary Ingress API version | `"networking.k8s.io/v1"` |
| [controller.ingress.enabled](./values.yaml#L731) | bool | Enables the Primary ingress | `false` |
| [controller.ingress.hostName](./values.yaml#L771) | string | Primary Ingress hostname | `nil` |
| [controller.ingress.ingressClassName](./values.yaml#L763) | string | Primary Ingress ingressClassName | `nil` |
| [controller.ingress.labels](./values.yaml#L753) | object | Primary Ingress labels | `{}` |
| [controller.ingress.path](./values.yaml#L767) | string | Primary Ingress path | `nil` |
| [controller.ingress.pathType](./values.yaml#L746) | string | Primary Ingress rule pathType, choices are: Exact, ImplementationSpecific, Prefix | `"ImplementationSpecific"` |
| [controller.ingress.paths](./values.yaml#L735) | list | Override for the default Primary Ingress paths | `[]` |
| [controller.ingress.resourceRootUrl](./values.yaml#L773) | string | Primary Hostname to serve assets from | `nil` |
| [controller.ingress.tls](./values.yaml#L775) | list | Primary Ingress TLS configuration | `[]` |
| [controller.initConfigMap](./values.yaml#L475) | string | Name of the existing ConfigMap that contains init scripts | `nil` |
| [controller.initContainerEnv](./values.yaml#L159) | list | Environment variables for Init Container | `[]` |
| [controller.initContainerEnvFrom](./values.yaml#L155) | list | Environment variable sources for Init Container | `[]` |
| [controller.initContainerResources](./values.yaml#L146) | object | Resources allocation (Requests and Limits) for Init Container | `{}` |
| [controller.initScripts](./values.yaml#L471) | object | Map of groovy init scripts to be executed during Jenkins controller start | `{}` |
| [controller.initializeOnce](./values.yaml#L443) | bool | Initialize only on first installation. Ensures plugins do not get updated inadvertently. Requires `persistence.enabled` to be set to `true` | `false` |
| [controller.installLatestPlugins](./values.yaml#L432) | bool | Download the minimum required version or latest version of all dependencies | `true` |
| [controller.installLatestSpecifiedPlugins](./values.yaml#L435) | bool | Set to true to download the latest version of any plugin that is requested to have the latest version | `false` |
| [controller.installPlugins](./values.yaml#L424) | list | List of Jenkins plugins to install. If you don't want to install plugins, set it to `false` | `["kubernetes:4568.v451eb_61b_83ea_","workflow-aggregator:608.v67378e9d3db_1","git:5.11.1","configuration-as-code:2166.v72b_0b_61a_8482"]` |
| [controller.javaOpts](./values.yaml#L174) | string | Append to `JAVA_OPTS` env var. Put JVM options and system properties (`-D...`) here. Line breaks are replaced with spaces | `nil` |
| [controller.jenkinsAdminEmail](./values.yaml#L108) | string | Email address for the administrator of the Jenkins instance | `nil` |
| [controller.jenkinsHome](./values.yaml#L113) | string | Custom Jenkins home path | `"/var/jenkins_home"` |
| [controller.jenkinsOpts](./values.yaml#L176) | string | Append to `JENKINS_OPTS` env var. These are Jenkins command line arguments (`--...`), so system properties (`-D...`) belong in `javaOpts`. Line breaks are replaced with spaces | `nil` |
| [controller.jenkinsRef](./values.yaml#L118) | string | Custom Jenkins reference path | `"/usr/share/jenkins/ref"` |
| [controller.jenkinsUriPrefix](./values.yaml#L191) | string | Root URI Jenkins will be served on | `nil` |
| [controller.jenkinsUrl](./values.yaml#L186) | string | Set Jenkins URL if you are not using the ingress definitions provided by the chart | `nil` |
| [controller.jenkinsUrlProtocol](./values.yaml#L183) | string | Set protocol for Jenkins URL; `https` if `controller.ingress.tls`, `http` otherwise | `nil` |
| [controller.jenkinsWar](./values.yaml#L121) | string |  | `"/usr/share/jenkins/jenkins.war"` |
| [controller.jmxPort](./values.yaml#L414) | string | Open a port, for JMX stats | `nil` |
| [controller.legacyRemotingSecurityEnabled](./values.yaml#L390) | bool | Whether legacy remoting security should be enabled | `false` |
| [controller.lifecycle](./values.yaml#L64) | object | Lifecycle specification for controller-container | `{}` |
| [controller.loadBalancerIP](./values.yaml#L405) | string | Optionally assign a known public LB IP | `nil` |
| [controller.loadBalancerSourceRanges](./values.yaml#L401) | list | Allowed inbound IP addresses | `["0.0.0.0/0"]` |
| [controller.markupFormatter](./values.yaml#L462) | string | Yaml of the markup formatter to use | `"plainText"` |
| [controller.nodePort](./values.yaml#L248) | string | k8s node port. Only used if serviceType is NodePort | `nil` |
| [controller.nodeSelector](./values.yaml#L690) | object | Node labels for pod assignment | `{}` |
| [controller.numExecutors](./values.yaml#L75) | int | Set Number of executors | `0` |
| [controller.overwritePlugins](./values.yaml#L447) | bool | Overwrite installed plugins on start | `false` |
| [controller.overwritePluginsFromImage](./values.yaml#L451) | bool | Overwrite plugins that are already installed in the controller image | `true` |
| [controller.podAnnotations](./values.yaml#L711) | object | Annotations for controller pod | `{}` |
| [controller.podDisruptionBudget.annotations](./values.yaml#L341) | object |  | `{}` |
| [controller.podDisruptionBudget.apiVersion](./values.yaml#L339) | string | Policy API version | `"policy/v1beta1"` |
| [controller.podDisruptionBudget.enabled](./values.yaml#L334) | bool | Enable Kubernetes Pod Disruption Budget configuration | `false` |
| [controller.podDisruptionBudget.labels](./values.yaml#L342) | object |  | `{}` |
| [controller.podDisruptionBudget.maxUnavailable](./values.yaml#L344) | string | Number of pods that can be unavailable. Either an absolute number or a percentage | `"0"` |
| [controller.podLabels](./values.yaml#L270) | object | Custom Pod labels (an object with `label-key: label-value` pairs) | `{}` |
| [controller.podSecurityContextOverride](./values.yaml#L219) | string | Completely overwrites the contents of the pod security context, ignoring the values provided for `runAsUser` and `fsGroup` | `nil` |
| [controller.priorityClassName](./values.yaml#L708) | string | The name of a `priorityClass` to apply to the controller pod | `nil` |
| [controller.probes.livenessProbe.failureThreshold](./values.yaml#L295) | int | Set the failure threshold for the liveness probe | `5` |
| [controller.probes.livenessProbe.httpGet.path](./values.yaml#L298) | string | Set the Pod's HTTP path for the liveness probe | `"{{ default \"\" .Values.controller.jenkinsUriPrefix }}/login"` |
| [controller.probes.livenessProbe.httpGet.port](./values.yaml#L300) | string | Set the Pod's HTTP port to use for the liveness probe | `"http"` |
| [controller.probes.livenessProbe.initialDelaySeconds](./values.yaml#L309) | string | Set the initial delay for the liveness probe in seconds | `nil` |
| [controller.probes.livenessProbe.periodSeconds](./values.yaml#L302) | int | Set the time interval between two liveness probes executions in seconds | `10` |
| [controller.probes.livenessProbe.timeoutSeconds](./values.yaml#L304) | int | Set the timeout for the liveness probe in seconds | `5` |
| [controller.probes.readinessProbe.failureThreshold](./values.yaml#L313) | int | Set the failure threshold for the readiness probe | `3` |
| [controller.probes.readinessProbe.httpGet.path](./values.yaml#L316) | string | Set the Pod's HTTP path for the liveness probe | `"{{ default \"\" .Values.controller.jenkinsUriPrefix }}/login"` |
| [controller.probes.readinessProbe.httpGet.port](./values.yaml#L318) | string | Set the Pod's HTTP port to use for the readiness probe | `"http"` |
| [controller.probes.readinessProbe.initialDelaySeconds](./values.yaml#L327) | string | Set the initial delay for the readiness probe in seconds | `nil` |
| [controller.probes.readinessProbe.periodSeconds](./values.yaml#L320) | int | Set the time interval between two readiness probes executions in seconds | `10` |
| [controller.probes.readinessProbe.timeoutSeconds](./values.yaml#L322) | int | Set the timeout for the readiness probe in seconds | `5` |
| [controller.probes.startupProbe.failureThreshold](./values.yaml#L282) | int | Set the failure threshold for the startup probe | `12` |
| [controller.probes.startupProbe.httpGet.path](./values.yaml#L285) | string | Set the Pod's HTTP path for the startup probe | `"{{ default \"\" .Values.controller.jenkinsUriPrefix }}/login"` |
| [controller.probes.startupProbe.httpGet.port](./values.yaml#L287) | string | Set the Pod's HTTP port to use for the startup probe | `"http"` |
| [controller.probes.startupProbe.periodSeconds](./values.yaml#L289) | int | Set the time interval between two startup probes executions in seconds | `10` |
| [controller.probes.startupProbe.timeoutSeconds](./values.yaml#L291) | int | Set the timeout for the startup probe in seconds | `5` |
| [controller.projectNamingStrategy](./values.yaml#L454) | string |  | `"standard"` |
| [controller.prometheus.alertingRulesAdditionalLabels](./values.yaml#L901) | object | Additional labels to add to the PrometheusRule object | `{}` |
| [controller.prometheus.alertingrules](./values.yaml#L899) | list | Array of prometheus alerting rules | `[]` |
| [controller.prometheus.enabled](./values.yaml#L884) | bool | Enables prometheus service monitor | `false` |
| [controller.prometheus.metricRelabelings](./values.yaml#L911) | list |  | `[]` |
| [controller.prometheus.prometheusRuleNamespace](./values.yaml#L903) | string | Set a custom namespace where to deploy PrometheusRule resource | `""` |
| [controller.prometheus.relabelings](./values.yaml#L909) | list |  | `[]` |
| [controller.prometheus.scrapeEndpoint](./values.yaml#L893) | string | The endpoint prometheus should get metrics from | `"/prometheus"` |
| [controller.prometheus.scrapeInterval](./values.yaml#L890) | string | How often prometheus should scrape metrics | `"60s"` |
| [controller.prometheus.serviceMonitorAdditionalLabels](./values.yaml#L886) | object | Additional labels to add to the service monitor object | `{}` |
| [controller.prometheus.serviceMonitorNamespace](./values.yaml#L888) | string | Set a custom namespace where to deploy ServiceMonitor resource | `nil` |
| [controller.prometheus.tlsConfig](./values.yaml#L895) | object | ServiceMonitor TLS settings, such as serverName and a CA reference. A non-empty map enables HTTPS scraping. | `{}` |
| [controller.publishNotReadyAddresses](./values.yaml#L256) | string |  | `nil` |
| [controller.replicas](./values.yaml#L59) | int | Number of replicas. Max 1. Can be set to 0 for maintenance scenarios. | `1` |
| [controller.resources](./values.yaml#L127) | object | Resource allocation (Requests and Limits) | `{"limits":{"cpu":"2000m","memory":"4096Mi"},"requests":{"cpu":"50m","memory":"256Mi"}}` |
| [controller.revisionHistoryLimit](./values.yaml#L721) | string | Maximum number of revisions that will be maintained in the StatefulSet's revision history | `nil` |
| [controller.route.annotations](./values.yaml#L840) | object | Route annotations | `{}` |
| [controller.route.enabled](./values.yaml#L836) | bool | Enables openshift route | `false` |
| [controller.route.labels](./values.yaml#L838) | object | Route labels | `{}` |
| [controller.route.path](./values.yaml#L842) | string | Route host. When `controller.ingress.hostName` and `controller.jenkinsUrl` are not set, it is also used for the Jenkins URL (`https://<path>`, the Route terminates TLS at the edge) | `nil` |
| [controller.runAsUser](./values.yaml#L201) | int | Deprecated in favor of `controller.podSecurityContextOverride`. uid that jenkins runs with. | `1000` |
| [controller.schedulerName](./values.yaml#L686) | string | Name of the Kubernetes scheduler to use | `""` |
| [controller.scriptApproval](./values.yaml#L466) | list | List of groovy functions to approve | `[]` |
| [controller.secondaryingress.annotations](./values.yaml#L800) | object | Secondary Ingress annotations | `{}` |
| [controller.secondaryingress.apiVersion](./values.yaml#L796) | string | Secondary Ingress API version | `"networking.k8s.io/v1"` |
| [controller.secondaryingress.enabled](./values.yaml#L786) | bool | Enables the Secondary Ingress | `false` |
| [controller.secondaryingress.hostName](./values.yaml#L809) | string | Secondary Ingress hostname | `nil` |
| [controller.secondaryingress.ingressClassName](./values.yaml#L806) | string | Secondary Ingress ingressClassName | `nil` |
| [controller.secondaryingress.labels](./values.yaml#L798) | object | Secondary Ingress labels | `{}` |
| [controller.secondaryingress.pathType](./values.yaml#L792) | string | Secondary Ingress rule pathType, choices are: Exact, ImplementationSpecific, Prefix | `"ImplementationSpecific"` |
| [controller.secondaryingress.paths](./values.yaml#L790) | list | Secondary Ingress paths | `[]` |
| [controller.secondaryingress.tls](./values.yaml#L811) | string | Secondary Ingress TLS configuration | `nil` |
| [controller.secretClaims](./values.yaml#L509) | list | List of `SecretClaim` resources to create | `[]` |
| [controller.securityContextCapabilities](./values.yaml#L210) | object | Deprecated and ignored, because Kubernetes does not allow `capabilities` in the pod security context. Set capabilities with `controller.containerSecurityContext.capabilities` instead. | `{}` |
| [controller.serviceAnnotations](./values.yaml#L259) | object | Jenkins controller service annotations | `{}` |
| [controller.serviceEnabled](./values.yaml#L234) | bool | enable or disable the controller k8s service | `true` |
| [controller.serviceExternalTrafficPolicy](./values.yaml#L252) | string |  | `nil` |
| [controller.serviceLabels](./values.yaml#L265) | object | Labels for the Jenkins controller-service | `{}` |
| [controller.servicePort](./values.yaml#L244) | int | k8s service port | `8080` |
| [controller.serviceType](./values.yaml#L239) | string | k8s service type | `"ClusterIP"` |
| [controller.shareProcessNamespace](./values.yaml#L136) | bool |  | `false` |
| [controller.sidecars.additionalSidecarContainers](./values.yaml#L668) | list | Configures additional sidecar container(s) for the Jenkins controller | `[]` |
| [controller.sidecars.configAutoReload.additionalVolumeMounts](./values.yaml#L614) | list | Enables additional volume mounts for the config auto-reload container | `[]` |
| [controller.sidecars.configAutoReload.containerSecurityContext](./values.yaml#L658) | object | Enable container security context | `{"allowPrivilegeEscalation":false,"capabilities":{"drop":["ALL"]},"readOnlyRootFilesystem":true,"seccompProfile":{"type":"RuntimeDefault"}}` |
| [controller.sidecars.configAutoReload.enabled](./values.yaml#L594) | bool | Enable Jenkins Config as Code auto-reload | `true` |
| [controller.sidecars.configAutoReload.env](./values.yaml#L646) | list | Environment variables for the Jenkins Config as Code auto-reload container | `[]` |
| [controller.sidecars.configAutoReload.envFrom](./values.yaml#L644) | list | Environment variable sources for the Jenkins Config as Code auto-reload container | `[]` |
| [controller.sidecars.configAutoReload.folder](./values.yaml#L651) | string |  | `"/var/jenkins_home/casc_configs"` |
| [controller.sidecars.configAutoReload.healthPort](./values.yaml#L604) | int | Port for sidecar health probes | `8060` |
| [controller.sidecars.configAutoReload.image.registry](./values.yaml#L597) | string | Registry for the image that triggers the reload | `"docker.io"` |
| [controller.sidecars.configAutoReload.image.repository](./values.yaml#L599) | string | Repository of the image that triggers the reload | `"kiwigrid/k8s-sidecar"` |
| [controller.sidecars.configAutoReload.image.tag](./values.yaml#L601) | string | Tag for the image that triggers the reload | `"2.20.1"` |
| [controller.sidecars.configAutoReload.imagePullPolicy](./values.yaml#L602) | string |  | `"IfNotPresent"` |
| [controller.sidecars.configAutoReload.logging](./values.yaml#L621) | object | Config auto-reload logging settings | `{"configuration":{"backupCount":3,"formatter":"JSON","logLevel":"INFO","logToConsole":true,"logToFile":false,"maxBytes":1024,"override":false}}` |
| [controller.sidecars.configAutoReload.logging.configuration.override](./values.yaml#L625) | bool | Enables custom log config utilizing using the settings below. | `false` |
| [controller.sidecars.configAutoReload.reqRetryConnect](./values.yaml#L639) | int | How many connection-related errors to retry on | `10` |
| [controller.sidecars.configAutoReload.resources](./values.yaml#L605) | object |  | `{}` |
| [controller.sidecars.configAutoReload.scheme](./values.yaml#L634) | string | The scheme to use when connecting to the Jenkins configuration as code endpoint | `"http"` |
| [controller.sidecars.configAutoReload.skipTlsVerify](./values.yaml#L636) | bool | Skip TLS verification when connecting to the Jenkins configuration as code endpoint | `false` |
| [controller.sidecars.configAutoReload.sleepTime](./values.yaml#L641) | string | How many seconds to wait before updating config-maps/secrets (sets METHOD=SLEEP on the sidecar) | `nil` |
| [controller.statefulSetAnnotations](./values.yaml#L713) | object | Annotations for controller StatefulSet | `{}` |
| [controller.statefulSetLabels](./values.yaml#L261) | object | Jenkins controller custom labels for the StatefulSet | `{}` |
| [controller.targetPort](./values.yaml#L246) | int | k8s target port | `8080` |
| [controller.terminationGracePeriodSeconds](./values.yaml#L696) | string | Set TerminationGracePeriodSeconds | `nil` |
| [controller.terminationMessagePath](./values.yaml#L698) | string | Set the termination message path | `nil` |
| [controller.terminationMessagePolicy](./values.yaml#L700) | string | Set the termination message policy | `nil` |
| [controller.testEnabled](./values.yaml#L922) | bool | Can be used to disable rendering controller test resources when using helm template | `true` |
| [controller.tolerations](./values.yaml#L694) | list | Toleration labels for pod assignment | `[]` |
| [controller.topologySpreadConstraints](./values.yaml#L724) | list | Topology spread constraints | `[]` |
| [controller.updateStrategy](./values.yaml#L717) | object | Update strategy for StatefulSet | `{}` |
| [controller.usePodSecurityContext](./values.yaml#L194) | bool | Enable pod security context (must be `true` if podSecurityContextOverride, runAsUser or fsGroup are set) | `true` |
| [credentialsId](./values.yaml#L27) | string | The Jenkins credentials to access the Kubernetes API server. For the default cluster it is not needed. | `nil` |
| [extraLabels](./values.yaml#L36) | object | Configures extra labels for the agent all objects | `{}` |
| [extraObjects](./values.yaml#L39) | string | Configures extra manifests | `nil` |
| [fullnameOverride](./values.yaml#L13) | string | Override the full resource names | `jenkins-(release-name)` or `jenkins` if the release-name is `jenkins` |
| [helmtest.bats.image.registry](./values.yaml#L1473) | string | Registry of the image used to test the framework | `"docker.io"` |
| [helmtest.bats.image.repository](./values.yaml#L1475) | string | Repository of the image used to test the framework | `"bats/bats"` |
| [helmtest.bats.image.tag](./values.yaml#L1477) | string | Tag of the image to test the framework | `"1.14.0"` |
| [helmtest.bats.imagePullSecretName](./values.yaml#L1470) | string | Name of the secret to be used to pull the image | `""` |
| [kubernetesServerCertificate](./values.yaml#L30) | string | PEM encoded CA certificate used to verify the Kubernetes API server, for example a remote cluster signed by a private CA. This corresponds to the "Kubernetes server certificate key" field in the kubernetes plugin UI. It is ignored when `agent.skipTlsVerify` is `true`. Never put a private key here. | `nil` |
| [kubernetesURL](./values.yaml#L24) | string | The URL of the Kubernetes API server | `"https://kubernetes.default"` |
| [nameOverride](./values.yaml#L10) | string | Override the resource name prefix | `Chart.Name` |
| [namespaceOverride](./values.yaml#L16) | string | Override the deployment namespace | `Release.Namespace` |
| [networkPolicy.apiVersion](./values.yaml#L1390) | string | NetworkPolicy ApiVersion | `"networking.k8s.io/v1"` |
| [networkPolicy.enabled](./values.yaml#L1385) | bool | Enable the creation of NetworkPolicy resources | `false` |
| [networkPolicy.externalAgents.except](./values.yaml#L1405) | list | A list of IP sub-ranges to be excluded from the allowlisted IP range | `[]` |
| [networkPolicy.externalAgents.ipCIDR](./values.yaml#L1403) | string | The IP range from which external agents are allowed to connect to controller, i.e., 172.17.0.0/16 | `nil` |
| [networkPolicy.internalAgents.allowed](./values.yaml#L1394) | bool | Allow internal agents (from the same cluster) to connect to controller. Agent pods will be filtered based on PodLabels | `true` |
| [networkPolicy.internalAgents.namespaceLabels](./values.yaml#L1398) | object | A map of labels (keys/values) that agents namespaces must have to be able to connect to controller. Quote values such as `010`, `1.10` or `yes` | `{}` |
| [networkPolicy.internalAgents.podLabels](./values.yaml#L1396) | object | A map of labels (keys/values) that agent pods must have to be able to connect to controller. Quote values such as `010`, `1.10` or `yes` | `{}` |
| [persistence.accessMode](./values.yaml#L1360) | string | The PVC access mode | `"ReadWriteOnce"` |
| [persistence.annotations](./values.yaml#L1356) | object | Annotations for the PVC | `{}` |
| [persistence.dataSource](./values.yaml#L1366) | object | Existing data source to clone PVC from | `{}` |
| [persistence.enabled](./values.yaml#L1340) | bool | Enable the use of a Jenkins PVC | `true` |
| [persistence.existingClaim](./values.yaml#L1346) | string | Provide the name of a PVC | `nil` |
| [persistence.labels](./values.yaml#L1358) | object | Labels for the PVC | `{}` |
| [persistence.mounts](./values.yaml#L1378) | list | Additional mounts | `[]` |
| [persistence.size](./values.yaml#L1362) | string | The size of the PVC | `"8Gi"` |
| [persistence.storageClass](./values.yaml#L1354) | string | Storage class for the PVC | `nil` |
| [persistence.subPath](./values.yaml#L1371) | string | SubPath for jenkins-home mount | `nil` |
| [persistence.volumes](./values.yaml#L1373) | list | Additional volumes | `[]` |
| [rbac.agentNamespaces](./values.yaml#L1414) | list | Additional namespaces, besides `agent.namespace`, in which the Jenkins service account may launch agents. The namespaces must already exist | `[]` |
| [rbac.create](./values.yaml#L1412) | bool | Whether RBAC resources are created | `true` |
| [rbac.readSecrets](./values.yaml#L1418) | bool | Whether the Jenkins service account should be able to read Kubernetes secrets | `false` |
| [rbac.useOpenShiftNonRootSCC](./values.yaml#L1420) | bool | Whether the Jenkins service account should be able to use the OpenShift "nonroot" Security Context Constraints | `false` |
| [renderHelmLabels](./values.yaml#L33) | bool | Enables rendering of the helm.sh/chart label to the annotations | `true` |
| [serviceAccount.annotations](./values.yaml#L1430) | object | Configures annotations for the ServiceAccount | `{}` |
| [serviceAccount.automountServiceAccountToken](./values.yaml#L1436) | bool | Auto-mount ServiceAccount token | `true` |
| [serviceAccount.create](./values.yaml#L1424) | bool | Configures if a ServiceAccount with this name should be created | `true` |
| [serviceAccount.extraLabels](./values.yaml#L1432) | object | Configures extra labels for the ServiceAccount | `{}` |
| [serviceAccount.imagePullSecretName](./values.yaml#L1434) | string | Controller ServiceAccount image pull secret | `nil` |
| [serviceAccount.name](./values.yaml#L1428) | string |  | `nil` |
| [serviceAccountAgent.annotations](./values.yaml#L1446) | object | Configures annotations for the agent ServiceAccount | `{}` |
| [serviceAccountAgent.automountServiceAccountToken](./values.yaml#L1452) | bool | Auto-mount ServiceAccount token | `true` |
| [serviceAccountAgent.create](./values.yaml#L1440) | bool | Configures if an agent ServiceAccount should be created | `false` |
| [serviceAccountAgent.extraLabels](./values.yaml#L1448) | object | Configures extra labels for the agent ServiceAccount | `{}` |
| [serviceAccountAgent.imagePullSecretName](./values.yaml#L1450) | string | Agent ServiceAccount image pull secret | `nil` |
| [serviceAccountAgent.name](./values.yaml#L1444) | string | The name of the agent ServiceAccount to be used by access-controlled resources | `nil` |
