resource "aws_iam_instance_profile" "mongodb_profile" {
  name = "${var.environment}_sre_mongodb_profile"
  role = aws_iam_role.mongodb_role.name
}

resource "aws_iam_role" "mongodb_role" {
  name = "${var.environment}_sre_mongodb_role"
  path = "/"

  assume_role_policy = <<EOF
{
    "Version": "2012-10-17",
    "Statement": [
        {
            "Action": "sts:AssumeRole",
            "Principal": {
               "Service": "ec2.amazonaws.com"
            },
            "Effect": "Allow",
            "Sid": ""
        }
    ]
}
EOF

  tags = merge(
    {
      Role        = "MongoDB"
      Environment = var.environment
    },
    local.common_tags
  )
}

resource "aws_iam_policy" "mongodb_policy" {
  name        = "${var.environment}_sre_mongodb_policy"
  path        = "/"
  description = "SRE MongoDB Policy"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = [
          "ec2:*",
          "s3:*",
          "ssm:*",
          "secretsmanager:*",
          "cloudwatch:*"
        ]
        Effect   = "Allow"
        Resource = "*"
      },
    ]
  })
}

resource "aws_iam_role_policy_attachment" "sre-mongodb-policy-attach" {
  policy_arn = aws_iam_policy.mongodb_policy.arn
  role       = aws_iam_role.mongodb_role.name
}

resource "aws_iam_role_policy_attachment" "sre-mongodb-systemsmanager-policy" {
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
  role       = aws_iam_role.mongodb_role.name
}