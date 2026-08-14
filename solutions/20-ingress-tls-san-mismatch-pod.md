# Solução — Certificado válido, mas emitido pro hostname errado (SAN mismatch)

**Pré-requisito:** Ingress Controller instalado — veja `setup/00-setup-ingress-nginx.md`.

**Diagnóstico:**
```bash
curl -v -H "Host: shop.local" https://localhost/ -k
# * SSL certificate problem: unable to get local issuer certificate  -- (com -k, ignoramos isso)
# sem -k:
curl -v -H "Host: shop.local" https://localhost/
# * SSL: no alternative certificate subject name matches target host name 'shop.local'

openssl s_client -connect localhost:443 -servername shop.local </dev/null 2>/dev/null | openssl x509 -noout -subject -ext subjectAltName
# subject=CN = wrong-shop.local
# X509v3 Subject Alternative Name: DNS:wrong-shop.local
```
Diferente dos cenários 18 e 19, aqui o handshake TLS **completa normalmente** — o certificado é
criptograficamente válido e corresponde à chave privada. O problema é semântico: o certificado foi
emitido pra `wrong-shop.local`, não pra `shop.local`. A verificação de hostname (que compara o `Host`
da requisição contra o `CN`/`SAN` do certificado) é quem rejeita a conexão — geralmente do lado do
**cliente** (navegador/curl), não do servidor.

**Correção:** reemitir o certificado com o SAN correto:
```bash
openssl req -x509 -newkey rsa:2048 -keyout tls.key -out tls.crt -days 365 -nodes \
  -subj "/CN=shop.local" -addext "subjectAltName=DNS:shop.local"
kubectl create secret tls checkout-tls --cert=tls.crt --key=tls.key --dry-run=client -o yaml | kubectl apply -f -
```

**Frase de teste prático:** "Esse é o único dos três cenários de TLS onde o handshake criptográfico
propriamente dito está 100% correto — a falha é de identidade, não de criptografia. Em produção isso
geralmente aparece depois de renomear um domínio ou consolidar múltiplos serviços atrás de um único
Ingress sem atualizar o SAN do certificado pra cobrir o novo hostname. `openssl s_client -servername`
é a forma mais direta de inspecionar exatamente qual certificado um determinado hostname está recebendo,
sem depender do navegador."
