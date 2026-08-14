# Solution — RBAC denying list/watch

**Diagnosis:**
```bash
kubectl logs pod-watcher
# Error from server (Forbidden): pods is forbidden: User "system:serviceaccount:default:watcher-sa"
# cannot list resource "pods" in API group "" at the cluster scope

kubectl auth can-i list pods --as=system:serviceaccount:default:watcher-sa
# no
```

**Fix:** add `list` and `watch` to the Role's `verbs` (or swap `Role`+`RoleBinding` for
`ClusterRole`+`ClusterRoleBinding` if the goal is cluster-wide access, since the pod requests
`--all-namespaces`).

**Practical test line:** "`kubectl auth can-i --as=` is the tool I use to simulate a ServiceAccount's
permissions without needing to log in as it — it resolves 90% of 'app can't talk to the K8s API' cases."
