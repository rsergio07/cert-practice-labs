#!/usr/bin/env bash
set -euo pipefail
NS=pvc-pending
kubectl create namespace $NS --dry-run=client -o yaml | kubectl apply -f -
kubectl apply -n $NS -f - <<'YAML'
apiVersion: v1
kind: PersistentVolumeClaim
metadata:
  name: ledger-data
spec:
  storageClassName: fast-ssd
  accessModes: ["ReadWriteMany"]
  resources:
    requests:
      storage: 1Gi
---
apiVersion: v1
kind: Pod
metadata:
  name: ledger
  labels:
    app: ledger
spec:
  containers:
    - name: app
      image: busybox:1.37
      command: ["sh", "-c", "date > /data/ready && sleep 3600"]
      readinessProbe:
        exec:
          command: ["test", "-f", "/data/ready"]
        periodSeconds: 2
      volumeMounts:
        - name: data
          mountPath: /data
  volumes:
    - name: data
      persistentVolumeClaim:
        claimName: ledger-data
YAML
echo "Task ready. Read tasks/cka/03-pvc-pending/task.md"
