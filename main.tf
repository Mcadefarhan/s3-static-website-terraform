terraform{
    required_providers{
        aws={
            source = "hashicorp/aws"
            version = "6.75.0"
        }
        random = {
            source  = "hashicorp/random"
            version = "3.9.1"
        }
    }
}
provider "aws" {
    region =  "ap-southeast-2"
}

#random provider
resource "random_id" "bucket_id"{
    byte_length = 8
}
#bucket banana
resource "aws_s3_bucket" "my_bucket"{
    bucket = "new-bucket-${random_id.bucket_id.hex}"
}

#public access block allow karega ye
resource "aws_s3_bucket_public_access_block" "example"{
    bucket = aws_s3_bucket.my_bucket.id

    block_public_acls = false
    block_public_policy = false
    ignore_public_acls = false
    restrict_public_buckets = false
}

#bucket policy: sabko files padhne do
resource "aws_s3_bucket_policy" "web_policy" {
  bucket     = aws_s3_bucket.my_bucket.id
  depends_on = [aws_s3_bucket_public_access_block.example]

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Sid       = "PublicRead"
      Effect    = "Allow"
      Principal = "*"
      Action    = "s3:GetObject"
      Resource  = "${aws_s3_bucket.my_bucket.arn}/*"
    }]
  })
}

#static website hosting
resource "aws_s3_bucket_website_configuration" "web" {
  bucket = aws_s3_bucket.my_bucket.id

  index_document {
    suffix = "index.html"
  }
}
#uploading the objects

resource "aws_s3_object" "index_html"{
    bucket = aws_s3_bucket.my_bucket.id
    key= "index.html" 
    source="./index.html" 
    content_type = "text/html"
}
resource "aws_s3_object" "style_css"{
    bucket = aws_s3_bucket.my_bucket.id
    key= "style.css" 
    source="./style.css" 
    content_type = "text/css"
}
#website ka url dega ye terminal me
output "website_url" {
  value = "http://${aws_s3_bucket_website_configuration.web.website_endpoint}"
}
