# Solution — Helm: ConfigMap referenced but never created

**Diagnosis:**
```bash
helm install demo ./chart
kubectl get pods                 # CreateContainerConfigError
kubectl describe pod <pod>       # configmap "app-config" not found
helm get manifest demo | grep -A5 kind:   # confirms the ConfigMap was never rendered
```

**Fix:** set `configMap.create=true` (via `values.yaml` or `--set configMap.create=true`), or remove the
`envFrom` from the deployment if the configmap genuinely shouldn't exist.

**Practical test line:** "This shows why it matters to run `helm template`/`helm get manifest` before assuming
a resource exists — `values.yaml` can silently disable something and it only blows up at pod runtime."
