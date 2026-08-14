# Solução — Ingress sem ingressClassName

**Nota importante sobre o ambiente:** com o manifesto oficial do `ingress-nginx` pro kind, o controller
sobe com `--publish-status-address=localhost`, então o `ADDRESS` **sempre** mostra `localhost` — pra
Ingress processado corretamente ou não. Não use o `ADDRESS` como sinal aqui (veja
`setup/00-setup-ingress-nginx.md` pro ajuste necessário e o teste de conectividade real).

**Diagnóstico:**
```bash
kubectl get ingress storefront-ingress
kubectl describe ingress storefront-ingress     # sem Events relevantes, Ingress não aparece nos logs do controller
kubectl get ingressclass                        # confirma qual IngressClass existe (ex: "nginx")

# teste de conectividade real, simulando a reclamação do usuário
curl -H "Host: storefront.local" http://localhost/
# 404 vindo do default backend do ingress-nginx = Ingress nunca foi assumido pelo controller
```
Sem `ingressClassName` (e sem um IngressClass marcado como default, e com
`--watch-ingress-without-class=true` desativado — veja a nota do setup), nenhum controller assume esse
Ingress — ele fica "órfão", sem erro explícito na maioria das versões.

**Correção:**
```yaml
spec:
  ingressClassName: nginx
  rules: ...
```

**Frase de teste prático:** "Desde que o `IngressClass` virou o padrão (substituindo a antiga annotation
`kubernetes.io/ingress.class`), um Ingress sem classe definida simplesmente não é meu problema de nenhum
controller — não dá erro, só fica inerte. É o tipo de bug 'silencioso' que só se pega comparando com
`get ingressclass`."
