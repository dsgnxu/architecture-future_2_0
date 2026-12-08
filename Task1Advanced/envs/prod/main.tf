module "vm" {
  source = "../../modules/vm"

  name           = var.vm_name
  zone           = var.zone
  cores          = var.cores
  memory         = var.memory
  core_fraction  = var.core_fraction
  disk_size      = var.disk_size
  disk_type      = var.disk_type
  subnet_id      = var.subnet_id
  ssh_public_key = var.ssh_public_key
  ssh_user       = var.ssh_user
  image_family   = var.image_family
  nat            = var.nat
  labels         = var.labels
}
