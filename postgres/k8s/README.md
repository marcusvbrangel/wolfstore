# PostgreSQL Kubernetes Manifests

Este diretório contém os manifestos Kubernetes para implantar PostgreSQL no Minikube.

## Arquivos

- **namespace.yaml** - Define o namespace `wolfstore`
- **configmap.yaml** - Configurações do PostgreSQL (database, user)
- **secret.yaml** - Senha do PostgreSQL (base64 encoded)
- **persistentvolume.yaml** - Volume persistente de 5Gi
- **persistentvolumeclaim.yaml** - Requisição de volume persistente
- **deployment.yaml** - Deployment do PostgreSQL com health checks
- **service.yaml** - Service ClusterIP para acessar o banco
- **kustomization.yaml** - Kustomize para aplicar todos os recursos

## Credenciais

- **Database**: `inventory_db`
- **User**: `inventory_user`
- **Password**: `inventorypass`
- **Host**: `postgres` (dentro do cluster) ou `localhost:5432` (port-forward)
- **Port**: `5432`

## Como aplicar

```bash
# Aplicar com kubectl
kubectl apply -k postgres/k8s/

# Ou aplicar cada arquivo individualmente
kubectl apply -f postgres/k8s/namespace.yaml
kubectl apply -f postgres/k8s/configmap.yaml
kubectl apply -f postgres/k8s/secret.yaml
kubectl apply -f postgres/k8s/persistentvolume.yaml
kubectl apply -f postgres/k8s/persistentvolumeclaim.yaml
kubectl apply -f postgres/k8s/deployment.yaml
kubectl apply -f postgres/k8s/service.yaml
```

## Verificar status

```bash
# Ver pods
kubectl get pods -n wolfstore

# Ver services
kubectl get svc -n wolfstore

# Ver logs
kubectl logs -f deployment/postgres -n wolfstore

# Acessar o banco
kubectl exec -it deployment/postgres -n wolfstore -- psql -U inventory_user -d inventory_db
```

## Port Forward

```bash
# Expor a porta 5432 localmente
kubectl port-forward svc/postgres 5432:5432 -n wolfstore
```

Depois conecte via:
- Host: `localhost`
- Port: `5432`
- User: `inventory_user`
- Password: `inventorypass`
- Database: `inventory_db`

## Deletar

```bash
kubectl delete -k postgres/k8s/
```
