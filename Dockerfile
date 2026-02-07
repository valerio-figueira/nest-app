# Stage 1: Build
FROM node:22-alpine AS builder
WORKDIR /app

# Copia apenas o necessário para instalar dependências
COPY package*.json ./
RUN npm install

# Copia o código e builda
COPY . .
RUN npm run build

# Stage 2: Run (Imagem final enxuta)
FROM node:22-alpine
WORKDIR /app

# Define ambiente de produção
ENV NODE_ENV=production

# Copia apenas os arquivos de dependência novamente para instalar só o essencial
COPY package*.json ./

# Instala apenas dependências de produção (ignora devDependencies)
# Isso reduz drasticamente o tamanho da imagem
RUN npm install --only=production

# Copia o build do estágio anterior
COPY --from=builder /app/dist ./dist

# Garante que a pasta app pertence ao usuário 'node' (segurança)
RUN chown -R node:node /app
USER node

EXPOSE 3000

# Boa prática: Usar o script de prod do package.json ou o comando direto
CMD ["node", "dist/main"]
