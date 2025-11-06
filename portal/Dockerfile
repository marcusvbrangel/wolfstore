# ------------------------------
# STAGE 1 - BUILD ANGULAR APP
# ------------------------------
FROM node:22-alpine AS build

# Definir diretório de trabalho dentro do container
WORKDIR /app

# Copiar os arquivos de dependências primeiro (melhor uso de cache)
COPY package*.json ./

# Instalar dependências
RUN npm ci

# Copiar o restante do código do projeto
COPY . .

# Build da aplicação Angular para produção
RUN npm run build -- --configuration production


# ------------------------------
# STAGE 2 - SERVE COM NGINX
# ------------------------------
FROM nginx:1.27-alpine AS runtime

# Remover arquivos padrão do Nginx
RUN rm -rf /usr/share/nginx/html/*

# Copiar o resultado do build Angular para o diretório padrão do Nginx
# Angular 20 compila para dist/portal/browser
COPY --from=build /app/dist/portal/browser /usr/share/nginx/html

# Copiar configuração customizada do Nginx (opcional)
# Se você tiver um arquivo nginx.conf personalizado, descomente a linha abaixo:
COPY nginx.conf /etc/nginx/conf.d/default.conf

# Expor a porta 3000 (evita conflito com porta 80)
EXPOSE 3000

# Comando padrão do container
CMD ["nginx", "-g", "daemon off;"]
