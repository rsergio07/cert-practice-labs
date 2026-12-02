# Task 06: A worker node that went NotReady

**Suggested time:** 7 minutes. **Node:** `certlab-worker2`. **Namespace:** `node-notready`

The node `certlab-worker2` reports `NotReady`. The `ledger` Deployment in namespace `node-notready` must run on that node, and both of its replicas are stuck.

Fix it so that:

1. `certlab-worker2` is `Ready` and schedulable.
2. The kubelet on `certlab-worker2` is running and will start again after a reboot.
3. Both `ledger` replicas run on `certlab-worker2`, and `kubectl logs` works for them.
4. Do not change the `ledger` Deployment and do not recreate the node.

On a real cluster you would `ssh` to the node. Here the node is a container: open a shell with `docker exec -it certlab-worker2 bash`.

Check your work with `make verify TASK=cka/06-node-notready`.

This is an original practice task based on the public CKA curriculum (Troubleshooting: troubleshoot clusters and nodes, troubleshoot cluster components). It is not a real exam question.
