
# Velero CLI (v1.18.0)
curl -LO https://github.com/vmware-tanzu/velero/releases/download/v1.18.0/velero-v1.18.0-linux-amd64.tar.gz

# Credentials file (AWS příklad)
cat > credentials-velero <<EOF
[default]
aws_access_key_id = GHLZM37198DGB3M8V7TI
aws_secret_access_key = nd_T_yxdL9b4uYSYQbPpglqExh9aYiJv57Ib8R_E
EOF

elero install \
  --image velero/velero:v1.18.0 \
  --provider aws \
  --plugins velero/velero-plugin-for-aws:v1.14.0 \
  --bucket int000003 \
  --secret-file ./credentials-velero \
  --backup-location-config region=eu-central-1,s3Url=https://s3-prg-1.dc.t-mobile.cz,s3ForcePathStyle=true,checksumAlgorithm="" \
  --snapshot-location-config region=eu-central-1 \
  --use-volume-snapshots=true \
  --use-node-agent=true \
  --default-volumes-to-fs-backup=true

s3Url=https://s3-prg-1.dc.t-mobile.cz      ✅ Custom endpoint
s3ForcePathStyle=true                      ✅ Bucket path style
checksumAlgorithm=""                       ✅ T-Mobile S3 fix
use-volume-snapshots=true                  ✅ Včetně CSI (node-agent backup)
default-volumes-to-fs-backup=true          ✅ Včetně pod volumes

openssl s_client -connect s3-prg-1.dc.t-mobile.cz:443 -showcerts </dev/null | openssl x509 -outform PEM > t-mobile-ca.crt
kubectl create configmap t-mobile-ca --from-file=t-mobile-ca.crt -n velero

kubectl -n velero delete backupstoragelocation default --ignore-not-found=true
velero backup-location create t-cloud \
  --provider aws \
  --bucket int000003 \
  --config s3Url=https://s3-prg-1.dc.t-mobile.cz,s3ForcePathStyle=true,insecureSkipTLSVerify=true,checksumAlgorithm="" \
  --default
velero backup-location get

aws s3 ls s3://int000003 --recursive --no-verify-ssl --endpoint https://s3-prg-1.dc.t-mobile.cz 2>/dev/null
aws s3 rm s3://int000003/backups/ --recursive   --endpoint-url https://s3-prg-1.dc.t-mobile.cz   --no-verify-ssl
velero backup create t-cloud-full \
  --storage-location t-cloud \
  --default-volumes-to-fs-backup=true
watch velero backup describe t-cloud-full --cacert ./t-mobile-ca.crt
kubectl get podvolumebackup -n velero
kubectl logs -n velero ds/node-agent -f
velero backup logs t-cloud-full --cacert ./t-mobile-ca.crt

velero backup get
velero backup delete bucket-test2 --confirm --cacert ./t-mobile-ca.crt
kubectl -n velero delete backup bucket-test2 # force delete z důvodu nekompletního odstranění z S3 (nefunguje `velero backup delete` kvůli SSL chybě)
- Backup CR: označen k odstranění
- S3 data: Kopia repo automaticky vyčistí (1-5 minut)
- Status: zmizí z `velero backup get`
