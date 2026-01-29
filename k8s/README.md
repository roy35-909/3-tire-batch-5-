# Kubernetes Deployment for BMI Health Tracker

## Prerequisites

- Minikube installed and running
- kubectl configured
- Docker images built

## Quick Start

### 1. Start Minikube

```bash
minikube start --driver=docker
```

### 2. Build Docker Images (use Minikube's Docker daemon)

```bash
# Point shell to Minikube's Docker daemon
# For PowerShell:
& minikube -p minikube docker-env --shell powershell | Invoke-Expression

# For Bash:
eval $(minikube docker-env)

# Build images
docker build -t bmi-backend:latest ./backend
docker build -t bmi-frontend:latest ./frontend
```

### 3. Deploy to Kubernetes

```bash
# Apply all manifests using kustomize
kubectl apply -k k8s/

# Or apply individually in order:
kubectl apply -f k8s/namespace.yaml
kubectl apply -f k8s/postgres-secret.yaml
kubectl apply -f k8s/postgres-configmap.yaml
kubectl apply -f k8s/postgres-pvc.yaml
kubectl apply -f k8s/postgres-deployment.yaml
kubectl apply -f k8s/postgres-service.yaml
kubectl apply -f k8s/backend-deployment.yaml
kubectl apply -f k8s/backend-service.yaml
kubectl apply -f k8s/frontend-configmap.yaml
kubectl apply -f k8s/frontend-deployment.yaml
kubectl apply -f k8s/frontend-service.yaml
```

### 4. Access the Application

**Option A: Using NodePort (Simplest)**

```bash
minikube service frontend-service -n bmi-app
```

**Option B: Using Ingress**

```bash
# Enable ingress addon
minikube addons enable ingress

# Apply ingress
kubectl apply -f k8s/ingress.yaml

# Add to hosts file (Windows: C:\Windows\System32\drivers\etc\hosts)
# <minikube-ip> bmi.local

# Get Minikube IP
minikube ip

# Access at http://bmi.local
```

**Option C: Port Forwarding**

```bash
# Frontend
kubectl port-forward svc/frontend-service 5173:5173 -n bmi-app

# Backend (for API testing)
kubectl port-forward svc/backend-service 3000:3000 -n bmi-app
```

## Useful Commands

```bash
# Check pod status
kubectl get pods -n bmi-app

# Check all resources
kubectl get all -n bmi-app

# View logs
kubectl logs -f deployment/backend -n bmi-app
kubectl logs -f deployment/frontend -n bmi-app
kubectl logs -f deployment/postgres -n bmi-app

# Describe pods (for debugging)
kubectl describe pods -n bmi-app

# Delete everything
kubectl delete -k k8s/

# Restart deployments
kubectl rollout restart deployment/backend -n bmi-app
kubectl rollout restart deployment/frontend -n bmi-app
```

## Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                      Minikube Cluster                       │
│  ┌─────────────────────────────────────────────────────┐   │
│  │                  Namespace: bmi-app                  │   │
│  │                                                      │   │
│  │  ┌──────────┐    ┌──────────┐    ┌──────────────┐  │   │
│  │  │ Frontend │───▶│ Backend  │───▶│  PostgreSQL  │  │   │
│  │  │ :5173    │    │ :3000    │    │  :5432       │  │   │
│  │  │ (2 pods) │    │ (2 pods) │    │  (1 pod)     │  │   │
│  │  └──────────┘    └──────────┘    └──────────────┘  │   │
│  │       │                                   │         │   │
│  │       │                                   │         │   │
│  │  NodePort:30173                    PVC: 1Gi        │   │
│  └─────────────────────────────────────────────────────┘   │
└─────────────────────────────────────────────────────────────┘
```

## Troubleshooting

### Pods not starting
```bash
kubectl describe pod <pod-name> -n bmi-app
kubectl logs <pod-name> -n bmi-app
```

### Database connection issues
```bash
# Check if postgres is ready
kubectl exec -it deployment/postgres -n bmi-app -- pg_isready -U bmi_user -d bmidb

# Connect to postgres
kubectl exec -it deployment/postgres -n bmi-app -- psql -U bmi_user -d bmidb
```

### Reset database
```bash
kubectl delete pvc postgres-pvc -n bmi-app
kubectl apply -f k8s/postgres-pvc.yaml
kubectl rollout restart deployment/postgres -n bmi-app
```
