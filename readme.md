# AWS Cloud-Native Infrastructure & CI/CD Pipeline

![CI/CD Status](https://img.shields.io/badge/CI%2FCD-GitHub_Actions-brightgreen?logo=github-actions)
![Terraform](https://img.shields.io/badge/IaC-Terraform_1.5+-623CE4?logo=terraform)
![AWS](https://img.shields.io/badge/Cloud-AWS-FF9900?logo=amazonaws)

This project provides a production-ready, highly available AWS containerized infrastructure orchestrated via **Terraform**. It delivers a complete closed-loop solution ranging from underlying network isolation and automated container orchestration to elastic scaling and GitOps CI/CD delivery.

---

##  Architecture

![AWS Cloud-Native Architecture](./architecture-aws.dot.png)

*(The diagram above is auto-generated using the Python `diagrams` library)*

---

##  Key Features

This architecture moves beyond a simple "toy project" and adopts enterprise-grade production standards:

*  **Network Security & Isolation (VPC Design)**
  * Implements a Multi-AZ (Availability Zone) high-availability architecture.
  * Compute containers (ECS Fargate) are deployed exclusively in **Private Subnets**, blocking direct internet access.
  * Only inbound traffic filtered through the Application Load Balancer (ALB) is allowed into the compute layer via strict Security Group rules.
*  **Adaptive Auto Scaling**
  * Abandons static replica counts in favor of Target Tracking policies based on **CPU (70%)** and **Memory (80%)** utilization.
  * Automatically scales out during traffic spikes (Max: 10) and scales in during off-peak hours (Min: 2) to optimize cloud computing costs.
*  **Remote State & Team Collaboration**
  * Eliminates the single point of failure associated with local `.tfstate` files.
  * Utilizes **Amazon S3** for encrypted state storage and **DynamoDB** for State Locking, ensuring safe and consistent multi-user collaboration and preventing state corruption.
*  **GitOps Automated Delivery (CI/CD)**
  * Deeply integrated with **GitHub Actions**. Code pushes automatically trigger Terraform formatting and syntax compliance checks (IaC Quality Gate).
  * Automates Docker image building, pushing to ECR, and triggering ECS zero-downtime rolling updates.

---

##  Project Structure

```text
aws-docker/
├── .github/workflows/ 
│   └── deploy.yml          # GitHub Actions CI/CD pipeline
├── app/                    # Application source code (Node.js/Python/Go, etc.)
│   ├── src/
│   └── Dockerfile          # Container image build script
├── infra/                  # Infrastructure as Code (Terraform)
│   ├── providers.tf        # AWS Provider & S3 Backend configuration
│   ├── vpc.tf              # Network topology (VPC, Subnets, Route Tables)
│   ├── alb.tf              # Public Gateway, Load Balancer, and Target Groups
│   ├── ecr.tf              # Image registry and lifecycle policies
│   ├── ecs.tf              # Fargate cluster and Auto Scaling policies
│   ├── variables.tf        # Parameterized variables
│   └── outputs.tf          # Key outputs (e.g., ALB DNS name)
├── generate_arch.py        # Architecture diagram generation script
└── architecture.png        # Auto-generated architecture diagram