# Solução — Deployment aceito, mas ReplicaSet barrado por ResourceQuota

**Diagnóstico:**
```bash
kubectl apply -f broken.yaml         # sucesso, sem nenhum erro
kubectl get deployment -n checkout   # DESIRED 5, mas AVAILABLE só 3
kubectl get pods -n checkout         # só 3 pods existem

kubectl describe replicaset -n checkout   # aqui está o erro:
# Warning FailedCreate: pods "checkout-worker-xxxx" is forbidden: exceeded quota: checkout-quota,
# requested: pods=1, used: pods=3, limited: pods=3

kubectl get resourcequota -n checkout -o yaml
```
Esse é o primeiro cenário onde o `kubectl apply` **não** mostra o erro na hora — porque quem tenta criar
os pods excedentes não é o `kubectl apply` (que só cria o Deployment), é o **controller do ReplicaSet**,
de forma assíncrona. O erro fica registrado nos Events do ReplicaSet, não do Deployment nem do apply.

**Correção:** reduzir `replicas` pra `3` (respeitando a quota), ou aumentar `hard.pods` na
`ResourceQuota` se o workload realmente precisa de 5.

**Frase de teste prático:** "Esse é o contraste direto com os cenários 21 e 22 (PodSecurity, LimitRange) —
lá a rejeição acontece *síncrona*, na hora do `apply`. Aqui é *assíncrona*: o objeto principal (Deployment)
é aceito, e é o controller subordinado (ReplicaSet) que esbarra na ResourceQuota depois, tentando criar
pods individualmente. Isso muda completamente onde eu vou procurar o erro."
