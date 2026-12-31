# End-to-End DevOps CI/CD Pipeline and AWS Infrastructure Automation

## Project Overview

This project demonstrates an end-to-end DevOps implementation that automates application building, testing, containerization, infrastructure provisioning, deployment and monitoring.

The application is developed using Python and FastAPI, containerized using Docker and deployed on AWS EC2. Jenkins automates the CI/CD pipeline, while Terraform manages AWS infrastructure. Nginx acts as a reverse proxy, and Prometheus, Grafana and AWS CloudWatch provide monitoring capabilities.

## Project Objectives

- Automate application build, testing and deployment.
- Implement Infrastructure as Code using Terraform.
- Deploy containerized applications on AWS.
- Automate deployment and rollback using Bash scripting.
- Configure Nginx as a reverse proxy.
- Monitor application and infrastructure performance.
- Implement application health checks and troubleshooting.

## Technology Stack

| Technology | Purpose |
|---|---|
| Python and FastAPI | Application development |
| Pytest | Automated testing |
| Git and GitHub | Version control |
| Jenkins | CI/CD automation |
| Docker | Containerization |
| Amazon ECR | Container image registry |
| AWS EC2 | Cloud deployment |
| AWS VPC | Cloud networking |
| AWS IAM | Access management |
| Terraform | Infrastructure as Code |
| Bash | Deployment automation |
| Nginx | Reverse proxy |
| Prometheus | Metrics collection |
| Grafana | Monitoring dashboards |
| AWS CloudWatch | Infrastructure monitoring |
| Ubuntu Linux | Server environment |

## System Architecture

```mermaid
flowchart TD
    A[Developer] --> B[GitHub Repository]
    B -->|SCM Polling| C[Jenkins CI/CD Server]

    C --> D[Build and Test]
    D --> E[Docker Image Build]
    E --> F[Amazon ECR]

    C -->|SSH Deployment| G[Bash Deployment Script]
    F -->|Pull Docker Image| G
    G --> H[Docker Application on EC2]

    U[End Users] --> I[Nginx Reverse Proxy]
    I --> H

    J[Terraform] -.->|Provision| C
    J -.->|Provision| F
    J -.->|Provision| K[AWS VPC and EC2]

    H --> L[Prometheus]
    M[Node Exporter] --> L
    L --> N[Grafana Dashboard]
    K --> O[AWS CloudWatch]
```

## AWS Infrastructure

The AWS infrastructure is provisioned using Terraform.

| Resource | Configuration |
|---|---|
| AWS Region | eu-north-1 |
| VPC | 10.0.0.0/16 |
| Public Subnet | 10.0.1.0/24 |
| Jenkins EC2 | t3.medium |
| Application EC2 | t3.small |
| Operating System | Ubuntu 24.04 |
| Container Registry | Amazon ECR |
| Jenkins Port | 8080 |
| Application Port | 8000 |
| Nginx Port | 80 |
| Grafana Port | 3000 |
| Prometheus Port | 9090 |
| Node Exporter Port | 9100 |

Jenkins access is restricted to the administrator's IP address. Application port 8000 and monitoring ports are not directly exposed to the internet.

## Project Structure

```text
devops-cicd-project/
│
├── app/
│   ├── __init__.py
│   └── main.py
│
├── tests/
│   └── test_main.py
│
├── terraform/
│   ├── main.tf
│   ├── variables.tf
│   ├── outputs.tf
│   ├── terraform.tfvars
│   ├── jenkins-init.sh
│   └── app-init.sh
│
├── scripts/
│   ├── deploy.sh
│   └── rollback.sh
│
├── nginx/
│   └── default.conf
│
├── monitoring/
│   ├── prometheus.yml
│   └── docker-compose.yml
│
├── Dockerfile
├── Jenkinsfile
├── requirements.txt
├── requirements-dev.txt
├── .dockerignore
├── .gitignore
└── README.md
```

## Prerequisites

- AWS account
- GitHub account
- Python 3
- Git
- Docker Desktop
- Terraform
- AWS CLI
- Visual Studio Code
- SSH key pair

## Installation and Deployment

### Step 1: Clone the Repository

```bash
git clone https://github.com/YOUR_USERNAME/devops-cicd-project.git

cd devops-cicd-project
```

### Step 2: Run the Application Locally

Create a Python virtual environment.

```powershell
python -m venv venv

.\venv\Scripts\Activate.ps1

pip install -r requirements-dev.txt
```

Start the FastAPI application.

```bash
python -m uvicorn app.main:app --reload
```

Access the application:

```text
http://localhost:8000
```

### Step 3: Run Automated Tests

```bash
python -m pytest tests/ -v
```

The test cases validate application availability, health status and application information.

### Step 4: Build and Run Docker Container

```bash
docker build -t devops-app:1.0 .
```

Stop the local Uvicorn server before running the container.

```bash
docker run -d \
  --name devops-app \
  -p 8000:8000 \
  devops-app:1.0
```

Verify the container.

