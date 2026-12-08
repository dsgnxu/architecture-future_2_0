#!/usr/bin/env bash
# Локальный init Task2 с remote S3 backend (Yandex Object Storage).
# НЕ вставляй AWS_ACCESS_KEY_ID="..." — нужны реальные key_id/secret.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
DEV="$ROOT/envs/dev"
cd "$DEV"

if [[ -z "${AWS_ACCESS_KEY_ID:-}" || "${AWS_ACCESS_KEY_ID}" == "..." ]]; then
  echo "Сначала создай static key и экспортируй РЕАЛЬНЫЕ значения:"
  echo "  yc iam access-key create --service-account-name my-robot"
  echo "  export AWS_ACCESS_KEY_ID=\"<key_id из вывода>\""
  echo "  export AWS_SECRET_ACCESS_KEY=\"<secret из вывода>\""
  exit 1
fi

if [[ -z "${AWS_SECRET_ACCESS_KEY:-}" || "${AWS_SECRET_ACCESS_KEY}" == "..." ]]; then
  echo "AWS_SECRET_ACCESS_KEY пустой или плейсхолдер '...'"
  exit 1
fi

export YC_TOKEN="${YC_TOKEN:-$(yc iam create-token)}"
export YC_CLOUD_ID="${YC_CLOUD_ID:-$(yc config get cloud-id)}"
export YC_FOLDER_ID="${YC_FOLDER_ID:-$(yc config get folder-id)}"

[[ -f backend.hcl ]] || cp backend.hcl.example backend.hcl
[[ -f dev.tfvars ]] || { echo "Создай envs/dev/dev.tfvars (см. example)"; exit 1; }

rm -rf .terraform
terraform init -reconfigure \
  -backend-config=backend.hcl \
  -backend-config="access_key=${AWS_ACCESS_KEY_ID}" \
  -backend-config="secret_key=${AWS_SECRET_ACCESS_KEY}"

echo
echo "OK: backend s3. Дальше: terraform plan -var-file=dev.tfvars"
terraform plan -var-file=dev.tfvars
