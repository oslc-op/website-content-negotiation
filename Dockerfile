# syntax=docker/dockerfile:1
# Scratch-based image for the OSLC content-negotiation server (connego).
# Static Go binary only — no base image, so no base-image CVE/update cadence.
# Build context: repository root (needs connego/ and config/).

FROM golang:1.27 AS build
WORKDIR /src/connego
COPY connego/go.mod connego/go.sum ./
RUN go mod download
COPY connego/main.go ./
ARG TARGETOS TARGETARCH
RUN CGO_ENABLED=0 GOOS=${TARGETOS} GOARCH=${TARGETARCH} go build -o /out/connego main.go

FROM scratch
WORKDIR /app/connego
COPY --from=build /out/connego /app/connego/connego
COPY config/conneg.yml /app/config/conneg.yml
# Runtime: mount the OSLC namespace files read-only at the same absolute path
# so base_dir in conneg.yml keeps working unchanged:
#   -v /var/www/oslc.co/public/ns:/var/www/oslc.co/public/ns:ro
# main.go listens on 127.0.0.1:3000 by default; set CONNEGO_LISTEN=0.0.0.0:3000
# in the container so published ports reach the server (see main.go in this PR).
ENTRYPOINT ["/app/connego/connego"]
