ARG BIN=velero
ARG PKG=github.com/vmware-tanzu/velero
ARG BIN=restic

docker build -t velero:1.18-latest .
docker tag velero:1.18-latest ghcr.io/romeo0012/velero:1.18-latest
GHCR_TOKEN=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
echo $GHCR_TOKEN | docker login ghcr.io -u romeo0012 --password-stdin
#docker system prune -a
docker push ghcr.io/romeo0012/velero:1.18-latest
