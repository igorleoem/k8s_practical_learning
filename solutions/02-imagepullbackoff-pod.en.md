# Solution — ImagePullBackOff

**Diagnosis:**
```bash
kubectl get pods
kubectl describe pod <pod>   # Events: Failed to pull image ... manifest unknown
```

**Fix:** correct the image tag to one that actually exists (`nginx:1.25`).

**Practical test nuance:** distinguish this from a *private registry without imagePullSecrets* issue — the
symptom in `describe` looks similar (`ImagePullBackOff`), but the error message differs: "manifest
unknown" (tag doesn't exist) vs "unauthorized"/"pull access denied" (missing credentials).
