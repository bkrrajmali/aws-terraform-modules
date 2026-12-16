variable "key_name" {
  type = string
}

variable "public_key" {
  description = "Public key material (never the private key)."
  type        = string
}

variable "tags" {
  type    = map(string)
  default = {}
}
