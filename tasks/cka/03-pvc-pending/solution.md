# Solution 03

Two faults, both in the claim:

1. `storageClassName: fast-ssd` does not exist in the cluster, so nothing provisions the volume.
2. `ReadWriteMany` is not supported by the cluster's default provisioner (kind ships local-path), so fixing only the class still fails.

What the cluster says (real output from our test run on kind, Kubernetes 1.37):

- PVC event: `storageclass.storage.k8s.io "fast-ssd" not found`
- Pod event: `0/3 nodes are available: pod has unbound immediate PersistentVolumeClaims.`
- Editing the class in place: `spec is immutable after creation except resources.requests and volumeAttributesClassName for bound claims`
- Default class but still ReadWriteMany: `NodePath only supports ReadWriteOnce and ReadWriteOncePod (1.22+) access modes`

Find it fast:

```bash
kubectl -n pvc-pending describe pvc ledger-data | tail -5
kubectl get storageclass
```

Most of a PVC spec is immutable, so recreate it, then the Pod:

```bash
kubectl -n pvc-pending get pod ledger -o yaml > ledger.yaml   # keep the Pod spec
kubectl -n pvc-pending delete pod ledger
kubectl -n pvc-pending delete pvc ledger-data
kubectl -n pvc-pending apply -f - <<'YAML'
apiVersion: v1
kind: PersistentVolumeClaim
metadata:
  name: ledger-data
spec:
  accessModes: ["ReadWriteOnce"]
  resources:
    requests:
      storage: 1Gi
YAML
kubectl -n pvc-pending apply -f ledger.yaml
```

Leaving `storageClassName` out uses the default class. Exam habit: read the PVC events before touching the Pod; the Pod only says it is waiting.
