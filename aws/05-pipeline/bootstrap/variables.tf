variable "region" {
  type        = string
  description = "Region the Infrastructure will be deployed"
}
variable "project_tag" {
  type        = string
  description = "Tag for this Lab Walkthrough Project"
}
variable "github_org" {
  type        = string
  description = "Name of GH ORG"
}
variable "github_repo" {
  type        = string
  description = "Name of GH Repo"
}
variable "github_org_id" {
  type        = string
  description = "Immutable numeric GitHub owner/org ID"
}
variable "github_repo_id" {
  type        = string
  description = "Immutable numeric GitHub repository ID"
}
