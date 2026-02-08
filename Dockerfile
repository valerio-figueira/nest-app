# Stage 1: Build
FROM public.ecr.aws/docker/library/node:22-alpine AS builder
WORKDIR /app
COPY package*.json ./
RUN npm install
COPY . .
RUN npm run build

# Stage 2: Run
FROM public.ecr.aws/docker/library/node:22-alpine
WORKDIR /app
ENV NODE_ENV=production

# Copia apenas o necessário para as dependências de prod
COPY package*.json ./
# Omitindo devDependencies para a imagem ficar minúscula
RUN npm install --omit=dev 

# Copia o código compilado do builder
COPY --from=builder /app/dist ./dist

# Segurança: troca para o usuário node
RUN chown -R node:node /app
USER node

EXPOSE 3000

CMD ["node", "dist/main"]
