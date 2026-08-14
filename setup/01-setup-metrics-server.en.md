# Optional setup — metrics-server (required for scenarios 33, 35, and 36)

kind doesn't ship with `metrics-server` installed by default — without it, `kubectl top` and any CPU/
memory-based `HPA` don't work. Scenario 34 explores exactly this absence; scenarios 33, 35, and 36 assume
metrics-server is **already installed**.

## 1. Install

```bash
kubectl apply -f https://github.com/kubernetes-sigs/metrics-server/releases/latest/download/components.yaml
```

## 2. Required adjustment for kind (⚠️ important)

The kubelet TLS certificates inside kind nodes aren't valid for metrics-server's default verification
(common for local/dev clusters) — without this adjustment, metrics-server ends up in
`CrashLoopBackOff` or never reports metrics. Add the `--kubelet-insecure-tls` flag:

```bash
kubectl patch deployment metrics-server -n kube-system --type='json' \
  -p='[{"op": "add", "path": "/spec/template/spec/containers/0/args/-", "value": "--kubelet-insecure-tls"}]'

kubectl rollout status deployment metrics-server -n kube-system
```

## 3. Confirm

```bash
kubectl top nodes
kubectl top pods -A
```

If both commands return numbers (not an error), metrics-server is functional and scenarios 33, 35/36 can be
practiced normally.
