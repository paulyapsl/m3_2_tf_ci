terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }

  backend "s3" {
    bucket = "py-tfstate-255945442255"
    key    = "py/m3_2_tf_ci/terraform.tfstate"
    region = "us-east-1"
  }
}

provider "aws" {
  region = "us-east-1"
}

resource "aws_s3_bucket" "workshop" {
  # checkov:skip=CKV_AWS_18:Access logging not required for a workshop bucket
  # checkov:skip=CKV_AWS_144:Cross-region replication not required for a workshop bucket
  # checkov:skip=CKV_AWS_145:SSE-S3 (AES256) default encryption is sufficient; no KMS key for the workshop
  # checkov:skip=CKV2_AWS_62:Event notifications not required for a workshop bucket
  bucket_prefix = "py-m3-2-"

  tags = {
    Purpose = "github-actions-workshop"
  }
}

resource "aws_s3_bucket_versioning" "workshop" {
  bucket = aws_s3_bucket.workshop.id

  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_public_access_block" "workshop" {
  bucket = aws_s3_bucket.workshop.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_lifecycle_configuration" "workshop" {
  bucket = aws_s3_bucket.workshop.id

  rule {
    id     = "workshop-cleanup"
    status = "Enabled"

    filter {}

    abort_incomplete_multipart_upload {
      days_after_initiation = 7
    }

    noncurrent_version_expiration {
      noncurrent_days = 30
    }
  }
}
