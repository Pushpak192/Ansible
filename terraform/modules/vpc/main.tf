resource "aws_vpc" "hope" {

  cidr_block           = var.vpc_cidr
  enable_dns_hostnames = true
  enable_dns_support   = true

}

data "aws_availability_zones" "available" {
  #Terraform queries AWS and retrieves the available Availability Zones in your configured region (ap-south-1).
  state = "available"

}
#Terraform uses zero-based indexing:
#names[0]	ap-south-1a
#names[1]	ap-south-1b
#names[2]   ap-south-1c

#A public subnet is not defined by whether instances receive public IPs. It is defined by its route to an Internet Gateway.

resource "aws_subnet" "public_1" {
  vpc_id                  = aws_vpc.hope.id
  availability_zone       = data.aws_availability_zones.available.names[0] #look we need to define the availbilityzone as per indexing.
  cidr_block              = var.public_subnet_1
  map_public_ip_on_launch = true #This automatically assigns public IPv4 addresses to instances launched in those subnets, unless overridden.
  tags = {
    "kubernetes.io/role/elb" = "1" #this tags after will helpful when we create alb using ingress controller
    # to expose our aplication on internet.
  }
}

resource "aws_subnet" "public_2" {
  vpc_id                  = aws_vpc.hope.id
  availability_zone       = data.aws_availability_zones.available.names[1] #look we need to define the availbilityzone as per indexing.
  cidr_block              = var.public_subnet_2
  map_public_ip_on_launch = true #This automatically assigns public IPv4 addresses to instances launched in those subnets, unless overridden.
  tags = {
    "kubernetes.io/role/elb" = "1" #this tags after will helpful when we create alb using ingress controller
    # to expose our aplication on internet.
  }
}

resource "aws_subnet" "private_1" {
  vpc_id            = aws_vpc.hope.id
  availability_zone = data.aws_availability_zones.available.names[0] #look we need to define the availbilityzone as per indexing.
  cidr_block        = var.private_subnet_1
  tags = {
    "kubernetes.io/role/internal-elb" = "1" #this tags after will helpful for internal load balncing

  }

}

resource "aws_subnet" "private_2" {
  vpc_id            = aws_vpc.hope.id
  availability_zone = data.aws_availability_zones.available.names[1] #look we need to define the availbilityzone as per indexing.
  cidr_block        = var.private_subnet_2
  tags = {
    "kubernetes.io/role/internal-elb" = "1"
  }
}
#create igw which is required for in ternet access for ou infra 
resource "aws_internet_gateway" "hope_igw" {
  vpc_id = aws_vpc.hope.id
  tags = {
    Name = "hope_igw"
  }
}

#before creating nat gateway we need to allocate elastic ip which required for nat gateway
resource "aws_eip" "nat_eip" {
  domain = "vpc"
}
#create nat gateway to provide internet acces to private subnet
resource "aws_nat_gateway" "hope_nat" {
  allocation_id = aws_eip.nat_eip.id #aalocate the elastic ip here which we have created.
  subnet_id     = aws_subnet.public_1.id
  depends_on    = [aws_internet_gateway.hope_igw]

}

#WE NEED TO CONFIGURE ROUTES
#create the routes for public subnet attach internet gateway to public subnet
resource "aws_route_table" "public_route" {
  vpc_id = aws_vpc.hope.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.hope_igw.id
  }
}
#attach public subnets to public route table
resource "aws_route_table_association" "public_associations-1" {
  route_table_id = aws_route_table.public_route.id
  subnet_id      = aws_subnet.public_1.id


}
resource "aws_route_table_association" "public_associations-2" {
  route_table_id = aws_route_table.public_route.id
  subnet_id      = aws_subnet.public_2.id
}

#Now create private route table
resource "aws_route_table" "Private_route" {
  vpc_id = aws_vpc.hope.id

  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.hope_nat.id
  }

}
#attach private subnets to private route table
resource "aws_route_table_association" "private_associations-1" {
  route_table_id = aws_route_table.Private_route.id
  subnet_id      = aws_subnet.private_1.id

}
resource "aws_route_table_association" "private_associations-2" {
  route_table_id = aws_route_table.Private_route.id
  subnet_id      = aws_subnet.private_2.id

}
