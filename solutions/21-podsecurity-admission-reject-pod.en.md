# Solution — Pod rejected by the PodSecurity admission controller

**Diagnosis:**
```bash
kubectl apply -f broken.yaml
# Error from server (Forbidden): error when creating "broken.yaml": pods "billing-worker" is forbidden:
# violates PodSecurity "restricted:latest": allowPrivilegeEscalation != false, ...
```
The error happens **right at apply time**, before the object even exists in etcd — unlike everything
we've seen so far, which always involved an object that got created and then failed afterward.

**Fix:** add a `securityContext` compatible with the restricted profile:
```yaml
spec:
  securityContext:
    runAsNonRoot: true
    seccompProfile:
      type: RuntimeDefault
  containers:
    - name: billing-worker
      image: nginx:1.25
      securityContext:
        allowPrivilegeEscalation: false
        capabilities:
          drop: ["ALL"]
```
(plain nginx:1.25 runs as root by default, so to genuinely run with `runAsNonRoot: true` you'd normally
also need a non-root image or an explicit `runAsUser`.)

**Practical test line:** "PodSecurity admission is built-in since PodSecurityPolicy was deprecated. Unlike
RBAC (which blocks the *action*), it blocks *object creation* based on the manifest's content — the
error shows up immediately at `kubectl apply`, it never becomes a pod."

## Going further: how to actually enforce this in production

The `pod-security.kubernetes.io/enforce: restricted` label on the Namespace is just a setting — anyone
with permission to edit the Namespace can remove it (`kubectl label ns team-billing
pod-security.kubernetes.io/enforce-`) and the protection disappears instantly. **Helm/IaC solves the
problem of consistent creation, but it doesn't stop someone from manually undoing it afterward.** For
real enforcement, combine layers:

1. **Cluster-wide default in the admission controller** (the most robust): configure an
   `AdmissionConfiguration` on the `kube-apiserver` with a default `enforce: restricted` for all
   namespaces, instead of depending on the per-namespace label. On EKS this is usually abstracted away
   by AWS — it's one of the few cases where self-managed gives you control that EKS doesn't expose
   directly.
2. **Policy engine (Kyverno or OPA Gatekeeper)** — the most common approach in practice: a
   `ClusterPolicy` that rejects any attempt to remove or downgrade the Namespace's label, regardless of
   RBAC.
3. **RBAC restricting who can edit `Namespace`** — coarser (it can't target specific labels), but still
   worth it as a layer, removing `update`/`patch` from application teams.
4. **GitOps with self-healing** (ArgoCD/Flux with `selfHeal: true`) — any manual edit that drifts from
   the state declared in Git gets automatically reverted on the next reconciliation cycle.

**Practical test line:** "Real security can't depend on convention alone — it needs a control that actively
rejects drift. It's the same logic I apply with Terraform + Crossplane: the manifest declares intent,
but it's the controller/admission/policy engine that guarantees reality doesn't diverge from it."
