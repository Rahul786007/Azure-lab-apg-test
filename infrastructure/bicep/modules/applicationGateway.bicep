param applicationGatewayName string
param location string
param skuName string
param instanceCount int
param publicIpId string
param subnetId string
param frontendPort int
param backendPoolName string
param keyVaultSecretId string
param wafPolicyId string
param logAnalyticsWorkspaceId string

resource appGw 'Microsoft.Network/applicationGateways@2022-09-01' = {
  name: applicationGatewayName
  location: location
  sku: { name: skuName, tier: skuName }
  properties: {
    autoscaleConfiguration: { minCapacity: instanceCount }
    gatewayIPConfigurations: [
      {
        name: 'appGwIpConfig'
        properties:{ subnet:{ id: subnetId } }
      }
    ]
    frontendIPConfigurations:[
      {
        name: 'appGwFrontendIP'
        properties:{ publicIPAddress:{ id: publicIpId } }
      }
    ]
    frontendPorts:[{
      name:'port443'
      properties:{ port:443 }
    }]
    backendAddressPools:[{
      name: backendPoolName
      properties:{ backendAddresses:[] }
    }]
    backendHttpSettingsCollection:[{
      name: 'httpSettings'
      properties:{
        port:80
        protocol:'Http'
      }
    }]
    httpListeners:[{
      name:'listener443'
      properties:{
        frontendIPConfiguration:{ id:'${appGw.id}/frontendIPConfigurations/appGwFrontendIP' }
        frontendPort:{ id:'${appGw.id}/frontendPorts/port443' }
        protocol: keyVaultSecretId == '' ? 'Http' : 'Https'
        sslCertificate: keyVaultSecretId == '' ? null : { id:'${appGw.id}/sslCertificates/sslCert1' }
      }
    }]
    sslCertificates: keyVaultSecretId == '' ? [] : [
      {
        name: 'sslCert1'
        properties:{ keyVaultSecretId:keyVaultSecretId }
      }
    ]
    requestRoutingRules:[
      {
        name:'rule1'
        properties:{
          ruleType:'Basic'
          httpListener:{ id:'${appGw.id}/httpListeners/listener443' }
          backendAddressPool:{ id:'${appGw.id}/backendAddressPools/' + backendPoolName }
          backendHttpSettings:{ id:'${appGw.id}/backendHttpSettingsCollection/httpSettings' }
        }
      }
    ]
    webApplicationFirewallPolicyLink:
      wafPolicyId == '' ? null : { id: wafPolicyId }
  }
}

resource diag 'Microsoft.Insights/diagnosticSettings@2021-05-01-preview' = {
  name: '${applicationGatewayName}-diag'
  scope: appGw
  properties:{
    workspaceId: logAnalyticsWorkspaceId
    logs:[
      { category:'ApplicationGatewayAccessLog', enabled:true },
      { category:'ApplicationGatewayPerformanceLog', enabled:true },
      { category:'ApplicationGatewayFirewallLog', enabled:true }
    ]
    metrics:[{ category:'AllMetrics', enabled:true }]
  }
}

output applicationGatewayId string = appGw.id
