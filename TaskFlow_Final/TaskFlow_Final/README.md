# TaskFlow — SOA et application Flutter Android

Gestion de tâches : inscription/connexion, catégories, tâches, sous-tâches, filtres, tableau de bord, planification SOAP et rappels Android locaux.

**Commencer par [GUIDE_DEMARRAGE.md](GUIDE_DEMARRAGE.md).** Les lanceurs Windows à la racine utilisent les installations déjà présentes sur ce PC. Les chemins peuvent être changés avec les variables `TASKFLOW_JAVA8`, `TASKFLOW_JAVA21`, `TASKFLOW_GLASSFISH` et `TASKFLOW_FLUTTER`.

| Composant | Technologie | Adresse sur le PC |
|---|---|---|
| SOAP | JAX-WS, Java 8, GlassFish 5.0.1 | http://localhost:8090/taskflow-soap/PlanificationTacheService |
| REST | Spring Boot 3.5, Java 17+, H2 | http://localhost:8082 |
| Documentation REST | OpenAPI / Swagger UI | http://localhost:8082/swagger-ui/index.html |
| Administration GlassFish | Console du domaine existant | http://localhost:4848 |
| Application | Flutter, Dart, Material 3 | Android |

L'application Flutter appelle REST pour les données et SOAP pour les calculs. Le serveur REST n'appelle pas SOAP. SOAP est un service de calcul sans état : aucune tâche privée n'y est stockée.

## Contenu

- `soa-rest` : sources, validation, authentification par token opaque et tests d'intégration.
- `soa-soap` : service Bottom-Up, règles métier et tests JUnit.
- `soa-client` : client Java généré depuis le WSDL et programme Main.
- `mobile` : écrans, services HTTP/XML, tests unitaires et widget.
- `postman` : collection de 24 requêtes et environnement local, sans token réel.
- `dist` : WAR SOAP et distribution REST JAR + bibliothèques, prête à lancer.
- `docs` : architecture, contrats et résultats de validation.

## Reconstruction

Avec Maven et Java 17+ : `mvn -f soa-rest/pom.xml verify` produit un JAR classique. Le profil `executable` permet `mvn -f soa-rest/pom.xml -Pexecutable package` pour produire un JAR Spring Boot autonome, après téléchargement des dépendances du plugin.

Avec Java 8 : `mvn -f soa-soap/pom.xml verify` produit le WAR à déployer sur GlassFish 5.

Dans `mobile` : `flutter pub get`, `flutter analyze`, `flutter test`, puis `flutter run` ou `flutter build apk --debug`.

Les données H2 sont dans `data/taskflow.mv.db` à la racine quand le lanceur REST est utilisé. Aucun compte réel ni ancienne base n'est inclus. Les tokens restent en mémoire dans Flutter ; il faut se reconnecter après fermeture. Le mode sombre et les adresses de serveurs sont conservés localement.
