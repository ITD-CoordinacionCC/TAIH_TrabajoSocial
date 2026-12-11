# ===== Build de Angular =====
FROM node:22-alpine AS build
WORKDIR /app
COPY package*.json ./
RUN npm ci
COPY . .
RUN npm run build

# ===== Servir con nginx (y hacer proxy /api y /hubs a la API) =====
FROM nginx:alpine
COPY nginx.conf /etc/nginx/conf.d/default.conf
# El builder de Angular 21 deja los archivos en dist/trabajo-social/browser
COPY --from=build /app/dist/trabajo-social/browser /usr/share/nginx/html
EXPOSE 80
