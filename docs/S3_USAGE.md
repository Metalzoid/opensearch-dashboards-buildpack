# Guide d'utilisation du plugin S3 avec OpenSearch Dashboards

## Vue d'ensemble

Le plugin `repository-s3` permet à OpenSearch de stocker et restaurer des snapshots dans des buckets S3 compatibles, y compris Scaleway Object Storage.

## Configuration requise

### 1. Variables d'environnement

Définissez ces variables dans votre environnement de déploiement :

```bash
export SCW_ACCESS_KEY="votre_clé_d_accès"
export SCW_SECRET_KEY="votre_clé_secrète"
export SCW_BUCKET_NAME="nom_de_votre_bucket"
```

### 2. Permissions Scaleway

Votre utilisateur Scaleway doit avoir les permissions suivantes sur le bucket :
- `s3:ListBucket`
- `s3:GetObject`
- `s3:PutObject`
- `s3:DeleteObject`

## Utilisation via l'API OpenSearch

### Créer un repository S3

```bash
curl -X PUT "localhost:9200/_snapshot/my-s3-repository" \
  -H "Content-Type: application/json" \
  -d '{
    "type": "s3",
    "settings": {
      "bucket": "nom_de_votre_bucket",
      "endpoint": "s3.fr-par.scw.cloud",
      "region": "fr-par",
      "access_key": "votre_clé_d_accès",
      "secret_key": "votre_clé_secrète",
      "compress": true,
      "server_side_encryption": false
    }
  }'
```

### Prendre un snapshot

```bash
# Snapshot de tous les index
curl -X PUT "localhost:9200/_snapshot/my-s3-repository/snapshot-$(date +%Y%m%d)" \
  -H "Content-Type: application/json" \
  -d '{
    "indices": "*",
    "ignore_unavailable": true,
    "include_global_state": false
  }'

# Snapshot d'index spécifiques
curl -X PUT "localhost:9200/_snapshot/my-s3-repository/snapshot-specific" \
  -H "Content-Type: application/json" \
  -d '{
    "indices": "logs-*,metrics-*",
    "ignore_unavailable": true,
    "include_global_state": false
  }'
```

### Lister les snapshots

```bash
# Lister tous les repositories
curl "localhost:9200/_snapshot/_all"

# Lister les snapshots d'un repository
curl "localhost:9200/_snapshot/my-s3-repository/_all"

# Obtenir le statut d'un snapshot
curl "localhost:9200/_snapshot/my-s3-repository/snapshot-20241201"
```

### Restaurer un snapshot

```bash
# Restaurer tous les index
curl -X POST "localhost:9200/_snapshot/my-s3-repository/snapshot-20241201/_restore" \
  -H "Content-Type: application/json" \
  -d '{
    "ignore_unavailable": true,
    "include_global_state": false
  }'

# Restaurer des index spécifiques avec renommage
curl -X POST "localhost:9200/_snapshot/my-s3-repository/snapshot-20241201/_restore" \
  -H "Content-Type: application/json" \
  -d '{
    "indices": "logs-*",
    "ignore_unavailable": true,
    "include_global_state": false,
    "rename_pattern": "logs-(.+)",
    "rename_replacement": "restored-logs-$1"
  }'
```

### Supprimer un snapshot

```bash
curl -X DELETE "localhost:9200/_snapshot/my-s3-repository/snapshot-20241201"
```

## Utilisation via OpenSearch Dashboards

### 1. Accéder à Snapshot Management

1. Ouvrez OpenSearch Dashboards
2. Allez dans **Stack Management** > **Snapshot and Restore**
3. Cliquez sur **Repositories**

### 2. Créer un repository

1. Cliquez sur **Register Repository**
2. Remplissez les informations :
   - **Name** : `my-s3-repository`
   - **Type** : `S3`
   - **Bucket** : `nom_de_votre_bucket`
   - **Region** : `fr-par`
   - **Endpoint** : `s3.fr-par.scw.cloud`
   - **Access Key** : `votre_clé_d_accès`
   - **Secret Key** : `votre_clé_secrète`

### 3. Prendre un snapshot

1. Allez dans l'onglet **Snapshots**
2. Cliquez sur **Take Snapshot**
3. Sélectionnez votre repository
4. Choisissez les index à inclure
5. Cliquez sur **Take Snapshot**

### 4. Restaurer un snapshot

1. Sélectionnez le snapshot à restaurer
2. Cliquez sur **Restore**
3. Configurez les options de restauration
4. Cliquez sur **Restore**

## Bonnes pratiques

### 1. Planification des snapshots

- Prenez des snapshots réguliers (quotidien, hebdomadaire)
- Utilisez des noms descriptifs avec des timestamps
- Retenez les snapshots selon votre politique de sauvegarde

### 2. Gestion des index

- Excluez les index temporaires ou de test
- Évitez de restaurer l'état global en production
- Testez les restaurations dans un environnement de développement

### 3. Sécurité

- Utilisez des IAM policies restrictives
- Considérez l'utilisation de rôles temporaires
- Chiffrez les données sensibles si nécessaire

### 4. Performance

- Activez la compression pour réduire l'espace de stockage
- Planifiez les snapshots pendant les périodes de faible activité
- Surveillez la taille des snapshots

## Dépannage

### Erreurs courantes

1. **Permission denied** : Vérifiez les permissions Scaleway
2. **Bucket not found** : Vérifiez le nom du bucket
3. **Invalid credentials** : Vérifiez vos clés d'accès
4. **Connection timeout** : Vérifiez la connectivité réseau

### Vérification de la configuration

Utilisez le script de test inclus :

```bash
./files/scripts/test-s3-connection.sh
```

### Logs

Consultez les logs d'OpenSearch pour plus de détails sur les erreurs :

```bash
tail -f /var/log/opensearch/opensearch.log
```

## Support

Pour plus d'informations :
- [Documentation OpenSearch S3](https://docs.opensearch.org/latest/tuning-your-cluster/availability-and-recovery/snapshots/snapshot-restore/#register-repository)
- [Documentation Scaleway Object Storage](https://www.scaleway.com/en/docs/storage/object/api-cli/object-storage/)
- [Forum OpenSearch](https://forum.opensearch.org/)
