# Estágio 1: Build (A fábrica)
FROM golang:1.24 AS builder

WORKDIR /app

# Copia os gerenciadores de dependência primeiro para aproveitar o cache de camadas do Docker
COPY go.mod go.sum ./
RUN go mod download

# Copia o resto do código da aplicação
COPY . .

# Compila o binário de forma estática (sem dependências externas de C)
RUN CGO_ENABLED=0 GOOS=linux GOARCH=amd64 go build -o saudacoes-aleatorias .

# Estágio 2: Produção (O produto final limpo)
FROM alpine:latest

# Instala certificados SSL (necessário se a sua API fizer requisições externas)
RUN apk --no-cache add ca-certificates tzdata

WORKDIR /app

# Copia ESTTRITAMENTE o binário do estágio anterior
COPY --from=builder /app/saudacoes-aleatorias .

COPY --from=builder /app/database ./database
COPY --from=builder /app/.envrc ./.envrc

# Opcional: Documenta a porta (geralmente 8080 para aplicações web Go, ajuste se necessário)
EXPOSE 8080

# Executa o binário
CMD ["./saudacoes-aleatorias"]