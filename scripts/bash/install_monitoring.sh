#!/usr/bin/env bash
# Install kube-prometheus-stack, agentMode: true into cluster

: "${CONFIG_DIR}:?" "${ENV_NAME:?}" "${AWS_REGION:?}" "${CHART_VERSION:?}"
NAMESPACE="monitoring"
RELEASE="kps"
SA_NAME="prometheus-agent-svc-acc"

# AMP ENDPOINT, reads from terraform output, but should read from SSM
AMP_ENDPOINT=$(#chdir to output dir and output terraform raw or consume from gha outputs)

if [ -z "$AMP_ENDPOINT" ]; then
  echo "AMP endpoint missing in SSM for ${ENV_NAME}: Verify AMP Endpoint is available"
  exit 1
fi

case $AMP_ENDPOINT in */) ;; *) AMP_ENDPOINT="${AMP_ENDPOINT}/" ;; esac

aws eks update-kubeconfig --name "$CLUSTER_NAME" --region "$AWS_REGION
kubectl -n "$NAMESPACE" get serviceaccount "$SA_NAME" >/dev/null

# Pass per-cluster values via helm

helm upgrade --install "$RELEASE" prometheus-community/kube-prometheus-stack \
  --namespace "$NAMESPACE" --version "$CHART_VERSION" \
  -f "$CONFIG_DIR/base.yaml" -f "$CONFIG_DIR/ephemeral.yaml" 
  --set-string "prometheus.prometheusSpec.externalLabels.cluster=${CLUSTER_NAME}" \
  --set-string "prometheus.prometheusSpec.externalLabels.environment=${ENV_NAME}" \
  --set-string "prometheus.prometheusSpec.remoteWrite[0].url=${AMP_ENDPOINT}api/v1/remote_write" \
  --set-string "prometheus.prometheusSpec.remoteWrite[0].sigv4.region=${AWS_REGION}" \
  --atomic --wait --timeout 10m
