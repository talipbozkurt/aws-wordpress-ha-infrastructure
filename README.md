# Highly Available WordPress Infrastructure on AWS with Terraform

Production-style highly available WordPress infrastructure deployed on AWS using Terraform.

This project demonstrates real-world Infrastructure as Code (IaC) practices using AWS services such as Auto Scaling Groups, Load Balancers, EFS, RDS, Route53, and CloudWatch.





![1778247823614](diagrams/1778247823614.png)


---

# Architecture Overview

The infrastructure is designed to provide:

- High Availability
- Scalability
- Infrastructure Automation
- Shared Persistent Storage
- Managed Database Layer
- DNS Routing
- Monitoring and Logging

---

# Architecture Diagram

![1778247650122](diagrams/1778247650122.png)

---

# Key Features

- Multi-AZ infrastructure design
- Infrastructure as Code with Terraform
- Auto Scaling Group for horizontal scaling
- Launch Templates for immutable infrastructure
- Shared storage using Amazon EFS
- MySQL database with Amazon RDS
- Route53 DNS integration
- CloudWatch logging and monitoring
- Security Group isolation
- VPC peering between environments

---

# Infrastructure Components

| Component          | Purpose                        |
| ------------------ | ------------------------------ |
| VPC                | Network isolation              |
| Public Subnets     | Internet-facing infrastructure |
| Private Subnets    | Internal application resources |
| Internet Gateway   | Internet connectivity          |
| Load Balancer      | Traffic distribution           |
| Auto Scaling Group | Automatic horizontal scaling   |
| Launch Template    | EC2 configuration management   |
| EFS                | Shared WordPress storage       |
| RDS MySQL          | Managed relational database    |
| Route53            | DNS management                 |
| CloudWatch         | Monitoring and logging         |

---

# Deployment Flow

```text
Developer
   ↓
Terraform Init
   ↓
Terraform Validate
   ↓
Terraform Plan
   ↓
Terraform Apply
   ↓
AWS Infrastructure Provisioned
   ↓
Route53 DNS Routing
   ↓
Traffic Distributed to WordPress Instances
   ↓
Shared EFS + RDS Backend
```

# Deployment Instructions

## Clone Repository

```bash
git clone https://github.com/yourusername/aws-wordpress-ha-infrastructure.git
cd aws-wordpress-ha-infrastructure/terraform
```

---

## Initialize Terraform

```bash
terraform init
```

---

## Validate Configuration

```bash
terraform validate
```

---

## Review Execution Plan

```bash
terraform plan
```

---

## Deploy Infrastructure

```bash
terraform apply
```

---

# Security Considerations

- Security Groups are used for network isolation
- Private subnets are used for backend services
- Database access is restricted to application instances
- Infrastructure is provisioned using declarative Infrastructure as Code (IaC) principles

---

# Future Improvements

- Replace NLB with ALB
- Add NAT Gateway for private subnet outbound access
- Enable Multi-AZ RDS deployment
- Add AWS WAF protection
- Integrate GitHub Actions CI/CD pipeline
- Add ACM SSL Certificates
- Add CloudFront CDN
- Implement AWS Systems Manager Session Manager (SSM)

---

# Learning Outcomes

This project helped strengthen knowledge in:

- Terraform
- AWS Networking
- Infrastructure as Code (IaC)
- High Availability Architectures
- Auto Scaling
- Cloud Infrastructure Design
- DNS and Routing
- Monitoring and Observability

---
