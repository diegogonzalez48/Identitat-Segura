#!/bin/bash
# Connecta Keycloak amb l'Active Directory: només lectura i sempre xifrat.
. "$(dirname "$0")/comu.sh"
BASE=${BASE:-DC=empresa,DC=lab}
DC=${DC:-dc01.empresa.lab}
SVC=${SVC:-svc-keycloak@empresa.lab}
demana CLAU_SVC "Contrasenya de $SVC al domini"
PARE=$(kc get "realms/$REGNE" --fields id --format csv --noquotes)
[ -z "$(kc get components -r "$REGNE" -q name=empresa.lab --fields id --format csv --noquotes)" ] || mor "Ja hi ha una connexió «empresa.lab»"

avis "La connexió"
LDAP=$(kc create components -r "$REGNE" -i -f - <<JSON
{
  "name": "empresa.lab", "parentId": "$PARE",
  "providerId": "ldap", "providerType": "org.keycloak.storage.UserStorageProvider",
  "config": {
    "enabled": ["true"], "priority": ["0"], "vendor": ["ad"],
    "connectionUrl": ["ldaps://$DC:636"], "useTruststoreSpi": ["always"], "startTls": ["false"],
    "authType": ["simple"], "bindDn": ["$SVC"], "bindCredential": ["$CLAU_SVC"],
    "editMode": ["READ_ONLY"], "importEnabled": ["true"], "syncRegistrations": ["false"],
    "usersDn": ["OU=Persones,OU=Empresa,$BASE"], "searchScope": ["2"], "pagination": ["true"],
    "usernameLDAPAttribute": ["sAMAccountName"], "rdnLDAPAttribute": ["cn"], "uuidLDAPAttribute": ["objectGUID"],
    "userObjectClasses": ["person, organizationalPerson, user"],
    "trustEmail": ["true"], "connectionTimeout": ["5000"], "readTimeout": ["10000"],
    "changedSyncPeriod": ["300"], "fullSyncPeriod": ["86400"], "batchSizeForSync": ["500"],
    "cachePolicy": ["MAX_LIFESPAN"], "maxLifespan": ["60000"]
  }
}
JSON
)

avis "Els grups que comencen per «g-», i cap més"
MAPA=$(kc create components -r "$REGNE" -i -f - <<JSON
{
  "name": "grups", "parentId": "$LDAP",
  "providerId": "group-ldap-mapper", "providerType": "org.keycloak.storage.ldap.mappers.LDAPStorageMapper",
  "config": {
    "mode": ["READ_ONLY"], "groups.dn": ["OU=Grups,OU=Empresa,$BASE"], "groups.ldap.filter": ["(cn=g-*)"],
    "group.name.ldap.attribute": ["cn"], "group.object.classes": ["group"], "preserve.group.inheritance": ["false"],
    "membership.ldap.attribute": ["member"], "membership.attribute.type": ["DN"], "membership.user.ldap.attribute": ["sAMAccountName"],
    "user.roles.retrieve.strategy": ["LOAD_GROUPS_BY_MEMBER_ATTRIBUTE"], "drop.non.existing.groups.during.sync": ["true"], "groups.path": ["/"]
  }
}
JSON
)
avis "Sincronitzar"
kc create "user-storage/$LDAP/mappers/$MAPA/sync?direction=fedToKeycloak" -r "$REGNE"
kc create "user-storage/$LDAP/sync?action=triggerFullSync" -r "$REGNE"
kc get users -r "$REGNE" --fields username,email,enabled --format csv
kc get groups -r "$REGNE" --fields name --format csv
