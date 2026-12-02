#!/usr/bin/env bash
set -euo pipefail
NS=node-notready
NODE=certlab-worker2
CFG=/var/lib/kubelet/config.yaml
# Start from a healthy node (setup and reset can run more than once).
docker exec "$NODE" sed -i 's#/etc/kubernetes/pki/client-ca.crt#/etc/kubernetes/pki/ca.crt#' "$CFG"
docker exec "$NODE" systemctl enable kubelet >/dev/null 2>&1 || true
docker exec "$NODE" systemctl restart kubelet
kubectl wait --for=condition=Ready "node/$NODE" --timeout=120s >/dev/null
kubectl create namespace $NS --dry-run=client -o yaml | kubectl apply -f -
# Break the node: wrong client CA path, kubelet stopped and disabled.
docker exec "$NODE" sed -i 's#/etc/kubernetes/pki/ca.crt#/etc/kubernetes/pki/client-ca.crt#' "$CFG"
docker exec "$NODE" systemctl disable --now kubelet >/dev/null 2>&1
echo "Waiting for $NODE to report NotReady..."
for i in $(seq 1 60); do
  s=$(kubectl get node "$NODE" -o jsonpath='{.status.conditions[?(@.type=="Ready")].status}')
  [ "$s" != "True" ] && break
  sleep 3
done
kubectl apply -n $NS -f - <<'YAML'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: ledger
spec:
  replicas: 2
  selector:
    matchLabels:
      app: ledger
  template:
    metadata:
      labels:
        app: ledger
    spec:
      nodeSelector:
        kubernetes.io/hostname: certlab-worker2
      containers:
        - name: web
          image: nginx:1.27-alpine
          ports:
            - containerPort: 80
YAML
echo "Task ready. Read tasks/cka/06-node-notready/task.md"
