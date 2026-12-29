# One image: the server, which also serves the web app.
FROM node:24-alpine AS web
WORKDIR /app/web
COPY web/package.json web/yarn.lock ./
RUN corepack enable && yarn install --frozen-lockfile --non-interactive
COPY web/ ./
ARG VITE_APP_NAME="Store Manager"
ARG VITE_APP_URL=""
# The app and the server share one address, so the app is told none.
ENV VITE_API_URL="" VITE_APP_NAME=$VITE_APP_NAME VITE_APP_URL=$VITE_APP_URL
RUN yarn build

FROM oven/bun:1.4.3
WORKDIR /app/backend
COPY backend/package.json backend/bun.lock ./
RUN bun install --frozen-lockfile --production
COPY backend/ ./
COPY --from=web /app/web/dist /app/web/dist
ENV NODE_ENV=production PORT=3000 WEB_DIR=/app/web/dist UPLOAD_DIR=/data/uploads
EXPOSE 3000
CMD ["bun", "run", "index.ts"]
