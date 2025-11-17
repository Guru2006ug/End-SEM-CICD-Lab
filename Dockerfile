# Multi-stage Dockerfile for building a Vite + React app and serving it with nginx
FROM node:20-alpine AS build
WORKDIR /app

# Install dependencies using package-lock if present
COPY package*.json ./
RUN npm ci --prefer-offline --no-audit --no-fund

# Copy source and build
COPY . .
RUN npm run build

FROM nginx:stable-alpine
# Remove default nginx static content
RUN rm -rf /usr/share/nginx/html/*

# Copy built assets from the build stage
COPY --from=build /app/dist /usr/share/nginx/html

# Add nginx configuration for single-page-app fallback
COPY nginx.conf /etc/nginx/conf.d/default.conf

# Expose port 80 and run nginx
EXPOSE 80
CMD ["nginx", "-g", "daemon off;"]
