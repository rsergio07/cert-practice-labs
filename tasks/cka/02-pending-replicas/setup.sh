#!/usr/bin/env bash
set -euo pipefail
NS=pending-replicas
kubectl create namespace $NS --dry-run=client -o yaml | kubectl apply -f -
kubectl label nodes --all workload- >/dev/null 2>&1 || true
WORKER=$(kubectl get nodes -l '!node-role.kubernetes.io/control-plane' -o jsonpath='{.items[0].metadata.name}')
kubectl label node "$WORKER" workload=batch --overwrite
kubectl apply -n $NS -f - <<'YAML'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: reports
spec:
  replicas: 3
  selector:
    matchLabels:
      app: reports
  template:
    metadata:
      labels:
        app: reports
    spec:
      nodeSelector:
        workload: batch
      affinity:
        podAntiAffinity:
          requiredDuringSchedulingIgnoredDuringExecution:
            - labelSelector:
                matchLabels:
                  app: reports
              topologyKey: kubernetes.io/hostname
      containers:
        - name: app
          image: busybox:1.37
          command: ["sh", "-c", "sleep 36000"]
          resources:
            requests:
              memory: 64Gi
              cpu: 50m
YAML
sleep 5
kubectl -n $NS get pods -o wide
echo "Task ready. Read tasks/cka/02-pending-replicas/task.md"
