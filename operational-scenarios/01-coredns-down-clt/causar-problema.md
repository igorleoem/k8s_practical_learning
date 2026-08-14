# Como provocar

```bash
kubectl -n kube-system scale deployment coredns --replicas=0
```

Isso derruba a resolução de DNS do cluster inteiro (o mesmo que aconteceria se os pods do CoreDNS
crashassem, ficassem sem recursos, ou fossem removidos por engano num `kubectl delete` largo demais).
