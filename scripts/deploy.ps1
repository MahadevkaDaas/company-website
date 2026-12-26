param(
    [Parameter(Mandatory)]
    [string]$InstanceId,

    [Parameter(Mandatory)]
    [string]$Bucket,

    [string]$Region = "us-east-1"
)

$aws = "$env:USERPROFILE\AppData\Local\Programs\Amazon\AWSCLIV2\aws.exe"
$paramsFile = "$env:TEMP\company-ssm-params.json"
$commands = @(
    "sudo mkdir -p /opt/company",
    "sudo aws s3 cp s3://$Bucket/app.jar /opt/company/app.jar",
    "if [ -f /opt/company/app.pid ]; then sudo kill `$(cat /opt/company/app.pid) 2>/dev/null || true; fi",
    "sudo bash -c 'nohup java -jar /opt/company/app.jar --server.port=80 >/opt/company/app.log 2>&1 & echo `$! >/opt/company/app.pid'",
    "for i in {1..20}; do curl --fail --silent http://localhost/health && exit 0; sleep 3; done; exit 1"
)

@{ commands = $commands } | ConvertTo-Json -Compress | Set-Content $paramsFile
$commandId = & $aws ssm send-command `
    --instance-ids $InstanceId `
    --document-name AWS-RunShellScript `
    --parameters "file://$paramsFile" `
    --region $Region `
    --query "Command.CommandId" `
    --output text

if ($LASTEXITCODE -ne 0) { throw "SSM send-command failed" }

for ($i = 0; $i -lt 60; $i++) {
    $status = & $aws ssm get-command-invocation `
        --command-id $commandId `
        --instance-id $InstanceId `
        --region $Region `
        --query Status `
        --output text

    if ($status -eq "Success") {
        & $aws ssm get-command-invocation `
            --command-id $commandId `
            --instance-id $InstanceId `
            --region $Region `
            --query StandardOutputContent `
            --output text
        exit 0
    }
    if ($status -in @("Failed", "Cancelled", "TimedOut")) {
        & $aws ssm get-command-invocation `
            --command-id $commandId `
            --instance-id $InstanceId `
            --region $Region `
            --query StandardErrorContent `
            --output text
        throw "SSM deployment failed with status $status"
    }
    Start-Sleep -Seconds 5
}

throw "Timed out waiting for SSM deployment"
