# Solução — PVC pedindo ReadWriteMany, mas o único PV disponível só tem ReadWriteOnce

**Diagnóstico:**
```bash
kubectl get pvc shared-assets-pvc          # STATUS Pending
kubectl describe pvc shared-assets-pvc
# Warning FailedBinding: no persistent volumes available for this claim and no storage class is set
# (ou, dependendo da versão: volume "shared-assets-pv" access modes don't match)

kubectl get pv shared-assets-pv -o jsonpath='{.spec.accessModes}'    # ["ReadWriteOnce"]
kubectl get pvc shared-assets-pvc -o jsonpath='{.spec.accessModes}'  # ["ReadWriteMany"]
```
O `PersistentVolume` existe e tem o `storageClassName` certo, mas o binding entre PVC e PV exige que os
`accessModes` do PV sejam um **superconjunto** do que o PVC pede. `ReadWriteOnce` não cobre
`ReadWriteMany` — não é "quase igual", é uma capacidade diferente que o PV simplesmente não declara ter.

**Correção:** depende do que o volume real suporta:
- Se o backend de storage suporta múltiplos writers simultâneos (ex: NFS, EFS), corrigir o PV pra
  declarar `accessModes: [ReadWriteOnce, ReadWriteMany]` de fato
- Se não suporta (como `hostPath`, que é local ao node — nunca deveria ser `ReadWriteMany` de verdade),
  o design está errado: múltiplos pods em nodes diferentes não conseguem compartilhar um `hostPath` de
  qualquer forma, então a solução é trocar de backend (ex: EFS no EKS) ou repensar a arquitetura pra não
  depender de storage compartilhado

**Frase de teste prático:** "hostPath com ReadWriteMany é um erro de design, não só de manifesto — mesmo
que eu forçasse o accessMode a bater, múltiplos pods em nodes diferentes não conseguem ler o mesmo
`hostPath`, porque ele é literalmente um diretório local daquele node específico. No EKS isso seria
resolvido com um StorageClass baseado em EFS, que é de fato compartilhável entre AZs/nodes."
