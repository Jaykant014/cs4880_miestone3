variable "db_user" {
  description = "Database username."
  type        = string
  default     = "foo"
}

variable "db_pass" {
  description = "Database password."
  type        = string
  default     = "foobarbaz"
  sensitive   = true
}

variable "instance_count" {
  description = "Number of instances."
  type        = number
  default     = 1
  validation {
    condition     = var.instance_count > 0
    error_message = "The instance_count must be greater than 0."
  }
}

variable "instance_name" {
  description = "Value of the EC2 instance's Release tag."
  type        = string
  default     = "milestone-3"
}

variable "instance_type" {
  description = "The EC2 instance's type."
  type        = string
  default     = "t2.small"
}
