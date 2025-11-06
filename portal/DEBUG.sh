#!/bin/bash

echo "🔍 DEBUG - Container Portal"
echo ""

CONTAINER_ID="7339334a6a9731a66c5bdb2a7275d643dc055612975f07746fd127008f325661"

echo "1️⃣  Verificando container..."
docker ps | grep $CONTAINER_ID
echo ""

echo "2️⃣  Status do container..."
docker inspect $CONTAINER_ID | grep -A 5 "State"
echo ""

echo "3️⃣  Logs do container..."
docker logs $CONTAINER_ID
echo ""

echo "4️⃣  Processode Nginx..."
docker exec $CONTAINER_ID ps aux | grep nginx
echo ""

echo "5️⃣  Porta 80 dentro do container..."
docker exec $CONTAINER_ID netstat -an | grep 80 || docker exec $CONTAINER_ID ss -an | grep 80
echo ""

echo "6️⃣  Config do Nginx..."
docker exec $CONTAINER_ID cat /etc/nginx/conf.d/default.conf
echo ""

echo "7️⃣  Teste HTTP dentro do container..."
docker exec $CONTAINER_ID wget -O- http://localhost/ 2>/dev/null | head -20 || docker exec $CONTAINER_ID curl http://localhost/ 2>/dev/null | head -20
echo ""

echo "8️⃣  Port binding..."
docker port $CONTAINER_ID
echo ""

echo "9️⃣  Network..."
docker network inspect bridge | grep -A 20 $CONTAINER_ID
echo ""

echo "🔟 Teste direto com socat..."
docker exec $CONTAINER_ID socat - TCP:localhost:80 < /dev/null
echo ""
