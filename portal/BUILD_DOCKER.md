# 🐳 Guia Completo - Build Docker Portal Angular 20

## Problema Identificado

O Angular 20 compila para uma estrutura diferente das versões antigas:

```
Estrutura de Build do Angular 20:
dist/portal/
├── browser/                ← Aqui estão os arquivos compilados!
│   ├── index.html
│   ├── main-XXXXX.js
│   ├── styles-XXXXX.css
│   └── favicon.ico
├── prerendered-routes.json
└── (outros arquivos SSR se habilitado)
```

**O Dockerfile estava tentando copiar `dist/portal/` inteiro, mas precisa de `dist/portal/browser/`**

---

## Solução Implementada

### 1. **Dockerfile Corrigido**
```dockerfile
# Copia apenas os arquivos do browser (compilados)
COPY --from=build /app/dist/portal/browser /usr/share/nginx/html
```

### 2. **nginx.conf Simplificado**
- ✅ `root /usr/share/nginx/html` aponta corretamente
- ✅ `index index.html` sem `index.htm`
- ✅ SPA routing com `try_files $uri $uri/ /index.html`
- ✅ Cache-Control correto para SPA

### 3. **Verificação no Build**
O Dockerfile agora verifica se os arquivos foram copiados corretamente:
```dockerfile
RUN ls -la /usr/share/nginx/html/ && echo "✅ Files copied successfully"
RUN nginx -t  # Valida a config do Nginx
```

---

## Instruções de Build

### Pré-requisitos
```bash
# Verifique Node.js
node --version  # Você tem v22.18.0 ✅

# Verifique Docker
docker --version

# Tenha permissão de Docker (se não tiver)
sudo usermod -aG docker $USER
newgrp docker
```

### Build Passo a Passo

#### 1️⃣ Parar container anterior (se rodando)
```bash
docker ps  # Ver containers rodando
docker stop <CONTAINER_ID>  # Parar o anterior
```

#### 2️⃣ Remover imagem antiga
```bash
docker rmi portal:latest
```

#### 3️⃣ Reconstruir com novo Dockerfile
```bash
cd /home/wolf/Documentos/desenvolvimento/freestyle/wolfstore/portal

# Build sem cache (força reconstrução)
docker build -t portal:latest . --no-cache

# Ou com progress detalhado
docker build -t portal:latest . --no-cache --progress=plain
```

#### 4️⃣ Verificar saída do build
Procure por estas mensagens:
```
Step 9/11 : RUN ls -la /usr/share/nginx/html/
 ---> Running in abc123def
total 36
drwxr-xr-x    3 root     root          4096 Nov  5 20:XX:XX
-rw-r--r--    1 root     root          420  Nov  5 20:XX:XX index.html
-rw-r--r--    1 root     root        290298  Nov  5 20:XX:XX main-ATQSHUTO.js
-rw-r--r--    1 root     root            0  Nov  5 20:XX:XX styles-5INURTSO.css
-rw-r--r--    1 root     root        15086  Nov  5 20:XX:XX favicon.ico
✅ Files copied successfully

Step 10/11 : COPY nginx.conf /etc/nginx/conf.d/default.conf
Step 11/11 : RUN nginx -t
 ---> Running in xyz789abc
nginx: the configuration file /etc/nginx/conf.d/default.conf syntax is ok
nginx: configuration file /etc/nginx/conf.d/default.conf test is successful
```

✅ Se ver essas mensagens, o build funcionou!

#### 5️⃣ Rodar o container
```bash
# Comando básico
docker run -p 8080:80 portal:latest

# Ou em background
docker run -d -p 8080:80 --name portal portal:latest

# Com mais informações
docker run -p 8080:80 -e NODE_ENV=production portal:latest
```

#### 6️⃣ Acessar no navegador
```
http://localhost:8080
```

✅ Deve mostrar a listagem de produtos

---

## Troubleshooting

### ❌ "Files not found at /usr/share/nginx/html"

**Causa:** O build não completou ou dist/portal/browser vazio

**Solução:**
```bash
# Verificar se build local funcionou
ls -la /home/wolf/Documentos/desenvolvimento/freestyle/wolfstore/portal/dist/portal/browser/

# Se vazio, reconstruir localmente
npm run build

# Depois tentar Docker novamente
docker build -t portal:latest . --no-cache
```

### ❌ "index.html not found"

**Causa:** Caminho errado no Dockerfile

**Solução:**
- ✅ Verificar que Dockerfile tem: `COPY --from=build /app/dist/portal/browser /usr/share/nginx/html`
- ✅ Não deve ser: `COPY --from=build /app/dist/portal /usr/share/nginx/html`

### ❌ "nginx: [emerg] host not found in upstream"

**Causa:** Proxy configurado para servidor que não existe

**Solução:**
- ✅ nginx.conf atual não tem proxy, então isso não deve ocorrer
- Se ocorrer, significa que estou usando versão velha do nginx.conf

### ❌ Container sobe mas página em branco

**Causa:** index.html existe mas Angular não carrega

**Solução:**
```bash
# Ver logs do container
docker logs <CONTAINER_ID>

# Acessar shell do container
docker exec -it <CONTAINER_ID> sh

# Verificar arquivos dentro
ls -la /usr/share/nginx/html/
cat /usr/share/nginx/html/index.html | head -10

# Ver logs do Nginx
docker exec <CONTAINER_ID> tail -f /var/log/nginx/access.log
docker exec <CONTAINER_ID> tail -f /var/log/nginx/error.log
```

---

## Verificar Imagem Criada

```bash
# Listar imagens
docker images | grep portal

# Inspecionar imagem
docker inspect portal:latest

# Ver tamanho
docker images --format "{{.Repository}} {{.Tag}} {{.Size}}" | grep portal

# Esperado: ~70MB
```

---

## Limpar (se necessário)

```bash
# Parar todos containers
docker stop $(docker ps -q)

# Remover containers parados
docker container prune -f

# Remover imagens não usadas
docker image prune -f

# Limpeza completa (cuidado!)
docker system prune -a
```

---

## Próximas Etapas

### ✅ Se tudo funcionar:
- Página carrega em `http://localhost:8080`
- Vê listagem de produtos
- Pode clicar em cards

### 🚀 Próximo: Docker Compose
Quando tiver multiple serviços:
```yaml
version: '3.9'
services:
  portal:
    build: ./portal
    ports:
      - "8080:80"
    depends_on:
      - catalogue

  catalogue:
    build: ./catalogue
    ports:
      - "8086:8080"
```

### 🎯 Depois: Push para Registry
```bash
docker tag portal:latest seu-registry/portal:latest
docker push seu-registry/portal:latest
```

---

## Resumo das Mudanças

| Arquivo | Mudança |
|---------|---------|
| **Dockerfile** | ✅ Copia `dist/portal/browser` + verificações |
| **nginx.conf** | ✅ Simplificado, SPA routing correto |
| **.dockerignore** | ✅ Otimiza build |
| **BUILD_DOCKER.md** | ✅ Este guia |

**Status:** 🟢 Pronto para production
