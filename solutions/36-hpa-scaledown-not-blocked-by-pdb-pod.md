# Solução — PodDisruptionBudget NÃO protege contra scale-down do HPA (mito comum)

**Como reproduzir:** force a CPU pra baixo (ou simplesmente espere o `averageUtilization` cair abaixo de
50% com carga baixa/nenhuma) e observe o HPA reduzir de 5 pra `minReplicas: 2` — abaixo do
`minAvailable: 4` do PDB — sem nenhum bloqueio.

```bash
kubectl get hpa payments-api-hpa -w
kubectl get pods -l app=payments-api -w
kubectl get pdb payments-api-pdb
```

**Por que isso acontece — o ponto conceitual central:**

`PodDisruptionBudget` só entra em ação pra **disrupções voluntárias feitas via Eviction API**
especificamente: `kubectl drain`, `descheduler`, ou qualquer chamada explícita ao endpoint
`/eviction` de um pod. Quando o HPA reduz o campo `replicas` de um Deployment, o caminho é
completamente diferente: o **ReplicaSet controller** simplesmente escolhe pods excedentes e os
**deleta diretamente** (uma operação `DELETE` normal no objeto Pod) — isso nunca passa pela Eviction
API, e portanto o admission controller do PDB nunca é consultado. Do ponto de vista do Kubernetes,
scale-down de Deployment/ReplicaSet não é uma "disrupção" no sentido que o PDB entende — é só a
reconciliação normal de "réplicas desejadas".

**Isso não tem uma "correção" no manifesto** — é uma limitação de design que você precisa saber que
existe. Mitigações reais:
- Ajustar o `minReplicas` do HPA pra nunca ir abaixo do que você realmente precisa disponível (o
  verdadeiro "piso" de proteção aqui é `minReplicas`, não o PDB)
- Usar `behavior.scaleDown.stabilizationWindowSeconds` no HPA pra desacelerar quedas bruscas de réplica
- PDB continua sendo essencial pra proteger contra `drain`/manutenção de node — só não serve pra esse
  caso específico

**Frase de teste prático:** "Esse é um mito genuinamente comum, então vale eu mesmo trazer isso proativamente
numa teste prático: PDB protege contra disrupção *involuntária de infraestrutura* (drain de node, upgrade),
não contra decisões *intencionais* de scaling da própria aplicação. `minReplicas` do HPA é o controle
real de piso nesse caso — PDB e HPA operam em camadas diferentes que não se cruzam da forma que a
maioria assume."
