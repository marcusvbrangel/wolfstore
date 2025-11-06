#!/bin/bash

echo "🧪 Testing Portal Docker Image..."
echo ""

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Build
echo -e "${YELLOW}Step 1: Building image...${NC}"
docker build -t portal:test . --no-cache -q

if [ $? -eq 0 ]; then
    echo -e "${GREEN}✅ Build successful${NC}"
else
    echo -e "${RED}❌ Build failed${NC}"
    exit 1
fi

echo ""

# Run container in background
echo -e "${YELLOW}Step 2: Running container...${NC}"
CONTAINER_ID=$(docker run -d -p 8080:80 portal:test)
echo "Container ID: $CONTAINER_ID"

# Wait for Nginx to start
echo -e "${YELLOW}Step 3: Waiting for Nginx to start...${NC}"
sleep 3

# Check if container is running
if [ "$(docker ps -q -f id=$CONTAINER_ID)" ]; then
    echo -e "${GREEN}✅ Container is running${NC}"
else
    echo -e "${RED}❌ Container failed to start${NC}"
    echo "Logs:"
    docker logs $CONTAINER_ID
    exit 1
fi

echo ""

# Test file structure inside container
echo -e "${YELLOW}Step 4: Checking files inside container...${NC}"
echo ""
echo "Files in /usr/share/nginx/html/:"
docker exec $CONTAINER_ID ls -lh /usr/share/nginx/html/

echo ""
echo "Content of index.html (first 15 lines):"
docker exec $CONTAINER_ID head -15 /usr/share/nginx/html/index.html

echo ""

# Test HTTP request
echo -e "${YELLOW}Step 5: Testing HTTP request...${NC}"
echo ""
RESPONSE=$(curl -s -w "\n%{http_code}" http://localhost:8080/)
HTTP_CODE=$(echo "$RESPONSE" | tail -n1)
BODY=$(echo "$RESPONSE" | head -n-1)

echo "HTTP Response Code: $HTTP_CODE"

if [ "$HTTP_CODE" = "200" ]; then
    echo -e "${GREEN}✅ HTTP 200 OK${NC}"
    echo ""
    echo "Response body (first 20 lines):"
    echo "$BODY" | head -20
else
    echo -e "${RED}❌ HTTP $HTTP_CODE${NC}"
fi

echo ""

# Check Nginx logs
echo -e "${YELLOW}Step 6: Nginx logs...${NC}"
echo ""
echo "Access logs:"
docker exec $CONTAINER_ID tail -10 /var/log/nginx/access.log

echo ""
echo "Error logs:"
docker exec $CONTAINER_ID tail -10 /var/log/nginx/error.log

echo ""

# Summary
echo -e "${YELLOW}Step 7: Container info...${NC}"
echo ""
docker ps | grep $CONTAINER_ID

echo ""
echo -e "${YELLOW}To stop the container:${NC}"
echo "docker stop $CONTAINER_ID"

echo ""
echo -e "${YELLOW}To view more logs:${NC}"
echo "docker logs -f $CONTAINER_ID"

echo ""
echo -e "${YELLOW}To check inside:${NC}"
echo "docker exec -it $CONTAINER_ID sh"
