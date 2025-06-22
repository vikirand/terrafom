resource "aws_s3_bucket" "terraform-state" {
  bucket = "terraform-state-a2b6e19"

  tags = {
    Name = "Terraform state"
  }
}

