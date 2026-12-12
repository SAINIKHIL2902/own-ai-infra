#!/usr/bin/env bash
# ==============================================================================
# Kubernetes Deployment Automation Script for own-ai
# Usage:
#   ./scripts/k8s-deploy.sh          # Deploy with local NodePort service
#   ./scripts/k8s-deploy.sh cloud    # Deploy with cloud LoadBalancer service
# ==============================================================================
set -e

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$DIR"

TARGET="${1:-local}"

echo "=========================================================="
echo "☸️  Deploying own-ai to Kubernetes Cluster (target: ${TARGET})"
echo "=========================================================="

# 1. Verify kubectl is available
if ! command -v kubectl &> /dev/null; then
  echo "❌ Error: kubectl is not installed or not in PATH."
  echo "Please install kubectl: https://kubernetes.io/docs/tasks/tools/"
  exit 1
fi

# 2. Check cluster connection
echo "🔍 Checking cluster connectivity..."
if ! kubectl cluster-info &> /dev/null; then
  echo "❌ Error: Cannot connect to Kubernetes cluster."
  echo "Make sure your cluster (GKE / Docker Desktop / Minikube / K3s) is reachable."
  exit 1
fi

# 3. Apply separated manifests in dependency order
echo "📄 Applying Namespaces, ConfigMaps, PVCs, and Deployments..."
kubectl apply -f k8s/namespaces/
kubectl apply -f k8s/configmaps/
kubectl apply -f k8s/volumes/pvcs/
kubectl apply -f k8s/deployments/
kubectl apply -f k8s/services/ollama-service.yaml

if [ "$TARGET" = "cloud" ]; then
  echo "🌐 Applying Cloud LoadBalancer Service..."
  kubectl apply -f k8s/services/own-ai-service-cloud.yaml
else
  echo "🖥️  Applying Local NodePort Service..."
  kubectl apply -f k8s/services/own-ai-service-local.yaml
fi

# 4. Wait for Ollama pod
echo "⏳ Waiting for Ollama pod to start..."
kubectl rollout status deployment/ollama -n own-ai --timeout=120s

# 5. Ensure base model is pulled into Ollama
echo "📥 Ensuring base model 'qwen2.5:0.5b' is downloaded in Ollama container..."
OLLAMA_POD=$(kubectl get pod -n own-ai -l app=ollama -o jsonpath="{.items[0].metadata.name}")
kubectl exec -n own-ai "$OLLAMA_POD" -- ollama pull qwen2.5:0.5b || true

# 6. Wait for own-ai-app pod
echo "⏳ Waiting for own-ai-app pod to become Ready..."
kubectl rollout status deployment/own-ai-app -n own-ai --timeout=180s

echo ""
echo "=========================================================="
echo "🎉 SUCCESS: own-ai is running in Kubernetes!"
echo "=========================================================="
echo ""
echo "📊 Current Pod Status:"
kubectl get pods -n own-ai -o wide
echo ""
echo "🌐 Access your app:"
if [ "$TARGET" = "cloud" ]; then
  kubectl get svc own-ai-service -n own-ai
else
  echo "   1. Via NodePort: http://localhost:30080"
  echo "   2. Via Port-Forward:"
  echo "      kubectl port-forward -n own-ai svc/own-ai-service 8000:8000"
fi
echo "=========================================================="
