# Configuration S3 pour OpenSearch Dashboards avec Scaleway

Ce buildpack a été configuré pour supporter le plugin `repository-s3` d'OpenSearch Dashboards, permettant l'utilisation de buckets S3 hébergés sur Scaleway Object Storage.

## Variables d'environnement requises

Pour activer la fonctionnalité S3, vous devez définir les variables d'environnement suivantes :

```bash
SCW_ACCESS_KEY=votre_clé_d_accès_scaleway
SCW_SECRET_KEY=votre_clé_secrète_scaleway
SCW_BUCKET_NAME=nom_de_votre_bucket
```

## Configuration automatique

Le buildpack configure automatiquement :
- L'endpoint Scaleway : `s3.fr-par.scw.cloud`
- La région : `fr-par` (Paris)
- Le protocole : `https`
- La compression : activée
- Le chiffrement côté serveur : désactivé (configurable)

## Utilisation avec OpenSearch

Une fois déployé, vous pouvez utiliser l'API OpenSearch pour créer des repositories S3 :

### 1. Créer un repository S3

```bash
PUT /_snapshot/my-s3-repository
{
  "type": "s3",
  "settings": {
    "bucket": "nom_de_votre_bucket",
    "endpoint": "s3.fr-par.scw.cloud",
    "region": "fr-par",
    "access_key": "votre_clé_d_accès",
    "secret_key": "votre_clé_secrète",
    "compress": true
  }
}
```

### 2. Prendre un snapshot

```bash
PUT /_snapshot/my-s3-repository/my-snapshot
{
  "indices": "index1,index2",
  "ignore_unavailable": true,
  "include_global_state": false
}
```

### 3. Restaurer un snapshot

```bash
POST /_snapshot/my-s3-repository/my-snapshot/_restore
{
  "indices": "index1,index2",
  "ignore_unavailable": true,
  "include_global_state": false
}
```

## Configuration manuelle

Si vous souhaitez une configuration personnalisée, vous pouvez modifier le fichier `files/config/opensearch_dashboards.yml` ou ajouter des variables d'environnement supplémentaires.

## Sécurité

- Les clés d'accès sont stockées dans les variables d'environnement
- Utilisez des IAM policies restrictives sur Scaleway
- Considérez l'utilisation de rôles temporaires pour la production

## Support

Pour plus d'informations sur le plugin repository-s3, consultez la [documentation officielle OpenSearch](https://docs.opensearch.org/latest/tuning-your-cluster/availability-and-recovery/snapshots/snapshot-restore/#register-repository).
