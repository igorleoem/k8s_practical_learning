# Solução — PV preso em "Released", claimRef antigo bloqueando o rebind

> **Nota:** este é um cenário operacional — o bug não vem de um `kubectl apply`, e sim de uma ação executada no node/cluster. Veja `operational-scenarios/05-pv-released-stuck-clt/causar-problema.md` pra reproduzir.

**Diagnóstico:**
```bash
kubectl get pv test-db-pv          # STATUS: Released (não Available!)
kubectl get pvc test-db-pvc        # STATUS: Pending
kubectl describe pv test-db-pv     # Claim: default/test-db-pvc (aponta pro PVC ANTIGO, já deletado)
```
Com `persistentVolumeReclaimPolicy: Retain`, quando o PVC é deletado o PV **não** é apagado nem liberado
automaticamente — ele vira `Released`, e mantém no campo `.spec.claimRef` a referência ao PVC antigo
(mesmo esse PVC já não existindo mais). Um PVC novo, mesmo com nome idêntico, não é reconhecido como "o
mesmo" — o Kubernetes usa o UID interno do PVC antigo pra popular `claimRef`, não o nome. Por isso o PV
fica preso em `Released`, indisponível pra qualquer PVC novo até alguém limpar essa referência.

**Correção:**
```bash
kubectl patch pv test-db-pv -p '{"spec":{"claimRef": null}}'
kubectl get pv test-db-pv   # volta a Available
kubectl get pvc test-db-pvc # Bound
```
(⚠️ em produção, antes de limpar o `claimRef`, confirme que os dados no volume ainda são válidos pro novo
uso — o `Retain` existe exatamente pra dar essa chance de intervenção manual antes de qualquer coisa ser
reaproveitada ou apagada.)

**Frase de teste prático:** "`Retain` é a política certa pra dado que não pode ser perdido por engano — mas
o preço é que o rebind não é automático, alguém precisa decidir ativamente 'sim, pode reusar esse
volume'. Isso contrasta com `Delete` (reclama o PV e apaga o storage físico junto) e `Recycle`
(descontinuado). No EKS com EBS eu uso `Retain` pra volumes de banco de produção justamente por essa
trava manual — prefiro um PVC preso em Pending por alguns minutos a perder dado."
