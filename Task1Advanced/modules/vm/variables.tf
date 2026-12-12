variable "name" {
  description = "Имя виртуальной машины"
  type        = string
}

variable "zone" {
  description = "Зона доступности Yandex Cloud"
  type        = string
  default     = "ru-central1-a"
}

variable "cores" {
  description = "Количество ядер CPU"
  type        = number
}

variable "memory" {
  description = "Объём RAM в ГБ"
  type        = number
}

variable "core_fraction" {
  description = "Гарантированная доля vCPU (проценты)"
  type        = number
  default     = 100
}

variable "disk_size" {
  description = "Размер загрузочного диска в ГБ"
  type        = number
}

variable "disk_type" {
  description = "Тип диска (network-hdd / network-ssd)"
  type        = string
  default     = "network-ssd"
}

variable "subnet_id" {
  description = "ID подсети для сетевого интерфейса ВМ"
  type        = string
}

variable "ssh_public_key" {
  description = "Публичный SSH-ключ (содержимое *.pub)"
  type        = string
  sensitive   = true
}

variable "ssh_user" {
  description = "Имя пользователя для SSH-ключа в metadata"
  type        = string
  default     = "ubuntu"
}

variable "image_family" {
  description = "Семейство образа ОС"
  type        = string
  default     = "ubuntu-2204-lts"
}

variable "nat" {
  description = "Выдавать публичный IP (NAT)"
  type        = bool
  default     = true
}

variable "platform_id" {
  description = "Платформа вычислительных ресурсов"
  type        = string
  default     = "standard-v3"
}

variable "labels" {
  description = "Метки ресурса"
  type        = map(string)
  default     = {}
}
