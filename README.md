# aws-terraform-modules

Reusable AWS Terraform modules, one per resource. Requires AWS provider 6.x.

```hcl
module "vpc" {
  source = "git::https://github.com/bkrrajmali/aws-terraform-modules.git//modules/vpc?ref=v1.0.0"

  vpc_name = "eks-vpc"
  vpc_cidr = "10.0.0.0/16"
}
```

## Network

| Module | Creates |
|---|---|
| `vpc` | The VPC only |
| `internet-gateway` | Internet gateway |
| `subnet` | One tier of subnets, one per CIDR. Call once for public, once for private |
| `elastic-ip` | Elastic IP |
| `nat-gateway` | NAT gateway |
| `route-table` | Route table, its routes and subnet associations |
| `route` | One route in an existing route table |
| `route-table-association` | Links one subnet to a route table |
| `vpc-peering` | Private connection between two VPCs |
| `security-group-custom` | Only the inbound rules you list, all outbound |
| `security-group` | SSH from one CIDR, HTTP from anywhere, all outbound |

## IAM

| Module | Creates |
|---|---|
| `iam-role` | Role with managed policies attached |
| `iam-oidc-provider` | OIDC identity provider |
| `iam-instance-profile` | Lets an EC2 instance use a role |
| `irsa-role` | Role that only the given Kubernetes service accounts can assume |
| `github-actions-deploy-role` | Deploy role for one repo and branch: ECR push, plus an EKS access entry |

## EC2

| Module | Creates |
|---|---|
| `ec2` | One instance with an encrypted gp3 root disk |
| `key-pair` | SSH key pair from a public key |

## EKS and ECR

| Module | Creates |
|---|---|
| `eks-cluster` | Control plane only |
| `eks-node-group` | One managed node group |
| `eks-addon` | One add-on, with optional IRSA role and settings |
| `eks-access-entry` | Cluster access for one IAM user or role |
| `ecr` | Repository, with optional lifecycle policy |

## Database

| Module | Creates |
|---|---|
| `rds` | Encrypted PostgreSQL that one security group can reach. Private by default; `publicly_accessible` plus `allowed_cidr_blocks` open it to fixed IPs. Needs Terraform 1.11+ |

Optional settings, all off by default:

- `rds`: `iam_database_authentication_enabled`, `monitoring_interval` (Enhanced Monitoring; creates its role unless `monitoring_role_arn` is given), `performance_insights_enabled` + `performance_insights_retention_period`, `database_insights_mode`, `enabled_cloudwatch_logs_exports`, `parameters` (creates a parameter group), `max_allocated_storage`, `deletion_protection`. New outputs: `identifier`, `arn`, `resource_id`, `parameter_group_name`, `monitoring_role_arn`.
- `eks-cluster`: `enabled_cluster_log_types`, `cluster_log_retention_days` (creates the log group with that retention), `public_access_cidrs`.

```hcl
module "rds" {
  source = "git::https://github.com/bkrrajmali/aws-terraform-modules.git//modules/rds?ref=v1.3.0"
  # ...required inputs...
  iam_database_authentication_enabled = true
  monitoring_interval                 = 60
  performance_insights_enabled        = true
  database_insights_mode              = "standard"
  enabled_cloudwatch_logs_exports     = ["postgresql", "upgrade"]
  parameters = {
    log_min_duration_statement = { value = "1000" }
  }
}
```

See [terraform-aws-eks-platform](https://github.com/bkrrajmali/terraform-aws-eks-platform) for how they fit together.

## Releasing a change

Callers pin a tag, so nothing changes for them until they move to a new one:

```sh
git tag v1.1.0 && git push origin v1.1.0
```
