# Solução — Node NotReady por certificado de cliente do kubelet ausente/corrompido

> **Nota:** este é um cenário operacional — o bug não vem de um `kubectl apply`, e sim de uma ação executada no node/cluster. Veja `operational-scenarios/03-kubelet-client-cert-broken-clt/causar-problema.md` pra reproduzir.

**Diagnóstico:**
```bash
kubectl get nodes                              # worker2 NotReady
docker exec -it debug-practice-worker2 systemctl status kubelet   # active (running)! diferente do cenário 02-clt
docker exec -it debug-practice-worker2 journalctl -u kubelet -n 50 --no-pager
# procure por: "Unable to authenticate the request" / "x509: certificate signed by unknown authority"
# ou "no such file or directory" apontando pro kubelet-client-current.pem
```
Esse é o contraste chave com o cenário 02-clt: lá o processo estava parado; aqui ele está `active (running)`
mas incapaz de se comunicar — a causa está na camada de autenticação TLS, não no processo em si.

**Correção:**
```bash
docker exec -it debug-practice-worker2 bash
mv /var/lib/kubelet/pki/kubelet-client-current.pem.bak /var/lib/kubelet/pki/kubelet-client-current.pem
systemctl restart kubelet
exit
kubectl get nodes -w
```
(em produção real sem backup do certificado, a recuperação normalmente é via `kubeadm join` novamente
nesse node, que reemite as credenciais do zero.)

**Frase de teste prático:** "Aprendi a diferenciar os dois tipos de NotReady pelo `systemctl status`: processo
parado (cenário simples) vs processo rodando mas com falha de autenticação TLS (esse aqui). Isso evita
perder tempo reiniciando serviço quando o problema real é credencial expirada/corrompida — situação real
em clusters self-managed antigos, onde certificados de 1 ano expiram sem rotação automática configurada."
