# Solução — Pod rejeitado por violar LimitRange do namespace

**Diagnóstico:**
```bash
kubectl apply -f broken.yaml
# Error from server (Forbidden): error when creating "broken.yaml": pods "heavy-job" is forbidden:
# maximum memory usage per Container is 512Mi, but request is 1Gi

kubectl get limitrange -n staging -o yaml   # confirma os limites configurados no namespace
```

**Correção:** ajustar `resources.requests.memory` do pod para respeitar o teto do `LimitRange`
(ex: `256Mi`), ou pedir aumento do `LimitRange` se o workload realmente precisa de mais.

## Pegadinha: setar o request igual ao `max` não é suficiente

Se você tentar corrigir só igualando `requests.memory` ao `max` (`512Mi`) sem declarar `limits`
explicitamente, ainda vai tomar `Forbidden` — só que por um motivo diferente do erro original. O
`LimitRange` tem um segundo mecanismo agindo: ele injeta automaticamente um `limits.memory` **default**
(`256Mi`, do campo `default:` do `LimitRange`) em qualquer container que não declare `limits`. Isso ativa
a regra implícita de que `requests` nunca pode ser maior que `limits`:

```
requests.memory (512Mi, o que você definiu)
        >
limits.memory (256Mi, injetado automaticamente pelo default do LimitRange)
```

Duas formas corretas de resolver:

**Opção A — baixar o request pra abaixo do `default` limit** (sem declarar `limits`, o LimitRange
preenche `256Mi` sozinho):
```yaml
resources:
  requests:
    memory: "200Mi"
```

**Opção B — declarar `limits` explicitamente**, igual ou maior que o `request`, sem passar do `max`:
```yaml
resources:
  requests:
    memory: "512Mi"
  limits:
    memory: "512Mi"
```

**Frase de teste prático:** "`LimitRange` não valida só teto (`max`) e piso (`min`) — ele também injeta
`default`/`defaultRequest` silenciosamente em qualquer campo que o manifesto não preencha, e essa
injeção pode gerar uma violação de 'request > limit' que não tem nada a ver com os valores que você
realmente escreveu. Sempre confiro `kubectl get limitrange -o yaml` inteiro, não só o `max`, antes de
concluir o diagnóstico."
