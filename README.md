# WordPress on AWS with Terraform

WordPress running on an Auto Scaling group across two Availability Zones, with shared storage on EFS and a MySQL database on RDS. I first built the environment by hand in the AWS console, then wrote it as Terraform code.

> **Status:** an earlier version of this code was applied to AWS in May 2026. The current revision fixes the problems listed under [What I fixed](#what-i-fixed) and has not been applied yet.

## Architecture

```mermaid
flowchart TB
  user([Internet]) --> nlb
  admin([Admin IP]) -->|RDP| win

  subgraph A["VPC A: 10.100.0.0/16"]
    subgraph pubA["Public subnets (2 AZs)"]
      nlb[Network Load Balancer]
      nat[NAT Gateway]
    end
    subgraph priA["Private subnets (2 AZs)"]
      asg["Auto Scaling group<br/>2-4 x t3.micro"]
      rds[(RDS MySQL 8)]
      efs[(EFS)]
    end
    nlb -->|80| asg
    asg -->|3306| rds
    asg -->|2049| efs
    asg -->|updates| nat
  end

  subgraph B["VPC B: 10.200.0.0/16"]
    win[Windows Server 2022 client]
  end

  win -.->|VPC peering| asg
  asg --> cw[CloudWatch logs and dashboard]
```

| Component | Role |
|---|---|
| Network Load Balancer | Entry point; sends traffic only to healthy instances |
| Auto Scaling group | 2 to 4 instances in two AZs; scales to keep average CPU near 60% |
| EFS | WordPress files shared by all instances, with a mount target in each AZ |
| RDS MySQL | Encrypted and reachable only from the WordPress instances |
| NAT Gateway | Outbound internet access for the private instances |
| Route 53 private zone | `www.proje.local` resolves to the load balancer inside both VPCs |
| VPC B and Windows Server | Client machine for testing name resolution and peering |
| CloudWatch | Apache logs and a dashboard for EC2, NLB, RDS and EFS |

## Security

- Security groups form a chain: internet → load balancer → instances → database and file system.
- No SSH port is open. Instances are reached with SSM Session Manager.
- RDP is limited to `admin_cidr`; a validation rule rejects `0.0.0.0/0`.
- The database password is stored in SSM Parameter Store as a SecureString and read by the instance at boot. It is still present in the Terraform state, so the state file must be kept private.
- Instances accept only IMDSv2. EFS and RDS are encrypted at rest, and EFS traffic uses TLS.

## Usage

Requires Terraform 1.5 or later and AWS credentials for a test account.

**This creates paid resources** (NAT gateway, load balancer, RDS, EC2). Run `terraform destroy` when you finish testing.

```bash
git clone https://github.com/talipbozkurt/aws-wordpress-ha-infrastructure.git
cd aws-wordpress-ha-infrastructure/terraform

# RSA key used to decrypt the Windows administrator password
ssh-keygen -t rsa -b 4096 -m PEM -f wordpress-key -N ""

export TF_VAR_db_pass='choose-a-password'
export TF_VAR_admin_cidr="$(curl -s https://checkip.amazonaws.com)/32"

terraform init
terraform validate
terraform plan -out=tfplan
terraform apply tfplan

terraform output wordpress_url
terraform destroy
```

The first instance installs WordPress onto EFS, so the site may need several minutes before it responds.

## What I fixed

Reviewing my first version, I found that the code created resources but could not serve the site:

| Problem | Fix |
|---|---|
| The Auto Scaling group was not attached to the load balancer | Added `target_group_arns` and load balancer health checks |
| Private instances had no route to the internet, so package installs failed | Added a NAT gateway and a private route table |
| EFS was created but never mounted, and its security group blocked NFS | Mounted it at boot and applied the NFS security group |
| VPC peering had no routes | Added routes in both directions |
| SSH and RDP were open to the internet | Removed SSH, limited RDP to `admin_cidr` |
| The launch template had no security group | Added one that accepts HTTP only from the load balancer and VPC B |
| No scaling policy, so the group never grew | Added CPU target tracking |
| The log group existed but nothing wrote to it | Installed and configured the CloudWatch agent |

## Known limits

- One NAT gateway, so losing its AZ cuts outbound access for both. Production needs one per AZ.
- RDS runs in a single AZ by default to save cost; set `db_multi_az = true` for a standby.
- Traffic is plain HTTP. HTTPS needs a public domain and an ACM certificate.
- State is stored locally. A team would need a remote backend with locking.

## First version

The diagram of the environment I built in the console:

![First version of the architecture](diagrams/1778247823614.png)
