# How to trigger it

⚠️ Do this on `k8s-worker2` (not the same node as scenario 02-clt), so you don't mix the two causes.

```bash
docker exec -it debug-practice-worker2 bash
mv /var/lib/kubelet/pki/kubelet-client-current.pem /var/lib/kubelet/pki/kubelet-client-current.pem.bak
systemctl restart kubelet
exit
```

This removes the credential (client cert) the kubelet uses to authenticate to the apiserver — the
process keeps running normally, but every API call from it gets rejected.
