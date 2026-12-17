FROM node:20-slim
WORKDIR /app
COPY server/package*.json server/
COPY server/ server/
COPY public/ public/
WORKDIR /app/server
RUN npm install
EXPOSE 3000
CMD ["node", "server.js"]
