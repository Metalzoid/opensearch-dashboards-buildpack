#!/usr/bin/env bash

PATH="${PATH}:${HOME}/bin"
export PATH

# Populates OpenSearch Dashboards config file:

cat <<- EOF >> "${HOME}/config/opensearch_dashboards.yml"
server:
  host: 0.0.0.0
  port: ${PORT}

opensearch.hosts:
  - "${OPENSEARCH_URL}"
EOF

# Configuration S3 pour Scaleway si les variables d'environnement sont définies
if [ -n "${SCW_ACCESS_KEY}" ] && [ -n "${SCW_SECRET_KEY}" ] && [ -n "${SCW_BUCKET_NAME}" ]; then
    cat <<- EOF >> "${HOME}/config/opensearch_dashboards.yml"

# Configuration S3 Scaleway
plugins:
  repository_s3:
    default:
      endpoint: "s3.fr-par.scw.cloud"
      protocol: "https"
      region: "fr-par"
      access_key: "${SCW_ACCESS_KEY}"
      secret_key: "${SCW_SECRET_KEY}"
      bucket: "${SCW_BUCKET_NAME}"
      compress: true
      server_side_encryption: false
EOF
fi
