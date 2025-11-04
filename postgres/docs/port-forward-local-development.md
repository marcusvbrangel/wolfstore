# PostgreSQL Port Forward para Desenvolvimento Local

Este guia explica como conectar sua aplicação em desenvolvimento local ao PostgreSQL rodando no Minikube usando Port Forward.

## Como funciona

O Port Forward cria um túnel entre sua máquina local e o serviço PostgreSQL dentro do Minikube, permitindo acesso seguro sem expor o serviço publicamente.

## Passos

### 1. Inicie o Port Forward

```bash
kubectl port-forward svc/postgres 5432:5432 -n wolfstore
```

Você verá uma mensagem similar a:
```
Forwarding from 127.0.0.1:5432 -> 5432
```

**Mantenha este terminal aberto enquanto estiver desenvolvendo.**

### 2. Configure a aplicação local

No seu arquivo `inventory/src/main/resources/application.yaml`, use:

```yaml
spring:
  datasource:
    url: jdbc:postgresql://localhost:5432/inventory_db
    username: inventory_user
    password: inventorypass
    driver-class-name: org.postgresql.Driver
  jpa:
    hibernate:
      ddl-auto: update
    properties:
      hibernate:
        dialect: org.hibernate.dialect.PostgreSQLDialect
```

### 3. Rode sua aplicação localmente

```bash
cd inventory
mvn spring-boot:run
```

A aplicação conectará ao PostgreSQL via `localhost:5432`.

### 4. Teste a conexão

```bash
# Terminal 3 - Teste com curl
curl http://localhost:8085/api/v1/products

# Ou via ferramenta de banco de dados
# Host: localhost
# Port: 5432
# User: inventory_user
# Password: inventorypass
# Database: inventory_db
```

## Vantagens

✅ **Seguro** - O banco não é exposto publicamente
✅ **Simples** - Apenas um comando
✅ **Rápido** - Redirecionamento direto
✅ **Desenvolvimento local** - Usa ambiente do Minikube
✅ **Sem configuração extra** - Não precisa de Ingress ou NodePort

## Troubleshooting

### Porta 5432 já em uso

Se receber erro `Address already in use`:

```bash
# Encontrar processo usando porta 5432
lsof -i :5432

# Matar o processo
kill -9 <PID>

# Ou usar porta diferente
kubectl port-forward svc/postgres 5433:5432 -n wolfstore
# Depois use: jdbc:postgresql://localhost:5433/inventory_db
```

### Conexão recusada

Verifique se:
1. O PostgreSQL pod está rodando: `kubectl get pods -n wolfstore`
2. O Port Forward está ativo no terminal
3. A URL no application.yaml está correta

### Testar conexão manual

```bash
# Dentro do terminal do port-forward, em outro terminal:
psql -h localhost -U inventory_user -d inventory_db
# Senha: inventorypass
```

## Variáveis de ambiente

Você também pode usar variáveis de ambiente para flexibilidade:

```bash
export DB_HOST=localhost
export DB_PORT=5432
export DB_NAME=inventory_db
export DB_USER=inventory_user
export DB_PASSWORD=inventorypass

mvn spring-boot:run
```

E no `application.yaml`:

```yaml
spring:
  datasource:
    url: jdbc:postgresql://${DB_HOST}:${DB_PORT}/${DB_NAME}
    username: ${DB_USER}
    password: ${DB_PASSWORD}
```

## Resumo de comandos

```bash
# Terminal 1 - Port Forward (manter aberto)
kubectl port-forward svc/postgres 5432:5432 -n wolfstore

# Terminal 2 - Rodar aplicação
cd inventory
mvn spring-boot:run

# Terminal 3 - Testar
curl http://localhost:8085/api/v1/products
```
