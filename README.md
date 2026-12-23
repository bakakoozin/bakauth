# ZITADEL sur CapRover avec PostgreSQL externe

Ce dépôt construit une image Docker mono-service, directement déployable par CapRover. PostgreSQL n'est **pas** embarqué : fournissez une instance PostgreSQL 14 à 18, une base `zitadel` et un rôle disposant des droits nécessaires sur cette base.

L'image utilise ZITADEL avec son interface de connexion intégrée (Login V1). Login V2 nécessite un second conteneur et un routage par chemin ; il n'est donc pas inclus dans ce déploiement mono-service.

CapRover termine HTTPS. L'image démarre donc explicitement ZITADEL avec `--tlsMode external` : ne configurez ni certificat ni clé TLS dans l'application.

## Déploiement CapRover

1. Déployez ce dépôt normalement dans l'application CapRover. Le fichier `captain-definition` fait construire le `Dockerfile`.
2. Dans **App Configs > HTTP Settings**, définissez le **Container HTTP Port** sur `8080`, associez le domaine de `ZITADEL_DOMAIN`, puis activez HTTPS.
3. Dans **App Configs > Environmental Variables**, copiez les variables de `.env.example` en remplaçant impérativement toutes les valeurs d'exemple.
4. Redéployez l'application après avoir enregistré les variables.

N'ajoutez pas de volume PostgreSQL à l'application : la base est externe. Le DSN doit viser une base et un rôle existants. Les caractères réservés du mot de passe doivent être encodés dans l'URL ; utilisez de préférence `sslmode=verify-full`.

## Valeurs sensibles

`ZITADEL_MASTERKEY` doit faire exactement 32 caractères, être générée une seule fois puis sauvegardée hors du VPS. La modifier après l'initialisation rend les données chiffrées illisibles.

Les valeurs `ZITADEL_FIRSTINSTANCE_*` servent uniquement au premier démarrage. Le mot de passe initial doit comprendre au moins huit caractères, une majuscule, une minuscule, un chiffre et un symbole.

## Mise à jour

Consultez les [notes de version de ZITADEL](https://github.com/zitadel/zitadel/releases/tag/v4.23.2) et prenez une sauvegarde restaurable de PostgreSQL avant de mettre à jour le tag dans le `Dockerfile` et de redéployer depuis CapRover. Vérifiez ensuite les journaux de démarrage, l’accès à la console en HTTPS et la connexion à une application existante. Si un retour arrière est nécessaire après une migration, redéployez l’image précédente avec la sauvegarde PostgreSQL qui lui correspond.

### Vérifier les réglages de sécurité de l’instance

Les instances existantes conservent leurs réglages lors d’une mise à jour. Connectez-vous à la console avec un compte administrateur de l’instance pour vérifier les deux réglages suivants.

1. Dans **Default settings → Domain settings**, activez **Validate Organization Domains** (ou **Organization Domain verification required** selon la version). Activez aussi ce réglage dans chaque organisation qui possède sa propre politique de domaines, en conservant ses autres options. Les domaines déjà vérifiés le restent. [Avis sur la validation des domaines](https://github.com/zitadel/zitadel/security/advisories/GHSA-2xh6-jqcg-mh5j)
2. Dans **Default settings → Login Behavior and Security**, désactivez **Organization Registration allowed** si votre processus d’inscription n’utilise pas le formulaire public de création d’organisations. La création par les administrateurs et l’inscription des utilisateurs dans une organisation existante restent disponibles selon leurs réglages respectifs. [Avis sur l’inscription publique des organisations](https://github.com/zitadel/zitadel/security/advisories/GHSA-mvhg-4765-h2p5)

Après le redéploiement, vérifiez de nouveau ces réglages. Si vous avez désactivé l’inscription publique des organisations, une requête GET sans authentification vers `/ui/login/register/org` sur le domaine de l’instance doit renvoyer `404`.

Si l’un de ces réglages était permissif, suivez les procédures d’investigation en lecture seule des avis pour examiner les [revendications de domaines](https://github.com/zitadel/zitadel/security/advisories/GHSA-2xh6-jqcg-mh5j#investigation) ou les [organisations créées via le formulaire public](https://github.com/zitadel/zitadel/security/advisories/GHSA-mvhg-4765-h2p5#investigation).
