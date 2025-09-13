terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }

  backend "s3" {
    bucket         = "terraform-professional-course-tf-state-file"
    key            = "terraform.tfstate"
    region        = "us-east-1"
    use_lockfile = true
  }
}


resource "local_file" "testingfile" {
  content  = "This is a test file"
  filename = "${path.module}/testingfile.txt"
}