# Task 02: Replicas stuck in Pending

**Suggested time:** 8 minutes. **Namespace:** `pending-replicas`

The `reports` Deployment should run 3 replicas, but some Pods stay `Pending`.

Fix it so that:

1. All 3 replicas of `reports` are Running and Ready.
2. Keep `replicas: 3`.
3. Each container must keep a memory request of at least `64Mi`.
4. Pods must still run only on nodes labeled `workload=batch`. Label nodes if you need to; do not remove the scheduling rule.

Check your work with `make verify TASK=cka/02-pending-replicas`.

This is an original practice task based on the public CKA curriculum (Workloads and Scheduling, Troubleshooting). It is not a real exam question.
