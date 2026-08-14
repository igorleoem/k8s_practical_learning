# Solution — Pod stuck Pending due to resource requests

**Diagnosis:**
```bash
helm install demo ./chart
kubectl get pods    # Pending, stays there
kubectl describe pod <pod>   # Events: 0/1 nodes are available: 1 Insufficient cpu, 1 Insufficient memory
kubectl describe node <node> | grep -A5 Allocated
```

**Fix:** lower `resources.requests` in `values.yaml` to something that fits the node's real capacity
(`kubectl describe node` shows Allocatable).

**Practical test line:** "I distinguish this from scheduling stuck due to taints/affinity: the pod's describe
output is very explicit — 'Insufficient cpu' is about capacity, not a scheduling rule. Two different
troubleshooting paths that sometimes get mixed up."
