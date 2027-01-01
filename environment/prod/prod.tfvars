rgs = {
  prod = {
    name     = "RG-prod"
    location = "centralindia"
  }
}

virtual_networks = {
  prod = {
    name                = "vnet-telco-prod"
    location            = "centralindia"
    resource_group_name = "RG-prod"
    address_space       = ["10.30.0.0/16"]
  }
}

subnets = {
  frontend = {
    name                 = "snet-telco-frontend-prod"
    resource_group_name  = "RG-prod"
    virtual_network_name = "vnet-telco-prod"
    address_prefixes     = ["10.30.1.0/24"]
  }
  backend = {
    name                 = "snet-telco-backend-prod"
    resource_group_name  = "RG-prod"
    virtual_network_name = "vnet-telco-prod"
    address_prefixes     = ["10.30.2.0/24"]
  }
  database = {
    name                 = "snet-telco-database-prod"
    resource_group_name  = "RG-prod"
    virtual_network_name = "vnet-telco-prod"
    address_prefixes     = ["10.30.3.0/24"]
  }
}

nsgs = {
  frontend = {
    name                = "nsg-telco-frontend-prod"
    location            = "centralindia"
    resource_group_name = "RG-prod"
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
    name                = "nsg-telco-backend-prod"
    location            = "centralindia"
    resource_group_name = "RG-prod"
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
        source_address_prefix      = "10.30.1.0/24"
        destination_address_prefix = "*"
      }
    }
  }
  database = {
    name                = "nsg-telco-database-prod"
    location            = "centralindia"
    resource_group_name = "RG-prod"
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
        source_address_prefix      = "10.30.2.0/24"
        destination_address_prefix = "*"
      }
    }
  }
}

public_ips = {
  frontend = {
    name                = "pip-telco-frontend-prod"
    location            = "centralindia"
    resource_group_name = "RG-prod"
    allocation_method   = "Static"
    sku                 = "Standard"
  }
  backend = {
    name                = "pip-telco-backend-prod"
    location            = "centralindia"
    resource_group_name = "RG-prod"
    allocation_method   = "Static"
    sku                 = "Standard"
  }
  database = {
    name                = "pip-telco-database-prod"
    location            = "centralindia"
    resource_group_name = "RG-prod"
    allocation_method   = "Static"
    sku                 = "Standard"
  }
}

vms = {
  frontend = {
    name                        = "vm-telco-frontend-prod"
    location                    = "centralindia"
    resource_group_name         = "RG-prod"
    virtual_network_name        = "vnet-telco-prod"
    network_interface_name      = "nic-telco-frontend-prod"
    subnet_name                 = "snet-telco-frontend-prod"
    network_security_group_name = "nsg-telco-frontend-prod"
    public_ip_name              = "pip-telco-frontend-prod"
    private_ip_address          = "10.30.1.10"
    admin_username              = "azureadmin"
    admin_password              = "Telco@9113#Prod"
    size                        = "Standard_D2als_v6"
  }
  backend = {
    name                        = "vm-telco-backend-prod"
    location                    = "centralindia"
    resource_group_name         = "RG-prod"
    virtual_network_name        = "vnet-telco-prod"
    network_interface_name      = "nic-telco-backend-prod"
    subnet_name                 = "snet-telco-backend-prod"
    network_security_group_name = "nsg-telco-backend-prod"
    public_ip_name              = "pip-telco-backend-prod"
    private_ip_address          = "10.30.2.10"
    admin_username              = "azureadmin"
    admin_password              = "Telco@9113#Prod"
    size                        = "Standard_D2als_v6"
  }
  database = {
    name                        = "vm-telco-database-prod"
    location                    = "centralindia"
    resource_group_name         = "RG-prod"
    virtual_network_name        = "vnet-telco-prod"
    network_interface_name      = "nic-telco-database-prod"
    subnet_name                 = "snet-telco-database-prod"
    network_security_group_name = "nsg-telco-database-prod"
    public_ip_name              = "pip-telco-database-prod"
    private_ip_address          = "10.30.3.10"
    admin_username              = "azureadmin"
    admin_password              = "Telco@9113#Prod"
    size                        = "Standard_D2als_v6"
  }
}
