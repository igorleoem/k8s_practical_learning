# Solução — múltiplos nodeSelectorTerms são combinados com OR, não AND

**Preparação (rotule os nodes de forma que só bata um critério por vez):**
```bash
kubectl label node debug-practice-worker disktype=ssd
kubectl label node debug-practice-worker2 environment=prod
# nenhum dos dois nodes tem AMBOS os labels ao mesmo tempo
```

**Diagnóstico:**
```bash
kubectl get pod -o wide -l app=premium-cache   # o pod subiu mesmo assim, num dos dois nodes
kubectl get nodes --show-labels
```
O manifesto original *parece* pedir "SSD E prod", mas a estrutura de `nodeSelectorTerms` é uma **lista**
— e quando existe mais de um item na lista, o Kubernetes exige que o node bata com **pelo menos um**
`nodeSelectorTerm` inteiro (lógica OR entre termos). Dentro de um único termo, sim, os
`matchExpressions` são combinados com AND — mas isso não se estende entre termos diferentes.

Como o manifesto colocou `disktype=ssd` num termo e `environment=prod` em outro termo separado, o
resultado real é "SSD **OU** prod" — exatamente o oposto do que a pessoa queria.

**Correção:** juntar as duas condições no **mesmo** `nodeSelectorTerm` (mesma lista de
`matchExpressions`), pra ativar o AND de verdade:
```yaml
nodeSelectorTerms:
  - matchExpressions:
      - key: disktype
        operator: In
        values: ["ssd"]
      - key: environment
        operator: In
        values: ["prod"]
```
Com essa estrutura, nenhum node do cluster bate (já que nenhum tem os dois labels ao mesmo tempo) — o
pod fica `Pending`, que é o comportamento correto até existir um node com ambos os labels.

**Frase de teste prático:** "Essa é uma das pegadinhas mais citadas sobre `nodeAffinity`: a estrutura de
dois níveis (`nodeSelectorTerms` é OR, `matchExpressions` dentro de um termo é AND) é fácil de assumir
como AND em todo lugar, principalmente vindo de quem só usou `nodeSelector` simples antes. O efeito
prático de errar isso não é um erro óbvio — o pod sobe onde não devia, silenciosamente, o que é pior que
um Pending explícito."
