@description('Location for all resources')
param location string = 'eastus'

@description('Prefix for resource names')
param prefix string = 'fwci'

@description('Environment suffix (dev/lab/prod)')
param env string = 'lab'

@description('Application Gateway name')
param applicationGatewayName string = 'fwci-appgw-${env}'

@description('Public IP name')
param publicIpName string = '${prefix}-${env}-appgw-pip'

@description('VNet name (if empty, vnet will be created)')
param vnetName string = ''
@description('Subnet name for AppGW')
param appGwSubnetName string = 'appGwSubnet'

@description('SKU - Standard_v2 or WAF_v2')
param skuName string = 'WAF_v2'
@description('Instance count')
param instanceCount int = 2

@description('KeyVault secret id for PFX (optional)')
param keyVaultSecretId string = ''

@description('Use existing Public IP?')
param useExistingPublicIp bool = false
param existingPublicIpId string = ''

@description('Use existing VNet?')
param useExistingVnet bool = false
param existingVnetId string = ''

@description('Log Analytics workspace name')
param logAnalyticsWorkspaceName string = '${prefix}-${env}-law'

param createWafPolicy bool = true
param existingWafPolicyId string = ''

var vnetSubnetId = useExistingVnet ? '${existingVnetId}/subnets/${appGwSubnetName}' : ''

module publicIpModule 'modules/publicIP.bicep' = if (!useExistingPublicIp) {
  name: 'publicIp'
  params: {
    publicIpName: publicIpName
    location: location
  }
}

var publicIpId = useExistingPublicIp ? existingPublicIpId : publicIpModule.outputs.publicIpId

module vnetModule 'modules/vnet.bicep' = if (!useExistingVnet) {
  name: 'vnet'
  params: {
    vnetName: '${prefix}-${env}-vnet'
    location: location
    appGwSubnetName: appGwSubnetName
    appGwSubnetPrefix: '10.50.10.0/24'
  }
}

var subnetId = useExistingVnet ? vnetSubnetId : vnetModule.outputs.appGwSubnetResourceId

module wafModule 'modules/wafPolicy.bicep' = if (createWafPolicy) {
  name: 'wafPolicy'
  params: {
    wafPolicyName: '${prefix}-${env}-wafpolicy'
    location: location
  }
}

var wafPolicyId = createWafPolicy ? wafModule.outputs.wafPolicyId : existingWafPolicyId

module diag 'modules/diagnostics.bicep' = {
  name: 'diagnostics'
  params: {
    lawName: logAnalyticsWorkspaceName
    location: location
  }
}

module appGw 'modules/applicationGateway.bicep' = {
  name: 'applicationGateway'
  params: {
    applicationGatewayName: applicationGatewayName
    location: location
    skuName: skuName
    instanceCount: instanceCount
    publicIpId: publicIpId
    subnetId: subnetId
    frontendPort: 443
    backendPoolName: '${prefix}-${env}-be-pool'
    keyVaultSecretId: keyVaultSecretId
    wafPolicyId: wafPolicyId
    logAnalyticsWorkspaceId: diag.outputs.lawResourceId
  }
}

output applicationGatewayId string = appGw.outputs.applicationGatewayId
output publicIpOutId string = publicIpId
