# Three-Tier Architecture Infrastructure on AWS using Terraform

## Project Overview
This project implements a **Three-Tier Architecture** on **AWS** using **Terraform (Infrastructure as Code)**.  
The architecture is designed with **network isolation, security, scalability, and automation** in mind.

Terraform provisions the entire infrastructure, including networking, compute, and security components.

# Architecture Diagram

![](./Pictures/Terraform.drawio.png)

## Architecture Breakdown

### 1. Web Tier (Presentation Layer)
- EC2 instances in **public subnets**
- Internet-facing
- Handles HTTP traffic

### 2.Application Tier (Business Logic)
- EC2 instances in **private subnets**
- Communicates only with Web Tier and Database Tier
- No direct internet access

### 3. Database Tier (Data Layer)
- EC2 instance in **private subnet**
- Accessible only from Application Tier

## Deployment Steps

### Step-1: Write following configuration files:-
  - main.tf
  - variable.tf
  - output.tf
      
### Step-2: Apply Infrastructure

Use the following command to apply the above infrastructure-
        
        terraform plan
        terraform apply --auto-approve

![](./Pictures/1.png)

- Here is the output

![](./Pictures/2.png)

## Resources Created After `terraform apply`

Once the `terraform apply` command is executed successfully, Terraform provisions the following AWS resources:

### Terraform backend bucket

![](./Pictures/s3.png)

###  Networking Resources
**1. One VPC**
  - Custom CIDR block for isolated networking

  ![](./Pictures/3.png)

**2. Two Subnets**
  - 1 Public Subnet (Web Tier)
  - 2 Private Subnets (App Tier & Database Tier)

  ![](./Pictures/4.png)
  
**3. Two Route Tables**
   - Public route table with internet gateway route
   - Private route table with NAT Gateway route
   - Route Table Association
     - Associates public subnet with internet route table

   ![](./Pictures/5.png)
**4. One Internet Gateway**
   - Enables internet access for public subnet
   
   ![](./Pictures/6.png)

**5. NAT Gateway and Elastic IP**
  
  - NAT Gateway created in **public subnet**

  ![](./Pictures/7.png)

  - **Elastic IP** attached only to **NAT Gateway**

  ![](./Pictures/8.png)

**6. Security Group**
   
   - Allows HTTP (Port 80) and SSH(22) from the internet
   - Allows MySQL traffic only from App Tier on Port 3306

   ![](./Pictures/9.png)

**7. Three EC2 Instances**

- **Web Tier EC2**
    - Deployed in public subnet
    - Public IP assigned
- **Application Tier EC2**
    - Deployed in private subnet
    - No public access
- **Database Tier EC2**
    - Deployed in private subnet
    - Fully isolated from internet

![](./Pictures/10.png)

### Security Design

- Web Tier → Internet access allowed

- App Tier → Only Web Tier access

- DB Tier → Only App Tier access

- Private subnets prevent direct exposure

### Cleanup (Important)
      terraform destroy --auto-approve

##  Conclusion
This project demonstrates how Terraform can automate deployment of a secure, scalable Three-Tier Architecture on AWS.
It follows real-world DevOps best practices and is suitable for learning, interviews, and production-ready designs.


##  Access Terraform Source Code

All Terraform configuration files used to build this three-tier architecture are available in this repository.

Clone the repository to get started:

```bash
git https://github.com/iamsakshi7108/3-Tier-Architecture-using-Terraform.git



