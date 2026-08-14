# Solução — Secret TLS com tipo/chaves de dados errados

**Pré-requisito:** Ingress Controller instalado — veja `setup/00-setup-ingress-nginx.md`.

**Diagnóstico:**
```bash
curl -v -H "Host: shop.local" https://localhost/ -k
# handshake completa, mas o certificado apresentado NÃO é o "catalog-tls" que você configurou —
# é o certificado default/fallback autogerado do próprio ingress-nginx

kubectl get secret catalog-tls -o yaml
# type: Opaque   (deveria ser kubernetes.io/tls)
# data: cert.pem, key.pem   (deveria ser tls.crt, tls.key)

kubectl -n ingress-nginx logs deploy/ingress-nginx-controller | grep -i catalog-tls
# W... secret catalog-tls does not contain expected key tls.crt or key.key does not contain valid data
```
O `ingress-nginx` (e o Kubernetes de forma geral, pra Secrets TLS) espera um contrato específico: `type:
kubernetes.io/tls` e as chaves de dados exatamente `tls.crt`/`tls.key`. Um Secret `Opaque` com dados
funcionalmente idênticos (mesmo certificado, mesma chave) mas nomeado diferente não é reconhecido — o
controller simplesmente ignora esse Secret como fonte de TLS e usa o certificado padrão dele, que não
bate com o domínio configurado.

**Correção:**
```yaml
apiVersion: v1
kind: Secret
metadata:
  name: catalog-tls
type: kubernetes.io/tls
data:
  tls.crt: <mesmo base64 de antes>
  tls.key: <mesmo base64 de antes>
```
(ou recriar com `kubectl create secret tls`, que já usa o tipo e as chaves certas automaticamente)

**Frase de teste prático:** "Isso é uma pegadinha de 'dado certo, contrato errado' — o certificado em si é
válido, só não está no formato que o consumidor (ingress-nginx) sabe reconhecer. É parecido com o
cenário 09 (chave errada num ConfigMap), só que aplicado a Secret TLS: o Kubernetes não valida
semanticamente que um Secret Opaque 'deveria' ser TLS, ele só segue o contrato literal do campo `type`."
