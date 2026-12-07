param baseName string
param location string
param tags object
param appInsightsName string
param appUrl string
param alertEmail string
param enableAvailabilityTest bool

resource appi 'Microsoft.Insights/components@2020-02-02' existing = {
  name: appInsightsName
}

resource ag 'Microsoft.Insights/actionGroups@2023-01-01' = {
  name: 'ag-${baseName}'
  location: 'global'
  tags: tags
  properties: {
    groupShortName: 'pcopilot'
    enabled: true
    emailReceivers: [
      {
        name: 'owner'
        emailAddress: alertEmail
        useCommonAlertSchema: true
      }
    ]
  }
}

resource failures 'Microsoft.Insights/scheduledQueryRules@2026-03-01' = {
  name: 'alert-failures-${baseName}'
  location: location
  tags: tags
  properties: {
    displayName: 'Policy Copilot: failed requests'
    description: 'More than 5 failed requests in 15 minutes. See docs/runbook.md'
    severity: 2
    enabled: true
    scopes: [ appi.id ]
    evaluationFrequency: 'PT5M'
    windowSize: 'PT15M'
    criteria: {
      allOf: [
        {
          query: 'requests | where success == false'
          timeAggregation: 'Count'
          operator: 'GreaterThan'
          threshold: 5
          failingPeriods: {
            numberOfEvaluationPeriods: 1
            minFailingPeriodsToAlert: 1
          }
        }
      ]
    }
    actions: {
      actionGroups: [ ag.id ]
    }
  }
}

resource availability 'Microsoft.Insights/webtests@2022-06-15' = if (enableAvailabilityTest) {
  name: 'avail-${baseName}'
  location: location
  tags: union(tags, { 'hidden-link:${appi.id}': 'Resource' })
  kind: 'standard'
  properties: {
    SyntheticMonitorId: 'avail-${baseName}'
    Name: 'Policy Copilot /health'
    Enabled: true
    Frequency: 900
    Timeout: 30
    Kind: 'standard'
    RetryEnabled: true
    Locations: [
      { Id: 'emea-nl-ams-azr' }
      { Id: 'emea-gb-db3-azr' }
    ]
    Request: {
      RequestUrl: '${appUrl}/health'
      HttpVerb: 'GET'
    }
    ValidationRules: {
      ExpectedHttpStatusCode: 200
      SSLCheck: true
      SSLCertRemainingLifetimeCheck: 7
    }
  }
}
