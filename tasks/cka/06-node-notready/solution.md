# Solution 06

The kubelet on `certlab-worker2` has two faults:

1. The service is stopped and disabled, so nothing reports the node's status.
2. Its config file, `/var/lib/kubelet/config.yaml`, points `authentication.x509.clientCAFile` at `/etc/kubernetes/pki/client-ca.crt`, a file that does not exist. The real CA is `/etc/kubernetes/pki/ca.crt`.

Find it fast:

```bash
kubectl get nodes
kubectl describe node certlab-worker2 | grep -A6 Conditions
docker exec -it certlab-worker2 bash
systemctl status kubelet
journalctl -u kubelet --no-pager | tail -20
```

Fix it on the node:

```bash
sed -i 's#/etc/kubernetes/pki/client-ca.crt#/etc/kubernetes/pki/ca.crt#' /var/lib/kubelet/config.yaml
systemctl enable --now kubelet
systemctl restart kubelet
exit
kubectl get nodes -w
```

Why not just `systemctl start kubelet`? It starts, reads the config, fails on the missing CA file and exits. systemd keeps restarting it and the node stays `NotReady`. And `start` alone does not survive a reboot: the grader checks `is-enabled` too.

What the cluster says (real output from our test run on kind 0.33.0, Kubernetes 1.37):

- After setup, `kubectl get nodes` shows `certlab-worker2   NotReady`. `kubectl describe node` shows every condition `Unknown` with `Kubelet stopped posting node status.` and the taints `node.kubernetes.io/unreachable`. Both `ledger` Pods are `Pending`. The grader shows 1/7.
- `systemctl start kubelet` alone: `Active: activating (auto-restart) (Result: exit-code)`, and the journal says `"command failed" err="failed to run Kubelet: open /etc/kubernetes/pki/client-ca.crt: no such file or directory"`. The node stays `NotReady`.
- Config fixed and kubelet restarted, but not enabled: the node is `Ready` and both Pods run, but the grader shows 6/7 (`kubelet starts on boot` fails).
- After `systemctl enable kubelet`, the grader shows 7/7.