```bash
docker ps

docker logs devops-app
```

### Step 5: Configure AWS CLI

```bash
aws configure

aws sts get-caller-identity
```

Configure AWS credentials and select the appropriate AWS region. Temporary credentials are recommended.

### Step 6: Provision AWS Infrastructure

Create an EC2 SSH key pair named `devops-key`.

Navigate to the Terraform directory.

```bash
cd terraform
```

Create a local `terraform.tfvars` file.

```hcl
aws_region = "eu-north-1"
key_name   = "devops-key"
my_ip      = "YOUR_PUBLIC_IP/32"
```

Initialize and validate Terraform.

```bash
terraform init

terraform fmt

terraform validate

terraform plan
```

Provision the infrastructure.

```bash
terraform apply
```

Retrieve infrastructure information.

```bash
terraform output
```

Terraform provisions:

- Virtual Private Cloud
- Public subnet
- Internet gateway
- Route table
- Security groups
- Jenkins EC2 instance
- Application EC2 instance
- IAM roles and instance profiles
- Amazon ECR repository

### Step 7: Configure Jenkins

Connect to the Jenkins EC2 instance.

```bash
ssh -i devops-key.pem ubuntu@JENKINS_PUBLIC_IP
```

Wait for the initialization script to finish.

```bash
sudo cloud-init status --wait
```

Configure the Jenkins package repository using the official Jenkins Linux installation documentation.

https://www.jenkins.io/doc/book/installing/linux/

Install Jenkins.

```bash
sudo apt update

sudo apt install jenkins -y

sudo systemctl enable --now jenkins
```

Configure Docker access.

```bash
sudo usermod -aG docker jenkins

sudo systemctl restart jenkins
```

Retrieve the initial administrator password.

```bash
sudo cat /var/lib/jenkins/secrets/initialAdminPassword
```

Access Jenkins:

```text
http://JENKINS_PUBLIC_IP:8080
```

Install the required plugins:

- Git
- GitHub
- Pipeline
- Credentials Binding
- SSH Agent
- JUnit

Add the application server SSH private key to Jenkins Credentials using the credential ID `ec2-ssh-key`.

Verify the application server SSH host fingerprint and configure the Jenkins user's `known_hosts` file before deployment.

### Step 8: Configure Nginx

Copy the Nginx configuration to the application server.

```bash
scp -i devops-key.pem nginx/default.conf \
  ubuntu@APP_PUBLIC_IP:/tmp/default.conf
```

Connect to the application server.

```bash
ssh -i devops-key.pem ubuntu@APP_PUBLIC_IP
```

Apply the configuration.

```bash
sudo cp /tmp/default.conf /etc/nginx/sites-available/default

sudo nginx -t

sudo systemctl reload nginx
```

Nginx forwards incoming HTTP requests from port 80 to the Docker application running on port 8000.

### Step 9: Configure the CI/CD Pipeline

Update the AWS account ID, AWS region and application server private IP in the Jenkinsfile.

Create a new Jenkins Pipeline project with the following configuration:

- Pipeline name: `devops-cicd-pipeline`
- Definition: Pipeline script from SCM
- SCM: Git
- Repository: GitHub repository URL
- Branch: `*/main`
- Script path: `Jenkinsfile`

Enable Poll SCM using:

```text
H/2 * * * *
```

Click Build Now to execute the initial deployment.

## CI/CD Pipeline Workflow

```mermaid
flowchart LR
    A[Git Push] --> B[Checkout]
    B --> C[Build and Test]
    C --> D{Tests Passed?}
    D -->|No| E[Pipeline Failed]
    D -->|Yes| F[Docker Build]
    F --> G[Push to ECR]
    G --> H[Deploy to EC2]
    H --> I{Health Check}
    I -->|Passed| J[Deployment Successful]
    I -->|Failed| K[Automatic Rollback]
```

The pipeline consists of six stages:

1. **Checkout:** Retrieves the latest source code from GitHub.
2. **Build and Test:** Installs Python dependencies and executes automated test cases.
3. **Docker Build:** Creates a versioned Docker image.
4. **ECR Push:** Uploads the Docker image to Amazon ECR.
5. **Deployment:** Connects to the application server using SSH and executes the Bash deployment script.
6. **Verification:** Validates application availability through Nginx.

If automated tests fail, the pipeline stops before deployment.

## Automated Deployment and Rollback

The Bash deployment script performs the following operations:

- Authenticates with Amazon ECR.
- Pulls the versioned Docker image.
- Preserves the previous application container.
- Starts the new application container.
- Performs application health checks.
- Restores the previous container if the new container fails its health check.

Manual rollback can also be performed by copying `scripts/rollback.sh` to the application server and executing:

```bash
bash rollback.sh
```

The deployment uses a single application container, so brief downtime may occur during container replacement.

## Application Endpoints

| Endpoint | Description |
|---|---|
| `/` | Application dashboard |
| `/health` | Application health status |
| `/api/info` | Version and environment information |
| `/docs` | Swagger API documentation |
| `/metrics` | Internal Prometheus metrics |

