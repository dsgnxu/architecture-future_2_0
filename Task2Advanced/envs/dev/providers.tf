terraform {
  required_version = ">= 1.5.0"

  required_providers {
    yandex = {
      source  = "yandex-cloud/yandex"
      version = "~> 0.140"
    }
  }

  # Параметры бакета передаются через:
  #   terraform init -backend-config=backend.hcl
  # Секреты S3 (статический ключ YC) — только из окружения:
  #   AWS_ACCESS_KEY_ID / AWS_SECRET_ACCESS_KEY
  backend "s3" {}
}

provider "yandex" {
  # YC_TOKEN / YC_SERVICE_ACCOUNT_KEY_FILE, YC_CLOUD_ID, YC_FOLDER_ID
  zone = var.zone
}
