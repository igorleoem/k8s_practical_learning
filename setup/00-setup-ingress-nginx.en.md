# Optional setup — Ingress Controller (required for scenarios 16, 17, 18, 19, and 20)

The Ingress scenarios need a real Ingress Controller running in the cluster (kind doesn't ship one by
default). Use `ingress-nginx`, which has an official manifest ready for the kind provider.

## 1. Recreate the cluster with ports mapped to the host

```yaml
# kind-multi-node-ingress.yaml
kind: Cluster
apiVersion: kind.x-k8s.io/v1alpha4
name: debug-practice
nodes:
  - role: control-plane
    kubeadmConfigPatches:
      - |
        kind: InitConfiguration
        nodeRegistration:
          kubeletExtraArgs:
            node-labels: "ingress-ready=true"
    extraPortMappings:
      - containerPort: 80
        hostPort: 80
        protocol: TCP
      - containerPort: 443
        hostPort: 443
        protocol: TCP
  - role: worker
  - role: worker
```

```bash
kind delete cluster --name debug-practice
kind create cluster --config kind-multi-node-ingress.yaml
```

## 2. Install ingress-nginx

```bash
kubectl apply -f https://raw.githubusercontent.com/kubernetes/ingress-nginx/main/deploy/static/provider/kind/deploy.yaml
kubectl wait --namespace ingress-nginx \
  --for=condition=ready pod \
  --selector=app.kubernetes.io/component=controller \
  --timeout=120s
```

## 3. Confirm

```bash
kubectl get pods -n ingress-nginx
kubectl get ingressclass
```

## 4. Required adjustment for scenario 16 (⚠️ important)

The official kind manifest starts the controller with `--watch-ingress-without-class=true`, which makes
it process **any** Ingress even without an `ingressClassName` — this cancels out scenario 16's bug (the
"orphaned" Ingress). Remove that flag before practicing this specific scenario:

```bash
kubectl -n ingress-nginx get deployment ingress-nginx-controller -o json \
  | jq '.spec.template.spec.containers[0].args |= map(select(. != "--watch-ingress-without-class=true"))' \
  | kubectl apply -f -

kubectl -n ingress-nginx rollout status deployment ingress-nginx-controller
```

Without `jq` installed (`sudo apt install jq` on WSL2), the alternative is `kubectl edit deployment
ingress-nginx-controller -n ingress-nginx` and manually deleting the
`- --watch-ingress-without-class=true` line from `args`.

**Note on ADDRESS showing `localhost`:** this is expected and does **not** indicate whether the Ingress
is actually being processed — the controller always publishes this fixed value in this environment
(`--publish-status-address=localhost`), even for an Ingress it's ignoring. Don't use the ADDRESS field
as a diagnostic signal in this scenario; use the connectivity test below instead.

## 5. Testing the connectivity reported by the user

With the ports mapped (`extraPortMappings` 80/443), the controller is reachable via `localhost` on your
machine. Simulate the real request by sending the `Host` header the Ingress expects:

```bash
curl -H "Host: storefront.local" http://localhost/
```

- **Ingress being ignored** (scenario 16's bug, with the flag removed): a `404` response from
  ingress-nginx's own **default backend** (not your application) — a sign that no server block is
  configured for that host.
- **Ingress working** (after adding `ingressClassName: nginx`): a `200` response with the actual nginx
  app content.

To confirm even more directly that the host isn't configured in the controller's internal nginx config:

```bash
kubectl exec -n ingress-nginx deploy/ingress-nginx-controller -- cat /etc/nginx/nginx.conf | grep -A2 storefront.local
```
No output = confirmation that the Ingress was never picked up by the controller.

From here, scenarios 16, 17, 18, 19, and 20 work normally with `kubectl apply`. Once you're done with those two, if
you want to go back to the "default" cluster (without mapped ports), just run `./reset.sh` again.
