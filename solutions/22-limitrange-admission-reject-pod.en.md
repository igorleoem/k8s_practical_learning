# Solution — Pod rejected for violating the namespace's LimitRange

**Diagnosis:**
```bash
kubectl apply -f broken.yaml
# Error from server (Forbidden): error when creating "broken.yaml": pods "heavy-job" is forbidden:
# maximum memory usage per Container is 512Mi, but request is 1Gi

kubectl get limitrange -n staging -o yaml   # confirms the limits configured for the namespace
```

**Fix:** adjust the pod's `resources.requests.memory` to respect the `LimitRange` ceiling (e.g.
`256Mi`), or request a `LimitRange` increase if the workload genuinely needs more.

## Gotcha: setting the request equal to `max` isn't enough

If you try to fix it by just matching `requests.memory` to `max` (`512Mi`) without explicitly declaring
`limits`, you'll still hit `Forbidden` — just for a different reason than the original error. The
`LimitRange` has a second mechanism at play: it automatically injects a **default** `limits.memory`
(`256Mi`, from the LimitRange's `default:` field) into any container that doesn't declare `limits`. That
triggers the implicit rule that `requests` can never be greater than `limits`:

```
requests.memory (512Mi, what you set)
        >
limits.memory (256Mi, auto-injected by the LimitRange default)
```

Two correct ways to fix it:

**Option A — lower the request below the `default` limit** (without declaring `limits`, the LimitRange
fills in `256Mi` on its own):
```yaml
resources:
  requests:
    memory: "200Mi"
```

**Option B — declare `limits` explicitly**, equal to or greater than the `request`, without exceeding
`max`:
```yaml
resources:
  requests:
    memory: "512Mi"
  limits:
    memory: "512Mi"
```

**Practical test line:** "`LimitRange` doesn't just validate a ceiling (`max`) and floor (`min`) — it also
silently injects `default`/`defaultRequest` into any field the manifest doesn't fill in, and that
injection can produce a 'request > limit' violation that has nothing to do with the values you actually
wrote. I always check the full `kubectl get limitrange -o yaml`, not just the `max`, before concluding
a diagnosis."
