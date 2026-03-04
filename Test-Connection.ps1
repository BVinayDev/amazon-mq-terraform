# Test-Connection.ps1
param(
    [Parameter(Mandatory=$true)]
    [string]$Environment
)

Write-Host "Testing Amazon MQ Connection for Environment: $Environment" -ForegroundColor Cyan

$envDir = "C:mazon-mq-terraform\environments\$Environment"
Set-Location $envDir

$mqEndpoint = terraform output -raw mq_endpoint
$ecsCluster = terraform output -raw ecs_cluster_name

Write-Host "`nMQ Endpoint: $mqEndpoint" -ForegroundColor Yellow
Write-Host "ECS Cluster: $ecsCluster" -ForegroundColor Yellow

Write-Host "`n1. Testing Telnet Connection..." -ForegroundColor Green
Write-Host "   Command: telnet $mqEndpoint 5671" -ForegroundColor Gray

Write-Host "`n2. Testing from ECS Task..." -ForegroundColor Green
Write-Host "   Command: aws ecs execute-command --cluster $ecsCluster --task <TASK_ID> --container mq-consumer --interactive --command '/bin/sh -c "telnet $mqEndpoint 5671"'" -ForegroundColor Gray

Write-Host "`n3. Testing Java Connection..." -ForegroundColor Green
Write-Host "   Command: aws ecs execute-command --cluster $ecsCluster --task <TASK_ID> --container mq-consumer --interactive --command '/bin/sh -c "java -cp app.jar ConnectionTest"'" -ForegroundColor Gray

Write-Host "`nTo get task ID, run:" -ForegroundColor Yellow
Write-Host "   aws ecs list-tasks --cluster $ecsCluster" -ForegroundColor Gray
