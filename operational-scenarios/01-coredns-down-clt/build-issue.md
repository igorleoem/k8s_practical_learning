# How to trigger it

```bash
kubectl -n kube-system scale deployment coredns --replicas=0
```

This takes down cluster-wide DNS resolution (the same thing that would happen if the CoreDNS pods
crashed, ran out of resources, or got removed by an overly broad `kubectl delete`).
