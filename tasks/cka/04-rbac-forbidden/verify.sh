#!/usr/bin/env bash
set -uo pipefail
source "$(dirname "$0")/../../../lib.sh"
NS=rbac-forbidden
SA=system:serviceaccount:$NS:auditor
can()    { kubectl auth can-i "$@" --as="$SA" >/dev/null 2>&1; }
cannot() { ! kubectl auth can-i "$@" --as="$SA" >/dev/null 2>&1; }
echo "Verifying task 04 in namespace $NS"
check "ServiceAccount auditor exists" kubectl -n $NS get serviceaccount auditor
check "auditor can list pods in $NS" can list pods -n $NS
check "auditor can get and watch pods in $NS" bash -c "kubectl auth can-i get pods -n $NS --as=$SA && kubectl auth can-i watch pods -n $NS --as=$SA"
check "a real request as auditor returns audit-target" bash -c "kubectl -n $NS get pods --as=$SA -o name | grep -qx pod/audit-target"
check "auditor cannot list pods in default" cannot list pods -n default
check "auditor cannot delete pods or get secrets in $NS" bash -c "! kubectl auth can-i delete pods -n $NS --as=$SA && ! kubectl auth can-i get secrets -n $NS --as=$SA"
kind=$(kubectl -n $NS get rolebinding auditor-binding -o jsonpath='{.roleRef.kind}/{.roleRef.name}' 2>/dev/null)
check "RoleBinding auditor-binding points to Role pod-reader (got ${kind:-missing})" test "${kind:-}" = Role/pod-reader
crb=$(kubectl get clusterrolebindings -o jsonpath='{range .items[*]}{range .subjects[*]}{.namespace}/{.name}{"\n"}{end}{end}' 2>/dev/null | grep -cx "$NS/auditor")
check "no ClusterRoleBinding grants auditor anything (found ${crb:-0})" test "${crb:-0}" -eq 0
summary
