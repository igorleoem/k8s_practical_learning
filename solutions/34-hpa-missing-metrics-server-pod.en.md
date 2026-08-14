# Solution — HPA stuck because metrics-server is missing

**Diagnosis:**
```bash
kubectl get hpa web-worker-hpa
# NAME             REFERENCE               TARGETS         MINPODS   MAXPODS   REPLICAS
# web-worker-hpa   Deployment/web-worker   <unknown>/50%   1         5         1

kubectl describe hpa web-worker-hpa
# Warning FailedGetResourceMetric: unable to get metrics for resource cpu:
# unable to fetch metrics from resource metrics API: the server is currently unable to handle the request

kubectl top pods
# error: Metrics API not available
```
`<unknown>` in the `TARGETS` field is the definitive symptom — the HPA can't compute *any* percentage
because the metrics source (`metrics.k8s.io`, served by `metrics-server`) simply doesn't exist in the
cluster. `kubectl top` failing with the same kind of error confirms it's not specific to this
HPA/Deployment, it's the entire component missing.

**Fix:** install metrics-server — see `setup/01-setup-metrics-server.en.md` (kind needs the
`--kubelet-insecure-tls` flag, without it metrics-server won't even come up correctly).

**Practical test line:** "On EKS, metrics-server is usually already installed or a one-click add-on — it's
easy to forget it's an external dependency of the HPA, not something native to the control plane.
`<unknown>` in TARGETS is always the first sign the problem is the metrics source, not the HPA
configuration itself."
