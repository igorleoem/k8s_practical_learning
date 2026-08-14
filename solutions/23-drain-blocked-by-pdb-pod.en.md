# Solution — Drain blocked by an unsatisfiable PodDisruptionBudget

**Diagnosis:**
```bash
kubectl get pods -o wide -l app=critical-app   # see which node they're on
kubectl drain <node> --ignore-daemonsets
# evicting pod default/critical-app-xxxx
# error when evicting pod: Cannot evict pod as it would violate the pod's disruption budget.

kubectl get pdb critical-app-pdb    # ALLOWED DISRUPTIONS: 0
```
With `replicas: 2` and `minAvailable: 2`, the PDB never allows *any* replica to leave — even
temporarily during a normal drain. `drain` keeps retrying and never makes progress.

**Fix:** set the PDB to something realistic (`minAvailable: 1`, or `maxUnavailable: 1`), or scale up
`replicas` on the Deployment before doing node maintenance.

**Practical test line:** "This shows why a badly configured PDB is dangerous: it doesn't just block manual
drain, it blocks any legitimate disruption — including automated managed node rollouts (on EKS this
would show up as node draining stuck during a node group upgrade, for example)."
