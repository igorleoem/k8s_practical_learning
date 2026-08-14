# Solução — CoreDNS fora do ar (falha cluster-wide)

> **Nota:** este é um cenário operacional — o bug não vem de um `kubectl apply`, e sim de uma ação executada no node/cluster. Veja `operational-scenarios/01-coredns-down-clt/causar-problema.md` pra reproduzir.

**Diagnóstico:**
```bash
kubectl get pods -n kube-system -l k8s-app=kube-dns   # 0 pods, ou CrashLoopBackOff
kubectl run tmp --rm -it --image=busybox -- nslookup kubernetes.default   # timeout total, qualquer nome
kubectl get events -n kube-system --sort-by=.lastTimestamp | tail -20
```
O sintoma "tudo parou ao mesmo tempo, sem deploy recente" é a maior pista de um componente compartilhado
de infraestrutura (não de uma aplicação específica) — CoreDNS é o suspeito clássico nesse padrão.

**Correção:**
```bash
kubectl -n kube-system scale deployment coredns --replicas=2
kubectl -n kube-system rollout status deployment coredns
```

**Frase de teste prático:** "No EKS o CoreDNS geralmente é um add-on gerenciado, então esse tipo de falha
é abstraído — mas simular derrubar ele manualmente ajuda a reconhecer o *padrão* do sintoma rapidinho
numa produção real: falha correlacionada entre serviços não relacionados = suspeita de componente
compartilhado (DNS, CNI, admission webhook), não bug de aplicação individual."
