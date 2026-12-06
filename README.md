# Lab 01 – Quản lý và triển khai hạ tầng AWS bằng Terraform và CloudFormation

Môn học: Công nghệ DevOps và ứng dụng (NT548) – Lớp NT548.R11 – Nhóm 6

Dự án dùng **Terraform** (viết dạng module) và **CloudFormation** để tự động triển khai hạ tầng mạng trên AWS (region `ap-southeast-1` – Singapore).

## 1. Kiến trúc

![Kiến trúc hệ thống](architecture.png)

| Thành phần | Chi tiết |
|---|---|
| VPC | `10.0.0.0/16`, kèm Default Security Group chỉ cho traffic nội bộ |
| Public Subnet | `10.0.1.0/24`, định tuyến `0.0.0.0/0` qua Internet Gateway |
| Private Subnet | `10.0.2.0/24`, định tuyến `0.0.0.0/0` qua NAT Gateway |
| Internet Gateway | Cho Public Subnet truy cập Internet |
| NAT Gateway + Elastic IP | Đặt ở Public Subnet, cho Private Subnet đi ra Internet |
| Public EC2 | Có public IP, SSH (22) chỉ từ IP của người dùng (`my_ip`) |
| Private EC2 | Không có public IP, SSH (22) chỉ từ Security Group của Public EC2 |

## 2. Cấu trúc thư mục

```
.
├── main.tf                  # Gọi các module
├── variables.tf             # Biến đầu vào (region, my_ip, key_name, ...)
├── outputs.tf               # IP của 2 EC2 và vpc_id
├── provider.tf              # Provider AWS
├── terraform.tfvars.example # File mẫu cấu hình
├── modules/
│   ├── vpc/                 # VPC, subnets, IGW, NAT, EIP, route tables, default SG
│   ├── security_group/      # Security Group cho Public và Private EC2
│   └── ec2/                 # EC2 instance (dùng lại cho cả Public và Private)
└── cloudformation/
    └── template.yaml        # Template CloudFormation tương đương
```

## 3. Yêu cầu

- Terraform >= 1.3, AWS CLI đã cấu hình (`aws configure`) với IAM user có quyền tạo VPC/EC2
- Key Pair đã tạo sẵn trên AWS (ví dụ `lab01-key`) trong cùng region
- IP public của bạn: `curl https://checkip.amazonaws.com`

## 4. Chạy Terraform

```bash
cp terraform.tfvars.example terraform.tfvars
# Sửa my_ip (dạng CIDR, ví dụ 1.2.3.4/32) và key_name trong terraform.tfvars

terraform init
terraform validate
terraform plan
terraform apply          # gõ yes
```

Sau khi apply xong, Terraform in ra `public_ec2_public_ip`, `private_ec2_private_ip` và `vpc_id`.

Dọn dẹp (tránh bị tính tiền NAT Gateway):

```bash
terraform destroy        # gõ yes
```

> **Lưu ý:** không commit `terraform.tfvars`, `*.tfstate` và file `.pem` (đã có trong `.gitignore`).

## 5. Kết nối SSH

Thêm vào `~/.ssh/config` (thay IP bằng giá trị trong output):

```
Host lab-public
  HostName <public_ec2_public_ip>
  User ec2-user
  IdentityFile /đường/dẫn/lab01-key.pem

Host lab-private
  HostName <private_ec2_private_ip>
  User ec2-user
  IdentityFile /đường/dẫn/lab01-key.pem
  ProxyJump lab-public
```

```bash
ssh lab-public     # vào Public EC2
ssh lab-private    # vào Private EC2 thông qua Public EC2 (jump host)
```

## 6. Chạy CloudFormation

```bash
aws cloudformation deploy \
  --template-file cloudformation/template.yaml \
  --stack-name lab01-cfn \
  --parameter-overrides MyIp=<IP_CUA_BAN>/32 KeyName=lab01-key

aws cloudformation delete-stack --stack-name lab01-cfn
```

Hoặc tạo stack trên AWS Console bằng cách upload file `template.yaml`.

## 7. Test cases

| # | Test | Lệnh | Kết quả mong đợi |
|---|---|---|---|
| 1 | Triển khai hạ tầng | `terraform apply` | `Apply complete! Resources: 15 added` |
| 2 | SSH vào Public EC2 từ IP được phép | `ssh lab-public` | Kết nối thành công |
| 3 | SSH vào Public EC2 từ IP không được phép | Đổi `my_ip` sang IP khác rồi `ssh lab-public` | Timeout (bị Security Group chặn) |
| 4 | Public EC2 ra Internet | `curl -I https://google.com` / `curl https://checkip.amazonaws.com` | `HTTP/2 301`, ra public IP của Public EC2 |
| 5 | SSH từ Public sang Private | `ssh lab-private` | Kết nối thành công |
| 6 | SSH trực tiếp vào Private từ ngoài | `ssh -i key.pem ec2-user@<private_ip>` | Timeout (không có public IP) |
| 7 | Private EC2 ra Internet qua NAT | `curl https://checkip.amazonaws.com` | Ra Elastic IP của NAT Gateway |
| 8 | Dọn dẹp | `terraform destroy` | `Destroy complete! Resources: 15 destroyed` |

## 8. Bảo mật

- SSH vào Public EC2 chỉ từ một IP cụ thể (`/32`), biến `my_ip` bắt buộc khai báo (không có giá trị mặc định).
- Private EC2 không có public IP; Security Group chỉ cho SSH từ Security Group của Public EC2 (tham chiếu theo SG, không theo IP).
- Private Subnet chỉ đi ra Internet qua NAT Gateway.
- Default Security Group của VPC chỉ cho phép traffic nội bộ.
