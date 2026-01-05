variable "region" {
  description = "Alicloud region"
  type        = string
  default     = "ap-northeast-1"
}
provider "alicloud" {
  region = var.region
}
variable "instance_mini_type" {
  default = "ecs.r8a.large"
}
variable "instance_max_type" {
  default = "ecs.r7a.xlarge"
}
data "alicloud_images" "rocky" {
  name_regex = "^rockylinux_9.*64"
  owners     = "system"
  architecture = "x86_64"
}
variable "password" {
  default = "MWgMjbMmcjyKjzLGXKze0A=="
}
variable "internet_bandwidth" {
  type    = number
  default = 5
}
data "alicloud_zones" "max" {
  available_disk_category     = "cloud_efficiency"
  available_resource_creation = "VSwitch"
  available_instance_type     = var.instance_max_type
}
resource "alicloud_vpc" "vpc" {
  vpc_name   = "vpc"
  cidr_block = "172.16.0.0/12"
}
resource "alicloud_vswitch" "vsw" {
  vpc_id     = alicloud_vpc.vpc.id
  cidr_block = "172.16.0.0/21"
  zone_id    = "ap-northeast-1b"
}
resource "alicloud_security_group" "default" {
  security_group_name   = "security"
  vpc_id = alicloud_vpc.vpc.id
}
resource "alicloud_security_group_rule" "allow_tcp_22" {
  type              = "ingress"
  ip_protocol       = "tcp"
  nic_type          = "intranet"
  policy            = "accept"
  port_range        = "22/22"
  priority          = 1
  security_group_id = alicloud_security_group.default.id
  cidr_ip           = "0.0.0.0/0"
}
locals {
  instances = {
    repo = {
      name = "repo-server"
      type = var.instance_max_type
      system_disk_size = 60
    }
    exec = {
      name = "auto-exec-server"
      type = var.instance_max_type
      system_disk_size = 40
    }
    monitor = {
      name = "monitor-server"
      type = var.instance_mini_type
      system_disk_size = 40
    }
  }
}


resource "alicloud_instance" "ecs" {
  for_each = local.instances

  instance_name              = each.value.name
  instance_type              = each.value.type
  availability_zone          = "ap-northeast-1b"
  vswitch_id                 = alicloud_vswitch.vsw.id
  security_groups            = [alicloud_security_group.default.id]
  password                   = var.password
  image_id                   = data.alicloud_images.rocky.images[0].id
  system_disk_category       = "cloud_essd"
  internet_max_bandwidth_out = var.internet_bandwidth
}

output "ecs_public_ips" {
  value = {
    for k, v in alicloud_instance.ecs :
    k => v.public_ip
  }
}

resource "null_resource" "deploy" {
  for_each = alicloud_instance.ecs

  triggers = {
    instance_id = each.value.id
  }

  connection {
    type     = "ssh"
    user     = "root"
    password = var.password
    host     = each.value.public_ip
    timeout  = "5m"
  }

  provisioner "remote-exec" {
    inline = [
      "mkdir -p /opt/${each.key}-server"
    ]
  }

  provisioner "file" {
    source      = "${path.module}/${each.key}-server/"
    destination = "/opt/${each.key}-server"
  }
}
