# Solução — Pod rejeitado por ValidatingAdmissionPolicy (CEL)

**Diagnóstico:**
```bash
kubectl version   # confirme >= 1.30 (ValidatingAdmissionPolicy estável)
kubectl apply -f broken.yaml
# Error from server: error when creating "broken.yaml": pods "analytics-job" is forbidden:
# ValidatingAdmissionPolicy 'require-cost-center-label' with binding
# 'require-cost-center-label-binding' denied request: todo pod precisa do label 'cost-center' definido

kubectl get validatingadmissionpolicy
kubectl get validatingadmissionpolicybinding
```
Diferente do PodSecurity (built-in, com regras fixas) e do Kyverno/OPA (motores externos instalados à
parte), `ValidatingAdmissionPolicy` é built-in do próprio Kubernetes (desde 1.30 estável) e usa **CEL**
(Common Expression Language) pra você escrever a regra de validação diretamente num objeto do cluster —
sem precisar instalar nenhum controller adicional.

**Correção:** adicionar o label exigido ao pod:
```yaml
metadata:
  labels:
    app: analytics-job
    cost-center: "platform-eng"
```

**Frase de teste prático:** "Isso é relativamente novo no ecossistema — antes, pra regra de validação
customizada, praticamente só existia Kyverno/OPA Gatekeeper como opção viável. `ValidatingAdmissionPolicy`
resolve casos mais simples sem trazer outro componente pro cluster, com a lógica escrita em CEL direto no
manifesto. Pra regras mais complexas (mutação, políticas com muita lógica condicional), ainda faz sentido
um policy engine externo — mas pra 'esse label é obrigatório' isso já resolve nativamente."
