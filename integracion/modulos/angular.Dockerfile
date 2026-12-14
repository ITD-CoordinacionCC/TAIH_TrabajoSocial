# Para los frontends Angular sin Dockerfile. nginx sirve la página y manda /api a API_URL.
FROM node:24-alpine AS build
WORKDIR /src
COPY package*.json ./
RUN npm ci
COPY . .
RUN npx ng build && mkdir /out && cp -r "$(dirname "$(find dist -name index.html | head -1)")"/. /out

FROM nginx:alpine
ENV API_URL=http://localhost
COPY --from=build /out /usr/share/nginx/html
RUN printf 'server {\n listen 80;\n root /usr/share/nginx/html;\n location /api { proxy_pass ${API_URL}; proxy_set_header Host $http_host; }\n location / { try_files $uri $uri/ /index.html; }\n}\n' > /tmp/t && mkdir -p /etc/nginx/templates && mv /tmp/t /etc/nginx/templates/default.conf.template
