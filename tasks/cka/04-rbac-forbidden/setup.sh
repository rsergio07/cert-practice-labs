#!/usr/bin/env bash
set -euo pipefail
NS=rbac-forbidden
kubectl create namespace $NS --dry-run=client -o yaml | kubectl apply -f -
kubectl apply -n $NS -f - <<'YAML'
apiVersion: v1
kind: ServiceAccount
metadata:
  name: auditor
---
apiVersion: rbac.authorization.k8s.io/v1
kind: Role
metadata:
  name: pod-reader
rules:
  - apiGroups: [""]
    resources: ["pod"]
    verbs: ["get", "watch"]
---
apiVersion: rbac.authorization.k8s.io/v1
kind: RoleBinding
metadata:
  name: auditor-binding
subjects:
  - kind: ServiceAccount
    name: auditor
    namespace: default
roleRef:
  apiGroup: rbac.authorization.k8s.io
  kind: Role
  name: pod-reader
---
apiVersion: v1
kind: Pod
metadata:
  name: audit-target
  labels:
    app: audit-target
spec:
  containers:
    - name: app
      image: busybox:1.37
      command: ["sh", "-c", "sleep 3600"]
---
apiVersion: v1
kind: Secret
metadata:
  name: audit-settings
stringData:
  note: "practice value, not a real secret"
YAML
echo "Task ready. Read tasks/cka/04-rbac-forbidden/task.md"
