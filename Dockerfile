FROM node:20
WORKDIR /app
COPY package*.json ./
COPY server/ server/
COPY public/ public/
RUN npm install
EXPOSE 3000
CMD ["node", "server.js"]

