variable "db_user" {
  description = "Database administrator username"
  type        = string
  default     = "admin"
}

variable "db_pass" {
  description = "Database administrator password"
  type        = string
  sensitive   = true

  # RDS'in kabul etmediği ve wp-config.php içinde sorun çıkaran karakterler dışarıda bırakılır.
  validation {
    condition     = can(regex("^[A-Za-z0-9_!#%+=.-]{8,41}$", var.db_pass))
    error_message = "db_pass must be 8-41 characters long and use only letters, digits and _ ! # % + = . -"
  }
}

variable "db_multi_az" {
  description = "Run RDS with a standby in a second AZ (roughly doubles the database cost)"
  type        = bool
  default     = false
}

variable "admin_cidr" {
  description = "Your own public IP in CIDR form (for example 203.0.113.10/32). Only this address can use RDP."
  type        = string

  validation {
    condition     = can(cidrhost(var.admin_cidr, 0)) && !endswith(var.admin_cidr, "/0")
    error_message = "admin_cidr must be a valid CIDR block and cannot be open to the whole internet."
  }
}

variable "public_key_path" {
  description = "RSA public key used to decrypt the Windows administrator password"
  type        = string
  default     = "wordpress-key.pub"
}
