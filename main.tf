terraform {
  backend "s3" {
    bucket = "terraform-3-tier-backend-bucket"
    key = "terraform.tfstate"
    region = "us-west-1"
    
  }
}
  provider "aws" {
    region = var.region
    
}
#create VPC
resource "aws_vpc" "my-vpc" {
    cidr_block = var.vpc_cidr
    tags = {
        Name = "${var.project_name}VPC"
    } 
}
#Create Private Subnet

resource "aws_subnet" "Private-subnet" {
    vpc_id = aws_vpc.my-vpc.id
    cidr_block = var.Private_cidr
    availability_zone = var.AZ1
    tags= {
    Name = "${var.project_name}-Private-Subnet"
    }
}
#Create Public Subnet
resource "aws_subnet" "Public-subnet" {
    vpc_id = aws_vpc.my-vpc.id
    cidr_block = var.public_cidr
    availability_zone = var.AZ2
    map_public_ip_on_launch = true
    tags= {
    Name = "${var.project_name}-Public-Subnet"
    }
}

# Create a internet gateway
resource "aws_internet_gateway" "my-IGW" {
    vpc_id = aws_vpc.my-vpc.id
    tags = {
      Name = "${var.project_name}-IGW"
    }
}

#Create a default Route table

resource "aws_default_route_table" "main-RT" {
    default_route_table_id = aws_vpc.my-vpc.default_route_table_id
    tags = {
      Name= "${var.project_name}-main-RT"
    }
}
# add route in main RT
resource "aws_route" "aws-route" {
    route_table_id = aws_default_route_table.main-RT.id
    destination_cidr_block = var.IGW_cidr
    gateway_id = aws_internet_gateway.my-IGW.id
}

# Create elastic ip 

resource "aws_eip" "Eip" {
  domain = "vpc"
}

# Create NAT Gateway

resource "aws_nat_gateway" "NAT-Gateway" {
  allocation_id = aws_eip.Eip.id
  subnet_id     = aws_subnet.Public-subnet.id

  tags = {
    Name = "${var.project_name}-NAT-Gateway"
  }
  depends_on = [aws_internet_gateway.my-IGW]
}

# Create private Route table

resource "aws_route_table" "Private_RT" {
    vpc_id = aws_vpc.my-vpc.id
    tags = {
        Name = "${var.project_name}-Private-RT"
    }
}

# add route of NAT gateway in private RT
resource "aws_route" "aws-route2" {
    route_table_id = aws_route_table.Private_RT.id
    destination_cidr_block = var.NAT_cidr
    gateway_id = aws_nat_gateway.NAT-Gateway.id
}

# Association 

resource "aws_route_table_association" "a" {
  subnet_id      = aws_subnet.Private-subnet.id
  route_table_id = aws_route_table.Private_RT.id
}

# Create security group
resource "aws_security_group" "my-security-group" {
  vpc_id = aws_vpc.my-vpc.id
  tags = {
    name = "${var.project_name}-SG"
  }
  description = "allow ssh, http,mysql tarffic"

  ingress {
    protocol = "tcp"
    to_port = 22
    from_port = 22
    cidr_blocks = ["0.0.0.0/0"]
  }
   ingress {
    protocol = "tcp"
    to_port = 80
    from_port = 80
    cidr_blocks = ["0.0.0.0/0"]
  }
   ingress {
    protocol = "tcp"
    to_port = 3306
    from_port = 3306
    cidr_blocks = ["0.0.0.0/0"]
  }
egress {
    protocol = -1
    to_port = 0
    from_port = 0
    cidr_blocks = ["0.0.0.0/0"]
 } 
 depends_on = [ aws_vpc.my-vpc ] #explicite dependancy

}

#Create a public server (Proxy-server)

resource "aws_instance" "public_server" {
    subnet_id = aws_subnet.Public-subnet.id
    ami = var.ami
    instance_type = var.instance_type
    key_name = var.key
    vpc_security_group_ids = [aws_security_group.my-security-group.id]
    tags = {
      Name = "${var.project_name}-Proxy-server-server"
    }
    depends_on = [ aws_security_group.my-security-group ]
  
}

# Create a private server (app-server)

resource "aws_instance" "private_server1" {
  subnet_id = aws_subnet.Private-subnet.id
  ami = var.ami
  instance_type = var.instance_type
  key_name = var.key
  vpc_security_group_ids = [aws_security_group.my-security-group.id]
  tags = {
    Name = "${var.project_name}-app-server"
  }
  depends_on = [ aws_security_group.my-security-group ]
}

# Create a private server (db-server)

resource "aws_instance" "private_server2" {
  subnet_id = aws_subnet.Private-subnet.id
  ami = var.ami
  instance_type = var.instance_type
  key_name = var.key
  vpc_security_group_ids = [aws_security_group.my-security-group.id]
  tags = {
    Name = "${var.project_name}-db-server"
  }
  depends_on = [ aws_security_group.my-security-group ]
}

