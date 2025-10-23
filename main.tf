resource "aws_vpc" "myvpc" {
  cidr_block = "${var.cidr}"
  
}
resource "aws_subnet" "subn1" {
  vpc_id            = aws_vpc.myvpc.id
  cidr_block        = "10.0.0.0/24"
  availability_zone = "us-east-1a"
  map_public_ip_on_launch = true
}
resource "aws_subnet" "subn2" {
  vpc_id            = aws_vpc.myvpc.id
  cidr_block        = "10.0.1.0/24"
  availability_zone = "us-east-1b"
  map_public_ip_on_launch = true
}
resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.myvpc.id
}
resource "aws_route_table" "rt" {
  vpc_id = aws_vpc.myvpc.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.igw.id
  }
}

resource "aws_route_table_association" "rta1" {
  subnet_id      = aws_subnet.subn1.id
  route_table_id = aws_route_table.rt.id
}
resource "aws_route_table_association" "rta2" {
  subnet_id      = aws_subnet.subn2.id
  route_table_id = aws_route_table.rt.id
}

resource "aws_security_group" "sitesg" {
  name        = "site"
  description = "Allow HTTP and SSH"
  vpc_id      = aws_vpc.myvpc.id

  ingress {
    description = "ssh"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
  ingress {
    description = "http"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
    }

   egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
   }

   tags = {
    Name = "site-sg"
   }
}
resource "aws_s3_bucket" "example_bucket" {
  bucket = "mridhulterraforms3bucket222"
  
}

resource "aws_instance" "webserver1" {
  ami           = "ami-0360c520857e3138f" 
  instance_type = "t2.micro"
  subnet_id     = aws_subnet.subn1.id
  vpc_security_group_ids = [aws_security_group.sitesg.id]
  user_data = base64encode(file("userdata1.sh"))
}
resource "aws_instance" "webserver2" {
  ami           = "ami-0360c520857e3138f" 
  instance_type = "t2.micro"
  subnet_id     = aws_subnet.subn2.id
  vpc_security_group_ids = [aws_security_group.sitesg.id]
  user_data = base64encode(file("userdata2.sh"))
}

#create aws load balancer
resource "aws_lb" "app_lb" {
  name               = "app-lb"
  internal           = false
  load_balancer_type = "application"
  security_groups    = [aws_security_group.sitesg.id]
  subnets            = [aws_subnet.subn1.id, aws_subnet.subn2.id]

   tags = {
    Name = "site"
  }
}

#Create target group
resource "aws_lb_target_group" "app_tg" {
  name     = "app-tg"
  port     = 80
  protocol = "HTTP"
  vpc_id   = aws_vpc.myvpc.id

  health_check {
    path = "/"
    port = "traffic-port"
  }
   tags = {
    Name = "site"
  }
}

resource "aws_lb_target_group_attachment" "attach1" {
  target_group_arn = aws_lb_target_group.app_tg.arn
  target_id        = aws_instance.webserver1.id
  port             = 80
}
resource "aws_lb_target_group_attachment" "attach2" {
  target_group_arn = aws_lb_target_group.app_tg.arn
  target_id        = aws_instance.webserver1.id
  port             = 80
}

resource "aws_lb_listener" "listener"  {
  load_balancer_arn = aws_lb.app_lb.arn
  port              = "80"
  protocol          = "HTTP"
    default_action {
        type             = "forward"
        target_group_arn = aws_lb_target_group.app_tg.arn
    }
}

output "loadbalancerdns" {
  value = aws_lb.app_lb.dns_name
}