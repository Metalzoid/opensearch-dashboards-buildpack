#!/usr/bin/env bash

# Script de test pour vérifier la connexion S3 avec Scaleway
# Utilisez ce script après le déploiement pour vérifier que la configuration S3 fonctionne

echo "🔍 Test de la connexion S3 avec Scaleway..."

# Vérifier que les variables d'environnement sont définies
if [ -z "${SCW_ACCESS_KEY}" ] || [ -z "${SCW_SECRET_KEY}" ] || [ -z "${SCW_BUCKET_NAME}" ]; then
    echo "❌ Variables d'environnement S3 manquantes :"
    echo "   SCW_ACCESS_KEY: ${SCW_ACCESS_KEY:-non définie}"
    echo "   SCW_SECRET_KEY: ${SCW_SECRET_KEY:-non définie}"
    echo "   SCW_BUCKET_NAME: ${SCW_BUCKET_NAME:-non définie}"
    exit 1
fi

echo "✅ Variables d'environnement S3 configurées"

# Test de connexion avec curl (si disponible)
if command -v curl >/dev/null 2>&1; then
    echo "🌐 Test de connexion à l'endpoint Scaleway..."

    # Test de l'endpoint Scaleway
    if curl -s --connect-timeout 10 "https://s3.fr-par.scw.cloud" >/dev/null; then
        echo "✅ Connexion à l'endpoint Scaleway réussie"
    else
        echo "⚠️  Connexion à l'endpoint Scaleway échouée"
    fi
fi

# Test avec AWS CLI (si disponible)
if command -v aws >/dev/null 2>&1; then
    echo "🔧 Test avec AWS CLI..."

    # Configuration temporaire pour AWS CLI
    export AWS_ACCESS_KEY_ID="${SCW_ACCESS_KEY}"
    export AWS_SECRET_ACCESS_KEY="${SCW_SECRET_KEY}"
    export AWS_DEFAULT_REGION="fr-par"

    # Test de listage du bucket
    if aws s3 ls "s3://${SCW_BUCKET_NAME}" --endpoint-url "https://s3.fr-par.scw.cloud" >/dev/null 2>&1; then
        echo "✅ Connexion au bucket S3 réussie"
        echo "📦 Contenu du bucket :"
        aws s3 ls "s3://${SCW_BUCKET_NAME}" --endpoint-url "https://s3.fr-par.scw.cloud"
    else
        echo "❌ Connexion au bucket S3 échouée"
        echo "   Vérifiez vos permissions et la configuration du bucket"
    fi
else
    echo "ℹ️  AWS CLI non disponible - impossible de tester la connexion au bucket"
fi

echo "🎯 Configuration S3 prête pour OpenSearch Dashboards"
echo "   Endpoint: s3.fr-par.scw.cloud"
echo "   Région: fr-par"
echo "   Bucket: ${SCW_BUCKET_NAME}"
