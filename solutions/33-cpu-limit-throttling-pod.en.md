# Solution — CPU throttling masked by low average usage

**Prerequisite:** metrics-server installed — see `setup/01-setup-metrics-server.en.md` (the `kubectl
top` used in the diagnosis below depends on it; without it the command fails with `error: Metrics API
not available`).

**Diagnosis:**
```bash
kubectl top pod -l app=bursty-api
# CPU: ~15-20m  -- looks fine, well under the 100m limit

kubectl exec -it deploy/bursty-api -- cat /sys/fs/cgroup/cpu.stat
# nr_periods 1200
# nr_throttled 380       <- here's the real problem
# throttled_usec 41000000
```
(if the node uses cgroup v1 instead of v2: `cat /sys/fs/cgroup/cpu/cpu.stat`, looking for the same
`nr_periods`/`nr_throttled`/`throttled_time` fields)

`kubectl top` shows an **average** CPU usage over the collection interval (usually several seconds) —
this completely hides short, intense spikes. The kernel enforces CFS quota in **100ms windows by
default**: if the container tries to use more CPU than `limit` allows within ONE of those 100ms
windows, it gets throttled (suspended) until the next window — even if, on average, the container is
using well below the limit. A high `nr_throttled` is the proof: the process was forcibly paused
hundreds of times, even with 15-20% average usage.

## Why check the pod/container, not the node

Every container has its **own cgroup**, independent of the other containers on the same node — the
real hierarchy is roughly:

```
/sys/fs/cgroup/
  kubepods.slice/                          <- aggregate of everything K8s on the node
    kubepods-podXXXX.slice/                <- the POD's cgroup (all its containers)
      kubepods-podXXXX-containerYYY.scope/ <- the individual CONTAINER's cgroup
        cpu.stat   <- this is what we checked above
        cpu.max
```

`cpu.max`/CFS quota is configured and **evaluated inside that specific cgroup** — the kernel doesn't
ask "how much is the whole node using" to decide whether to throttle; it asks only "did this specific
cgroup exceed its own quota within this 100ms window?" That's why the node can be 90% CPU **idle** and
a specific pod still gets throttled — the limit that matters is its own (`100m` in this scenario), not
the actual hardware capacity available.

When you run `kubectl exec -it <pod> -- cat /sys/fs/cgroup/cpu.stat`, the kernel already resolves this
automatically via namespaces: inside the container, `/sys/fs/cgroup/cpu.stat` **is** that specific
container's cgroup file — you don't need to navigate the tree manually.

There is a "node view" (`kubectl describe node` shows `Allocated resources`; cAdvisor/node_exporter
expose whole-node aggregate CPU), but none of them answer "was Pod X throttled Y times" — throttling is
a property of **one specific cgroup against its own limit**, not an aggregate property of the node.

**Fix:** raise `limits.cpu` to accommodate the real spikes (e.g. `500m`-`1` depending on the workload),
or — in many cases — **remove `limits.cpu` entirely** and keep only `requests.cpu`. Without a `limit`,
the container is still correctly prioritized via `requests` (CFS shares), but doesn't suffer artificial
throttling when the node has spare capacity.

**Practical test line:** "This is one of the most common and most poorly diagnosed causes of intermittent
latency in production — `kubectl top`/average-based dashboards hide burst throttling because the
kernel's enforcement window (100ms) is much smaller than the metrics collection interval (usually
15-30s). I always check `cpu.stat`/`nr_throttled` directly in the container's cgroup when the complaint
is 'slow sometimes, CPU looks fine' — throttling isn't a cluster-capacity metric, it's a per-workload
configuration metric, so a node-level view will never rule it out."
