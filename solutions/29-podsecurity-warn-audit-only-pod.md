# Solução — namespace só com "warn", não "enforce" (não bloqueia de verdade)

**Diagnóstico:**
```bash
kubectl apply -f broken.yaml
# Warning: would violate PodSecurity "restricted:latest": allowPrivilegeEscalation != false, ...
# pod/growth-worker created          <-- CRIADO, apesar do warning!

kubectl get namespace team-growth -o yaml   # confirma: só tem o label "warn", não "enforce"
kubectl get pods -n team-growth              # o pod está lá, rodando normalmente
```
O PodSecurity admission tem **três modos independentes** por namespace, e só um deles bloqueia de
verdade:
- `enforce` — rejeita a criação (é o modo usado nos cenários 21 e 28)
- `warn` — deixa criar, só imprime um aviso client-side no `kubectl apply` (não bloqueia nada)
- `audit` — deixa criar, só registra no audit log do apiserver (nem aparece no terminal de quem aplicou)

Esse namespace só tem `warn` configurado — o pod passa normalmente, com o aviso fácil de não notar (ou
de ignorar) em pipelines de CI que não capturam stderr/warnings do `kubectl`.

**Correção:** trocar (ou adicionar) o label pra `enforce`:
```yaml
metadata:
  labels:
    pod-security.kubernetes.io/enforce: restricted
    pod-security.kubernetes.io/enforce-version: latest
```
(os três modos podem coexistir com perfis diferentes — é comum usar `warn`/`audit` num perfil mais
rígido como "preview" antes de promover pra `enforce`, sem quebrar deploys existentes de uma vez.)

**Frase de teste prático:** "Isso é um bug de operação, não de manifesto — o warning **estava lá**, só
ninguém olhou. Uso isso pra reforçar por que pipelines de CI/CD deveriam capturar e falhar em warnings
do `kubectl apply`, não só no exit code — um `enforce` mal configurado como `warn` por engano passa
despercebido justamente porque tecnicamente não retorna erro nenhum."
