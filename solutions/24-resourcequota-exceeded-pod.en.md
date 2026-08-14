# Solution — Deployment accepted, but the ReplicaSet gets blocked by a ResourceQuota

**Diagnosis:**
```bash
kubectl apply -f broken.yaml         # succeeds, no error at all
kubectl get deployment -n checkout   # DESIRED 5, but AVAILABLE only 3
kubectl get pods -n checkout         # only 3 pods exist

kubectl describe replicaset -n checkout   # the error is here:
# Warning FailedCreate: pods "checkout-worker-xxxx" is forbidden: exceeded quota: checkout-quota,
# requested: pods=1, used: pods=3, limited: pods=3

kubectl get resourcequota -n checkout -o yaml
```
This is the first scenario where `kubectl apply` does **not** show the error right away — because
what's trying to create the extra pods isn't `kubectl apply` (which only creates the Deployment), it's
the **ReplicaSet controller**, asynchronously. The error is logged in the ReplicaSet's Events, not the
Deployment's, not the apply's.

**Fix:** lower `replicas` to `3` (respecting the quota), or raise `hard.pods` on the `ResourceQuota` if
the workload genuinely needs 5.

**Practical test line:** "This is the direct contrast with scenarios 21 and 22 (PodSecurity, LimitRange) —
there, rejection happens *synchronously*, right at `apply`. Here it's *asynchronous*: the top-level
object (Deployment) gets accepted, and it's the subordinate controller (ReplicaSet) that hits the
ResourceQuota afterward, trying to create pods one by one. That completely changes where I go looking
for the error."
