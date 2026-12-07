param name string
param location string
param tags object
param chatModel object
param appPrincipalId string
param developerPrincipalId string

var openAiUserRoleId = '5e0bd9bd-7b93-4f28-af87-19fc36ad61bd'

resource account 'Microsoft.CognitiveServices/accounts@2026-09-01' = {
  name: name
  location: location
  tags: tags
  kind: 'AIServices'
  sku: { name: 'S0' }
  identity: { type: 'SystemAssigned' }
  properties: {
    customSubDomainName: name
    allowProjectManagement: true
    disableLocalAuth: true          
    publicNetworkAccess: 'Enabled' 
  }
}

resource project 'Microsoft.CognitiveServices/accounts/projects@2025-06-01' = {
  parent: account
  name: 'policy-copilot'
  location: location
  tags: tags
  identity: { type: 'SystemAssigned' }
  properties: {
    displayName: 'Policy Copilot'
    description: 'RAG assistant over internal policies'
  }
}

resource chat 'Microsoft.CognitiveServices/accounts/deployments@2023-05-01' = {
  parent: account
  name: 'chat'
  sku: {
    name: 'GlobalStandard'
    capacity: chatModel.capacityK
  }
  properties: {
    model: {
      format: 'OpenAI'
      name: chatModel.name
      version: chatModel.version
    }
  }
  dependsOn: [ project ] 
}

resource roles 'Microsoft.Authorization/roleAssignments@2022-04-01' = [for p in [
  { id: appPrincipalId, type: 'ServicePrincipal' }
  { id: developerPrincipalId, type: 'User' }
]: {
  scope: account
  name: guid(account.id, p.id, openAiUserRoleId)
  properties: {
    principalId: p.id
    principalType: p.type
    roleDefinitionId: subscriptionResourceId('Microsoft.Authorization/roleDefinitions', openAiUserRoleId)
  }
}]

output openAiEndpoint string = 'https://${account.name}.openai.azure.com/'
output chatDeploymentName string = chat.name
