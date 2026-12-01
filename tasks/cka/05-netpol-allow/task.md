# Task 05: Only the frontend may call the API

**Suggested time:** 7 minutes. **Namespaces:** `netpol-allow`, `frontend`, `sandbox`

The `api` Deployment in namespace `netpol-allow` serves HTTP on port 80 behind the Service `api`. The namespace has a default-deny ingress policy, and a second NetworkPolicy, `allow-frontend`, was written to let the frontend in. The frontend still times out.

Fix it so that:

1. Pods in namespace `frontend` can reach `http://api.netpol-allow` on port 80.
2. Pods in namespace `sandbox` still cannot reach it.
3. Other Pods in `netpol-allow` (for example `worker`) still cannot reach it.
4. Keep the NetworkPolicy `default-deny` as it is: it must still select every Pod in `netpol-allow` and deny ingress. Do not change the `api` Deployment or the Service.

Your cluster's CNI must enforce NetworkPolicy. The default kindnet CNI in recent kind releases does (tested with kind 0.33.0).

Check your work with `make verify TASK=cka/05-netpol-allow`.

This is an original practice task based on the public CKA curriculum (Services and Networking: define and enforce Network Policies). It is not a real exam question.
