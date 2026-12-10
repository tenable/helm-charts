# Tenable Charts

[![License](https://img.shields.io/badge/license-MIT-blue)](https://github.com/tenable/helm-charts/blob/main/LICENSE)

## Usage

[Helm](https://helm.sh) must be installed to use the charts.
Please refer to Helm's [documentation](https://helm.sh/docs/) to get started.

Once Helm is set up properly, add the repo as follows:

```console
helm repo add tenable https://charts.tenable.com
```

Then, to see the charts:

```console
helm search repo tenable
```

### Cloud Security

[Connect Kubernetes Cluster](https://docs.ermetic.com/docs/onboard-cluster-via-tenable-connector)

[Connect Network-Isolated Servers](https://docs.ermetic.com/docs/connect-network-isolated-servers)

#### Admission controller TLS with cert-manager

To manage admission webhook certificates with cert-manager, install [cert-manager](https://cert-manager.io/docs/installation/) with its CRDs and CA injector before installing the Kubernetes cluster chart. Enable the admission controller and set its certificate mode in your Helm values.

```yaml
admissionController:
  enabled: true
  certManager:
    enabled: true
```

The chart creates a dedicated CA and webhook Certificate in the admission controller namespace. Cert-manager issues the serving certificate and injects the CA bundle into the webhook configuration. If your GitOps tool compares the injected `caBundle` against the rendered manifest, exclude that field from the drift comparison for this webhook.

The default mode generates the TLS Secret and CA bundle with Helm. Switching modes changes the Secret mounted by the admission controller and may briefly interrupt the webhook while the new certificate is issued and the CA bundle is injected.

### Security Center

> **Deprecated:** The standalone Security Center Helm chart is deprecated and will no longer receive updates.
> Customers should migrate to [Tenable Enclave Security](#tenable-enclave-security), which includes Security Center and is the supported deployment path going forward.

[Install Security Center](https://docs.tenable.com/quick-reference/container-deployments/Content/security-center-in-kubernetes-install.htm)

### Tenable Enclave Security

[Install Tenable Enclave Security](https://docs.tenable.com/enclave-security/Content/install.htm)
