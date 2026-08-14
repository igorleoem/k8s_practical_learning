# Solução — podAntiAffinity exige 1 pod por node, mas faltam nodes

**Diagnóstico:**
```bash
kubectl get nodes                          # confirme quantos workers realmente aceitam workload
# no lab: debug-practice-control-plane (tainted, não agenda) + 2 workers = só 2 nodes elegíveis

kubectl get pods -o wide -l app=ha-api     # 2 Running, 1 Pending
kubectl describe pod <pod-pending>
# Warning FailedScheduling: 0/3 nodes are available: 2 node(s) didn't match pod anti-affinity rules,
# 1 node(s) had untolerated taint {node-role.kubernetes.io/control-plane: }
```
`requiredDuringSchedulingIgnoredDuringExecution` com `topologyKey: kubernetes.io/hostname` significa
"nenhum node pode ter mais de um pod com esse label" — é uma regra rígida, não uma preferência. Com
`replicas: 3` mas só 2 nodes elegíveis pra receber workload (o control-plane tem taint por padrão), a
matemática simplesmente não fecha: a 3ª réplica nunca vai encontrar um node livre, pra sempre, até que
mais um node passe a existir.

**Correção:** três caminhos válidos, dependendo da causa real:
- **Adicionar mais um worker** ao cluster (resolve de verdade, sem abrir mão da garantia de HA)
- **Reduzir `replicas` pra 2** (adequar a exigência à capacidade real disponível)
- **Trocar pra `preferredDuringSchedulingIgnoredDuringExecution`** (vira uma preferência, não uma regra
  rígida — o Kubernetes tenta espalhar, mas permite dobrar num mesmo node se não houver alternativa):
```yaml
podAntiAffinity:
  preferredDuringSchedulingIgnoredDuringExecution:
    - weight: 100
      podAffinityTerm:
        labelSelector:
          matchLabels:
            app: ha-api
        topologyKey: "kubernetes.io/hostname"
```

**Frase de teste prático:** "`required` vs `preferred` em anti-affinity é uma decisão real de trade-off,
não só sintaxe: `required` garante a distribuição mas pode deixar réplicas presas em Pending se a
capacidade não acompanhar; `preferred` nunca trava o deploy, mas pode silenciosamente abrir mão da
distribuição em momentos de pressão de capacidade. No EKS eu normalmente uso `preferred` combinado com
Pod Disruption Budget, porque prefiro degradar a garantia de HA a travar um rollout inteiro."
