# ---- Étape 1 : build ----
FROM node:20.19.0-alpine AS build
WORKDIR /app

COPY package*.json ./
RUN npm ci --cache .npm --prefer-offline

COPY . .
RUN npm run build

# ---- Étape 2 : serveur Nginx ----
FROM nginx:1.27.5-alpine
COPY nginx/nginx.conf /etc/nginx/nginx.conf

# Si le dossier "browser" n'existe pas chez vous, utilisez dist/olympic-games-starter
COPY --from=build /app/dist/olympic-games-starter/browser /app

EXPOSE 80
CMD ["nginx", "-g", "daemon off;"]