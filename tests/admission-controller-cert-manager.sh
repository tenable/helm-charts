#!/usr/bin/env bash
set -euo pipefail

chart=charts/cloud-security/kubernetes-cluster
output=$(mktemp -d)
trap 'rm -rf "$output"' EXIT

helm template cert-test "$chart" -n release-namespace \
    --set admissionController.enabled=true \
    --set admissionController.certManager.enabled=true \
    --set namespaceOverride=workloads > "$output/managed.yaml"
helm template cert-test "$chart" -n release-namespace \
    --set admissionController.enabled=true \
    --set admissionController.certManager.enabled=true \
    --set namespaceOverride=workloads > "$output/managed-again.yaml"
if ! cmp -s "$output/managed.yaml" "$output/managed-again.yaml"; then
    echo "cert-manager mode produced different manifests on identical renders" >&2
    exit 1
fi

grep -Fq 'cert-manager.io/inject-ca-from: "workloads/kubernetes-cluster-admission-controller-webhook"' "$output/managed.yaml"
grep -Fq 'secretName: kubernetes-cluster-admission-controller-webhook-tls' "$output/managed.yaml"
grep -Fq 'kubernetes-cluster-admission-controller-service.workloads.svc' "$output/managed.yaml"
grep -Fq 'kind: Certificate' "$output/managed.yaml"
if grep -Eq '^[[:space:]]+(caBundle|tls\.crt|tls\.key):' "$output/managed.yaml"; then
    echo "cert-manager mode rendered TLS material" >&2
    exit 1
fi

helm template cert-test "$chart" -n release-namespace \
    --set admissionController.enabled=true > "$output/default.yaml"
grep -Eq '^[[:space:]]+caBundle: [^[:space:]]+' "$output/default.yaml"
grep -Eq '^[[:space:]]+tls\.crt: [^[:space:]]+' "$output/default.yaml"
grep -Fq 'secretName: kubernetes-cluster-admission-controller-certificate-secret' "$output/default.yaml"
if grep -Eq 'kind: (Certificate|Issuer)' "$output/default.yaml"; then
    echo "default mode rendered cert-manager resources" >&2
    exit 1
fi

helm template cert-test "$chart" -n release-namespace \
    --set admissionController.certManager.enabled=true > "$output/disabled.yaml"
if grep -Eq 'kind: (Certificate|Issuer|ValidatingWebhookConfiguration)' "$output/disabled.yaml"; then
    echo "disabled admission controller rendered certificate or webhook resources" >&2
    exit 1
fi

echo "Admission controller certificate rendering checks passed"
