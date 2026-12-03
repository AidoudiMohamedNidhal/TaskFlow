# Vérifications réalisées le 29 novembre 2026

| Vérification | Résultat |
|---|---|
| Maven REST, Java 21 / bytecode Java 17 | BUILD SUCCESS ; 3 tests, 0 échec |
| Maven SOAP, Java 8 | BUILD SUCCESS ; 2 tests, 0 échec |
| Analyse Dart | No issues found |
| Tests Flutter | 8 réussis : API, formulaire de connexion, détail REST/SOAP et erreur SOAP |
| HTTP réel REST + SOAP | 32 contrôles réussis ; détail dans verification-http.json |
| Client Java généré avec wsimport | Appels effectifs : 2 jours, Urgent, 67 % |
| Service Dart réellement utilisé par Flutter | CRUD REST, révocation du token, trois appels SOAP réussis |
| H2 en fichier après arrêt/redémarrage REST | Données conservées ; reconnexion bloquée par le mode lecture seule imposé au fichier dans cet environnement |
| Contrats | OpenAPI exporté, WSDL et XSD récupérés sur les serveurs |
| Postman | 24 requêtes ; JSON et scripts JavaScript validés |

Les appels de validation HTTP ont été exécutés sur une instance REST isolée au port 18082 avec une base mémoire. Une base fichier a ensuite été créée sur 8082 : les données ont été conservées, mais après redémarrage le fichier est présenté en lecture seule au processus Java de cet environnement. La reconnexion complète après redémarrage n'est donc pas validée ici. Le lanceur Windows normal et les paramètres par défaut utilisent toujours H2 en fichier ; aucun fichier de données de test n'est livré.

Les scripts de la collection Postman ont été vérifiés syntaxiquement ; le Runner Postman lui-même n'a pas été exécuté. Les contrôles HTTP réels sont consignés séparément.

## Android

APK non produit dans cet environnement : les caches Gradle sont protégés et les métadonnées de certaines dépendances Android ne sont pas disponibles hors connexion. Le lanceur 06_Construire_APK.cmd est fourni pour construire avec un accès normal aux dépôts.

Aucun téléphone ou émulateur n'était connecté lors de la validation. Les tests widget utilisent des réponses simulées ; ils ne remplacent pas une exécution Android. L'intégration réseau du service Dart a, elle, été vérifiée avec les vrais serveurs.

Les rappels Android et leur affichage après redémarrage du téléphone restent à vérifier sur appareil. Aucune réussite de ce test n'est revendiquée. Le SOAP est stateless et la connexion mobile ne conserve pas le token après fermeture de l'application.
