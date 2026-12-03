# Expliquer TaskFlow simplement

« TaskFlow est une application Android de gestion de tâches. Flutter fournit les écrans. REST gère les comptes et les données. SOAP calcule les jours restants, l'urgence et la progression. »

| Question | Réponse |
|---|---|
| Pourquoi SOA ? | Les fonctionnalités sont exposées par des services réutilisables par plusieurs clients. |
| Pourquoi REST et SOAP ? | REST manipule des ressources en JSON ; SOAP propose des opérations définies par un WSDL et échange du XML. |
| Bottom-Up ? | La classe Java annotée JAX-WS existe d'abord ; GlassFish publie ensuite son contrat WSDL. |
| Rôle de wsimport ? | Générer le proxy et les messages Java depuis le WSDL. Main utilise ensuite ce proxy. |
| JWT ? | Non : un token opaque aléatoire, dont le hash et l'expiration sont vérifiés en base. |
| Sécurité des tâches ? | Chaque lecture ou modification vérifie aussi le propriétaire de la tâche. |
| Deux progressions ? | Le tableau de bord compte les tâches terminées ; SOAP compte les sous-tâches terminées de la tâche ouverte. |
| IA ? | Non. Le classement repose sur une règle explicite et facile à expliquer. |
| Si SOAP est indisponible ? | Le détail REST reste accessible et l'écran propose de réessayer les calculs. |
| Notifications ? | Rappels locaux Android, avec autorisation de l'utilisateur et déclenchement approximatif. |

À connaître : `AuthService.java`, `TaskController.java`, `TaskService.java`, `PlanificationTache.java`, `api.dart` et `task_details.dart`.

Limites : démonstration locale, pas de partage de tâches, pas de synchronisation hors ligne ni de récupération de mot de passe. La session mobile reste en mémoire et le mot de passe n'est pas enregistré dans les préférences.
