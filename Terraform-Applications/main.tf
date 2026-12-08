terraform {
  required_version = ">= 1.3.0"
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = ">= 3.80.0, < 5.0.0"
    }
  }
}

provider "azurerm" {
  features {}
}

# 1. Resource Group
resource "azurerm_resource_group" "rg" {
  name     = var.resource_group_name
  location = var.location
}

# 2. Virtual Network & Subnet
resource "azurerm_virtual_network" "vnet" {
  name                = "vnet-cloud-apps"
  address_space       = ["10.0.0.0/16"]
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
}

resource "azurerm_subnet" "subnet" {
  name                 = "snet-apps"
  resource_group_name  = azurerm_resource_group.rg.name
  virtual_network_name = azurerm_virtual_network.vnet.name
  address_prefixes     = ["10.0.1.0/24"]
}

# 3. Network Security Group (Firewall)
resource "azurerm_network_security_group" "nsg" {
  name                = "nsg-cloud-apps"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name

  security_rule {
    name                       = "Allow-HTTP"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "80"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }

  security_rule {
    name                       = "Allow-SSH"
    priority                   = 110
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "22"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }
}

# 4. Public IP untuk Load Balancer
resource "azurerm_public_ip" "lb_pip" {
  name                = "pip-apps-loadbalancer"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  allocation_method   = "Static"
  sku                 = "Standard"
}

# 5. Network Interfaces (NICs)
resource "azurerm_network_interface" "lb_nic" {
  name                = "nic-apps-loadbalancer"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name

  ip_configuration {
    name                          = "internal"
    subnet_id                     = azurerm_subnet.subnet.id
    private_ip_address_allocation = "Static"
    private_ip_address            = "10.0.1.10"
    public_ip_address_id          = azurerm_public_ip.lb_pip.id
  }
}

resource "azurerm_network_interface_security_group_association" "lb_nic_nsg" {
  network_interface_id      = azurerm_network_interface.lb_nic.id
  network_security_group_id = azurerm_network_security_group.nsg.id
}

resource "azurerm_network_interface" "web1_nic" {
  name                = "nic-wordpress"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name

  ip_configuration {
    name                          = "internal"
    subnet_id                     = azurerm_subnet.subnet.id
    private_ip_address_allocation = "Static"
    private_ip_address            = "10.0.1.11"
  }
}

resource "azurerm_network_interface_security_group_association" "web1_nic_nsg" {
  network_interface_id      = azurerm_network_interface.web1_nic.id
  network_security_group_id = azurerm_network_security_group.nsg.id
}

resource "azurerm_network_interface" "web2_nic" {
  name                = "nic-moodle"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name

  ip_configuration {
    name                          = "internal"
    subnet_id                     = azurerm_subnet.subnet.id
    private_ip_address_allocation = "Static"
    private_ip_address            = "10.0.1.12"
  }
}

resource "azurerm_network_interface_security_group_association" "web2_nic_nsg" {
  network_interface_id      = azurerm_network_interface.web2_nic.id
  network_security_group_id = azurerm_network_security_group.nsg.id
}

# 6. Virtual Machines

# Web Server 1: WordPress Application
resource "azurerm_linux_virtual_machine" "wordpress" {
  name                = "vm-wordpress"
  resource_group_name = azurerm_resource_group.rg.name
  location            = azurerm_resource_group.rg.location
  size                = var.vm_size
  admin_username      = var.admin_username
  network_interface_ids = [
    azurerm_network_interface.web1_nic.id,
  ]

  admin_ssh_key {
    username   = var.admin_username
    public_key = var.ssh_public_key != "" ? var.ssh_public_key : file("~/.ssh/id_rsa.pub")
  }

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts-gen2"
    version   = "latest"
  }

  custom_data = base64encode(<<-EOF
              #!/bin/bash
              export DEBIAN_FRONTEND=noninteractive
              apt-get update -y
              apt-get install -y apache2 ghostscript libapache2-mod-php mysql-server php php-bcmath php-curl php-imagick php-intl php-mbstring php-mysql php-xml php-zip curl
              
              # Unduh dan pasang WordPress
              mkdir -p /var/www/html/wordpress
              curl -s https://wordpress.org/latest.tar.gz | tar -xz --strip-components=1 -C /var/www/html/wordpress
              chown -R www-data:www-data /var/www/html/wordpress
              chmod -R 755 /var/www/html/wordpress
              
              systemctl restart apache2
              systemctl enable apache2
              EOF
  )
}

# Web Server 2: Moodle LMS Application
resource "azurerm_linux_virtual_machine" "moodle" {
  name                = "vm-moodle"
  resource_group_name = azurerm_resource_group.rg.name
  location            = azurerm_resource_group.rg.location
  size                = var.vm_size
  admin_username      = var.admin_username
  network_interface_ids = [
    azurerm_network_interface.web2_nic.id,
  ]

  admin_ssh_key {
    username   = var.admin_username
    public_key = var.ssh_public_key != "" ? var.ssh_public_key : file("~/.ssh/id_rsa.pub")
  }

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts-gen2"
    version   = "latest"
  }

  custom_data = base64encode(<<-EOF
              #!/bin/bash
              export DEBIAN_FRONTEND=noninteractive
              apt-get update -y
              apt-get install -y apache2 mysql-server git curl graphviz aspell clamav php libapache2-mod-php php-pspell php-curl php-gd php-intl php-mysql php-xml php-ldap php-zip php-soap php-mbstring
              
              # Unduh Moodle modern
              cd /opt
              git clone --depth 1 -b MOODLE_404_STABLE git://git.moodle.org/moodle.git || git clone --depth 1 -b master https://github.com/moodle/moodle.git
              cp -R /opt/moodle /var/www/html/
              mkdir -p /var/moodledata
              chown -R www-data:www-data /var/moodledata /var/www/html/moodle
              chmod -R 777 /var/moodledata
              chmod -R 0755 /var/www/html/moodle
              
              systemctl restart apache2
              systemctl enable apache2
              EOF
  )
}

# Load Balancer VM (HAProxy Routing to WordPress & Moodle)
resource "azurerm_linux_virtual_machine" "loadbalancer" {
  name                = "vm-apps-loadbalancer"
  resource_group_name = azurerm_resource_group.rg.name
  location            = azurerm_resource_group.rg.location
  size                = "Standard_B1s"
  admin_username      = var.admin_username
  network_interface_ids = [
    azurerm_network_interface.lb_nic.id,
  ]

  admin_ssh_key {
    username   = var.admin_username
    public_key = var.ssh_public_key != "" ? var.ssh_public_key : file("~/.ssh/id_rsa.pub")
  }

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts-gen2"
    version   = "latest"
  }

  custom_data = base64encode(<<-EOF
              #!/bin/bash
              export DEBIAN_FRONTEND=noninteractive
              apt-get update -y
              apt-get install -y haproxy
              cat << 'HAPROXY' > /etc/haproxy/haproxy.cfg
              global
                  log /dev/log local0
                  log /dev/log local1 notice
                  daemon
              defaults
                  log global
                  mode http
                  option httplog
                  timeout connect 5000ms
                  timeout client 50000ms
                  timeout server 50000ms
              frontend http_in
                  bind *:80
                  acl is_moodle path_beg /moodle
                  use_backend moodle_backend if is_moodle
                  default_backend wordpress_backend
              backend wordpress_backend
                  server wp 10.0.1.11:80 check
              backend moodle_backend
                  server md 10.0.1.12:80 check
              HAPROXY
              systemctl restart haproxy
              systemctl enable haproxy
              EOF
  )
}
