rgs = {
  dev = {
    name     = "RG-dev"
    location = "centralindia"
  }
}

virtual_networks = {
  dev = {
    name                = "vnet-telco-dev"
    location            = "centralindia"
    resource_group_name = "RG-dev"
    address_space       = ["10.10.0.0/16"]
  }
}

subnets = {
  frontend = {
    name                 = "snet-telco-frontend-dev"
    resource_group_name  = "RG-dev"
    virtual_network_name = "vnet-telco-dev"
    address_prefixes     = ["10.10.1.0/24"]
  }
  backend = {
    name                 = "snet-telco-backend-dev"
    resource_group_name  = "RG-dev"
    virtual_network_name = "vnet-telco-dev"
    address_prefixes     = ["10.10.2.0/24"]
  }
  database = {
    name                 = "snet-telco-database-dev"
    resource_group_name  = "RG-dev"
    virtual_network_name = "vnet-telco-dev"
    address_prefixes     = ["10.10.3.0/24"]
  }
}

nsgs = {
  frontend = {
    name                = "nsg-telco-frontend-dev"
    location            = "centralindia"
    resource_group_name = "RG-dev"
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
    name                = "nsg-telco-backend-dev"
    location            = "centralindia"
    resource_group_name = "RG-dev"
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
        source_address_prefix      = "10.10.1.0/24"
        destination_address_prefix = "*"
      }
    }
  }
  database = {
    name                = "nsg-telco-database-dev"
    location            = "centralindia"
    resource_group_name = "RG-dev"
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
        source_address_prefix      = "10.10.2.0/24"
        destination_address_prefix = "*"
      }
    }
  }
}

public_ips = {
  frontend = {
    name                = "pip-telco-frontend-dev"
    location            = "centralindia"
    resource_group_name = "RG-dev"
    allocation_method   = "Static"
    sku                 = "Standard"
  }
  backend = {
    name                = "pip-telco-backend-dev"
    location            = "centralindia"
    resource_group_name = "RG-dev"
    allocation_method   = "Static"
    sku                 = "Standard"
  }
  database = {
    name                = "pip-telco-database-dev"
    location            = "centralindia"
    resource_group_name = "RG-dev"
    allocation_method   = "Static"
    sku                 = "Standard"
  }
}

vms = {
  frontend = {
    name                        = "vm-telco-frontend-dev"
    location                    = "centralindia"
    resource_group_name         = "RG-dev"
    virtual_network_name        = "vnet-telco-dev"
    network_interface_name      = "nic-telco-frontend-dev"
    subnet_name                 = "snet-telco-frontend-dev"
    network_security_group_name = "nsg-telco-frontend-dev"
    public_ip_name              = "pip-telco-frontend-dev"
    private_ip_address          = "10.10.1.10"
    admin_username              = "azureadmin"
    admin_password              = "Telco@9113#Dev"
    size                        = "Standard_D2als_v6"
  }
  backend = {
    name                        = "vm-telco-backend-dev"
    location                    = "centralindia"
    resource_group_name         = "RG-dev"
    virtual_network_name        = "vnet-telco-dev"
    network_interface_name      = "nic-telco-backend-dev"
    subnet_name                 = "snet-telco-backend-dev"
    network_security_group_name = "nsg-telco-backend-dev"
    public_ip_name              = "pip-telco-backend-dev"
    private_ip_address          = "10.10.2.10"
    admin_username              = "azureadmin"
    admin_password              = "Telco@9113#Dev"
    size                        = "Standard_D2als_v6"
  }
  database = {
    name                        = "vm-telco-database-dev"
    location                    = "centralindia"
    resource_group_name         = "RG-dev"
    virtual_network_name        = "vnet-telco-dev"
    network_interface_name      = "nic-telco-database-dev"
    subnet_name                 = "snet-telco-database-dev"
    network_security_group_name = "nsg-telco-database-dev"
    public_ip_name              = "pip-telco-database-dev"
    private_ip_address          = "10.10.3.10"
    admin_username              = "azureadmin"
    admin_password              = "Telco@9113#Dev"
    size                        = "Standard_D2als_v6"
  }
}
