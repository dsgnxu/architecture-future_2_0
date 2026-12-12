# Task2Advanced — CI/CD и удалённое состояние

Terraform с remote backend в **Yandex Object Storage** (S3 API) и пайплайн **GitHub Actions**: `init` → `plan` → `apply` (ручной approve).

## Подготовка backend в Yandex Cloud

1. Создайте бакет:

```bash
yc storage bucket create --name future20-tfstate --default-storage-class standard --max-size 1073741824
```

2. Создайте статический ключ доступа сервисного аккаунта с ролью `storage.editor` на бакет:

```bash
yc iam access-key create --service-account-name <sa-name>
# Access Key ID → AWS_ACCESS_KEY_ID
# Secret          → AWS_SECRET_ACCESS_KEY
```

3. Скопируйте конфиг backend:

```bash
cd Task2Advanced/envs/dev
cp backend.hcl.example backend.hcl
# отредактируйте bucket / key при необходимости
# Важно: workspace_key_prefix = "workspaces" — иначе YC Object Storage
# отвечает 400 на ListObjects с дефолтным префиксом "env:"
```

4. Задайте credentials:

```bash
export AWS_ACCESS_KEY_ID="<access_key>"
export AWS_SECRET_ACCESS_KEY="<secret_key>"
export YC_TOKEN="$(yc iam create-token)"
export YC_CLOUD_ID="<cloud_id>"
export YC_FOLDER_ID="<folder_id>"
```

## Локальный запуск

```bash
cd Task2Advanced/envs/dev
cp dev.tfvars.example dev.tfvars
# заполните subnet_id и ssh_public_key

terraform init -backend-config=backend.hcl
terraform validate
terraform plan  -var-file=dev.tfvars
terraform apply -var-file=dev.tfvars
```

Проверка, что state удалённый:

```bash
terraform state pull | head
# локального terraform.tfstate быть не должно (или только backend-stub)
ls -la terraform.tfstate 2>/dev/null || echo "local state absent — OK"
```

## GitHub Actions

### Jobs

| Job | Когда | Что делает |
| --- | --- | --- |
| `plan` | push/PR по `Task2Advanced/**`, или `workflow_dispatch` + `plan` | `init` → `validate` → `plan -out=tfplan`, артефакт |
| `apply` | только `workflow_dispatch` + `apply` | environment **`production`** (required reviewers) → `plan` → `apply tfplan` |

### Секреты репозитория

| Secret | Назначение |
| --- | --- |
| `YC_TOKEN` | OAuth/IAM токен провайдера Yandex |
| `YC_CLOUD_ID` | Cloud ID |
| `YC_FOLDER_ID` | Folder ID |
| `AWS_ACCESS_KEY_ID` | Статический ключ Object Storage |
| `AWS_SECRET_ACCESS_KEY` | Секрет Object Storage |
| `TF_BACKEND_BUCKET` | Имя бакета state |
| `TF_BACKEND_KEY` | Ключ объекта state (например `task2/dev/terraform.tfstate`) |
| `TF_VAR_subnet_id` | ID подсети |
| `TF_VAR_ssh_public_key` | Публичный SSH-ключ |

### Environment `production`

Settings → Environments → `production` → включите **Required reviewers**.  
Так `apply` ждёт ручного approve (аналог «кнопки» из ТЗ).

### Запуск apply

Actions → **Task2 Terraform** → Run workflow → action = `apply` → после approve environment.

## Модель безопасности

- Ключи и токены только в GitHub Secrets / локальном окружении, не в git
- `apply` изолирован от автоматического push/PR
- Working directory ограничен `Task2Advanced/envs/dev`
- Remote state в Object Storage; коллаборация и блокировки через S3 backend
- Plan сохраняется артефактом для аудита изменений перед apply

