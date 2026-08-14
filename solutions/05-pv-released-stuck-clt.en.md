# Solution — PV stuck in "Released", stale claimRef blocking the rebind

> **Note:** this is an operational scenario — the bug does not come from a `kubectl apply`, but from an action run on the node/cluster. See `operational-scenarios/05-pv-released-stuck-clt/build-issue.md` to reproduce it.

**Diagnosis:**
```bash
kubectl get pv test-db-pv          # STATUS: Released (not Available!)
kubectl get pvc test-db-pvc        # STATUS: Pending
kubectl describe pv test-db-pv     # Claim: default/test-db-pvc (points to the OLD, already-deleted PVC)
```
With `persistentVolumeReclaimPolicy: Retain`, when the PVC is deleted the PV is **not** automatically
deleted or freed — it becomes `Released`, and keeps a reference to the old PVC in `.spec.claimRef` (even
though that PVC no longer exists). A new PVC, even with an identical name, isn't recognized as "the
same one" — Kubernetes populates `claimRef` using the old PVC's internal UID, not its name. That's why
the PV stays stuck in `Released`, unavailable to any new PVC until someone clears that reference.

**Fix:**
```bash
kubectl patch pv test-db-pv -p '{"spec":{"claimRef": null}}'
kubectl get pv test-db-pv   # back to Available
kubectl get pvc test-db-pvc # Bound
```
(⚠️ in production, before clearing `claimRef`, confirm the data still on the volume is actually valid
for the new use — `Retain` exists precisely to give this chance for manual intervention before anything
gets reused or deleted.)

**Practical test line:** "`Retain` is the right policy for data that can't be lost by accident — but the
price is that rebinding isn't automatic, someone has to actively decide 'yes, this volume can be
reused.' This contrasts with `Delete` (reclaims the PV and deletes the underlying storage along with it)
and `Recycle` (deprecated). On EKS with EBS I use `Retain` for production database volumes precisely for
this manual gate — I'd rather have a PVC stuck Pending for a few minutes than lose data."
