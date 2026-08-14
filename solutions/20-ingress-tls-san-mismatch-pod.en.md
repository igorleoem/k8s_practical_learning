# Solution — Valid certificate, but issued for the wrong hostname (SAN mismatch)

**Prerequisite:** Ingress Controller installed — see `setup/00-setup-ingress-nginx.en.md`.

**Diagnosis:**
```bash
curl -v -H "Host: shop.local" https://localhost/ -k
# * SSL certificate problem: unable to get local issuer certificate  -- (with -k, we ignore this)
# without -k:
curl -v -H "Host: shop.local" https://localhost/
# * SSL: no alternative certificate subject name matches target host name 'shop.local'

openssl s_client -connect localhost:443 -servername shop.local </dev/null 2>/dev/null | openssl x509 -noout -subject -ext subjectAltName
# subject=CN = wrong-shop.local
# X509v3 Subject Alternative Name: DNS:wrong-shop.local
```
Unlike scenarios 18 and 19, here the TLS handshake **completes normally** — the certificate is
cryptographically valid and matches the private key. The problem is semantic: the certificate was issued
for `wrong-shop.local`, not `shop.local`. Hostname verification (which compares the request's `Host`
against the certificate's `CN`/`SAN`) is what rejects the connection — usually on the **client** side
(browser/curl), not the server.

**Fix:** reissue the certificate with the correct SAN:
```bash
openssl req -x509 -newkey rsa:2048 -keyout tls.key -out tls.crt -days 365 -nodes \
  -subj "/CN=shop.local" -addext "subjectAltName=DNS:shop.local"
kubectl create secret tls checkout-tls --cert=tls.crt --key=tls.key --dry-run=client -o yaml | kubectl apply -f -
```

**Practical test line:** "This is the only one of the three TLS scenarios where the cryptographic handshake
itself is 100% correct — the failure is about identity, not cryptography. In production this usually
shows up after renaming a domain or consolidating multiple services behind a single Ingress without
updating the certificate's SAN to cover the new hostname. `openssl s_client -servername` is the most
direct way to inspect exactly which certificate a given hostname is receiving, without depending on a
browser."
