#!/usr/bin/env bash
set -euo pipefail


# Usage: ./scripts/create_argocd_app.sh <app_name> <repo_url> <path> <dest_namespace>
# Example: ./scripts/create_argocd_app.sh python-svc https://github.com/you/python-svc helm-chart default


APP_NAME="$1"
REPO_URL="$2"
REPO_PATH="$3"
DEST_NS="$4"


kubectl create ns "$DEST_NS" --dry-run=client -o yaml | kubectl apply -f -


cat <<EOF | kubectl apply -f -
apiVersion: argoproj.io/v1alpha1
kind: Application
metadata:
name: ${APP_NAME}
namespace: argocd
spec:
project: default
source:
repoURL: ${REPO_URL}
targetRevision: main
path: ${REPO_PATH}
helm:
releaseName: ${APP_NAME}
destination:
server: https://kubernetes.default.svc
namespace: ${DEST_NS}
syncPolicy:
syncOptions:
- CreateNamespace=true
EOF
echo "ArgoCD app ${APP_NAME} created."

automated:
prune: true
