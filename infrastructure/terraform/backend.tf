# Remote backend configuration (requires AWS credentials and S3 bucket)
# Uncomment when deploying to AWS:
# terraform {
#   backend "s3" {
#     bucket         = "shopmicro-terraform-state"
#     key            = "terraform/state"
#     region         = "us-east-1"
#     dynamodb_table = "terraform-locks"
#     encrypt        = true
#   }
# }