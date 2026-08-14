# How to trigger it

```bash
# 1. Create a PV (Retain), a PVC, and a pod using the volume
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

# 2. Simulate the "reset": delete the pod and PVC, but the PV survives thanks to Retain
kubectl delete pod test-db
kubectl delete pvc test-db-pvc

# 3. Confirm the PV became "Released" (not "Available")
kubectl get pv test-db-pv

# 4. Recreate a new, identical PVC, expecting to reuse the volume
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
