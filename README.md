# own-ai-infra

Deployment, Kubernetes manifests, and infrastructure automation scripts for **own-ai**.

> **Application Source Code:** Maintained separately in the `own-ai` repository.

## Repository Structure

```text
own-ai-infra/
├── k8s/
│   ├── namespaces/
│   │   └── own-ai-namespace.yaml
│   ├── configmaps/
│   │   └── own-ai-config.yaml
│   ├── secrets/
│   │   └── own-ai-secrets.example.yaml   # Template only (never commit real secrets)
│   ├── volumes/
│   │   ├── pvs/                          # PersistentVolumes (if using static storage)
│   │   └── pvcs/
│   │       ├── own-ai-data-pvc.yaml
│   │       └── ollama-models-pvc.yaml
│   ├── deployments/
│   │   ├── ollama-deployment.yaml
│   │   └── own-ai-app-deployment.yaml
│   ├── pods/                             # Standalone / debug pod manifests
│   ├── services/
│   │   ├── ollama-service.yaml
│   │   ├── own-ai-service-cloud.yaml     # LoadBalancer / ClusterIP-NEG (GKE / EKS / AKS)
│   │   └── own-ai-service-local.yaml     # NodePort (30080)
│   ├── network/
│   │   ├── own-ai-cert.yaml              # GKE ManagedCertificate (HTTPS SSL)
│   │   └── own-ai-ingress.yaml           # GKE Ingress routing & TLS termination
│   ├── cloud-https/
│   │   └── kustomization.yaml            # Cloud app + Managed SSL Ingress (no in-cluster Ollama)
│   ├── cloud-no-ollama/
│   │   └── kustomization.yaml            # Cloud app only (Ollama runs on user's laptop)
│   └── kustomization.yaml                # Applies full cloud stack via `kubectl apply -k k8s/`
├── scripts/
│   └── k8s-deploy.sh                     # Automated deployment (`local` or `cloud`)
├── docker-compose.deploy.yml             # Pre-built Docker Hub image deployment stack
├── .env.example                          # Environment variable template for Docker Compose
└── README.md
```

## Quick Start

### 1. Deploy to Cloud Kubernetes (GKE / EKS / AKS)
Ensure `own-ai-secrets` exists in the `own-ai` namespace (see `k8s/secrets/own-ai-secrets.example.yaml`), then run:
```bash
# Option A: Using Kustomize
kubectl apply -k k8s/

# Option B: Using the deployment script
./scripts/k8s-deploy.sh cloud
```

### 2. Deploy to Local Kubernetes (Docker Desktop / Minikube / K3s)
```bash
./scripts/k8s-deploy.sh local
```

### 3. Deploy with Docker Compose (Pre-built Image)
```bash
cp .env.example .env
# Fill in your API keys / DB URL in .env
docker compose -f docker-compose.deploy.yml up -d
```
