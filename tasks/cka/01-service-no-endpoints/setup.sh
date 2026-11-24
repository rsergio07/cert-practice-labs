#!/usr/bin/env bash
set -euo pipefail
NS=service-no-endpoints
kubectl create namespace $NS --dry-run=client -o yaml | kubectl apply -f -
kubectl apply -n $NS -f - <<'YAML'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: storefront
spec:
  replicas: 2
  selector:
    matchLabels:
      app: storefront
      tier: web
  template:
    metadata:
      labels:
        app: storefront
        tier: web
    spec:
      containers:
        - name: nginx
          image: nginx:1.27-alpine
          ports:
            - containerPort: 80
---
apiVersion: v1
kind: Service
metadata:
  name: storefront
spec:
  selector:
    app: store-front
    tier: web
  ports:
    - port: 80
      targetPort: 8080
YAML
kubectl -n $NS rollout status deploy/storefront --timeout=120s
echo "Task ready. Read tasks/cka/01-service-no-endpoints/task.md"
