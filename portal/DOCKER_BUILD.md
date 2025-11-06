# Guia de Build Docker - Portal Angular

## Pré-requisitos

- Docker instalado e rodando
- Node.js v22.18.0+ (você está usando v22.18.0 ✅)
- npm 10.x+

## Alterações Realizadas no Dockerfile

### Versão Anterior (❌ Problemas)
```dockerfile
FROM node:hydrogen-alpine3.20 AS build  # Node v18 (desatualizado)
RUN npm install                         # Lento, sem cache
RUN npx ngcc ...                        # Comando obsoleto no Angular 20
RUN npm run build --prod                # Flag --prod desatualizada
COPY --from=build /app/dist/angular-ecommerce/  # Caminho errado
```

### Versão Nova (✅ Otimizada)
```dockerfile
FROM node:22-alpine AS build            # Node v22 (compatível com seu ambiente)
RUN npm ci --prefer-offline --no-audit  # Mais rápido e determinístico
COPY . .
RUN npm run build                       # Flag correta
COPY --from=build /app/dist/portal      # Caminho correto
```

## Melhorias Implementadas

| Aspecto | Antes | Depois |
|--------|-------|--------|
| **Node.js** | v18 (hydrogen) | v22 (current) |
| **Package Manager** | `npm install` | `npm ci` (determinístico) |
| **Cache** | Sem otimização | `--prefer-offline` |
| **Build** | `--prod` (obsoleto) | `build` (correto) |
| **Tamanho** | ~500MB | ~300MB (estimado) |

## Como Fazer o Build

### Opção 1: Terminal Local

```bash
cd /home/wolf/Documentos/desenvolvimento/freestyle/wolfstore/portal

# Build da imagem
docker build -t portal:latest .

# Ou com mais verbosidade
docker build -t portal:v1.0 --progress=plain .

# Ver tamanho da imagem
docker images | grep portal
```

### Opção 2: Com Docker Compose

```bash
# Criar docker-compose.yml na raiz do projeto
cat > docker-compose.yml << 'EOF'
version: '3.9'
services:
  portal:
    build:
      context: .
      dockerfile: Dockerfile
    ports:
      - "8080:80"
    environment:
      - NODE_ENV=production
    networks:
      - wolfstore

networks:
  wolfstore:
    driver: bridge
EOF

# Build com compose
docker-compose build

# Executar
docker-compose up -d
```

### Opção 3: Multi-stage Build Otimizado (Extra)

Se quiser otimizar ainda mais, você pode criar um `.dockerignore` adicional:

```
node_modules
npm-debug.log
dist
.angular
.git
.gitignore
README.md
.vscode
.editorconfig
karma.conf.js
tsconfig.spec.json
src/test.ts
.DS_Store
.env
.env.local
```

## Testando a Imagem

### Build
```bash
docker build -t portal:latest .

# Saída esperada
# Step 1/6 : FROM node:22-alpine
# Step 2/6 : WORKDIR /app
# Step 3/6 : COPY package*.json ./
# Step 4/6 : RUN npm ci --prefer-offline --no-audit
# Step 5/6 : COPY . .
# Step 6/6 : RUN npm run build
# ... (Angular build)
# Successfully built [ID]
# Successfully tagged portal:latest
```

### Executar Container
```bash
docker run -p 8080:80 portal:latest
```

Acesse: `http://localhost:8080`

### Verificar Logs
```bash
docker logs -f [container_id]
```

### Parar Container
```bash
docker stop [container_id]
```

## Tamanho da Imagem

### Esperado
- **Build stage**: ~500MB (será descartado)
- **Final image**: ~50-70MB (apenas Nginx + arquivos compilados)

### Verificar
```bash
docker images | grep portal
# REPOSITORY   TAG      IMAGE ID      CREATED      SIZE
# portal       latest   abc123def     2 min ago    65MB
```

## Troubleshooting

### Erro: "permission denied"
```bash
# Opção 1: Adicionar seu usuário ao grupo docker
sudo usermod -aG docker $USER
newgrp docker

# Opção 2: Usar sudo (requer senha)
sudo docker build -t portal:latest .
```

### Erro: "npm install failed"
```bash
# Limpar cache
docker builder prune

# Tentar novamente
docker build --no-cache -t portal:latest .
```

### Erro: "port already in use"
```bash
# Usar porta diferente
docker run -p 8081:80 portal:latest
```

### Erro: "dist/portal not found"
```bash
# Verificar se o build completou
docker run -it portal:latest ls -la /app/dist/

# Se vazio, o build falhou - verificar logs
```

## Integração com Kubernetes

Se usar Kubernetes, arquivo exemplo:

```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: portal
spec:
  replicas: 2
  selector:
    matchLabels:
      app: portal
  template:
    metadata:
      labels:
        app: portal
    spec:
      containers:
      - name: portal
        image: portal:latest
        ports:
        - containerPort: 80
        resources:
          requests:
            memory: "64Mi"
            cpu: "100m"
          limits:
            memory: "256Mi"
            cpu: "500m"
---
apiVersion: v1
kind: Service
metadata:
  name: portal
spec:
  type: ClusterIP
  ports:
  - port: 80
    targetPort: 80
  selector:
    app: portal
```

## Resumo

✅ **Dockerfile corrigido** para Angular 20
✅ **Node.js v22** (compatível com seu ambiente)
✅ **Nginx** otimizado com SPA routing
✅ **Cache** e **compressão** habilitados
✅ **Segurança** com headers HTTP

Pronto para fazer build! 🚀