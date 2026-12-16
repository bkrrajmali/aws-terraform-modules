variable "url" {
  description = "Issuer URL, e.g. module eks-cluster output oidc_issuer_url."
  type        = string
}

variable "client_id_list" {
  type    = list(string)
  default = ["sts.amazonaws.com"]
}

variable "tags" {
  type    = map(string)
  default = {}
}
