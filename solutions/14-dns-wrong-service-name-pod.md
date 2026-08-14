# Solução — Nome de Service errado (typo) causando falha de DNS

**Diagnóstico:**
```bash
kubectl get pods                          # ambos Running, nada óbvio
kubectl exec -it deploy/orders -- env | grep PAYMENT   # revela a URL configurada
kubectl run tmp --rm -it --image=busybox -- nslookup paymnet-svc   # NXDOMAIN
kubectl run tmp --rm -it --image=busybox -- nslookup payment-svc   # resolve normalmente
```
O erro da aplicação ("não encontrado") na verdade é o próprio resolver DNS do cluster (CoreDNS) devolvendo
`NXDOMAIN` porque o nome do Service não existe — não é timeout de rede, é erro de resolução de nome.

**Correção:** corrigir a env var para `http://payment-svc`.

**Frase de teste prático:** "Esse tipo de bug engana porque a mensagem de erro da aplicação é genérica.
`nslookup`/`dig` de dentro de um pod temporário isola rapidamente se o problema é DNS (nome não existe)
ou conectividade (nome resolve mas a conexão falha) — são dois troubleshooting completamente diferentes."
