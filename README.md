# DevOps Assessment – Terraform & Database Reliability

## Overview

This repository contains my solution for the DevOps Assessment. The project demonstrates infrastructure design using Terraform and practical database reliability tasks using PostgreSQL running in Docker.

The solution includes:

- Infrastructure as Code (Terraform)
- Reusable Terraform modules
- Environment-specific configurations (Development & Production)
- Local PostgreSQL using Docker Compose
- Database migrations
- Seed data generation
- Query optimization using indexes
- Database backup and restore scripts
- GitHub Actions for Terraform validation

---

# Architecture

```
                Internet
                    │
                    ▼
      Application Load Balancer (ALB)
                    │
                    ▼
             ECS Fargate Service
                    │
                    ▼
            Amazon RDS PostgreSQL
```

RDS is deployed in private subnets and is accessible only from the ECS service through dedicated security groups.

---

# Project Structure

```
terraform_assessment/
│
├── infra/
│   ├── modules/
│   │   ├── network/
│   │   ├── ecs/
│   │   └── rds/
│   │
│   └── envs/
│       ├── dev/
│       └── prod/
│
├── docker/
│   └── docker-compose.yml
│
├── database/
│   ├── migrations/
│   ├── seeds/
│   └── indexes/
│
├── scripts/
│   ├── backup.sh
│   └── restore.sh
│
├── .github/
│   └── workflows/
│
├── README.md
└── .gitignore
```

---

# Technologies Used

- Terraform
- AWS
- ECS Fargate
- Application Load Balancer
- RDS PostgreSQL
- Docker Compose
- PostgreSQL
- GitHub Actions
- Bash

---

# Terraform Infrastructure

The infrastructure has been implemented using reusable Terraform modules.

### Network Module

- VPC
- Internet Gateway
- NAT Gateway
- Public Subnets
- Private Subnets
- Route Tables

### ECS Module

- ECS Cluster
- ECS Task Definition
- ECS Service
- Application Load Balancer
- Target Group
- Listener
- CloudWatch Logs
- IAM Roles

### RDS Module

- PostgreSQL
- DB Subnet Group
- Parameter Group
- Security Groups

Only the ECS Security Group is allowed to connect to the RDS instance.

---

# Environment Configuration

Two environments are provided.

## Development

- Small resource sizing
- Backup retention: **3 Days**
- Deletion Protection: **Disabled**

## Production

- Larger resource sizing
- Backup retention: **30 Days**
- Deletion Protection: **Enabled**

---

# Terraform Commands

Move to the required environment.

```bash
cd infra/envs/dev
```

Initialize Terraform.

```bash
terraform init
```

Format Terraform code.

```bash
terraform fmt -recursive
```

Validate configuration.

```bash
terraform validate
```

Generate execution plan.

```bash
terraform plan
```

---

# Local Database Setup

Start PostgreSQL.

```bash
cd docker

docker compose up -d
```

Verify the container.

```bash
docker ps
```

---

# Database Schema

The database contains two tables.

### hotel_bookings

Stores hotel booking information including:

- Organization
- Hotel
- City
- Check-in Date
- Check-out Date
- Booking Amount
- Booking Status

### booking_events

Stores booking lifecycle events using JSON payloads.

---

# Database Migration

Migration file:

```
database/migrations/001_create_tables.sql
```

Run manually if required.

```bash
psql -U appuser -d appdb -f database/migrations/001_create_tables.sql
```

---

# Seed Data

Seed script:

```
database/seeds/seed.sql
```

The seed script generates:

- 100 Hotel Bookings
- Multiple Organizations
- Multiple Hotels
- Multiple Cities
- Multiple Booking Statuses
- Booking Events

Load the seed data.

```bash
psql -U appuser -d appdb -f database/seeds/seed.sql
```

---

# Query Optimization

The following query was optimized.

```sql
SELECT
    org_id,
    status,
    COUNT(*),
    SUM(amount)
FROM hotel_bookings
WHERE city='delhi'
AND created_at >= NOW() - INTERVAL '30 days'
GROUP BY org_id,status;
```

Indexes created:

```sql
CREATE INDEX idx_hotel_bookings_city_created
ON hotel_bookings(city, created_at);

CREATE INDEX idx_hotel_bookings_org_status
ON hotel_bookings(org_id, status);
```

### Why these indexes?

- **(city, created_at)** helps filter records efficiently.
- **(org_id, status)** improves GROUP BY performance.

---

# Backup

Run:

```bash
bash scripts/backup.sh
```

The script:

- Creates a timestamped SQL dump
- Stores the backup inside the `backups/` folder

---

# Restore

Run:

```bash
bash scripts/restore.sh
```

The script:

- Drops the existing schema
- Recreates the schema
- Restores the latest backup automatically

---

# Verification

Terraform

```bash
terraform fmt
terraform validate
terraform plan
```

Docker

```bash
docker compose up -d
```

Database

```sql
SELECT COUNT(*) FROM hotel_bookings;

SELECT COUNT(*) FROM booking_events;
```

Expected Result

```
hotel_bookings : 100

booking_events : 100
```

---

# GitHub Actions

A GitHub Actions workflow is included to automatically run:

- Terraform Format
- Terraform Init
- Terraform Validate
- Terraform Plan

This helps verify Terraform changes before deployment.

---

# Future Improvements

Some enhancements that can be added in the future:

- Remote Terraform State (S3 + DynamoDB)
- ECS Application Deployment Pipeline
- AWS Secrets Manager
- Monitoring with CloudWatch
- Database Performance Monitoring
- Automated Integration Tests

---

# Author

**Shiva Mekala**

DevOps Engineer

Skills:

- AWS
- Terraform
- Docker
- Kubernetes
- Jenkins
- GitHub Actions
- PostgreSQL
- Linux