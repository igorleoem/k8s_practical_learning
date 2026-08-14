# Solução — Drain bloqueado por PodDisruptionBudget impossível de satisfazer

**Diagnóstico:**
```bash
kubectl get pods -o wide -l app=critical-app   # ver em qual node estão
kubectl drain <node> --ignore-daemonsets
# evicting pod default/critical-app-xxxx
# error when evicting pod: Cannot evict pod as it would violate the pod's disruption budget.

kubectl get pdb critical-app-pdb    # ALLOWED DISRUPTIONS: 0
```
Com `replicas: 2` e `minAvailable: 2`, o PDB nunca permite que *nenhuma* réplica saia — mesmo temporariamente
durante um drain normal. O `drain` fica retentando e nunca progride.

**Correção:** ajustar o PDB pra algo realista (`minAvailable: 1`, ou `maxUnavailable: 1`), ou aumentar
`replicas` do Deployment antes de fazer manutenção no node.

**Frase de teste prático:** "Isso mostra por que PDB mal configurado é perigoso: ele não trava só drain
manual, trava qualquer disruption legítima — inclusive rolling upgrade automático de nodes gerenciado
(no EKS isso apareceria como node draining travado durante um upgrade de node group, por exemplo)."
