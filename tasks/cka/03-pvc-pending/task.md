# Task 03: A Pod stuck waiting for its volume

**Suggested time:** 6 minutes. **Namespace:** `pvc-pending`

The `ledger` Pod has been Pending since it was created. It needs a 1Gi volume mounted at `/data`.

Fix it so that:

1. The PersistentVolumeClaim `ledger-data` in namespace `pvc-pending` is `Bound`, requests `1Gi`, and uses the cluster's default StorageClass.
2. The Pod `ledger` is `Running` and `Ready`, with `ledger-data` mounted at `/data`.
3. The file `/data/ready` exists inside the Pod (the Pod writes it at start).
4. Keep the names `ledger` and `ledger-data`. You may delete and recreate either one.

Check your work with `make verify TASK=cka/03-pvc-pending`.

This is an original practice task based on the public CKA curriculum (Storage, Troubleshooting). It is not a real exam question.
