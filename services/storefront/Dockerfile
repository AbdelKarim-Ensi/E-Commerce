# storefront : Angular 21 SSR servi par Express (port 4000)
FROM --platform=$BUILDPLATFORM node:22-alpine AS builder

WORKDIR /app

RUN apk update && apk upgrade --no-cache

COPY package*.json ./
RUN npm ci

COPY . .

# Pendant le build, Angular lance l'app côté serveur pour extraire les routes.
# Une URL locale échoue tout de suite au lieu d'attendre un serveur distant.
ENV API_URL_SSR=http://localhost:3000/api

RUN npm run build


FROM node:22-alpine AS runner
RUN apk upgrade --no-cache

WORKDIR /app

ENV NODE_ENV=production \
    PORT=4000

RUN apk update && apk upgrade --no-cache \
 && rm -rf /usr/local/lib/node_modules/npm /usr/local/bin/npm /usr/local/bin/npx

COPY --from=builder --chown=node:node /app/dist ./dist

USER node

EXPOSE 4000

HEALTHCHECK --interval=30s --timeout=3s --start-period=15s --retries=3 \
  CMD wget -qO- http://127.0.0.1:4000/health || exit 1

CMD ["node", "dist/frontend/server/server.mjs"]
