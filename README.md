## Node.js server to handle content negotiation for the OSLC website.

[![Go](https://github.com/oslc-op/website-content-negotiation/actions/workflows/golang.yml/badge.svg?branch=master)](https://github.com/oslc-op/website-content-negotiation/actions/workflows/golang.yml)
[![Discourse status](https://img.shields.io/discourse/https/meta.discourse.org/status.svg)](https://forum.open-services.net/)

## Getting started

First, [install Go.](https://go.dev/dl/)

Then, if necessary, adjust `config/conneg.yml` to point to your local copy of https://github.com/oslc-op/website/tree/master/content/ns

Finally, run:

```sh
cd connego
go run ./main.go
```

## Deployment

### Manual (systemd service on the server)

Run from the repository root (the previous version of this section changed into
`connego/` twice — the second `cd connego` fails):

```sh
cd ~/workspace/oslc-site-content-negotiation
git checkout master
git pull
cd connego
go build -o connego main.go
sudo systemctl daemon-reload
sudo systemctl restart connego
sudo systemctl enable connego
sudo systemctl status connego
```

### Container image (GHCR)

Every push to the default branch touching `connego/`, `config/` or the
Dockerfile, and every published release, builds and pushes a scratch-based
image to `ghcr.io/oslc-op/connego` (tag `latest` on the default branch,
semver tags on releases). The image contains only the static binary
(`CGO_ENABLED=0`) and `config/conneg.yml` — no base image.

Run it (example with rootless Podman; the namespace files are mounted
read-only at the same absolute path so `base_dir` in `conneg.yml` keeps
working unchanged):

```sh
podman run -d --name connego \
  -e CONNEGO_LISTEN=0.0.0.0:3000 \
  -p 127.0.0.1:3000:3000 \
  -v /var/www/oslc.co/public/ns:/var/www/oslc.co/public/ns:ro \
  ghcr.io/oslc-op/connego:latest
```

`CONNEGO_LISTEN` defaults to `127.0.0.1:3000` (the historical behavior);
a container needs `0.0.0.0:3000` for published ports to reach the server.

## Testing

To test the prod endpoint:

    ./test.sh -p

To test the local endpoint:

    ./test.sh
