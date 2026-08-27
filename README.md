# ZITADEL sur CapRover avec PostgreSQL externe

Cette stack exécute ZITADEL, Login V2 et un proxy Traefik. PostgreSQL n'est **pas** inclus : fournissez une base PostgreSQL 14 à 18, une base `zitadel` et un rôle ayant les droits nécessaires sur cette base.

Le proxy Traefik conserve le routage ZITADEL et l'amont HTTP/2 (h2c). La stack est donc lancée directement avec Docker Compose, puis publiée par une application « Nginx Reverse Proxy » CapRover. Le collage du fichier dans l'importeur Compose de CapRover n'est pas adapté : les réseaux externes et les labels Traefik seraient ignorés.

## Préparation

1. Copiez l'exemple : `cp .env.example .env`.
2. Remplacez toutes les valeurs d'exemple. La clé `ZITADEL_MASTERKEY` doit compter exactement 32 caractères, être sauvegardée hors du serveur et ne jamais être modifiée après l'initialisation.
3. Créez au préalable la base et le rôle PostgreSQL puis renseignez un DSN PostgreSQL URL-encodé. Utilisez `sslmode=verify-full` avec une autorité de certification reconnue par le conteneur ; adaptez ce réglage seulement si votre infrastructure le nécessite.
4. Vérifiez le réseau CapRover : `docker network inspect captain-overlay-network`. Ajustez `TRAEFIK_TRUSTED_IPS` aux CIDR de ce réseau afin que Traefik accepte les en-têtes transmis par CapRover.

## Déploiement

Sur le VPS, depuis ce répertoire :

```sh
docker compose --env-file .env up -d
```

Dans CapRover, créez une application de type **Nginx Reverse Proxy**, associez-lui le domaine défini dans `ZITADEL_DOMAIN`, activez HTTPS et utilisez l'amont :

```text
http://zitadel-proxy
```

N'exposez aucun port de cette stack sur Internet. CapRover termine TLS ; ZITADEL est donc réglé avec `ZITADEL_EXTERNALSECURE=true`, le port public `443` et TLS désactivé dans le conteneur.

L'administrateur initial est créé uniquement au premier démarrage. Son identifiant de connexion est généralement `admin@<organisation>.<domaine>` lorsque le nom d'utilisateur n'est pas déjà une adresse e-mail. Les variables `ZITADEL_FIRSTINSTANCE_*` ne modifient pas une instance déjà initialisée.

## Exploitation

Vérifier l'état et les journaux :

```sh
docker compose --env-file .env ps
docker compose --env-file .env logs -f zitadel-api zitadel-login proxy
```

Avant toute mise à jour, sauvegardez PostgreSQL et le volume `zitadel-bootstrap`, lisez les notes de version ZITADEL, modifiez `ZITADEL_VERSION`, puis relancez `docker compose --env-file .env up -d`.
