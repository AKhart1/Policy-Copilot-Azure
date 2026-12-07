param baseName string
param location string
param tags object

resource law 'Microsoft.OperationalInsights/workspaces@2026-03-01' = {
  name: 'law-${baseName}'
  location: location
  tags: tags
  properties: {
    sku: { name: 'PerGB2018' }
    retentionInDays: 30
  }
}

resource appi 'Microsoft.Insights/components@2020-02-02' = {
  name: 'appi-${baseName}'
  location: location
  tags: tags
  kind: 'web'
  properties: {
    Application_Type: 'web'
    WorkspaceResourceId: law.id
  }
}

output logAnalyticsName string = law.name
output appInsightsName string = appi.name
