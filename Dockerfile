# Stage 1: Build
FROM golang:1.25-alpine AS builder

WORKDIR /app

# Install ca-certificates for HTTPS and git for private modules
RUN apk add --no-cache ca-certificates git

# Cache dependencies - copy go.mod/go.sum first
COPY go.mod go.sum ./
RUN go mod download

# Copy source and build
COPY . .
RUN CGO_ENABLED=0 GOOS=linux go build -trimpath -ldflags="-s -w" -o server .

# Stage 2: Runtime
FROM alpine:3.20

WORKDIR /app

# Install ca-certificates for HTTPS calls and tzdata for timezone support
RUN apk --no-cache add ca-certificates tzdata

# Create non-root user for security
RUN addgroup -S appgroup && adduser -S appuser -G appgroup
USER appuser

# Copy binary from builder
COPY --from=builder /app/server .

ENTRYPOINT ["./server"]
