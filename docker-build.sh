docker build -t velero:latest .
docker tag velero:latest ghcr.io/romeo0012/velero:latest
GHCR_TOKEN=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
echo $GHCR_TOKEN | docker login ghcr.io -u romeo0012 --password-stdin
#docker system prune -a
docker push ghcr.io/romeo0012/velero:latest
