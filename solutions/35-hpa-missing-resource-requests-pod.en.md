# Solution — HPA needs `requests.cpu` to compute a percentage, not just the raw metric

**Prerequisite:** metrics-server installed — see `setup/01-setup-metrics-server.en.md`.

**Diagnosis:**
```bash
kubectl top pods -l app=image-processor
# NAME                     CPU(cores)   MEMORY(bytes)
# image-processor-xxxx     3m           12Mi          <- the raw metric exists and works

kubectl get hpa image-processor-hpa
# TARGETS still <unknown>/60% !

kubectl describe hpa image-processor-hpa
# Warning FailedGetResourceMetric: failed to get cpu utilization: missing request for cpu
```
Unlike scenario 34, here `metrics-server` is working perfectly (`kubectl top` proves it) — the problem
is conceptual: `averageUtilization` is a **percentage relative to the container's `requests.cpu`**
(`current usage / configured request`). Without `requests.cpu` set, there's no denominator for that
math — the HPA literally has no way to compute the percentage, even with the absolute CPU usage
available.

**Fix:** set `resources.requests.cpu` on the Deployment:
```yaml
resources:
  requests:
    cpu: "100m"
```

**Practical test line:** "This shows that `Utilization`-based HPA (percentage) depends on two independent
components: the raw metric (from metrics-server) AND the container's `requests.cpu` (to become the
denominator). If I don't want to depend on a well-calibrated request, I can use
`target.type: AverageValue` instead of `Utilization` — then the HPA compares directly against an
absolute value (e.g. `500m`), no request needed at all."
