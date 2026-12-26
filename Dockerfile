FROM golang:1.23-alpine AS build
WORKDIR /src
COPY . .
RUN CGO_ENABLED=0 go build -trimpath -ldflags="-s -w" -o /reloc .
FROM alpine:3.20
RUN apk add --no-cache ca-certificates
COPY --from=build /reloc /usr/local/bin/reloc
ENV RELOC_ONLY_INTERCEPT=1
CMD ["sh","-c","exec reloc -addr 0.0.0.0:8463 -ui 0.0.0.0:${PORT:-8464} -state /tmp/reloc-state.json"]
