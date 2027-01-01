rgs = {
  qa = {
    name     = "RG-qa"
    location = "centralindia"
  }
}

virtual_networks = {
  qa = {
    name                = "vnet-telco-qa"
    location            = "centralindia"
    resource_group_name = "RG-qa"
    address_space       = ["10.20.0.0/16"]
  }
}

subnets = {
  frontend = {
    name                 = "snet-telco-frontend-qa"
    resource_group_name  = "RG-qa"
    virtual_network_name = "vnet-telco-qa"
    address_prefixes     = ["10.20.1.0/24"]
  }
  backend = {
    name                 = "snet-telco-backend-qa"
    resource_group_name  = "RG-qa"
    virtual_network_name = "vnet-telco-qa"
    address_prefixes     = ["10.20.2.0/24"]
  }
  database = {
    name                 = "snet-telco-database-qa"
    resource_group_name  = "RG-qa"
    virtual_network_name = "vnet-telco-qa"
    address_prefixes     = ["10.20.3.0/24"]
  }
}

nsgs = {
  frontend = {
    name                = "nsg-telco-frontend-qa"
    location            = "centralindia"
    resource_group_name = "RG-qa"
    security_rules = {
      allow_ssh = {
        priority                   = 100
        direction                  = "Inbound"
        access                     = "Allow"
        protocol                   = "Tcp"
        source_port_range          = "*"
        destination_port_range     = "22"
        source_address_prefix      = "*"
        destination_address_prefix = "*"
      }
      allow_http = {
        priority                   = 110
        direction                  = "Inbound"
        access                     = "Allow"
        protocol                   = "Tcp"
        source_port_range          = "*"
        destination_port_range     = "80"
        source_address_prefix      = "*"
        destination_address_prefix = "*"
      }
      allow_https = {
        priority                   = 120
        direction                  = "Inbound"
        access                     = "Allow"
        protocol                   = "Tcp"
        source_port_range          = "*"
        destination_port_range     = "443"
        source_address_prefix      = "*"
        destination_address_prefix = "*"
      }
    }
  }
  backend = {
    name                = "nsg-telco-backend-qa"
    location            = "centralindia"
    resource_group_name = "RG-qa"
    security_rules = {
      allow_ssh = {
        priority                   = 100
        direction                  = "Inbound"
        access                     = "Allow"
        protocol                   = "Tcp"
        source_port_range          = "*"
        destination_port_range     = "22"
        source_address_prefix      = "*"
        destination_address_prefix = "*"
      }
      allow_api_from_frontend = {
        priority                   = 110
        direction                  = "Inbound"
        access                     = "Allow"
        protocol                   = "Tcp"
        source_port_range          = "*"
        destination_port_range     = "8000"
        source_address_prefix      = "10.20.1.0/24"
        destination_address_prefix = "*"
      }
    }
  }
  database = {
    name                = "nsg-telco-database-qa"
    location            = "centralindia"
    resource_group_name = "RG-qa"
    security_rules = {
      allow_ssh = {
        priority                   = 100
        direction                  = "Inbound"
        access                     = "Allow"
        protocol                   = "Tcp"
        source_port_range          = "*"
        destination_port_range     = "22"
        source_address_prefix      = "*"
        destination_address_prefix = "*"
      }
      allow_postgres_from_backend = {
        priority                   = 110
        direction                  = "Inbound"
        access                     = "Allow"
        protocol                   = "Tcp"
        source_port_range          = "*"
        destination_port_range     = "5432"
        source_address_prefix      = "10.20.2.0/24"
        destination_address_prefix = "*"
      }
    }
  }
}

public_ips = {
  frontend = {
    name                = "pip-telco-frontend-qa"
    location            = "centralindia"
    resource_group_name = "RG-qa"
    allocation_method   = "Static"
    sku                 = "Standard"
  }
  backend = {
    name                = "pip-telco-backend-qa"
    location            = "centralindia"
    resource_group_name = "RG-qa"
    allocation_method   = "Static"
    sku                 = "Standard"
  }
  database = {
    name                = "pip-telco-database-qa"
    location            = "centralindia"
    resource_group_name = "RG-qa"
    allocation_method   = "Static"
    sku                 = "Standard"
  }
}

vms = {
  frontend = {
    name                        = "vm-telco-frontend-qa"
    location                    = "centralindia"
    resource_group_name         = "RG-qa"
    virtual_network_name        = "vnet-telco-qa"
    network_interface_name      = "nic-telco-frontend-qa"
    subnet_name                 = "snet-telco-frontend-qa"
    network_security_group_name = "nsg-telco-frontend-qa"
    public_ip_name              = "pip-telco-frontend-qa"
    private_ip_address          = "10.20.1.10"
    admin_username              = "azureadmin"
    admin_password              = "Telco@9113#Qa1"
    size                        = "Standard_D2als_v6"
  }
  backend = {
    name                        = "vm-telco-backend-qa"
    location                    = "centralindia"
    resource_group_name         = "RG-qa"
    virtual_network_name        = "vnet-telco-qa"
    network_interface_name      = "nic-telco-backend-qa"
    subnet_name                 = "snet-telco-backend-qa"
    network_security_group_name = "nsg-telco-backend-qa"
    public_ip_name              = "pip-telco-backend-qa"
    private_ip_address          = "10.20.2.10"
    admin_username              = "azureadmin"
    admin_password              = "Telco@9113#Qa1"
    size                        = "Standard_D2als_v6"
  }
  database = {
    name                        = "vm-telco-database-qa"
    location                    = "centralindia"
    resource_group_name         = "RG-qa"
    virtual_network_name        = "vnet-telco-qa"
    network_interface_name      = "nic-telco-database-qa"
    subnet_name                 = "snet-telco-database-qa"
    network_security_group_name = "nsg-telco-database-qa"
    public_ip_name              = "pip-telco-database-qa"
    private_ip_address          = "10.20.3.10"
    admin_username              = "azureadmin"
    admin_password              = "Telco@9113#Qa1"
    size                        = "Standard_D2als_v6"
  }
}
