#!/bin/bash

# Script para construir e testar a imagem Docker do Portal Angular

set -e

echo "🐳 Building Docker image for Portal..."
echo ""

# Build sem cache
docker build -t portal:latest . --no-cache

echo ""
echo "✅ Build completed successfully!"
echo ""
echo "📊 Image info:"
docker images | grep portal | awk '{print "  Repository: " $1 "\n  Tag: " $2 "\n  Size: " $7}'

echo ""
echo "🚀 To run the container, execute:"
echo ""
echo "  docker run -p 8080:80 portal:latest"
echo ""
echo "📱 Then access: http://localhost:8080"
echo ""
