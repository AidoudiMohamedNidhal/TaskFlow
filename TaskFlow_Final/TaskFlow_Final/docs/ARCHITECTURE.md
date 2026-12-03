# Architecture et règles à expliquer

```mermaid
flowchart TD
    U[Utilisateur] --> F[Flutter Android]
    F -->|HTTP JSON + Bearer| R[API REST Spring Boot]
    R --> D[(Base H2)]
    F -->|SOAP XML| S[Planification JAX-WS]
    J[Client Java généré] --> S
```

REST fournit les opérations CRUD et protège les données par utilisateur. SOAP calcule jours restants, urgence et progression des sous-tâches. Le client Java est généré depuis le contrat WSDL avec `wsimport`, comme dans le TP3.

| Entité | Champs essentiels | Relation |
|---|---|---|
| Utilisateur | id, nom, email, mot de passe haché | Possède catégories, tâches et sessions |
| Session | hash du token, utilisateur, expiration | Validité de 24 heures, révocation à la déconnexion |
| Catégorie | id, utilisateur, nom | Catégorie facultative d'une tâche |
| Tâche | titre, description, priorité, échéance, état | Appartient à un utilisateur |
| Sous-tâche | titre, état | Appartient à une tâche ; supprimée avec elle |

Le mot de passe est haché avec BCrypt ; le token est aléatoire, envoyé en Bearer et stocké sous forme SHA-256 côté serveur. Il s'agit d'un token opaque, pas d'un JWT. Le serveur vérifie systématiquement le propriétaire des tâches. Le refus d'accès à une tâche d'un autre utilisateur renvoie 404.

La progression du tableau de bord concerne les tâches principales. La progression calculée par SOAP concerne les sous-tâches de la tâche ouverte. Ces deux pourcentages ont des dénominateurs différents.

Le classement REST est une règle explicite : retard +100, aujourd'hui +80, échéance à deux jours maximum +60, à sept jours maximum +30 ; priorité HIGH +30, MEDIUM +20, LOW +10. Les tâches terminées sont placées après les tâches ouvertes. Le libellé SOAP « Urgent » est une règle distincte de ce score.

Le serveur SOAP utilise la date du PC. Les tests de dates doivent donc utiliser une échéance relative au jour de la démonstration.

Ce projet est une démonstration locale : HTTP est autorisé pour les serveurs du réseau local. Les rappels utilisent le système Android ; ils ne prouvent pas une livraison push distante. La compilation et l'exécution sur appareil doivent être distinguées des tests unitaires.
