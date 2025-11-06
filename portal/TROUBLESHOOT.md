# 🆘 Troubleshooting - ERR_CONNECTION_REFUSED

## ❌ Erro: "A conexão com localhost foi recusada"

Isso significa que o container NÃO está rodando na porta 8080.

---

## 🔧 Solução Passo a Passo

### Passo 1: Verificar se container está rodando

```bash
docker ps
```

**Esperado:**
```
CONTAINER ID   IMAGE          PORTS                  STATUS
abc123def      portal:latest  0.0.0.0:8080->80/tcp   Up 2 minutes
```

**Se não aparecer:** O container parou ou não iniciou

---

### Passo 2: Ver por que parou

```bash
# Ver container parado
docker ps -a | grep portal

# Ver logs do container
docker logs portal-test
```

**Procure por erros como:**
- `nginx: [emerg]` - erro no Nginx
- `permission denied` - permissão
- `Address already in use` - porta 8080 ocupada

---

### Passo 3: Executar diagnóstico completo

```bash
chmod +x DIAGNOSE.sh
./DIAGNOSE.sh
```

Isso vai:
1. ✅ Parar container anterior
2. ✅ Iniciar novo container
3. ✅ Verificar arquivos
4. ✅ Testar HTTP
5. ✅ Mostrar logs

---

## 🎯 Possíveis Problemas

### ❌ Problema 1: Porta 8080 já em uso

**Sintoma:**
```
Error response from daemon: bind: address already in use
```

**Solução:**
```bash
# Encontrar o que está na porta 8080
lsof -i :8080
# Ou
netstat -antp | grep 8080

# Matar o processo
kill -9 <PID>

# Ou usar porta diferente
docker run -p 8081:80 portal:latest
```

---

### ❌ Problema 2: Container parou por erro

**Sintoma:**
```
docker ps  # Não mostra container
docker ps -a  # Mostra como "Exited (1)"
```

**Solução:**
```bash
# Ver por que parou
docker logs portal-test

# Se erro de Nginx:
docker run -it portal:latest sh
# Dentro do container:
nginx -t
cat /etc/nginx/conf.d/default.conf
```

---

### ❌ Problema 3: Arquivo não encontrado

**Sintoma:**
```
docker logs portal-test
# mostra: 404 Not Found
```

**Solução:**
```bash
# Verificar arquivos dentro do container
docker exec portal-test ls -la /usr/share/nginx/html/

# Se vazio, problema é na cópia do Dockerfile
```

---

### ❌ Problema 4: Nginx não inicia

**Sintoma:**
```
docker logs portal-test
# mostra: [emerg] host not found in upstream
```

**Solução:**
```bash
# Ver config do Nginx
docker exec portal-test cat /etc/nginx/conf.d/default.conf

# Se tiver proxy para 'catalogue', remover
# (ou ter serviço catalogue rodando)
```

---

## 🚀 Solução Rápida (Tente isso)

```bash
#!/bin/bash

# 1. Parar e remover container anterior
docker stop portal-test 2>/dev/null || true
docker rm portal-test 2>/dev/null || true

# 2. Remover imagem
docker rmi portal:latest 2>/dev/null || true

# 3. Rebuild
docker build -t portal:latest . --no-cache

# 4. Rodar novo
docker run -d -p 8080:80 --name portal-test portal:latest

# 5. Esperar
sleep 3

# 6. Testar
curl -v http://localhost:8080/

# 7. Ver logs
docker logs portal-test
```

---

## 📋 Checklist Final

- [ ] `docker ps` mostra container rodando
- [ ] Status é "Up X seconds"
- [ ] PORTS mostra "0.0.0.0:8080->80/tcp"
- [ ] `curl http://localhost:8080/` retorna HTTP 200
- [ ] Navegador em `http://localhost:8080` carrega página

---

## 🆘 Se ainda não funcionar

Execute e me mande:

```bash
# Saída completa de diagnóstico
./DIAGNOSE.sh > diagnostico.log 2>&1

# Ver o arquivo
cat diagnostico.log
```

Me envie o conteúdo de `diagnostico.log` para que eu possa ajudar!

---

## 🔗 Referência Rápida

```bash
# Ver containers
docker ps -a

# Ver logs
docker logs <CONTAINER_ID>

# Entrar no container
docker exec -it <CONTAINER_ID> sh

# Testar HTTP
curl -v http://localhost:8080/

# Parar container
docker stop <CONTAINER_ID>

# Remover container
docker rm <CONTAINER_ID>

# Ver imagens
docker images

# Remover imagem
docker rmi <IMAGE_ID>
```
