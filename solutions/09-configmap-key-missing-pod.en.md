# Solution — Missing key in a ConfigMap

**Diagnosis:**
```bash
kubectl get pods           # CreateContainerConfigError
kubectl describe pod <pod> # Error: couldn't find key FEATURE_FLAG in ConfigMap default/app-settings
```

**Fix:** add `FEATURE_FLAG` to the ConfigMap's `data`, or remove the env var referencing the missing
key, or use `optional: true` on the `configMapKeyRef` if its absence is acceptable.

**Practical test line:** "CreateContainerConfigError is different from CrashLoopBackOff — the container never
even starts, so `logs` won't help; the real error only shows up in `describe`/`events`. It's one of the
few cases where `kubectl logs` is a waste of time."
