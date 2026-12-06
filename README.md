# Lab 01 - Terraform & CloudFormation tren AWS (NT548)

Ha tang: 1 VPC, Public/Private Subnet, Internet Gateway, NAT Gateway,
2 Route Table, 2 EC2 (Public & Private), Security Groups.

## Yeu cau
- Terraform >= 1.3, AWS CLI, tai khoan AWS co IAM user (da `aws configure`)
- Key Pair tao san tren AWS (vi du `lab01-key`)

## Chay Terraform
```bash
cp terraform.tfvars.example terraform.tfvars   # sua my_ip va key_name
terraform init
terraform validate
terraform plan
terraform apply
terraform destroy   # don dep sau khi test xong
```

## Chay CloudFormation
```bash
aws cloudformation deploy --template-file cloudformation/template.yaml \
  --stack-name lab01 \
  --parameter-overrides MyIp=1.2.3.4/32 KeyName=lab01-key
aws cloudformation delete-stack --stack-name lab01
```

## Test cases
Xem bang test case trong bao cao (SSH Public, SSH Private qua Public, ping/curl Internet, ...).
