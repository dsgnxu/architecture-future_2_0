# Task1Advanced — модульная инфраструктура для нескольких сред

## Параметры модуля `modules/vm`

| Переменная | Описание |
| --- | --- |
| `name` | Имя ВМ |
| `zone` | Зона (`ru-central1-a` по умолчанию) |
| `cores` | Число ядер |
| `memory` | RAM, ГБ |
| `disk_size` | Размер загрузочного диска, ГБ |
| `disk_type` | `network-hdd` / `network-ssd` |
| `subnet_id` | ID подсети |
| `ssh_public_key` | Публичный SSH-ключ |
| `ssh_user` | Пользователь для metadata (`ubuntu`) |
| `image_family` | Семейство образа (`ubuntu-2204-lts`) |
| `nat` | Публичный IP |
| `labels` | Метки |

### Outputs модуля

| Output | Описание |
| --- | --- |
| `instance_id` | ID ВМ |
| `instance_name` | Имя ВМ |
| `fqdn` | FQDN |
| `internal_ip` | Внутренний IP |
| `external_ip` | Публичный IP |
| `disk_id` | ID диска |
| `zone` | Зона |

## Конфигурации окружений

| Env | cores | memory | disk | disk_type |
| --- | ---: | ---: | ---: | --- |
| `dev` | 2 | 2 | 20 | network-hdd |
| `stage` | 2 | 4 | 40 | network-ssd |
| `prod` | 4 | 8 | 80 | network-ssd |

Параметры лежат в `envs/<env>/<env>.tfvars`. Перед `apply` подставьте реальные `subnet_id` и `ssh_public_key`.

```bash
export YC_TOKEN="$(yc iam create-token)"
export YC_CLOUD_ID="<cloud_id>"
export YC_FOLDER_ID="<folder_id>"
```

`subnet_id` можно взять так:

```bash
yc vpc subnet list
```

## Запуск для окружения

Из каталога нужного окружения:

```bash
cd Task1Advanced/envs/dev
terraform init
terraform plan  -var-file=dev.tfvars
terraform apply -var-file=dev.tfvars
```

Уничтожение ресурсов:

```bash
terraform destroy -var-file=<env>.tfvars
```