# Stage 1: build frontend
FROM node:18-alpine AS frontend-build
WORKDIR /app/front

# copiar solo package.json para cachear
COPY front-juego-acacia/package*.json ./
RUN npm ci

COPY front-juego-acacia/ ./
# build de Vite -> /app/front/dist
RUN npm run build

# Stage 2: build+run backend, copiar dist del frontend
FROM node:18-alpine AS backend
WORKDIR /app

# instalar dependencias de backend en modo producción
COPY backend-juego-acacia-main/package*.json ./
RUN npm ci --only=production

# copiar código del backend
COPY backend-juego-acacia-main/ ./

# copiar los assets estáticos del frontend al directorio público del backend
# Ajusta la ruta destino si tu servidor espera otra carpeta (ej: public, static, client)
COPY --from=frontend-build /app/front/dist ./public

EXPOSE 3000

# CMD de producción: arranca el servidor Node
CMD ["node", "server/index.js"]