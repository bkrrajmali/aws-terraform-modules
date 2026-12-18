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

See [terraform-aws-eks-platform](https://github.com/bkrrajmali/terraform-aws-eks-platform) for how they fit together.

## Releasing a change

Callers pin a tag, so nothing changes for them until they move to a new one:

```sh
git tag v1.1.0 && git push origin v1.1.0
```
