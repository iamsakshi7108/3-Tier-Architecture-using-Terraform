variable "region" {
    default = "us-west-1"
}
#For private subnet
variable "AZ1" {
    default = "us-west-1a"
  
}
#for public subnet
variable "AZ2" {
    default = "us-west-1c"
  
}

variable "vpc_cidr" {
    default = "10.0.0.0/16"
  
}
variable "Private_cidr" {
  default = "10.0.0.0/20"
}
variable "public_cidr" {
    default = "10.0.16.0/20"
  
}
variable "project_name" {
    default = "FCT"
  
}

variable "IGW_cidr" {
  default = "0.0.0.0/0"
}
variable "NAT_cidr" {
  default = "0.0.0.0/0"
}


variable "ami" {
    default = "ami-0623300d1b7caee89"
}
variable "instance_type" {
  default = "t3.micro"
}

variable "key" {
    default = "Server-Key"

}