# 🧪 Como Testar o Container Localmente

## Passo 1: Build da imagem debug

Execute NO SEU TERMINAL (com permissão Docker):

```bash
cd /home/wolf/Documentos/desenvolvimento/freestyle/wolfstore/portal

# Build com output detalhado
docker build -f Dockerfile.debug -t portal:debug . --no-cache --progress=plain
```

---

## Passo 2: Rodar o container

```bash
# Rodar em foreground (vê os logs em tempo real)
docker run -p 8080:80 portal:debug

# Ou em background
docker run -d -p 8080:80 --name portal-test portal:debug
```

---

## Passo 3: Testar acesso

Abra o navegador e acesse:
```
http://localhost:8080
```

---

## Passo 4: Se não funcionar, debugar

### Ver logs do build
```bash
docker build -f Dockerfile.debug -t portal:debug . --progress=plain 2>&1 | tail -50
```

### Entrar no container rodando
```bash
# Encontrar container ID
docker ps | grep portal

# Entrar no shell
docker exec -it <CONTAINER_ID> sh

# Dentro do container, execute:
ls -la /usr/share/nginx/html/
cat /usr/share/nginx/html/index.html | head -10
cat /etc/nginx/conf.d/default.conf
ps aux | grep nginx
```

### Ver logs do Nginx
```bash
docker exec <CONTAINER_ID> tail -20 /var/log/nginx/error.log
docker exec <CONTAINER_ID> tail -20 /var/log/nginx/access.log
```

### Testar HTTP direto
```bash
curl -v http://localhost:8080/
```

### Ver estrutura de arquivos local
```bash
ls -la dist/portal/browser/
```

---

## O que o build deveria mostrar

Procure por estas linhas no output do build:

```
=== Files in /usr/share/nginx/html ===
-rw-r--r--    1 root     root        420  index.html
-rw-r--r--    1 root     root      290298  main-ATQSHUTO.js
-rw-r--r--    1 root     root          0  styles-5INURTSO.css
-rw-r--r--    1 root     root      15086  favicon.ico

=== Content of index.html ===
<!doctype html>
<html lang="en" data-beasties-container>
<head>
  <meta charset="utf-8">
  <title>Portal</title>

=== Testing Nginx config ===
nginx: the configuration file /etc/nginx/conf.d/default.conf syntax is ok
nginx: configuration file /etc/nginx/conf.d/default.conf test is successful
```

---

## Checklist de Debug

- [ ] Build completa sem erros
- [ ] Container inicia sem erros
- [ ] `http://localhost:8080` responde HTTP 200
- [ ] index.html é servido (não 404)
- [ ] JavaScript/CSS carregam
- [ ] Página mostra "Catálogo de Produtos"
- [ ] Lista de produtos aparece (se API funcionar)

---

## Se ainda não funcionar...

### Verificar saúde local

```bash
# Build local sem Docker
npm run build

# Servir local
npx http-server dist/portal/browser/ -p 8080

# Testar no navegador
http://localhost:8080
```

Se funcionar localmente mas não no Docker, é problema de:
1. Cópia de arquivos (COPY)
2. Caminho do Nginx
3. Permissões de arquivo

---

## Me envie a saída do build

Para que eu possa ajudar, execute:

```bash
docker build -f Dockerfile.debug -t portal:debug . --progress=plain 2>&1 | tee build-output.log

# Ou captura num arquivo
docker build -f Dockerfile.debug -t portal:debug . --progress=plain > build-output.log 2>&1

# Me envie o conteúdo de build-output.log
cat build-output.log
```

Isso me ajudará a identificar exatamente onde está o problema.
