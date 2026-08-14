# Solução — PVC Pending por StorageClass inexistente

**Diagnóstico:**
```bash
kubectl get pvc              # STATUS Pending, indefinidamente
kubectl describe pvc data-pvc  # Warning ProvisioningFailed: storageclass "fast-ssd" not found
kubectl get storageclass     # confirma quais existem de fato (kind usa "standard" por padrão)
kubectl get pods             # pod também fica Pending, "waiting for pvc"
```

**Correção — opção A (mais rápida):** trocar `storageClassName` para `standard` (a StorageClass default do kind), ou remover o campo pra usar a default do cluster.

**Correção — opção B (criar a StorageClass que faltava):** em vez de se adaptar à `standard` existente, criar de fato a `fast-ssd` que o manifesto pedia:

```yaml
apiVersion: storage.k8s.io/v1
kind: StorageClass
metadata:
  name: fast-ssd
provisioner: rancher.io/local-path   # mesmo provisionador da "standard" no kind
volumeBindingMode: WaitForFirstConsumer
reclaimPolicy: Delete
```

```bash
kubectl apply -f fast-ssd-storageclass.yaml
kubectl get storageclass          # "fast-ssd" agora existe
kubectl apply -f broken.yaml       # reaplica o PVC original, sem editar nada nele
kubectl get pvc data-pvc           # Bound
```

**Diferença entre as duas correções:** a opção A resolve o pod rápido, mas muda a *intenção* do manifesto
original (quem pediu `fast-ssd` queria uma classe de serviço específica, não "qualquer uma"). A opção B
resolve criando o objeto que estava genuinamente faltando — mais correta quando o nome da StorageClass foi
uma decisão deliberada (ex: separar tiers de performance), não um typo.

**Ressalva importante pra citar em teste prático:** no kind, criar `fast-ssd` **não entrega SSD de verdade** —
é o mesmo `local-path-provisioner` por baixo, só com outro nome. A diferenciação real de storage classes
(gp2 vs gp3 vs io1, por exemplo) depende de um **CSI driver** que provisiona backends distintos de fato —
no EKS isso é o `ebs-csi-driver`.

**Frase de teste prático:** "Aqui o pod nem chega a ser um problema de scheduling de CPU/memória — ele fica
Pending porque está esperando um volume que nunca vai ficar Bound. Resolvi criando a StorageClass em vez
de só trocar pra padrão, porque no meu dia a dia em EKS a StorageClass é o objeto que declara qual CSI
driver e qual tipo de volume EBS usar — no kind ela existe mas é só metadado, já que o provisionador é
local-path. Isso reforça que StorageClass é uma abstração de *classe de serviço*, o provisionador/CSI é
quem decide o que ela significa de verdade."
