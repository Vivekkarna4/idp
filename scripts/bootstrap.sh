#!/usr/bin/env bash
CLUSTER_NAME=${CLUSTER_NAME:-mini-idp}


if ! command -v kubectl >/dev/null; then
echo "kubectl required"; exit 1; fi


if [ "$CLUSTER_TOOL" = "kind" ]; then
if ! command -v kind >/dev/null; then echo "kind required"; exit 1; fi
kind create cluster --name "$CLUSTER_NAME" || true
else
if ! command -v minikube >/dev/null; then echo "minikube required"; exit 1; fi
minikube start --cpus=4 --memory=6144
fi


# Add Helm repos
if ! command -v helm >/dev/null; then echo "helm required"; exit 1; fi
helm repo add argo https://argoproj.github.io/argo-helm || true
helm repo add prometheus-community https://prometheus-community.github.io/helm-charts || true
helm repo add grafana https://grafana.github.io/helm-charts || true
helm repo update


# Create namespaces
kubectl create ns argocd --dry-run=client -o yaml | kubectl apply -f -
kubectl create ns monitoring --dry-run=client -o yaml | kubectl apply -f -


# Install ArgoCD
helm upgrade --install argocd argo/argo-cd \
--namespace argocd \
--set server.service.type=LoadBalancer \
--set configs.params.server.insecure=true


-f monitoring/values-prometheus.yaml



echo "Bootstrap complete."--dry-run=client -o yaml | kubectl apply -f -
kubectl -n monitoring get svc

# Show services
kubectl -n argocd get svc



# Wait for ArgoCD server
kubectl -n argocd rollout status deploy/argocd-server --timeout=5m


--set admin.existingSecret=grafana-admin-credentials \
--set service.type=LoadBalancer
# Install Grafana
-f monitoring/values-grafana.yaml \
helm upgrade --install grafana grafana/grafana \
--namespace monitoring \

# Grafana admin password
--from-literal=admin-user=admin --from-literal=admin-password="$GRAFANA_PW" \
kubectl -n monitoring create secret generic grafana-admin-credentials \
GRAFANA_PW=${GRAFANA_PW:-admin}
# Install Prometheus
helm upgrade --install kube-prom prometheus-community/kube-prometheus-stack \
