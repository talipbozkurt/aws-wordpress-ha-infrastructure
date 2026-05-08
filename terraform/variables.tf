variable "ami_id" {
  description = "The AMI ID to use for the EC2 instances"
  type        = string
  default     = "ami-0c1c30571d2dae953" # Amazon Linux 2 AMI ID (eu-west-1 için güncel)
}

variable "db_user" {
  description = "Database administrator username"
  type        = string
  default     = "admin"
}

variable "db_pass" {
  description = "Database administrator password"
  type        = string
  sensitive   = true
}
