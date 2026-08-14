# Solution — PVC Pending due to a nonexistent StorageClass

**Diagnosis:**
```bash
kubectl get pvc              # STATUS Pending, indefinitely
kubectl describe pvc data-pvc  # Warning ProvisioningFailed: storageclass "fast-ssd" not found
kubectl get storageclass     # confirms what actually exists (kind uses "standard" by default)
kubectl get pods             # pod is also Pending, "waiting for pvc"
```

**Fix — option A (fastest):** change `storageClassName` to `standard` (kind's default StorageClass),
or drop the field to fall back to the cluster default.

**Fix — option B (create the StorageClass that was missing):** instead of adapting to the existing
`standard` class, actually create the `fast-ssd` the manifest asked for:

```yaml
apiVersion: storage.k8s.io/v1
kind: StorageClass
metadata:
  name: fast-ssd
provisioner: rancher.io/local-path   # same provisioner as "standard" in kind
volumeBindingMode: WaitForFirstConsumer
reclaimPolicy: Delete
```

```bash
kubectl apply -f fast-ssd-storageclass.yaml
kubectl get storageclass          # "fast-ssd" now exists
kubectl apply -f broken.yaml       # reapply the original PVC, unedited
kubectl get pvc data-pvc           # Bound
```

**Difference between the two fixes:** option A fixes the pod fast, but changes the *intent* of the
original manifest (whoever asked for `fast-ssd` wanted a specific service class, not "whatever's
available"). Option B fixes it by creating the object that was genuinely missing — more correct when the
StorageClass name was a deliberate decision (e.g. separating performance tiers), not a typo.

**Important caveat for the practical test:** in kind, creating `fast-ssd` does **not** give you real SSD
performance — it's the same `local-path-provisioner` underneath, just a different name. Real storage
class differentiation (gp2 vs gp3 vs io1, for example) depends on a **CSI driver** that actually
provisions distinct backends — on EKS that's the `ebs-csi-driver`.

**Practical test line:** "This isn't a CPU/memory scheduling problem — the pod is Pending because it's
waiting on a volume that will never become Bound. I fixed it by creating the StorageClass instead of
just falling back to the default, because in my day-to-day on EKS the StorageClass is the object that
declares which CSI driver and EBS volume type to use — in kind it exists but it's just metadata, since
the provisioner is local-path. It reinforces that StorageClass is a *service class* abstraction; the
provisioner/CSI is what actually decides what it means."