The deployed application is accessible at:

```text
http://APP_PUBLIC_IP
```

## Monitoring and Observability

### Prometheus

Prometheus collects application metrics, including:

- Application availability
- HTTP request count
- Request duration
- HTTP error rate

### Node Exporter

Node Exporter collects Linux infrastructure metrics, including:

- CPU utilization
- Memory utilization
- Disk usage
- Network statistics

### Grafana

Grafana visualizes application and infrastructure metrics using monitoring dashboards.

Copy the monitoring directory to the application server.

```bash
scp -i devops-key.pem -r monitoring \
  ubuntu@APP_PUBLIC_IP:/home/ubuntu/
```

Install Docker Compose on the application server.

```bash
sudo apt update

sudo apt install -y docker-compose-v2
```

Start monitoring services.

```bash
cd ~/monitoring

read -rsp "Grafana password: " GRAFANA_PASSWORD

export GRAFANA_PASSWORD

docker compose up -d

unset GRAFANA_PASSWORD
```

Verify monitoring containers.

```bash
docker compose ps
```

Access Grafana and Prometheus through SSH port forwarding.

```bash
ssh -i devops-key.pem \
  -L 3000:127.0.0.1:3000 \
  -L 9090:127.0.0.1:9090 \
  ubuntu@APP_PUBLIC_IP
```

| Service | URL |
|---|---|
| Grafana | http://localhost:3000 |
| Prometheus | http://localhost:9090 |

Configure Prometheus as the Grafana data source using `http://127.0.0.1:9090`.

### AWS CloudWatch

AWS CloudWatch monitors EC2 CPU utilization, network activity and instance status checks.

A CloudWatch alarm can be configured to send an SNS email notification when CPU utilization exceeds 80%.

## Security Implementation

- IAM roles for AWS service authentication.
- Restricted security group inbound rules.
- SSH key-based authentication.
- Jenkins Credentials for sensitive deployment credentials.
- Private Amazon ECR repository.
- Docker application running as a non-root user.
- Encrypted EC2 root volumes.
- IMDSv2 enabled on EC2 instances.
- Immutable Docker image tags.
- Container image scanning.
- Monitoring services accessible through SSH tunneling.
- Sensitive files excluded using `.gitignore`.

## Troubleshooting

| Issue | Troubleshooting Command |
|---|---|
| Jenkins service failure | `sudo journalctl -u jenkins` |
| Docker container failure | `docker logs devops-app` |
| Nginx configuration error | `sudo nginx -t` |
| Application unavailable | `curl http://localhost:8000/health` |
| High CPU utilization | `top` |
| Memory issues | `free -h` |
| Disk space issues | `df -h` |
| Port conflicts | `sudo ss -tulnp` |
| Container resource usage | `docker stats` |
| AWS authentication failure | `aws sts get-caller-identity` |
| Monitoring container failure | `docker compose logs` |

## Project Screenshots

### Application Dashboard

Add a screenshot of the deployed application.

### Jenkins CI/CD Pipeline

Add a screenshot of a successful Jenkins pipeline execution.

### AWS EC2 Instances

Add a screenshot of the Jenkins and application EC2 instances.

### Amazon ECR

Add a screenshot of versioned Docker images stored in ECR.

### Terraform Infrastructure

Add a screenshot of successful Terraform provisioning.

### Grafana Monitoring Dashboard

Add a screenshot showing CPU, memory and application metrics.

### Prometheus Targets

Add a screenshot showing active monitoring targets.

## Key Learning Outcomes

Through this project, I gained practical experience in:

- End-to-end CI/CD pipeline implementation.
- AWS cloud infrastructure management.
- Infrastructure as Code using Terraform.
- Docker containerization and image management.
- Linux server administration.
- Bash scripting and deployment automation.
- Reverse proxy configuration.
- Application monitoring and observability.
- Infrastructure troubleshooting.
- Automated health checks and rollback strategies.

## Future Enhancements

- Kubernetes deployment using Amazon EKS.
- Ansible-based configuration management.
- HTTPS using SSL/TLS certificates.
- Blue-green and rolling deployments.
- SonarQube code quality analysis.
- Trivy container vulnerability scanning.
- Centralized logging using Loki or ELK Stack.
- Terraform remote state management.
- Automated Slack or email deployment notifications.
- AWS Application Load Balancer and Auto Scaling.

## Infrastructure Cleanup

To avoid unnecessary AWS charges, remove the infrastructure when it is no longer required.

```bash
cd terraform

terraform plan -destroy

terraform destroy
```

Delete ECR images if required before destroying the repository. Back up Jenkins configuration and monitoring data before deleting EC2 instances.

## Author

**Yuvaraj**

B.E. in Computer Science and Business Systems

Srinivas Institute of Technology, Mangaluru

Interests: DevOps, Cloud Computing, Software Engineering and Infrastructure Automation.
