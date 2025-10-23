# Terraform-AWS-Infrastructure
This project provisions a  AWS infrastructure using Terraform. It includes a VPC, subnets, security groups, EC2 instances, an S3 bucket, and an Application Load Balancer (ALB).


Components Created

VPC – Custom VPC with a user-defined CIDR block.

Subnets – Two public subnets in different availability zones.

Internet Gateway & Route Table – Enables internet access for the instances.

Security Group – Allows inbound HTTP (port 80) and SSH (port 22) access.

EC2 Instances – Two web servers launched with user data scripts.

S3 Bucket – For general storage or static content.

Application Load Balancer (ALB) – Distributes traffic across both web servers.
