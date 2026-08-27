Feature: Déploiement ZITADEL sur CapRover avec PostgreSQL externe
  Scenario: Publier l'image ZITADEL sans créer de base de données locale
    Given un PostgreSQL externe contenant une base et un rôle dédiés à ZITADEL
    And un domaine HTTPS configuré dans CapRover
    When CapRover construit l'image à partir du captain-definition
    Then l'image ne contient aucun service PostgreSQL
    And CapRover transmet le trafic HTTPS au port 8080 de ZITADEL
    And ZITADEL délègue la terminaison TLS à CapRover
    And la page de connexion ZITADEL est disponible sur le domaine configuré
