# Solução — Pod sem toleration pro taint do node

> **Nota:** este é um cenário operacional — o bug não vem de um `kubectl apply`, e sim de uma ação executada no node/cluster. Veja `operational-scenarios/06-taint-noschedule-missing-toleration-clt/causar-problema.md` pra reproduzir.

**Diagnóstico:**
```bash
kubectl get pods -o wide                    # alguns Pending
kubectl describe pod <pod-pending>
# Warning FailedScheduling: 0/1 nodes are available: 1 node(s) had untolerated taint
# {dedicated: gpu}: {NoSchedule}. (contando só o node com taint; o outro pode já estar cheio)

kubectl describe node debug-practice-worker | grep -A2 Taints
```
Taint e Toleration funcionam ao contrário de `nodeSelector`/afinidade: em vez do **pod** dizer onde ele
quer rodar, é o **node** que diz quem ele recusa por padrão. Sem uma toleration correspondente, nenhum
pod agenda ali — mesmo que o pod não tenha nenhuma preferência declarada.

**Correção:** duas abordagens legítimas, dependendo da intenção:
- Se o pod **não deveria** rodar nesse node: nenhuma ação necessária no manifesto — o taint está
  funcionando como esperado, só falta capacidade nos outros nodes (adicionar mais workers, se for o
  caso).
- Se o pod **deveria** conseguir rodar ali quando necessário (ex: workload que usa GPU):
```yaml
spec:
  tolerations:
    - key: "dedicated"
      operator: "Equal"
      value: "gpu"
      effect: "NoSchedule"
```
Tolerar o taint **não obriga** o pod a rodar ali — só remove o bloqueio. Pra realmente direcionar o
workload de GPU pra esse node específico, a toleration normalmente vem acompanhada de `nodeSelector`
ou `nodeAffinity` combinando os dois mecanismos.

**Frase de teste prático:** "Taint/toleration e nodeAffinity resolvem problemas opostos e complementares:
taint é o node dizendo 'por padrão eu recuso todo mundo', toleration é o pod dizendo 'eu aceito esse
tipo de recusa'. nodeAffinity é o pod dizendo 'eu *quero* esse node'. Pra reservar um node de verdade
(só GPU roda lá, e GPU só roda lá), preciso dos dois: taint+toleration pra bloquear os outros, e
affinity/nodeSelector pra direcionar o certo."
