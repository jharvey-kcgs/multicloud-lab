# multicloud-lab

A personal lab for learning and refreshing my AWS and Terraform skills, with GitHub Actions to come. I work mainly in Azure, and this repo is where I practice the same ideas on AWS through free labs and Claude-guided tutorials.

Everything here runs on the AWS free plan from a personal account. Each lab is built with Terraform and torn down with `terraform destroy` when I'm done.

## Labs

| Lab | What I practiced |
|-----|------------------|
| `aws/01-s3` | Terraform basics: providers, resources, references, state, drift, and destroy. Builds an S3 bucket with public access blocked and versioning on. |

## Notes

- Terraform state and `.terraform/` are never committed. See `.gitignore`.
- AWS credentials are never stored in this repo.
