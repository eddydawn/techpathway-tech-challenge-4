# TechPathway Enterprise Capstone --- Tech Challenge 4

A three-service Flask application deployed on **Amazon EKS**,
provisioned with **Terraform**, using Kubernetes persistent volumes for
SQLite data and Prometheus/Grafana for infrastructure and workload
monitoring.

> **Project status:** Deployed and validated in AWS `us-east-1`. The
> `weekly-call` application is exposed through an AWS Application Load
> Balancer. The supporting services are internal Kubernetes services.

## Architecture

``` text
                         Internet
                            |
                     AWS Application
                     Load Balancer
                            |
                    weekly-call :5111
                    (public entry point)
                            |
              +-------------+-------------+
              |                           |
      action-messages               techpathway-warehouse
          :5001                           :5002
      (ClusterIP)                      (ClusterIP)
              |                           |
       SQLite PVC                    SQLite PVC

             All three workloads run in Amazon EKS

     Prometheus collects metrics  --->  Grafana dashboards
              (monitoring namespace; internal access)
```

### Application services

  -----------------------------------------------------------------------------------
  Service                   Purpose               Kubernetes service Health endpoint
                                                                port 
  ------------------------- ------------------ --------------------- ----------------
  `weekly-call`             Main                                5111 `/health`
                            storefront/admin                         
                            application                              

  `action-messages`         Notification                        5001 `/health`
                            service                                  

  `techpathway-warehouse`   Warehouse and                       5002 `/health`
                            inventory service                        
  -----------------------------------------------------------------------------------

The main application communicates with the supporting services through
Kubernetes DNS:

-   `http://action-messages:5001`
-   `http://techpathway-warehouse:5002`

Only `weekly-call` is exposed externally. The supporting services use
internal `ClusterIP` services.

## AWS and Kubernetes infrastructure

-   **Amazon EKS:** `tech-challenge-4-cluster`
-   **AWS Region:** `us-east-1`
-   **Provisioning:** Terraform
-   **Container registry:** Amazon Elastic Container Registry (ECR)
-   **Networking:** VPC with public and private subnets
-   **Ingress/load balancing:** AWS Load Balancer Controller and an
    Application Load Balancer
-   **Storage:** Encrypted Amazon EBS `gp3` volumes, provisioned through
    the EBS CSI driver
-   **Application persistence:** One persistent volume claim for each
    service's SQLite database
-   **Deployment strategy:** Kubernetes Deployments and ClusterIP
    Services

The application Deployments use persistent volume claims so application
data survives pod replacement. The application Deployments use a
`Recreate` strategy to avoid multiple pods writing to the same SQLite
volume at the same time.

## Monitoring

The project uses the Prometheus community `kube-prometheus-stack` Helm
chart.

-   **Prometheus** collects Kubernetes and container metrics.
-   **Grafana** displays the metrics in a custom dashboard named
    **TechPathway --- Application Monitoring**.
-   The dashboard includes:
    1.  Application CPU usage
    2.  Application memory usage
    3.  Application pod availability

Grafana and Prometheus are kept internal to the cluster. Grafana can be
accessed locally with port forwarding:

``` bash
kubectl port-forward -n monitoring svc/monitoring-grafana 3000:80
```

Then open <http://localhost:3000> in a browser. Sign in using the
Grafana credentials configured for the deployment. Do not commit
passwords or Kubernetes Secret values to this repository.

## Repository layout

``` text
.
├── action-messages/              # Notification Flask service
├── techpathway-warehouse/        # Warehouse Flask service
├── weekly-call/                  # Main Flask application
├── terraform/                    # AWS infrastructure as code
├── k8s/
│   ├── apps/                      # Deployments, services and ingress
│   └── storage/                   # StorageClass and PVC manifests
├── monitoring-values.yaml         # Helm values for monitoring stack
└── Dawn Peters - Tech Challenge 4.docx
                                   # Project report and screenshot evidence
```

## Tools and technologies

-   Python and Flask
-   Docker
-   Amazon Web Services (AWS)
-   Amazon EKS and Kubernetes
-   Terraform
-   Amazon ECR
-   Application Load Balancer (ALB)
-   Amazon EBS and EBS CSI driver
-   Helm
-   Prometheus
-   Grafana
-   Git and GitHub

## Deployment notes

This repository contains the Terraform configuration, Kubernetes
manifests, and Helm values used for the project. To reproduce the
deployment:

1.  Install and configure the AWS CLI, Terraform, `kubectl`, Docker,
    Helm, and `eksctl` as needed.
2.  Configure AWS credentials and select the intended AWS account and
    region.
3.  Review the Terraform variables and infrastructure configuration
    before running Terraform.
4.  Build and push the application container images to the corresponding
    ECR repositories.
5.  Create the required Kubernetes Secrets (including the main
    application's Flask secret) without placing secret values in Git.
6.  Apply the storage and application Kubernetes manifests.
7.  Install/configure the AWS Load Balancer Controller and apply the
    ingress manifest.
8.  Install the Prometheus/Grafana stack using `monitoring-values.yaml`.
9.  Verify pod readiness, service health endpoints, persistent storage,
    ALB target health, and Grafana metrics.

**Important:** Resource names, image tags, account settings, and secret
values may need to be adjusted for another AWS account or environment.
Review the manifests and Terraform variables before applying them. Do
not commit Terraform state files, saved plan files, `.env` files,
database files, credentials, or generated password files.

## Validation and evidence

The project validation included:

-   All three application pods running and ready.
-   Application health endpoints returning successful responses.
-   Internal connectivity from `weekly-call` to both supporting
    services.
-   Persistent application data retained after pod replacement.
-   The ALB target reporting healthy and the main application loading
    through the ALB.
-   Prometheus and Grafana running with persistent storage.
-   The custom Grafana dashboard displaying CPU, memory, and pod
    availability metrics.

See **Dawn Peters - Tech Challenge 4.docx** in this repository for the
project report and screenshot evidence.

## Future improvements

-   Configure HTTPS with an AWS Certificate Manager certificate and an
    HTTPS ALB listener.
-   Add application-level metrics such as request rate, response
    latency, and error rate.
-   Move SQLite databases to a managed database service for a production
    multi-replica architecture.
-   Add alerting and log aggregation.
-   Add automated CI/CD workflows for image builds, security checks, and
    deployments.

------------------------------------------------------------------------

**Author:** Dawn Peters\
**Project:** TechPathway Enterprise Capstone --- Tech Challenge 4
