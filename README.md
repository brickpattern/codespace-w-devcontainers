# KIND Kubernetes Development Environment

This project sets up a GitHub Codespace with a devcontainer that installs KIND, kubectl, and Helm, and automatically creates a Kubernetes cluster with standard resources.

## Features

- Automatically installs:
  - Docker
  - kubectl
  - KIND (Kubernetes in Docker)
  - Helm

- Creates a 3-node KIND cluster (1 control-plane, 2 workers)

- Automatically sets up:
  - Standard namespaces (dev, test, prod)
  - Resource quotas
  - RBAC configurations
  - NGINX Ingress Controller
  - Test pod (infoblox/dnstools) in test namespace

## Getting Started

1. Open this repository in GitHub Codespaces
2. The container will automatically set up the environment and create the KIND cluster
3. Once setup is complete, you can interact with the cluster using `kubectl`

## Interacting with the Test Pod

To access the test pod (dnstools), run:

```bash
kubectl exec -it -n test dnstools -- bash
```

## Folder Structure

```
.
├── .devcontainer/        # Devcontainer configuration
├── k8s/                  # Kubernetes resource definitions
│   ├── namespaces/       # Namespace configurations
│   ├── quotas/           # Resource quota definitions
│   ├── rbac/             # RBAC rules
│   ├── ingress/          # Ingress configurations
│   └── test-pod/         # Test pod definitions
└── scripts/              # Setup and utility scripts
```

## Manual Setup

If you need to manually recreate the cluster, you can run:

```bash
bash /workspace/scripts/setup.sh
```
