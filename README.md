# Azure Lab App Gateway Infra (Modular Bicep + DevOps Pipeline)

This repository contains a production-ready modular Bicep + Azure DevOps deployment pipeline for Application Gateway.

## Modules Included
- Public IP
- VNet
- Application Gateway (HTTPS or HTTP)
- WAF Policy
- Diagnostics (Log Analytics)

## Deployment Steps
1. Configure service connections in Azure DevOps:
   - LAB-AZURE-SC
2. Update parameter files if needed.
3. Enable pipeline in Azure DevOps.
4. Push changes, pipeline triggers deployment.

