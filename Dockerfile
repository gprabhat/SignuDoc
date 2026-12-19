# Self-hosting image for SignuDoc (not part of upstream).
FROM node:24-slim
WORKDIR /app
ENV NEXT_TELEMETRY_DISABLED=1
COPY package.json package-lock.json ./
RUN npm ci
COPY . .
RUN npm run build
ENV NODE_ENV=production \
    PORT=3000 \
    HOSTNAME=0.0.0.0 \
    STORAGE_DRIVER=local \
    STORAGE_LOCAL_DIR=/data/storage
RUN mkdir -p /data/storage && chown -R node:node /data /app
USER node
EXPOSE 3000
# Apply new migrations on every start, then serve.
CMD ["sh", "-c", "node db/migrate.mjs && npm run start"]
