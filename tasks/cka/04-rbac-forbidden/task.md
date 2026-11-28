# Task 04: A ServiceAccount that can't list Pods

**Suggested time:** 6 minutes. **Namespace:** `rbac-forbidden`

The `auditor` ServiceAccount in namespace `rbac-forbidden` must read Pods in its own namespace, but every request it makes is forbidden. A Role and a RoleBinding were created for it.

Fix it so that:

1. `auditor` can `get`, `list` and `watch` Pods in namespace `rbac-forbidden`.
2. `auditor` still cannot list Pods in any other namespace (for example `default`).
3. `auditor` still cannot delete Pods or read Secrets in `rbac-forbidden`.
4. Keep the names `auditor`, `pod-reader` (a Role) and `auditor-binding` (a RoleBinding). Do not use ClusterRoles or ClusterRoleBindings.

Check your work with `make verify TASK=cka/04-rbac-forbidden`.

This is an original practice task based on the public CKA curriculum (Cluster Architecture, Installation and Configuration: role-based access control). It is not a real exam question.
