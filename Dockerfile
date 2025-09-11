FROM node:18-alpine

WORKDIR /app
ENV NODE_ENV=production

# Copie tout le projet
COPY . .

# Installe les deps seulement si package.json existe
RUN if [ -f package.json ]; then \
      if [ -f package-lock.json ]; then npm ci --omit=dev; \
      else npm install --omit=dev; fi; \
    else echo "No package.json found, skipping npm install"; fi

# Crée un user non-root (optionnel mais recommandé)
RUN addgroup -g 1001 -S nodejs && adduser -S nodejs -u 1001 && chown -R nodejs:nodejs /app
USER nodejs

EXPOSE 3000
CMD ["node", "index.js"]
