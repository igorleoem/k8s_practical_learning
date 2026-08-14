# ⚠️ Cenário avançado — pode deixar o control-plane inacessível

Recomendo rodar esse por último, e ter certeza de que sabe recriar o cluster (`./reset.sh`) caso não
consiga recuperar. Sempre faça backup do arquivo antes de mexer.

```bash
docker exec -it debug-practice-control-plane bash
cp /etc/kubernetes/pki/apiserver.crt /etc/kubernetes/pki/apiserver.crt.bak
echo "certificado inválido" > /etc/kubernetes/pki/apiserver.crt

# força o kubelet a recriar o static pod do apiserver
crictl ps --name kube-apiserver
crictl rm -f <container-id-do-kube-apiserver>
exit
```

O static pod do apiserver vai ser recriado automaticamente pelo kubelet (ele monitora
`/etc/kubernetes/manifests/`), mas vai falhar ao subir porque o certificado está corrompido.
