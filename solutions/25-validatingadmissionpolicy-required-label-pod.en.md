# Solution — Pod rejected by a ValidatingAdmissionPolicy (CEL)

**Diagnosis:**
```bash
kubectl version   # confirm >= 1.30 (ValidatingAdmissionPolicy stable)
kubectl apply -f broken.yaml
# Error from server: error when creating "broken.yaml": pods "analytics-job" is forbidden:
# ValidatingAdmissionPolicy 'require-cost-center-label' with binding
# 'require-cost-center-label-binding' denied request: every pod requires the 'cost-center' label

kubectl get validatingadmissionpolicy
kubectl get validatingadmissionpolicybinding
```
Unlike PodSecurity (built-in, fixed rules) and Kyverno/OPA (external engines installed separately),
`ValidatingAdmissionPolicy` is built into Kubernetes itself (stable since 1.30) and uses **CEL** (Common
Expression Language) to let you write the validation rule directly as a cluster object — no need to
install any extra controller.

**Fix:** add the required label to the pod:
```yaml
metadata:
  labels:
    app: analytics-job
    cost-center: "platform-eng"
```

**Practical test line:** "This is relatively new in the ecosystem — before it, for a custom validation rule,
Kyverno/OPA Gatekeeper was pretty much the only viable option. `ValidatingAdmissionPolicy` handles
simpler cases without bringing another component into the cluster, with the logic written in CEL right
in the manifest. For more complex rules (mutation, heavy conditional logic), an external policy engine
still makes sense — but for 'this label is required' it now solves it natively."
