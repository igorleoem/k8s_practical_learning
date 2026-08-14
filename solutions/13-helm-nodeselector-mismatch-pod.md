# Solução — Helm: nodeSelector sem node correspondente

**Diagnóstico:**
```bash
helm install demo scenarios/13-helm-nodeselector-mismatch-pod/chart
kubectl get pods                # Pending
kubectl describe pod <pod>      # Warning FailedScheduling: 0/3 nodes are available:
                                 # 3 node(s) didn't match node selector
kubectl get nodes --show-labels # confirma que nenhum node tem disktype=ssd
```

**Correção:** remover o `nodeSelector` do values, ou rotular um node de fato:
```bash
kubectl label node debug-practice-worker disktype=ssd
```

**Frase de teste prático:** "Comparo esse com o cenário 08 (Pending por falta de capacidade) — a mensagem de FailedScheduling é parecida na estrutura ('0/N nodes are available'), mas a causa é regra de afinidade, não recurso insuficiente. Saber ler a frase completa do Warning é o que diferencia os dois rapidamente."
