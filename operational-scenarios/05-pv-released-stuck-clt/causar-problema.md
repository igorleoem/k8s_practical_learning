# Como provocar

```bash
# 1. Cria PV (Retain), PVC e um pod usando o volume
kubectl apply -f - << 'YAML'
apiVersion: v1
kind: PersistentVolume
metadata:
  name: test-db-pv
spec:
  capacity:
    storage: 1Gi
  accessModes:
    - ReadWriteOnce
  persistentVolumeReclaimPolicy: Retain
  storageClassName: manual
  hostPath:
    path: /mnt/test-db
---
apiVersion: v1
kind: PersistentVolumeClaim
metadata:
  name: test-db-pvc
spec:
  accessModes:
    - ReadWriteOnce
  storageClassName: manual
  resources:
    requests:
      storage: 1Gi
---
apiVersion: v1
kind: Pod
metadata:
  name: test-db
spec:
  containers:
    - name: test-db
      image: nginx:1.25
      volumeMounts:
        - name: data
          mountPath: /data
  volumes:
    - name: data
      persistentVolumeClaim:
        claimName: test-db-pvc
YAML

kubectl wait --for=condition=Ready pod/test-db --timeout=60s

# 2. Simula o "reset": apaga pod e PVC, mas o PV sobrevive por causa do Retain
kubectl delete pod test-db
kubectl delete pvc test-db-pvc

# 3. Confirma que o PV virou "Released" (não "Available")
kubectl get pv test-db-pv

# 4. Recria um PVC novo, idêntico, esperando reusar o volume
kubectl apply -f - << 'YAML'
apiVersion: v1
kind: PersistentVolumeClaim
metadata:
  name: test-db-pvc
spec:
  accessModes:
    - ReadWriteOnce
  storageClassName: manual
  resources:
    requests:
      storage: 1Gi
YAML
```
