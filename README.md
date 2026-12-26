# Capstone Project 5: Multi-Cloud Deployment & Management with Terraform (`TravelOps Booking Engine`)

[![Terraform](https://shields.io)](https://terraform.io)
[![AWS](https://shields.io)](https://amazon.com)
[![Azure](https://shields.io)](https://microsoft.com)
[![GCP](https://shields.io)](https://google.com)
[![FastAPI](https://shields.io)](https://tiangolo.com)

## Overview
**`capstone5-travelops-multicloud`** implements an enterprise-grade, FinOps-optimized multi-cloud infrastructure across **AWS**, **Microsoft Azure**, and **Google Cloud Platform (GCP)** using modular **Terraform**. It hosts the **TravelOps Booking Engine** (built on Python FastAPI, React, and PostgreSQL) with automated Layer-7 global failover, zero-trust identity federation via **HashiCorp Vault**, centralized **Prometheus/Grafana** observability, and cross-cloud disaster recovery.

---

## Architecture & Multi-Cloud Workload Strategy

| Cloud Provider | Region | Architectural Role | Enterprise Services | FinOps Cost Control |
| :--- | :--- | :--- | :--- | :--- |
| **AWS** | `ap-south-1` (Mumbai) & `ap-south-2` (Hyderabad) | Primary Compute & Multi-Region Database | Amazon EKS (`m6i.large`), RDS PostgreSQL (`db.m6i.large`), ALB, S3 | Spot worker pools (65% discount) + intra-AWS private replication (\$0.02/GB vs. \$0.09/GB internet egress) |
| **Microsoft Azure** | `centralindia` (Pune) | Global Edge Gateway, WAF & Warm Standby | Azure Front Door + WAF, Azure AKS (`Standard_D2s_v5`), Azure Blob | Warm 1-node baseline cluster with Cluster Autoscaler triggered only during failover |
| **Google Cloud (GCP)** | `asia-south1` (Mumbai) | Observability, Secrets & Cold DR Vault | GKE (`e2-standard-2`), Prometheus, Grafana, Alertmanager, HashiCorp Vault, GCS Nearline, Cloud SQL | Centralized open-source monitoring + Pilot-Light Cloud SQL (`count = 0` when idle) |

> **FinOps Impact:** Achieves a **60.1% monthly cost reduction** (\$578/mo vs. \$1,450/mo unoptimized active-active baseline) using production-grade enterprise SKUs without free-tier micro-instance shortcuts.

---

## Repository Structure

```text
capstone5-travelops-multicloud/
├── .github/workflows/                 # CI/CD pipelines (Docker build, OIDC Terraform, K8s deploy, DR drill)
├── full-stack-fastapi-travelops/      # Python FastAPI + React + PostgreSQL application codebase
├── terraform/
│   ├── bootstrap/                     # Remote state backends (S3 + DynamoDB / GCS)
│   ├── modules/                       # Reusable cloud & security Terraform modules
│   └── environments/prod/             # Root multi-cloud orchestration
├── kubernetes/
│   ├── base/                          # Shared Deployments, Services, HPA, ConfigMaps
│   ├── overlays/                      # Cloud-specific Ingress, IRSA & Entra Workload Identity overlays
│   └── monitoring/                    # Prometheus, Alertmanager & Grafana configs for GKE
├── ops-scripts/                       # Cross-cloud pg_dump backup, Cloud SQL restore & outage simulation scripts
├── docs/                              # Business Requirements (BRD), Technical Design (TDD), Runbooks & Diagrams
├── .gitignore
└── README.md
