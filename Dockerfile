FROM node:18-alpine

# Setăm folderul de lucru
WORKDIR /app

# Copiem dependențele și le instalăm
COPY package.json .
RUN npm install

# Copiem restul codului
COPY . .

# Expunem portul 3000
EXPOSE 3000

# Pornim serverul
CMD ["npm", "start"]