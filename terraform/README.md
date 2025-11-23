# AI Agent Infrastructure - Terraform Configuration

This Terraform configuration deploys an AI agent application with a vector database on AWS using ECS Fargate.

## Architecture Overview

The infrastructure includes:
- **VPC** with public and private subnets across 2 availability zones
- **EFS** for persistent vector database storage
- **ECS Fargate** cluster running:
  - Vector Database service (ChromaDB) with EFS storage
  - AI Agent service (LangChain-based)
- **Application Load Balancer** for external access
- **Service Discovery** for internal service communication
- **CloudWatch** for logging

### Architecture Diagram

![AI Agent Infrastructure on AWS Fargate](../.gemini/antigravity/brain/5283ae84-7f39-42e1-9623-6cef32cebb0c/aws_architecture_diagram_1763896975923.png)

### Architecture Components

**Public Layer:**
- **Application Load Balancer**: Routes external traffic to agent services
- **Internet Gateway**: Provides internet connectivity

**Private App Layer (ECS Fargate Cluster):**
- **Agent Service (LangChain)**: Scalable multi-container service that handles user requests
- **Vector DB Service**: Singleton service running ChromaDB/Qdrant for vector storage
- **AWS Cloud Map**: Service discovery for internal DNS resolution (`vectordb.internal.local`)

**Private Storage Layer:**
- **AWS EFS**: Persistent storage for vector database data

### Traffic Flow

1. **User Request** → ALB via HTTPS
2. **ALB** → Agent Service (`/chat`, `/health` endpoints)
3. **Agent Service** → Vector DB Service (RAG queries via API)
4. **Agent Service** → Cloud Map (service discovery for DB endpoint)
5. **Vector DB Service** → EFS (persistent data storage at `/chroma/chroma`)


## File Structure

```
terraform/
├── provider.tf           # Terraform and AWS provider configuration
├── variables.tf          # Input variables
├── networking.tf         # VPC, subnets, security groups
├── storage.tf            # EFS file system
├── ecs-cluster.tf        # ECS cluster and service discovery
├── vectordb-service.tf   # Vector database ECS service
├── agent-service.tf      # AI agent ECS service
├── load-balancer.tf      # Application Load Balancer
├── iam.tf                # IAM roles and policies
├── outputs.tf            # Output values
└── terraform.tfvars.example  # Example variables file
```

## Prerequisites

1. **AWS CLI** configured with appropriate credentials
2. **Terraform** >= 1.0
3. **Docker images** pushed to ECR:
   - Vector database image (default: chromadb/chroma:latest)
   - AI agent image (update in terraform.tfvars)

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

## License

MIT
