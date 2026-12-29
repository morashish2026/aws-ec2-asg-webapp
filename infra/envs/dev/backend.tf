terraform {
  backend "s3" {
    bucket         = "devops-portfolio-tfstate-891990840707"
    key            = "aws-ec2-asg-webapp/dev/terraform.tfstate"
    region         = "ap-south-1"
    dynamodb_table = "terraform-state-locks"
    encrypt        = true
  }
}
