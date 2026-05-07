# stage1 Frontend builder
FROM node:20-alpine as Frontend_builder

WORKDIR /app

COPY ./Frontend/package*.json /app
RUN npm install
COPY ./Frontend /app

RUN npm run build

# stage2 Backend builder
FROM node:20-alpine as Backend_builder

WORKDIR /app

COPY ./Backend/package*.json /app
RUN npm install
COPY ./Backend /app

COPY --from=Frontend_builder /app/dist /app/public

CMD ["node", "server.js"]