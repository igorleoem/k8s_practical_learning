# ⚠️ Advanced scenario — may leave the control plane unreachable

Recommended to run this one last, and make sure you know how to recreate the cluster (`./reset.sh`) in
case you can't recover it. Always back up the file before touching it.

```bash
docker exec -it debug-practice-control-plane bash
cp /etc/kubernetes/pki/apiserver.crt /etc/kubernetes/pki/apiserver.crt.bak
echo "invalid certificate" > /etc/kubernetes/pki/apiserver.crt

# force the kubelet to recreate the apiserver static pod
crictl ps --name kube-apiserver
crictl rm -f <kube-apiserver-container-id>
exit
```

The apiserver's static pod gets automatically recreated by the kubelet (it watches
`/etc/kubernetes/manifests/`), but it will fail to start because the certificate is corrupted.
