##
# Watcher demo database: OpenTofu settings.
#
# The S3 backend is left empty on purpose. Day2Ops supplies the bucket, key
# and region of the state registered for this folder when it plans or applies,
# so the state always lives in this account's Day2Ops state bucket.
##

terraform {
  required_providers {
    aws = {
      source = "hashicorp/aws"
    }
  }

  backend "s3" {}
}

provider "aws" {
  region = var.region
}
