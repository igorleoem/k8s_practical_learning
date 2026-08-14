# Solution — PVC requesting ReadWriteMany, but the only available PV is ReadWriteOnce

**Diagnosis:**
```bash
kubectl get pvc shared-assets-pvc          # STATUS Pending
kubectl describe pvc shared-assets-pvc
# Warning FailedBinding: no persistent volumes available for this claim and no storage class is set
# (or, depending on version: volume "shared-assets-pv" access modes don't match)

kubectl get pv shared-assets-pv -o jsonpath='{.spec.accessModes}'    # ["ReadWriteOnce"]
kubectl get pvc shared-assets-pvc -o jsonpath='{.spec.accessModes}'  # ["ReadWriteMany"]
```
The `PersistentVolume` exists and has the right `storageClassName`, but binding between a PVC and a PV
requires the PV's `accessModes` to be a **superset** of what the PVC requests. `ReadWriteOnce` doesn't
cover `ReadWriteMany` — it's not "close enough," it's a different capability the PV simply doesn't claim
to have.

**Fix:** depends on what the real volume backend actually supports:
- If the storage backend supports multiple simultaneous writers (e.g. NFS, EFS), fix the PV to actually
  declare `accessModes: [ReadWriteOnce, ReadWriteMany]`
- If it doesn't (like `hostPath`, which is local to the node — it should never really be
  `ReadWriteMany`), the design itself is wrong: multiple pods on different nodes can't share a
  `hostPath` no matter what, so the fix is switching backends (e.g. EFS on EKS) or rethinking the
  architecture to not depend on shared storage

**Practical test line:** "hostPath with ReadWriteMany is a design error, not just a manifest one — even if I
forced the access mode to match, multiple pods on different nodes still couldn't read the same
`hostPath`, because it's literally a local directory on that specific node. On EKS this would be solved
with an EFS-backed StorageClass, which is genuinely shareable across AZs/nodes."
