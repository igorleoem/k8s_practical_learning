# Solution — Node NotReady because the kubelet is stopped

> **Note:** this is an operational scenario — the bug does not come from a `kubectl apply`, but from an action run on the node/cluster. See `operational-scenarios/02-kubelet-stopped-notready-clt/build-issue.md` to reproduce it.

**Diagnosis:**
```bash
kubectl get nodes                          # STATUS NotReady on the affected worker
kubectl describe node debug-practice-worker
# Conditions: Ready False, Reason: KubeletNotReady / NodeStatusUnknown

docker exec -it debug-practice-worker systemctl status kubelet    # inactive/failed
docker exec -it debug-practice-worker journalctl -u kubelet -n 50 --no-pager
```
This confirms: the kubelet process isn't running — unlike a network problem between kubelet and the
apiserver (which also produces NotReady, but with the process active and logs showing a TLS/timeout
connection error, not "service stopped").

**Fix:**
```bash
docker exec -it debug-practice-worker systemctl start kubelet
kubectl get nodes -w   # back to Ready within seconds
```

**Cluster admin decision:** before "repairing," it's worth deciding whether the node should be repaired
or replaced — if critical pods were already redistributed to the other nodes (the scheduler's default
behavior once a node has been NotReady long enough), sometimes replacing is simpler than diagnosing the
root cause of a single sick node.

**Practical test line:** "On EKS the Node Group handles replacing unhealthy nodes automatically — here I
simulated it manually to understand the mechanism behind that: the kubelet is what reports heartbeats to
the apiserver, and without it the node goes NotReady on timeout, even though the underlying
VM/container is 100% alive."
