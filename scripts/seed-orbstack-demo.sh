#!/bin/sh
# Start OrbStack Kubernetes and load Plexus's demo resources into it.
set -eu

ROOT="$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)"

command -v orb >/dev/null 2>&1 || {
  echo "OrbStack CLI (orb) is required. Install OrbStack first." >&2
  exit 1
}

orb start
orbctl start k8s

# Wait briefly for the API server to answer.
i=0
until kubectl get nodes >/dev/null 2>&1; do
  i=$((i + 1))
  if [ "$i" -ge 60 ]; then
    echo "OrbStack Kubernetes did not become ready in time." >&2
    exit 1
  fi
  sleep 1
done

kubectl apply -f "$ROOT/scripts/demo/orbstack-demo.yaml"

# metrics-server powers Plexus's live CPU/memory cards. Install it once.
if ! kubectl -n kube-system get deployment metrics-server >/dev/null 2>&1; then
  kubectl apply -f https://github.com/kubernetes-sigs/metrics-server/releases/latest/download/components.yaml
  kubectl -n kube-system patch deployment metrics-server --type=json \
    -p '[{"op":"add","path":"/spec/template/spec/containers/0/args/-","value":"--kubelet-insecure-tls"}]' >/dev/null
fi
kubectl -n kube-system rollout status deployment/metrics-server --timeout=90s >/dev/null 2>&1 || true

echo "OrbStack demo cluster is ready (context: $(kubectl config current-context))."
