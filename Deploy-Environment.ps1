# Deploy-Environment.ps1
param(
    [Parameter(Mandatory=$true)]
    [ValidateSet("dev", "qa", "perf", "prod")]
    [string]$Environment,

    [Parameter()]
    [ValidateSet("plan", "apply", "destroy")]
    [string]$Action = "plan"
)

$ErrorActionPreference = "Stop"

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Amazon MQ Terraform Deployment" -ForegroundColor Cyan
Write-Host "Environment: $Environment" -ForegroundColor Cyan
Write-Host "Action: $Action" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan

$envDir = "C:mazon-mq-terraform\environments\$Environment"

if (-not (Test-Path $envDir)) {
    Write-Error "Environment directory not found: $envDir"
    exit 1
}

Set-Location $envDir

Write-Host "`nInitializing Terraform..." -ForegroundColor Yellow
terraform init

switch ($Action) {
    "plan" {
        Write-Host "`nRunning Terraform Plan..." -ForegroundColor Yellow
        terraform plan -var-file="terraform.tfvars"
    }
    "apply" {
        Write-Host "`nRunning Terraform Apply..." -ForegroundColor Yellow
        terraform apply -var-file="terraform.tfvars"
    }
    "destroy" {
        Write-Host "`nRunning Terraform Destroy..." -ForegroundColor Red
        $confirm = Read-Host "Are you sure you want to destroy $Environment? (yes/no)"
        if ($confirm -eq "yes") {
            terraform destroy -var-file="terraform.tfvars"
        } else {
            Write-Host "Destroy cancelled." -ForegroundColor Yellow
        }
    }
}

Write-Host "`nDeployment complete!" -ForegroundColor Green
