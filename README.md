# AWS Fargate Vector Memory 🧠

[![Terraform](https://img.shields.io/badge/Terraform-1.0%2B-purple?logo=terraform)](https://www.terraform.io/)
[![AWS](https://img.shields.io/badge/AWS-ECS%20Fargate-orange?logo=amazon-aws)](https://aws.amazon.com/)
[![License](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)

A production-ready Terraform blueprint for deploying **Stateful Vector Databases** (ChromaDB, Qdrant, etc.) on **AWS ECS Fargate** with persistent **EFS** storage.

This architecture solves the "amnesia" problem in AI Agents by decoupling the compute (Agents) from the memory (Vector Store), allowing for a serverless, scalable, and persistent RAG (Retrieval Augmented Generation) infrastructure.

---

## 🏗 Architecture

![Architecture Diagram](./architecture_diagram.png)


### The Challenge
Running Vector Databases in standard containers is risky:
1.  **Data Loss:** If the container restarts, the in-memory index is lost.
2.  **Concurrency Issues:** Multiple agents trying to write to the same file-based DB (like SQLite/Chroma) cause locking conflicts and corruption.
3.  **Complexity:** Managed Vector DBs are great but can be expensive or face data sovereignty issues.

### The Solution
This stack implements a **Client-Server** pattern:
* **Storage Layer (EFS):** A scalable, serverless file system mounted to the database container. Data survives task restarts.
* **Database Layer (Singleton):** A single Fargate task runs the Vector DB (e.g., ChromaDB). It is the *exclusive writer* to the EFS, preventing corruption.
* **Compute Layer (Agents):** Multiple, stateless Agent containers (LangChain/LangGraph) scale up/down based on traffic.
* **Service Discovery:** AWS Cloud Map provides internal DNS (`vectordb.internal.local`), so agents automatically find the database.

---

## 🚀 Features

* **Serverless:** No EC2 instances to patch or manage.
* **Persistent:** Vector embeddings are stored on AWS EFS (Encrypted at rest).
* **Scalable Agents:** The Agent service sits behind an ALB and can auto-scale.
* **Internal Networking:** Database is isolated in private subnets; only accessible via internal Service Discovery.
* **Infrastructure as Code:** Fully modular Terraform configuration.

---

## 🛠 Prerequisites

* [Terraform](https://www.terraform.io/downloads.html) installed (v1.0+)
* [AWS CLI](https://aws.amazon.com/cli/) configured with appropriate credentials.
* **Docker images** pushed to ECR:
   - Vector database image (default: chromadb/chroma:latest)
   - AI agent image (update in terraform.tfvars)

---

## 📦 Deployment Guide

### 1. Clone the Repository
```bash
git clone [https://github.com/SmartTarun/aws-fargate-vector-memory.git](https://github.com/SmartTarun/aws-fargate-vector-memory.git)
cd aws-fargate-vector-memory/terraform
```

## Usage

### 1. Initialize Terraform

```bash
cd terraform
terraform init
```

### 2. Configure Variables

Copy the example variables file and update with your values:

```bash
cp terraform.tfvars.example terraform.tfvars
```

Edit `terraform.tfvars` and update:
- `agent_image`: Your ECR image URI for the AI agent
- `aws_region`: Your preferred AWS region
- Other variables as needed

### 3. Plan Deployment

Review the planned changes:

```bash
terraform plan
```

### 4. Deploy Infrastructure

```bash
terraform apply
```

Type `yes` when prompted to confirm.

### 5. Access Your Application

After deployment completes, get the load balancer URL:

```bash
terraform output load_balancer_url
```

## Important Configuration Notes

### Agent Image
Update the `agent_image` variable in `terraform.tfvars` with your actual ECR image:
```hcl
agent_image = "123456789012.dkr.ecr.us-east-1.amazonaws.com/agent-repo:latest"
```

### Health Check Endpoint
The agent service must expose a `/health` endpoint for the load balancer health checks.

### Vector Database
- The vector database runs as a singleton (desired_count = 1) to prevent data corruption
- Data is persisted on EFS at `/chroma/chroma`
- Accessible internally at `vectordb.internal.local:8000`

### Scaling
To scale the agent service, update `agent_desired_count` in `terraform.tfvars` and run:
```bash
terraform apply
```

## Outputs

After deployment, the following outputs are available:

- `load_balancer_url`: Public URL to access your application
- `vpc_id`: VPC identifier
- `ecs_cluster_name`: ECS cluster name
- `efs_file_system_id`: EFS file system ID
- `vectordb_discovery_endpoint`: Internal endpoint for vector database

View all outputs:
```bash
terraform output
```

## Cleanup

To destroy all resources:

```bash
terraform destroy
```

Type `yes` when prompted to confirm.

## Security Considerations

1. **Update Security Groups**: Restrict ALB ingress to specific IP ranges instead of `0.0.0.0/0`
2. **Enable HTTPS**: Add SSL/TLS certificate to the load balancer listener
3. **Secrets Management**: Use AWS Secrets Manager for sensitive configuration
4. **VPC Endpoints**: Add VPC endpoints for ECR, CloudWatch, and other AWS services to avoid NAT costs
5. **Enable Encryption**: EFS encryption is enabled by default

## Cost Optimization

- **Fargate Spot**: Consider using Fargate Spot for non-critical workloads
- **Auto Scaling**: Implement auto-scaling policies based on CPU/memory metrics
- **NAT Gateway**: Currently using public subnets for ECS tasks; consider NAT Gateway for production

## Troubleshooting

### Check ECS Service Status
```bash
aws ecs describe-services --cluster ai-agent-cluster --services agent-service vectordb-service
```

### View Logs
```bash
aws logs tail /ecs/ai-agent --follow
```

### Check Task Health
```bash
aws ecs list-tasks --cluster ai-agent-cluster
aws ecs describe-tasks --cluster ai-agent-cluster --tasks <task-arn>
```

