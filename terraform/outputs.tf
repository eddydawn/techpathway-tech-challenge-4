
# ECR repository URLs
output "ecr_repository_urls" {
  description = "URLs of the application ECR repositories"

  value = {
    for name, repository in aws_ecr_repository.apps :
    name => repository.repository_url
  }
}

# VPC ID
output "vpc_id" {
  description = "ID of the project VPC"
  value       = aws_vpc.main.id
}

# Public subnet IDs
output "public_subnet_ids" {
  description = "IDs of the public subnets"
  value       = aws_subnet.public[*].id
}

# Private subnet IDs
output "private_subnet_ids" {
  description = "IDs of the private subnets"
  value       = aws_subnet.private[*].id
}

# EKS cluster name
output "eks_cluster_name" {
  description = "Name of the EKS cluster"
  value       = aws_eks_cluster.main.name
}

# EKS cluster endpoint
output "eks_cluster_endpoint" {
  description = "Kubernetes API endpoint"
  value       = aws_eks_cluster.main.endpoint
}

# EKS worker node group
output "eks_node_group_name" {
  description = "Name of the managed EKS node group"
  value       = aws_eks_node_group.main.node_group_name
}
