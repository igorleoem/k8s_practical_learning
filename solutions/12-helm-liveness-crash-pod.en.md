# Solution — Helm: liveness probe killing the container prematurely

**Note on this scenario:** the chart includes a `sleep {{ startupDelaySeconds }}` before nginx starts,
simulating an app with a slow boot (a JVM with a cold start, for example). Without that artificial
delay, nginx comes up too fast and the probe never catches it "unready" — the bug simply wouldn't show
up.

**Diagnosis:**
```bash
helm install demo scenarios/12-helm-liveness-crash-pod/chart
kubectl get pods -w         # RESTARTS climbing fast, never stabilizing
kubectl describe pod <pod>  # Liveness probe failed... Killing container...
                             # Last State: Terminated, Reason: Error (killed by the kubelet, not the process itself)
```

**Fix:** raise `initialDelaySeconds` (give the app time to boot before the first check) and/or
`failureThreshold` (tolerate more failures before killing).

**Practical test line:** "Unlike scenario 01 (crash from an invalid command), here the application itself is
healthy — the kubelet itself is killing the container because of a badly tuned liveness probe. This is
one of the most common bugs right after deploying an app with a slow startup (e.g. a JVM with a cold
start)."
