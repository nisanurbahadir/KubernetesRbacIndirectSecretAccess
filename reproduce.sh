#!/bin/bash
set -euo pipefail

echo "=== KIND CLUSTER ==="
if ! kind get clusters | grep -qx "rbac-lab"; then
  kind create cluster --name rbac-lab
fi

kubectl config use-context kind-rbac-lab

echo "=== APPLY LAB RESOURCES ==="
kubectl apply -f manifests/namespace.yaml
kubectl apply -f manifests/serviceaccount.yaml
kubectl apply -f manifests/role.yaml
kubectl apply -f manifests/rolebinding.yaml
kubectl apply -f manifests/secret.yaml

echo "=== CREATE SERVICEACCOUNT TOKEN ==="
SA_TOKEN=$(kubectl -n rbac-lab create token pod-creator)

kubectl config set-credentials sa-test --token="$SA_TOKEN"
kubectl config set-context sa-test-context \
  --cluster=kind-rbac-lab \
  --user=sa-test \
  --namespace=rbac-lab

echo "=== CHECK RBAC PERMISSIONS ==="
CAN_CREATE=$(kubectl --context=sa-test-context auth can-i create pods -n rbac-lab)
CAN_GET_SECRETS=$(kubectl --context=sa-test-context auth can-i get secrets -n rbac-lab)

echo "create pods: $CAN_CREATE"
echo "get secrets: $CAN_GET_SECRETS"

if [[ "$CAN_CREATE" != "yes" || "$CAN_GET_SECRETS" != "no" ]]; then
  echo "Unexpected RBAC permissions. Stopping."
  exit 1
fi

echo "=== CREATE POD USING SERVICEACCOUNT ==="
kubectl --context=sa-test-context create -f manifests/pod.yaml

echo "=== WAIT FOR POD ==="
kubectl -n rbac-lab wait \
  --for=condition=Ready pod/secret-reader-real \
  --timeout=120s

echo "=== READ SECRET THROUGH POD ==="
SECRET_VALUE=$(kubectl -n rbac-lab exec secret-reader-real -- cat /mnt/secret/demo)
echo "$SECRET_VALUE"

if [[ "$SECRET_VALUE" != "LAB_ONLY_CONFIDENTIAL_2026" ]]; then
  echo "Secret read verification failed."
  exit 1
fi

echo "=== LAB COMPLETED ==="
