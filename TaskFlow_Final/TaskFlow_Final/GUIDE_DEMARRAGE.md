## 2. Démarrer SOAP

Double-cliquer `01_Demarrer_SOAP.cmd`. Si le domaine tourne déjà, le message indiquant que le port 4848 est occupé est attendu : ne pas démarrer un deuxième serveur.

Ouvrir http://localhost:8090/taskflow-soap/PlanificationTacheService?Tester . Les trois méthodes doivent apparaître. Si l'application n'est pas déployée, exécuter `05_Deployer_SOAP.cmd`, puis actualiser la page.

GlassFish 5 utilise **Java 8**. `JAVA_HOME` et `AS_JAVA` doivent pointer vers le même JDK 8. Ne pas confondre le port admin 4848 et le port HTTP 8090.

## 3. Démarrer REST

Double-cliquer `02_Demarrer_REST.cmd` et garder sa fenêtre ouverte. Ouvrir http://localhost:8082/health : la réponse contient `status: UP`. Ouvrir ensuite http://localhost:8082/swagger-ui/index.html .

Le lancement utilise les bibliothèques livrées ; aucun téléchargement Maven n'est requis. Pour arrêter REST, utiliser Ctrl+C dans sa fenêtre. Un autre lancement sur 8082 pendant qu'il tourne donnera une erreur de port occupé.

## 4. Ouvrir Flutter Android

Ouvrir le dossier `mobile` dans Android Studio, démarrer un émulateur Android, puis lancer `03_Demarrer_Flutter.cmd` ou utiliser Run dans Android Studio.

Sur l'écran de connexion, le bouton serveur en haut à droite ouvre la configuration.

| Appareil | URL REST | URL SOAP |
|---|---|---|
| Émulateur Android | `http://10.0.2.2:8082` | `http://10.0.2.2:8090/taskflow-soap/PlanificationTacheService` |
| Téléphone sur le Wi-Fi du PC | `http://IP_DU_PC:8082` | `http://IP_DU_PC:8090/taskflow-soap/PlanificationTacheService` |

Sur téléphone, `localhost` désigne le téléphone lui-même. Trouver l'IPv4 du PC avec `ipconfig`. Si Windows demande l'autorisation réseau pour Java, autoriser le réseau privé utilisé pour la démonstration.

Créer un compte, une catégorie, puis une tâche HIGH avec échéance dans six jours. Ajouter deux sous-tâches et en terminer une. Ouvrir le détail : SOAP affiche l'urgence, le nombre de jours et 50 % de progression des sous-tâches.

## 5. Tester dans Postman

Postman → Import → sélectionner les deux fichiers du dossier `postman`. Choisir l'environnement **TaskFlow Local**. Lancer le dossier **REST — parcours complet** dans l'ordre avec Run. Il crée un email unique, récupère le token, teste les opérations et nettoie la tâche de démo. Lancer ensuite le dossier SOAP.

Les réponses 400, 401 et 500 des requêtes nommées « refusée », « token révoqué » et « SOAP Fault » sont intentionnelles et testées. SOAP exige `Content-Type: text/xml; charset=UTF-8` et `SOAPAction: ""`. Un header `application/xml` peut entraîner HTTP 415.

Dans Swagger, appeler `/auth/register` ou `/auth/login`, copier `token`, cliquer Authorize et coller le token seul ; Swagger ajoute `Bearer`.

## 6. Démontrer le client Java

Lancer `04_Tester_Client_Java.cmd` pendant que SOAP tourne. Résultats attendus : 2 jours, « Urgent », 67 %. Les classes générées sont incluses ; `soa-client/README.md` explique comment les régénérer avec `wsimport`.

