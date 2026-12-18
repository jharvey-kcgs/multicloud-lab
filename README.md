# multicloud-lab

Hands-on labs to build multi-cloud DevOps skills, starting from an Azure background and adding AWS, Terraform and GitHub Actions. Every lab is built, verified and destroyed, so the account stays at zero cost.

## Labs

| Lab | What it builds | Concepts |
|-----|----------------|----------|
| `aws/01-s3` | S3 bucket with public access blocked and versioning on | Providers, resources, state, drift, `plan`/`apply`/`destroy` |
| `aws/02-vpc` | VPC, public and private subnets across two AZs, internet gateway, route table, security group with SSH limited to one IP, EC2 instance | Dependency graph, data sources (AZs, latest AMI), variables, IMDSv2, tagging |
| `aws/03-web` | VPC plus an EC2 instance running Apache from `user_data`, reachable on port 80 from one IP only | Variables and outputs, `user_data`, `depends_on`, replacement on change |
| `aws/04-iam-s3` | VPC plus an EC2 instance whose IAM role can write one object to a private, versioned S3 bucket | IAM role, trust vs permissions policy, instance profile, least privilege, negative testing |

## Notes

- Region: `us-east-2`
- State is local and gitignored. Secrets and `*.tfvars` are never committed.
- Each lab is destroyed at the end of the session.