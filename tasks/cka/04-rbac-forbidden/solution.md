# Solution 04

Three faults, and each one alone keeps every request forbidden:

1. The Role names the resource `pod`. RBAC matches the plural resource name, so the rule must say `pods`.
2. The Role allows `get` and `watch` but not `list`, and `kubectl get pods` is a list call.
3. The RoleBinding subject points to `auditor` in namespace `default`, a different ServiceAccount that does not exist.

What the cluster says (real output from our test run on kind, Kubernetes 1.37):

- `kubectl auth can-i list pods -n rbac-forbidden --as=$SA` prints `no`, and stays `no` after fixing only the verbs and the resource name.
- Editing the binding's role: `roleRef: Invalid value: ... field is immutable`
- A ClusterRoleBinding to `view` turns the first check into `yes`, and also `kubectl auth can-i list pods -n default --as=$SA` into `yes`. The grader fails it (6/8).

Find it fast. Ask the API server as the ServiceAccount:

```bash
SA=system:serviceaccount:rbac-forbidden:auditor
kubectl auth can-i list pods -n rbac-forbidden --as=$SA
kubectl -n rbac-forbidden describe role pod-reader
kubectl -n rbac-forbidden describe rolebinding auditor-binding
```

Fix the Role and the binding subject. `roleRef` is immutable, but `subjects` can be edited:

```bash
kubectl -n rbac-forbidden patch role pod-reader --type json \
  -p '[{"op":"replace","path":"/rules/0/resources","value":["pods"]},{"op":"replace","path":"/rules/0/verbs","value":["get","list","watch"]}]'
kubectl -n rbac-forbidden patch rolebinding auditor-binding --type json \
  -p '[{"op":"replace","path":"/subjects/0/namespace","value":"rbac-forbidden"}]'
kubectl auth can-i list pods -n rbac-forbidden --as=$SA   # yes
kubectl auth can-i list pods -n default --as=$SA          # no
```

Why not a ClusterRoleBinding to `view`? It makes the first check pass, but it grants read access in every namespace, which the task forbids.
