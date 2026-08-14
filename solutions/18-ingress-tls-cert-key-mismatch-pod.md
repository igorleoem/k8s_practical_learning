# Solução — Secret TLS com certificado e chave privada que não correspondem

**Pré-requisito:** Ingress Controller instalado — veja `setup/00-setup-ingress-nginx.md`.

**Diagnóstico:**
```bash
curl -v -H "Host: shop.local" https://localhost/ -k
# curl: (35) OpenSSL SSL_connect: SSL_ERROR_SYSCALL / error:...:SSL routines::tlsv1 alert internal error

kubectl -n ingress-nginx logs deploy/ingress-nginx-controller | grep -i shop-tls
# W... error creating certificate: tls: private key does not match public key
```
O handshake TLS falha de um jeito diferente de "certificado inválido" — a conexão nem se estabelece,
porque o `ingress-nginx` tenta carregar o par certificado+chave do Secret e falha internamente antes de
sequer oferecer um certificado ao cliente. Isso é diferente de um certificado expirado ou de CN errado
(que completam o handshake e falham na validação do lado do cliente) — aqui o servidor TLS não consegue
nem inicializar aquele host.

**Confirmando a causa raiz:**
```bash
kubectl get secret shop-tls -o jsonpath='{.data.tls\.crt}' | base64 -d > /tmp/check.crt
kubectl get secret shop-tls -o jsonpath='{.data.tls\.key}' | base64 -d > /tmp/check.key
diff <(openssl x509 -noout -modulus -in /tmp/check.crt) <(openssl rsa -noout -modulus -in /tmp/check.key)
# saída diferente = confirma que a chave privada não é o par matemático desse certificado
```

**Correção:** regenerar o Secret com um par cert+key que realmente correspondem:
```bash
openssl req -x509 -newkey rsa:2048 -keyout tls.key -out tls.crt -days 365 -nodes \
  -subj "/CN=shop.local" -addext "subjectAltName=DNS:shop.local"
kubectl create secret tls shop-tls --cert=tls.crt --key=tls.key --dry-run=client -o yaml | kubectl apply -f -
```

**Frase de teste prático:** "Isso costuma acontecer na prática quando alguém copia/cola cert e key de
lugares diferentes durante uma rotação manual — por exemplo, pegou o `.crt` novo mas esqueceu de trocar
o `.key` junto. `openssl x509 -modulus` vs `openssl rsa -modulus` é o teste mais rápido pra confirmar se
um par realmente corresponde, sem precisar montar nada no cluster pra testar."
