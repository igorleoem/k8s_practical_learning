# Solução — Pod rejeitado pelo admission controller PodSecurity

**Diagnóstico:**
```bash
kubectl apply -f broken.yaml
# Error from server (Forbidden): error when creating "broken.yaml": pods "billing-worker" is forbidden:
# violates PodSecurity "restricted:latest": allowPrivilegeEscalation != false, ...
```
O erro vem **na hora do apply**, antes do objeto sequer existir no etcd — diferente de tudo que vimos até
agora, que sempre envolvia um objeto já criado e então falhando depois.

**Correção:** adicionar um `securityContext` compatível com o perfil restricted:
```yaml
spec:
  securityContext:
    runAsNonRoot: true
    seccompProfile:
      type: RuntimeDefault
  containers:
    - name: billing-worker
      image: nginx:1.25
      securityContext:
        allowPrivilegeEscalation: false
        capabilities:
          drop: ["ALL"]
```
(nginx:1.25 puro roda como root por padrão, então pra rodar com `runAsNonRoot: true` de verdade
normalmente também é preciso trocar pra uma imagem non-root ou definir `runAsUser` explicitamente.)

**Frase de teste prático:** "O PodSecurity admission é built-in desde que o PodSecurityPolicy foi
descontinuado. Diferente de RBAC (que barra a *ação*), ele barra a *criação do objeto* baseado no
conteúdo do manifesto — o erro aparece imediatamente no `kubectl apply`, nunca chega a virar um pod."

## Indo além: como forçar isso de verdade em produção

O label `pod-security.kubernetes.io/enforce: restricted` no Namespace é só uma configuração — qualquer
pessoa com permissão de editar o Namespace pode removê-lo (`kubectl label ns team-billing
pod-security.kubernetes.io/enforce-`) e a proteção desaparece na hora. **Helm/IaC resolve o problema de
criação consistente, mas não impede alguém de desfazer manualmente depois.** Pra enforcement de verdade,
combine camadas:

1. **Default de cluster no admission controller** (a mais robusta): configurar um `AdmissionConfiguration`
   no `kube-apiserver` com um `enforce: restricted` default pra todos os namespaces, não dependendo do
   label individual. No EKS isso normalmente é abstraído pela AWS — é um dos poucos casos onde
   self-managed te dá controle que o EKS não expõe diretamente.
2. **Policy engine (Kyverno ou OPA Gatekeeper)** — a abordagem mais comum na prática: uma `ClusterPolicy`
   que rejeita qualquer tentativa de remover ou rebaixar o label do Namespace, independente de RBAC.
3. **RBAC restringindo quem edita `Namespace`** — mais grosseiro (não mira em labels específicos), mas
   ainda vale como camada, tirando `update`/`patch` de times de aplicação.
4. **GitOps com self-healing** (ArgoCD/Flux com `selfHeal: true`) — qualquer edição manual que desvie do
   estado declarado em Git é revertida automaticamente no próximo ciclo de reconciliação.

**Frase de teste prático:** "Segurança de verdade não pode depender só de convenção — precisa de um controle
que rejeite ativamente o desvio. É a mesma lógica que aplico com Terraform + Crossplane: o manifesto
declara a intenção, mas é o controller/admission/policy engine que garante que a realidade não diverge
dela."
