# Estágio 1: Build (A fábrica)
FROM golang:1.24 AS builder
WORKDIR /app

# Baixa as dependências primeiro
COPY go.mod go.sum ./
RUN go mod download

# Copia o código fonte
COPY . .

# Compila o binário (Removido o CGO_ENABLED=0 para permitir compilação do SQLite)
RUN go build -o saudacoes-aleatorias .

# Estágio 2: Produção (O ambiente compatível)
# Usamos o Debian Slim para ter a mesma biblioteca base (glibc) do construtor
FROM debian:bookworm-slim

# Instala certificados SSL nativos do Debian
RUN apt-get update && apt-get install -y ca-certificates && rm -rf /var/lib/apt/lists/*

WORKDIR /app

# Copia o binário e os arquivos de configuração
COPY --from=builder /app/saudacoes-aleatorias .
COPY --from=builder /app/database ./database
COPY --from=builder /app/.envrc ./.envrc

EXPOSE 8080

CMD ["./saudacoes-aleatorias"]