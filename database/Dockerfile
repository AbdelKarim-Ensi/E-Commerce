# AJOUT : image one-shot qui applique les migrations Prisma
FROM node:22-alpine
WORKDIR /app
RUN apk add --no-cache openssl
COPY package*.json ./
RUN npm ci --omit=dev && npm cache clean --force
COPY prisma ./prisma
USER node
CMD ["npx", "prisma", "migrate", "deploy"]
