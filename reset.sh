#!/usr/bin/env bash
# Recria o cluster kind do zero (multi-node: 1 control-plane + 2 workers),
# limpo, pronto pra próxima rodada de prática.
set -e
CLUSTER_NAME="debug-practice"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

if kind get clusters | grep -q "^${CLUSTER_NAME}$"; then
  echo "Deletando cluster existente..."
  kind delete cluster --name "${CLUSTER_NAME}"
fi

echo "Criando cluster multi-node..."
kind create cluster --config "${SCRIPT_DIR}/kind-multi-node.yaml"
kubectl cluster-info --context "kind-${CLUSTER_NAME}"
echo ""
echo "Nodes:"
kubectl get nodes
echo ""
echo "Pronto. Rode um cenário com: kubectl apply -f scenarios/<nome>/broken.yaml"
