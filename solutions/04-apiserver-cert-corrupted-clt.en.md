# Solution — apiserver won't start due to a corrupted certificate

> **Note:** this is an operational scenario — the bug does not come from a `kubectl apply`, but from an action run on the node/cluster. See `operational-scenarios/04-apiserver-cert-corrupted-clt/build-issue.md` to reproduce it.

**Diagnosis:**

`kubectl` won't work (the apiserver itself is down), so diagnosis has to happen via `docker exec`
straight into the control-plane node, using `crictl`/`journalctl` — the same constraint you'd face in a
real apiserver-down incident.

```bash
docker exec -it debug-practice-control-plane bash
crictl ps -a --name kube-apiserver          # container in Exited/CrashLoopBackOff state
crictl logs <container-id>                  # certificate parse error / "malformed" / "PEM"
```

**Fix:**
```bash
cp /etc/kubernetes/pki/apiserver.crt.bak /etc/kubernetes/pki/apiserver.crt
crictl rm -f <old-container-id-if-still-present>
exit
kubectl get nodes   # confirms the API is back
```

**Practical test line:** "This scenario simulates why PKI backups matter in a self-managed cluster — without
the `.bak`, the only way out would be regenerating certificates with `kubeadm init phase certs
apiserver` (which exists, but requires access to the cluster's CA, also stored under
`/etc/kubernetes/pki`). On EKS this whole layer is managed by AWS; here I got to see firsthand what
'managed' is actually hiding."
