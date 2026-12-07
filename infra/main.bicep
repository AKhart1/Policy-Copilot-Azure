targetScope = 'resourceGroup'

import { environmentName, requiredTags, chatModelConfig } from 'types.bicep'

@description('Environment name; part of every resource name.')
param env environmentName

@description('Region for all resources. Defaults to the resource group region.')
param location string = resourceGroup().location

@description('Tags applied to every resource.')
param tags requiredTags

@description('Full image reference. A public placeholder is used until the pipeline pushes the real image.')
param containerImage string

@description('Entra object ID of the developer who runs ingest and the app locally.')
param developerPrincipalId string

@description('Chat model deployed in Microsoft Foundry.')
param chatModel chatModelConfig

@description('AI Search tier. Only one free service is allowed per subscription.')
param searchSku 'free' | 'basic'

@description('Email address that receives alerts.')
param alertEmail string

@description('API version the app uses for chat completions.')
param openAiApiVersion string = '2024-10-21'

var suffix = take(uniqueString(resourceGroup().id), 6)
var baseName = 'pc-${env}-${suffix}'

resource appIdentity 'Microsoft.ManagedIdentity/userAssignedIdentities@2025-05-31-preview' = {
  name: 'id-app-${baseName}'
  location: location
  tags: tags
}

module monitoring 'modules/monitoring.bicep' = {
  name: 'monitoring'
  params: {
    baseName: baseName
    location: location
    tags: tags
  }
}

module registry 'modules/registry.bicep' = {
  name: 'registry'
  params: {
    name: 'acrpc${env}${suffix}'
    location: location
    tags: tags
    appPrincipalId: appIdentity.properties.principalId
  }
}

module foundry 'modules/foundry.bicep' = {
  name: 'foundry'
  params: {
    name: 'aif-${baseName}'
    location: location
    tags: tags
    chatModel: chatModel
    appPrincipalId: appIdentity.properties.principalId
    developerPrincipalId: developerPrincipalId
  }
}

module search 'modules/search.bicep' = {
  name: 'search'
  params: {
    name: 'srch-${baseName}'
    location: location
    tags: tags
    sku: searchSku
    appPrincipalId: appIdentity.properties.principalId
    developerPrincipalId: developerPrincipalId
  }
}

module storage 'modules/storage.bicep' = {
  name: 'storage'
  params: {
    name: 'stpc${env}${suffix}'
    location: location
    tags: tags
    developerPrincipalId: developerPrincipalId
  }
}

module app 'modules/app.bicep' = {
  name: 'app'
  params: {
    baseName: baseName
    location: location
    tags: tags
    containerImage: containerImage
    identityId: appIdentity.id
    identityClientId: appIdentity.properties.clientId
    registryServer: registry.outputs.loginServer
    logAnalyticsName: monitoring.outputs.logAnalyticsName
    appInsightsName: monitoring.outputs.appInsightsName
    openAiEndpoint: foundry.outputs.openAiEndpoint
    chatDeploymentName: foundry.outputs.chatDeploymentName
    openAiApiVersion: openAiApiVersion
    searchEndpoint: search.outputs.endpoint
  }
}

module alerts 'modules/alerts.bicep' = {
  name: 'alerts'
  params: {
    baseName: baseName
    location: location
    tags: tags
    appInsightsName: monitoring.outputs.appInsightsName
    appUrl: 'https://${app.outputs.fqdn}'
    alertEmail: alertEmail
    enableAvailabilityTest: env == 'prod'
  }
}

output appUrl string = 'https://${app.outputs.fqdn}'
output containerAppName string = app.outputs.name
output registryName string = registry.outputs.name
output searchEndpoint string = search.outputs.endpoint
output storageAccountName string = storage.outputs.name
output openAiEndpoint string = foundry.outputs.openAiEndpoint
