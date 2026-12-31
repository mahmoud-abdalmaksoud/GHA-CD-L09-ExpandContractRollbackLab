FROM node:22-alpine AS build
WORKDIR /app

COPY src/ticketflow-web/package.json ./
RUN npm install --no-audit --no-fund

COPY src/ticketflow-web/ ./
RUN npm run build

FROM nginx:1.27-alpine AS runtime
COPY src/ticketflow-web/nginx.conf /etc/nginx/conf.d/default.conf
COPY --from=build /app/dist/ticketflow-web/browser /usr/share/nginx/html
RUN mkdir -p /app/config
COPY src/ticketflow-web/public/assets/config.json /app/config/config.json
EXPOSE 80
CMD ["nginx", "-g", "daemon off;"]
