# Solução — Helm: Service targetPort errado

**Diagnóstico:**
```bash
helm install demo scenarios/11-helm-wrong-service-port-pod/chart
kubectl get endpoints demo-svc     # endpoint existe (pod tá Ready), mas...
kubectl run tmp --rm -it --image=busybox -- wget -qO- demo-svc:8080  # timeout/connection refused
kubectl get svc demo-svc -o yaml   # spec.ports[0].targetPort: 8080
kubectl get pods -o jsonpath='{.items[0].spec.containers[0].ports}'  # container só escuta 80
```

**Correção:** ajustar `service.targetPort` no `values.yaml` para `80` (a porta real do container).

**Frase de teste prático:** "Esse é sutil porque o Service *tem* endpoint — o pod tá saudável e registrado. O problema só aparece no teste de conectividade real, porque `targetPort` aponta pra porta errada dentro do container. Ensina a não confiar só em `get endpoints`, tem que testar a conexão de fato."
