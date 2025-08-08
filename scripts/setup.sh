#!/bin/bash
set -e

echo "🚀 Setting up KIND cluster and Kubernetes resources..."

# Create KIND cluster config
cat > /tmp/kind-config.yaml << EOF
kind: Cluster
apiVersion: kind.x-k8s.io/v1alpha4
nodes:
- role: control-plane
  kubeadmConfigPatches:
  - |
    kind: InitConfiguration
    nodeRegistration:
      kubeletExtraArgs:
        node-labels: "ingress-ready=true"
  extraPortMappings:
  - containerPort: 80
    hostPort: 80
    protocol: TCP
  - containerPort: 443
    hostPort: 443
    protocol: TCP
- role: worker
- role: worker
EOF

# Create KIND cluster
echo "🔄 Creating KIND cluster..."
kind create cluster --config /tmp/kind-config.yaml --name kind-workspace

# Wait for cluster to be ready
echo "⏳ Waiting for cluster to be ready..."
kubectl wait --for=condition=Ready nodes --all --timeout=300s

# Apply namespaces
echo "🔄 Creating namespaces..."
kubectl apply -f /workspace/k8s/namespaces/

# Apply resource quotas
echo "🔄 Applying resource quotas..."
kubectl apply -f /workspace/k8s/quotas/

# Apply RBAC
echo "🔄 Applying RBAC rules..."
kubectl apply -f /workspace/k8s/rbac/

# Install NGINX Ingress Controller
echo "🔄 Installing NGINX Ingress Controller..."
kubectl apply -f https://raw.githubusercontent.com/kubernetes/ingress-nginx/main/deploy/static/provider/kind/deploy.yaml

# Wait for Ingress Controller to be ready
echo "⏳ Waiting for Ingress Controller to be ready..."
kubectl wait --namespace ingress-nginx \
  --for=condition=ready pod \
  --selector=app.kubernetes.io/component=controller \
  --timeout=300s

# Apply custom ingress configurations
echo "🔄 Applying custom ingress configurations..."
kubectl apply -f /workspace/k8s/ingress/

# Deploy test pod
echo "🔄 Deploying test pod (infoblox/dnstools)..."
kubectl apply -f /workspace/k8s/test-pod/

echo "✅ Cluster setup complete!"
echo "You can access the test pod using: kubectl exec -it -n test dnstools -- bash"
