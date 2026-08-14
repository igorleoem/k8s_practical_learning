# Solution — podAntiAffinity requires 1 pod per node, but there aren't enough nodes

**Diagnosis:**
```bash
kubectl get nodes                          # confirm how many workers actually accept workloads
# in the lab: debug-practice-control-plane (tainted, doesn't schedule) + 2 workers = only 2 eligible nodes

kubectl get pods -o wide -l app=ha-api     # 2 Running, 1 Pending
kubectl describe pod <pending-pod>
# Warning FailedScheduling: 0/3 nodes are available: 2 node(s) didn't match pod anti-affinity rules,
# 1 node(s) had untolerated taint {node-role.kubernetes.io/control-plane: }
```
`requiredDuringSchedulingIgnoredDuringExecution` with `topologyKey: kubernetes.io/hostname` means "no
node may have more than one pod with this label" — it's a hard rule, not a preference. With
`replicas: 3` but only 2 nodes eligible to receive workloads (the control-plane is tainted by default),
the math simply doesn't work out: the 3rd replica will never find a free node, forever, until one more
node exists.

**Fix:** three valid paths, depending on the real cause:
- **Add one more worker** to the cluster (genuinely fixes it, without giving up the HA guarantee)
- **Reduce `replicas` to 2** (match the requirement to the actual available capacity)
- **Switch to `preferredDuringSchedulingIgnoredDuringExecution`** (turns it into a preference, not a
  hard rule — Kubernetes tries to spread out, but allows doubling up on the same node if there's no
  alternative):
```yaml
podAntiAffinity:
  preferredDuringSchedulingIgnoredDuringExecution:
    - weight: 100
      podAffinityTerm:
        labelSelector:
          matchLabels:
            app: ha-api
        topologyKey: "kubernetes.io/hostname"
```

**Practical test line:** "`required` vs `preferred` in anti-affinity is a real trade-off decision, not just
syntax: `required` guarantees distribution but can leave replicas stuck Pending if capacity doesn't keep
up; `preferred` never blocks the deploy, but can silently give up distribution under capacity pressure.
On EKS I usually go with `preferred` combined with a Pod Disruption Budget, because I'd rather degrade
the HA guarantee than block an entire rollout."
