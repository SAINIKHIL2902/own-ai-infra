# own-ai-infra

Deployment, Kubernetes manifests, and infrastructure automation scripts for **own-ai**.

> **Application Source Code:** Maintained separately in the `own-ai` repository.

## Repository Structure

```text
own-ai-infra/
├── k8s/
│   ├── all-in-one.yaml         # Local/all-in-one Kubernetes deployment (NodePort 30080)
│   ├── cloud-deployment.yaml   # Production Cloud Kubernetes (GKE / EKS / AKS)
│   └── deployment.yaml         # Standard Kubernetes manifests
├── scripts/
│   └── k8s-deploy.sh           # Automated Kubernetes deployment script
├── docker-compose.deploy.yml   # Pre-built Docker Hub image deployment stack
├── .env.example                # Environment variable template for deployment
└── README.md
```

## Quick Start

### 1. Deploy to Local Kubernetes
```bash
./scripts/k8s-deploy.sh
```

### 2. Deploy to Cloud Kubernetes (GKE / EKS / AKS)
Ensure your cluster secrets (`own-ai-secrets`) are created, then apply:
```bash
kubectl apply -f k8s/cloud-deployment.yaml
```

### 3. Deploy with Docker Compose (Pre-built Image)
```bash
cp .env.example .env
# Fill in your API keys / DB URL in .env
docker compose -f docker-compose.deploy.yml up -d
```
