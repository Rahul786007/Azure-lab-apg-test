param vnetName string
param location string = resourceGroup().location
param appGwSubnetName string
param appGwSubnetPrefix string = '10.50.10.0/24'

resource vnet 'Microsoft.Network/virtualNetworks@2022-09-01' = {
  name: vnetName
  location: location
  properties: {
    addressSpace: { addressPrefixes: ['10.50.0.0/16'] }
    subnets: [
      {
        name: appGwSubnetName
        properties:{ addressPrefix: appGwSubnetPrefix }
      }
    ]
  }
}

output appGwSubnetResourceId string = vnet::subnets[0].id
