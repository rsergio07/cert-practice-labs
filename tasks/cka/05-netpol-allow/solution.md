# Solution 05

`allow-frontend` has two faults, and either one alone keeps the frontend out:

1. Its `podSelector` matches `app: api-server`, but the api Pods are labeled `app: api`. The policy selects no Pod, so only `default-deny` applies to the api.
2. It allows TCP port `8080`. NetworkPolicy ports are the Pod's port, not the Service port name or a guess: nginx listens on `80`.

Find it fast:

```bash
kubectl -n netpol-allow get pods --show-labels
kubectl -n netpol-allow describe networkpolicy allow-frontend
kubectl -n frontend exec client -- wget -q -O- -T 3 http://api.netpol-allow
```

Fix the policy:

```bash
kubectl -n netpol-allow patch networkpolicy allow-frontend --type json -p '[
  {"op":"replace","path":"/spec/podSelector/matchLabels","value":{"app":"api"}},
  {"op":"replace","path":"/spec/ingress/0/ports/0/port","value":80}]'
```

Why not delete `default-deny`? The frontend gets in, but so does every other Pod in the cluster. The grader fails it.

What the cluster says (real output from our test run on kind, Kubernetes 1.37, kindnet enforcing NetworkPolicy):

- Before the fix, `wget` from `frontend/client` ends with `wget: download timed out`. The grader shows 5/6.
- Deleting `default-deny` lets `frontend/client` in, but `sandbox/client` and `netpol-allow/worker` get the nginx page too. The grader shows 3/6.
- Fixing only the `podSelector` still times out: the policy now selects the api Pod, but it opens port 8080. The grader shows 5/6.
- With both fixes, the frontend gets the page, `sandbox` and `worker` time out, and the grader shows 6/6.
