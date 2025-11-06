#!/bin/bash

echo "=========================================="
echo "🔍 DIAGNÓSTICO COMPLETO - PORTAL DOCKER"
echo "=========================================="
echo ""

# Step 1: Check Docker
echo "1️⃣  Verificando Docker..."
docker --version
echo ""

# Step 2: List images
echo "2️⃣  Procurando imagem 'portal'..."
docker images | grep portal
echo ""

# Step 3: Kill any existing containers
echo "3️⃣  Parando containers anterior..."
docker stop portal-test 2>/dev/null || true
docker rm portal-test 2>/dev/null || true
sleep 1
echo "✅ Limpo"
echo ""

# Step 4: Run container
echo "4️⃣  Iniciando novo container..."
CONTAINER=$(docker run -d -p 8080:80 --name portal-test portal:latest)
echo "Container ID: $CONTAINER"
sleep 3
echo ""

# Step 5: Check if running
echo "5️⃣  Verificando se container está rodando..."
docker ps | grep portal-test

if [ $? -eq 0 ]; then
    echo "✅ Container rodando"
else
    echo "❌ Container NÃO está rodando"
    echo ""
    echo "Logs do container:"
    docker logs portal-test
    exit 1
fi

echo ""

# Step 6: Check files inside
echo "6️⃣  Verificando arquivos dentro do container..."
echo ""
echo "Arquivos em /usr/share/nginx/html/:"
docker exec portal-test ls -lh /usr/share/nginx/html/
echo ""

# Step 7: Check nginx config
echo "7️⃣  Verificando config do Nginx..."
echo ""
docker exec portal-test cat /etc/nginx/conf.d/default.conf
echo ""

# Step 8: Test HTTP from inside container
echo "8️⃣  Testando HTTP de dentro do container..."
docker exec portal-test wget -O- http://localhost/index.html 2>/dev/null | head -20
echo ""

# Step 9: Check nginx process
echo "9️⃣  Verificando processo Nginx..."
docker exec portal-test ps aux | grep nginx
echo ""

# Step 10: Check logs
echo "🔟 Logs do container..."
docker logs portal-test
echo ""

# Step 11: Port binding
echo "1️⃣1️⃣  Verificando port binding..."
docker port portal-test
echo ""

# Step 12: Test from host
echo "1️⃣2️⃣  Testando HTTP do host (localhost:8080)..."
echo ""
curl -v http://localhost:8080/ 2>&1 | head -30
echo ""
echo ""

# Summary
echo "=========================================="
echo "✅ DIAGNÓSTICO COMPLETO"
echo "=========================================="
echo ""
echo "Se chegou até aqui sem erros, o container está OK!"
echo ""
echo "Acesse no navegador:"
echo "  http://localhost:8080"
echo ""
echo "Para parar o container:"
echo "  docker stop portal-test"
echo ""
echo "Para ver logs em tempo real:"
echo "  docker logs -f portal-test"
echo ""
