# Solution 02

Three reasons stack up, and `kubectl describe pod` shows them one at a time:

1. The memory request is `64Gi`. No kind node has that much allocatable memory: `Insufficient memory`.
2. Only one node has `workload=batch`: `didn't match Pod's node affinity/selector`.
3. The required pod anti-affinity allows one `reports` Pod per node, so 3 replicas need 3 eligible nodes. kind here has 2 workers, plus a control plane that is tainted.

Fix:

```bash
kubectl -n pending-replicas patch deploy reports --type json -p '[
  {"op":"replace","path":"/spec/template/spec/containers/0/resources/requests/memory","value":"64Mi"},
  {"op":"replace","path":"/spec/template/spec/affinity/podAntiAffinity","value":{
    "preferredDuringSchedulingIgnoredDuringExecution":[{"weight":100,"podAffinityTerm":{
      "labelSelector":{"matchLabels":{"app":"reports"}},"topologyKey":"kubernetes.io/hostname"}}]}}
]'
kubectl get nodes -L workload          # find the worker without the label
kubectl label node <other-worker> workload=batch
```

The task does not forbid changing the anti-affinity, and with 2 eligible workers the rule cannot be met as `required`. Relaxing it to `preferred` keeps spreading where possible.

Exam habit: read the `Events` of one Pending Pod. The scheduler message lists every filter that failed, with node counts.
