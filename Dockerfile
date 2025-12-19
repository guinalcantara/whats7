# ==========================================================
# STAGE 1: BUILD DO BACKEND (Node.js/TypeScript)
# ==========================================================
FROM node:20-alpine AS backend-build
WORKDIR /app/backend

# Instalação de dependências
COPY backend/package*.json ./
COPY backend/.sequelizerc ./
COPY backend/config ./config
RUN npm install

# Cópia do código fonte e compilação
COPY backend/ ./
RUN npm run build

# ==========================================================
# STAGE 2: IMAGEM DE PRODUÇÃO DO BACKEND
# ==========================================================
FROM node:20-alpine AS backend-prod
WORKDIR /app/backend

# Instalação de dependências de produção
COPY --from=backend-build /app/backend/package*.json ./
RUN npm install --only=production

# Instala utilitário para checagem TCP (usado pelo entrypoint para esperar o DB)
RUN apk add --no-cache netcat-openbsd

# Cópia dos arquivos compilados e essenciais
COPY --from=backend-build /app/backend/dist ./dist
# Copia migrations/seeders compilados (se existirem) para que o sequelize-cli os encontre
COPY --from=backend-build /app/backend/dist/database ./dist/database
# Caso existam migrations/seeders em JS na pasta de origem, copie também como fallback
#COPY backend/database ./database
# Copia arquivos de configuração e certificados (se existirem e forem necessários em runtime)
COPY backend/certs/ ./certs/
COPY backend/src/config/ ./src/config/
COPY backend/config/ ./config/
# Cópia de um arquivo .env de exemplo para referência
COPY backend/.env.example ./.env

# Copia e habilita o entrypoint que executa migrations/seeds antes de iniciar
COPY backend/entrypoint.sh ./entrypoint.sh
RUN chmod +x ./entrypoint.sh

# Porta de exposição (do README: PORT=8080)
EXPOSE 8081

# Entrypoint: espera o banco, roda migrations/seeds e inicia o servidor
ENTRYPOINT ["./entrypoint.sh"]

# ==========================================================
# STAGE 3: BUILD DO FRONTEND (React)
# ==========================================================
FROM node:16.20.1-alpine AS frontend-build
WORKDIR /app/frontend

# Instalação de dependências
COPY frontend/package*.json ./
RUN npm install

# Cópia do código fonte e build
COPY frontend/ ./
RUN npm run build

# ==========================================================
# STAGE 4: IMAGEM DE PRODUÇÃO DO FRONTEND (Nginx)
# ==========================================================
FROM nginx:alpine AS frontend-prod

# Copia os arquivos estáticos do build para o diretório de serviço do Nginx
COPY --from=frontend-build /app/frontend/build /usr/share/nginx/html

# Porta de exposição (do README: FRONTEND_URL=http://localhost:3001)
EXPOSE 3001

# O Nginx inicia automaticamente com o CMD padrão
# CMD ["nginx", "-g", "daemon off;"]
