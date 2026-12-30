variable "aws_region" {
  default = "eu-north-1"
}

variable "key_name" {
  default = "devops-key"
}

variable "my_ip" {
  type = string
}

variable "jenkins_instance_type" {
  default = "t3.micro"
}

variable "app_instance_type" {
  default = "t3.micro"
}