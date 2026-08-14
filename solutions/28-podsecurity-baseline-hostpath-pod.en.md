# Solution — hostPath blocked even under the baseline profile (more permissive)

**Diagnosis:**
```bash
kubectl apply -f broken.yaml
# Error from server (Forbidden): pods "log-reader" is forbidden: violates PodSecurity "baseline:latest":
# hostPath volumes (volume "host-logs")
```
The common confusion here is assuming `baseline` means "barely any restriction" — it doesn't. `baseline`
already blocks a specific set of fields considered dangerous on their own, including `hostPath`, even
without requiring everything else `restricted` demands (`runAsNonRoot`, `seccompProfile`, etc).
`hostPath` gives direct access to the node's filesystem, which is enough to escape container isolation —
that's why it's banned even at the more permissive level.

**Fix:** there's no way to "fix" the manifest while keeping `hostPath` in a `baseline` namespace — the
real options are:
- Use a safer mechanism for this use case (e.g. a log-shipping DaemonSet running in a separate namespace
  with a `privileged` profile, sending logs over the network instead of mounting the disk directly into
  the application)
- If `hostPath` access is genuinely necessary and audited, move that specific workload to a namespace
  with `pod-security.kubernetes.io/enforce: privileged`

**Practical test line:** "This shows the three PodSecurity profiles aren't a linear slider of 'more or less
restrictive' — `baseline` already cuts off a fixed set of known escape vectors (hostPath, hostNetwork,
hostPID/IPC, privileged containers), regardless of how 'light' the rest of the manifest looks. Requesting
hostPath is always a signal that workload probably needs a dedicated namespace, not a one-off exception."
