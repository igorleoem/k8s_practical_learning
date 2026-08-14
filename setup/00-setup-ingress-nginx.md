# Setup opcional — Ingress Controller (necessário pros cenários 16, 17, 18, 19 e 20)

Os cenários de Ingress precisam de um Ingress Controller real rodando no cluster (o kind não vem com um
por padrão). Use o `ingress-nginx`, que tem manifesto oficial pronto pro provider kind.

## 1. Recriar o cluster com portas mapeadas pro host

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

## 2. Instalar o ingress-nginx

```bash
kubectl apply -f https://raw.githubusercontent.com/kubernetes/ingress-nginx/main/deploy/static/provider/kind/deploy.yaml
kubectl wait --namespace ingress-nginx \
  --for=condition=ready pod \
  --selector=app.kubernetes.io/component=controller \
  --timeout=120s
```

## 3. Confirmar

```bash
kubectl get pods -n ingress-nginx
kubectl get ingressclass
```

## 4. Ajuste necessário pro cenário 16 (⚠️ importante)

O manifesto oficial do kind sobe o controller com `--watch-ingress-without-class=true`, o que faz ele
processar **qualquer** Ingress mesmo sem `ingressClassName` — isso anula o bug do cenário 16 (Ingress
"órfão"). Remova essa flag antes de praticar esse cenário específico:

```bash
kubectl -n ingress-nginx get deployment ingress-nginx-controller -o json \
  | jq '.spec.template.spec.containers[0].args |= map(select(. != "--watch-ingress-without-class=true"))' \
  | kubectl apply -f -

kubectl -n ingress-nginx rollout status deployment ingress-nginx-controller
```

Sem `jq` instalado (`sudo apt install jq` no WSL2), a alternativa é `kubectl edit deployment
ingress-nginx-controller -n ingress-nginx` e apagar manualmente a linha `- --watch-ingress-without-class=true`
do `args`.

**Nota sobre o ADDRESS mostrar `localhost`:** isso é esperado e **não** indica se o Ingress está sendo
processado corretamente ou não — o controller sempre publica esse valor fixo nesse ambiente
(`--publish-status-address=localhost`), até pra Ingress que ele está ignorando. Não use o campo ADDRESS
como sinal de diagnóstico nesse cenário; use o teste de conectividade abaixo.

## 5. Testando a conectividade reportada pelo usuário

Com as portas mapeadas (`extraPortMappings` 80/443), o controller está acessível via `localhost` na sua
máquina. Simule a requisição real enviando o `Host` header que o Ingress espera:

```bash
curl -H "Host: storefront.local" http://localhost/
```

- **Ingress sendo ignorado** (bug do cenário 16, com a flag removida): resposta `404` vinda do **default
  backend** do próprio ingress-nginx (não da sua aplicação) — sinal de que não existe nenhum server block
  configurado pra esse host.
- **Ingress funcionando** (depois de adicionar `ingressClassName: nginx`): resposta `200` com o conteúdo
  real do nginx da aplicação.

Pra confirmar de forma ainda mais direta que o host nem está configurado no nginx interno do controller:

```bash
kubectl exec -n ingress-nginx deploy/ingress-nginx-controller -- cat /etc/nginx/nginx.conf | grep -A2 storefront.local
```
Sem resultado nenhum = confirmação de que o Ingress nunca foi assumido pelo controller.

A partir daqui os cenários 16, 17, 18, 19 e 20 funcionam normalmente com `kubectl apply`. Depois de terminar esses
dois cenários, se quiser voltar ao cluster "padrão" (sem portas mapeadas), rode `./reset.sh` de novo.
