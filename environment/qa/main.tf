module "resource_group" {
  source = "../../modules/azurerm_resource_group"
  rgs    = var.rgs
}

module "virtual_network" {
  source           = "../../modules/azurerm_virtual_network"
  depends_on       = [module.resource_group]
  virtual_networks = var.virtual_networks
}

module "subnet" {
  source     = "../../modules/azurerm_subnet"
  depends_on = [module.virtual_network]
  subnets    = var.subnets
}

module "nsg" {
  source     = "../../modules/azurerm_network_security_group"
  depends_on = [module.resource_group]
  nsgs       = var.nsgs
}

module "public_ip" {
  source     = "../../modules/azurerm_public_ip"
  depends_on = [module.resource_group]
  public_ips = var.public_ips
}

module "linux_vm" {
  source     = "../../modules/azurerm_linux_virtual_machine"
  depends_on = [module.subnet, module.nsg, module.public_ip]
  vms        = var.vms
}
