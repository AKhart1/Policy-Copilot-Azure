@export()
type environmentName = 'dev' | 'prod'

@export()
type requiredTags = {
  app: string
  env: environmentName
  owner: string
  dataClassification: 'public' | 'internal' | 'confidential'
}

@export()
type chatModelConfig = {
  @description('Model name, ex: gpt-4.1-mini')
  name: string
  @description('Model version, ex: 2026-12-06')
  version: string
  @description('Capacity in thousands of tokens per minute')
  @minValue(1)
  capacityK: int
}
