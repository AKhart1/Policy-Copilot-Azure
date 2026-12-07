using '../main.bicep'

param env = 'prod'
param tags = {
  app: 'policy-copilot'
  env: 'prod'
  owner: '<your-email>'
  dataClassification: 'internal'
}
param developerPrincipalId = '<your-entra-object-id>'
param alertEmail = '<your-email>'
param searchSku = 'basic'  
param chatModel = {
  name: 'gpt-4.1-mini'
  version: '2025-04-14'
  capacityK: 10
}
param containerImage = readEnvironmentVariable('IMAGE', 'mcr.microsoft.com/k8se/quickstart:latest')
