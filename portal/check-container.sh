#!/bin/bash

echo "🔍 VERIFICANDO CONTAINER PORTAL-SIMPLE"
echo ""

CONTAINER="portal-simple"

echo "1️⃣ Container está rodando?"
docker ps | grep $CONTAINER
if [ $? -ne 0 ]; then
    echo "❌ Container NÃO está rodando!"
    docker ps -a | grep $CONTAINER
    exit 1
fi
echo "✅ Container rodando"
echo ""

echo "2️⃣ Arquivos copiados?"
docker exec $CONTAINER ls -lah /usr/share/nginx/html/
echo ""

echo "3️⃣ Nginx está escutando na porta 80?"
docker exec $CONTAINER netstat -tuln | grep 80
echo ""

echo "4️⃣ Config do Nginx..."
docker exec $CONTAINER cat /etc/nginx/conf.d/default.conf
echo ""

echo "5️⃣ Teste HTTP de dentro do container..."
docker exec $CONTAINER curl -v http://127.0.0.1:80/ 2>&1 | head -30
echo ""

echo "6️⃣ Port mapping..."
docker port $CONTAINER
echo ""

echo "7️⃣ IP do container..."
docker inspect $CONTAINER | grep '"IPAddress"'
echo ""

echo "8️⃣ Conectividade do host para container..."
docker exec $CONTAINER ip addr show
echo ""

echo "9️⃣ Tentar acessar pelo IP do container..."
CONTAINER_IP=$(docker inspect -f '{{range.NetworkSettings.Networks}}{{.IPAddress}}{{end}}' $CONTAINER)
echo "IP do container: $CONTAINER_IP"
curl -v http://$CONTAINER_IP:80/ 2>&1 | head -20
echo ""

echo "🔟 Logs completos..."
docker logs $CONTAINER | tail -20
