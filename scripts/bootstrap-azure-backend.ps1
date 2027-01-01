param(
  [string]$Location = "centralindia",
  [string]$ResourceGroupName = "rg-tfstate-nextops",
  [string]$StorageAccountName = "aq01sa2",
  [string]$ContainerName = "aqlog"
)

$ErrorActionPreference = "Stop"

Write-Host "Creating Terraform state Resource Group: $ResourceGroupName..."
az group create --name $ResourceGroupName --location $Location | Out-Null

Write-Host "Creating Storage Account: $StorageAccountName..."
az storage account create `
  --name $StorageAccountName `
  --resource-group $ResourceGroupName `
  --location $Location `
  --sku Standard_LRS `
  --kind StorageV2 `
  --min-tls-version TLS1_2 | Out-Null

Write-Host "Fetching Storage Account Key..."
$AccountKey = az storage account keys list `
  --resource-group $ResourceGroupName `
  --account-name $StorageAccountName `
  --query "[0].value" `
  --output tsv

Write-Host "Creating Blob Container: $ContainerName..."
az storage container create `
  --name $ContainerName `
  --account-name $StorageAccountName `
  --account-key $AccountKey | Out-Null

Write-Host "Azure Terraform backend ready: $ResourceGroupName / $StorageAccountName / $ContainerName"
