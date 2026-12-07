param name string
param location string
param tags object
param sku 'free' | 'basic'
param appPrincipalId string
param developerPrincipalId string

var indexDataReader = '1407120a-92aa-4202-b7e9-c0e197c71c8f'
var indexDataContributor = '8ebe5a00-799e-43f5-93ac-243d3dce84a7'
var serviceContributor = '7ca78c08-252a-4471-8644-bb5ff32d4ba0'

resource search 'Microsoft.Search/searchServices@2026-09-01-preview' = {
  name: name
  location: location
  tags: tags
  sku: { name: sku }
  properties: {
    replicaCount: 1
    partitionCount: 1
    hostingMode: 'Default'
    disableLocalAuth: true
    publicNetworkAccess: 'enabled'
  }
}

var assignments = [
  { principalId: appPrincipalId, type: 'ServicePrincipal', role: indexDataReader }
  { principalId: developerPrincipalId, type: 'User', role: indexDataContributor }
  { principalId: developerPrincipalId, type: 'User', role: serviceContributor }
]

resource roles 'Microsoft.Authorization/roleAssignments@2022-04-01' = [for a in assignments: {
  scope: search
  name: guid(search.id, a.principalId, a.role)
  properties: {
    principalId: a.principalId
    principalType: a.type
    roleDefinitionId: subscriptionResourceId('Microsoft.Authorization/roleDefinitions', a.role)
  }
}]

output endpoint string = 'https://${search.name}.search.windows.net'
