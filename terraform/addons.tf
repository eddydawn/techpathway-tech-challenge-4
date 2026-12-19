# EKS Pod Identity Agent
resource "aws_eks_addon" "pod_identity" {
  cluster_name  = aws_eks_cluster.main.name
  addon_name    = "eks-pod-identity-agent"
  addon_version = "v1.5.0-eksbuild.3"

  depends_on = [
    aws_eks_node_group.main
  ]
}

# Associate the EBS CSI controller service account with its IAM role
resource "aws_eks_pod_identity_association" "ebs_csi" {
  cluster_name    = aws_eks_cluster.main.name
  namespace       = "kube-system"
  service_account = "ebs-csi-controller-sa"
  role_arn        = aws_iam_role.ebs_csi.arn

  depends_on = [
    aws_eks_addon.pod_identity,
    aws_iam_role_policy_attachment.ebs_csi
  ]
}

# AWS EBS CSI Driver
resource "aws_eks_addon" "ebs_csi" {
  cluster_name  = aws_eks_cluster.main.name
  addon_name    = "aws-ebs-csi-driver"
  addon_version = "v1.69.0-eksbuild.1"

  depends_on = [
    aws_eks_pod_identity_association.ebs_csi
  ]
}
