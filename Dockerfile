ARG GO_VERSION=1
ARG TAILWIND_VERSION=v4.3.5

FROM golang:${GO_VERSION}-bookworm AS css
ARG TAILWIND_VERSION
ARG TARGETARCH

WORKDIR /usr/src/app
RUN case "${TARGETARCH}" in \
      amd64) arch=x64 ;; \
      arm64) arch=arm64 ;; \
      *) echo "unsupported arch: ${TARGETARCH}" >&2; exit 1 ;; \
    esac && \
    curl -fsSL -o /usr/local/bin/tailwindcss \
      "https://github.com/tailwindlabs/tailwindcss/releases/download/${TAILWIND_VERSION}/tailwindcss-linux-${arch}" && \
    chmod +x /usr/local/bin/tailwindcss
COPY . .
RUN tailwindcss -i ./views/style/input.css -o ./static/output.css --minify

FROM golang:${GO_VERSION}-bookworm AS builder

WORKDIR /usr/src/app
COPY go.mod go.sum ./
RUN go mod download && go mod verify
COPY . .
RUN CGO_ENABLED=0 go build -v -o /run-app ./cmd/web/

FROM gcr.io/distroless/static-debian13

WORKDIR /app
COPY --from=builder /run-app /usr/local/bin/run-app
COPY --from=builder /usr/src/app/static ./static
COPY --from=css /usr/src/app/static/output.css ./static/output.css
CMD ["/usr/local/bin/run-app"]
