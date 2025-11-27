param wafPolicyName string
param location string = resourceGroup().location

resource waf 'Microsoft.Network/applicationGatewayWebApplicationFirewallPolicies@2021-08-01' = {
  name: wafPolicyName
  location: location
  properties: {
    policySettings: {
      enabled: true
      mode: 'Prevention'
    }
    managedRules: {
      managedRuleSets: [
        { ruleSetType: 'OWASP', ruleSetVersion: '3.2' }
      ]
    }
  }
}

output wafPolicyId string = waf.id
