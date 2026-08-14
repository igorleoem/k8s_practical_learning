# Solution — namespace only has "warn", not "enforce" (doesn't actually block anything)

**Diagnosis:**
```bash
kubectl apply -f broken.yaml
# Warning: would violate PodSecurity "restricted:latest": allowPrivilegeEscalation != false, ...
# pod/growth-worker created          <-- CREATED, despite the warning!

kubectl get namespace team-growth -o yaml   # confirms: only has the "warn" label, not "enforce"
kubectl get pods -n team-growth              # the pod is there, running normally
```
PodSecurity admission has **three independent modes** per namespace, and only one of them actually
blocks anything:
- `enforce` — rejects creation (the mode used in scenarios 21 and 28)
- `warn` — lets it through, just prints a client-side warning on `kubectl apply` (blocks nothing)
- `audit` — lets it through, just logs it in the apiserver's audit log (doesn't even show up in the
  terminal of whoever applied it)

This namespace only has `warn` configured — the pod goes through normally, with the warning easy to miss
(or ignore) in CI pipelines that don't capture `kubectl`'s stderr/warnings.

**Fix:** change (or add) the label to `enforce`:
```yaml
metadata:
  labels:
    pod-security.kubernetes.io/enforce: restricted
    pod-security.kubernetes.io/enforce-version: latest
```
(the three modes can coexist with different profiles — it's common to use `warn`/`audit` on a stricter
profile as a "preview" before promoting to `enforce`, without breaking existing deploys all at once.)

**Practical test line:** "This is an operational bug, not a manifest bug — the warning **was there**, nobody
looked. I use this to reinforce why CI/CD pipelines should capture and fail on `kubectl apply` warnings,
not just the exit code — an `enforce` misconfigured as `warn` by mistake slips through unnoticed
precisely because it technically returns no error at all."
