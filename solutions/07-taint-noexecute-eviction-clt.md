# Solução — NoExecute evict ativamente pods já rodando (diferente de NoSchedule)

> **Nota:** este é um cenário operacional — o bug não vem de um `kubectl apply`, e sim de uma ação executada no node/cluster. Veja `operational-scenarios/07-taint-noexecute-eviction-clt/causar-problema.md` pra reproduzir.

**Diagnóstico:**
```bash
kubectl get pods -o wide -l app=legacy-app    # pods que estavam nesse node sumiram ou foram recriados noutro
kubectl get events --sort-by=.lastTimestamp | grep -i evict
# Normal TaintManagerEviction: Marking for deletion Pod default/legacy-app-xxxx
kubectl describe node debug-practice-worker | grep -A2 Taints
```
A diferença crucial entre os `effect` de taint:
- **`NoSchedule`** — só impede **novos** agendamentos; pods já rodando ali continuam rodando normalmente
  (é o que o cenário 06-clt mostrou).
- **`NoExecute`** — além de impedir novos agendamentos, **remove ativamente** (evict) qualquer pod já
  rodando ali que não tenha toleration pra esse taint específico. É o mecanismo por trás de
  descomissionamento automático de node.

**Correção:** depende da intenção real:
- Se o objetivo era mesmo drenar esse node pra manutenção: nenhuma correção necessária, o
  comportamento é o esperado — o Deployment vai recriar as réplicas perdidas em outro node
  automaticamente (por isso é "seguro" pra workloads stateless com múltiplas réplicas).
- Se o pod deveria resistir por um tempo antes de ser evictado (ex: dar tempo de terminar requisições em
  andamento antes de sair):
```yaml
spec:
  tolerations:
    - key: "maintenance"
      operator: "Equal"
      value: "true"
      effect: "NoExecute"
      tolerationSeconds: 120   # tolera por 2 minutos, depois evict de qualquer forma
```

**Frase de teste prático:** "`tolerationSeconds` é o detalhe que costuma faltar em quem só decorou
'toleration ignora o taint' — com `NoExecute`, mesmo tolerando, dá pra definir uma janela de graça
limitada em vez de tolerar pra sempre. É exatamente o mecanismo que o Kubernetes usa internamente pra
lidar com node NotReady/NotResponding: existe uma toleration built-in com `tolerationSeconds: 300` que
todo pod recebe implicitamente, dando 5 minutos de graça antes de evictar por instabilidade transitória
do node."
