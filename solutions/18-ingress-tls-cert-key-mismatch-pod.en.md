# Solution — TLS Secret with a certificate and private key that don't match

**Prerequisite:** Ingress Controller installed — see `setup/00-setup-ingress-nginx.en.md`.

**Diagnosis:**
```bash
curl -v -H "Host: shop.local" https://localhost/ -k
# curl: (35) OpenSSL SSL_connect: SSL_ERROR_SYSCALL / error:...:SSL routines::tlsv1 alert internal error

kubectl -n ingress-nginx logs deploy/ingress-nginx-controller | grep -i shop-tls
# W... error creating certificate: tls: private key does not match public key
```
The TLS handshake fails differently from "invalid certificate" — the connection never even establishes,
because `ingress-nginx` tries to load the certificate+key pair from the Secret and fails internally
before it can even offer a certificate to the client. This differs from an expired certificate or wrong
CN (which complete the handshake and fail on client-side validation) — here the TLS server can't even
initialize for that host.

**Confirming the root cause:**
```bash
kubectl get secret shop-tls -o jsonpath='{.data.tls\.crt}' | base64 -d > /tmp/check.crt
kubectl get secret shop-tls -o jsonpath='{.data.tls\.key}' | base64 -d > /tmp/check.key
diff <(openssl x509 -noout -modulus -in /tmp/check.crt) <(openssl rsa -noout -modulus -in /tmp/check.key)
# different output = confirms the private key isn't the mathematical pair for this certificate
```

**Fix:** regenerate the Secret with a cert+key pair that actually correspond:
```bash
openssl req -x509 -newkey rsa:2048 -keyout tls.key -out tls.crt -days 365 -nodes \
  -subj "/CN=shop.local" -addext "subjectAltName=DNS:shop.local"
kubectl create secret tls shop-tls --cert=tls.crt --key=tls.key --dry-run=client -o yaml | kubectl apply -f -
```

**Practical test line:** "This tends to happen in practice when someone copy-pastes the cert and key from
different places during a manual rotation — for example, grabbed the new `.crt` but forgot to swap the
`.key` along with it. `openssl x509 -modulus` vs `openssl rsa -modulus` is the fastest test to confirm
whether a pair actually matches, without needing to deploy anything to the cluster to test it."
