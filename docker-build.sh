git checkout v1.15.2
export REGISTRY=ghcr.io/romeo0012
export VERSION=v1.15.2
make container

GHCR_TOKEN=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
echo $GHCR_TOKEN | docker login ghcr.io -u romeo0012 --password-stdin
#docker system prune -a
docker push ghcr.io/romeo0012/velero:v1.15.2
