# Démonstration en 6 minutes

1. Montrer les deux serveurs : REST sur 8082 et SOAP sur GlassFish 8090.
2. Ouvrir Postman : inscription, token, création de catégorie et tâche.
3. Montrer SOAP `calculerProgression(10, 4)` : réponse XML `40` et HTTP 200.
4. Dans Flutter : connexion, création/modification, filtres, sous-tâches et détail SOAP.
5. Terminer une tâche ; expliquer la mise à jour du tableau de bord. Montrer mode sombre et programmation d'un rappel si l'appareil est prêt.
6. Montrer le refus d'un token révoqué, le contrat Swagger et le client Java.

Phrase de présentation : « TaskFlow sépare la gestion des données en REST et les calculs de planification en SOAP. Flutter consomme les deux services. L'authentification protège les données de chaque utilisateur. »

Ne pas utiliser une ancienne date fixe pour les jours restants. Dans Postman, lancer d'abord l'inscription : elle prépare l'échéance relative et l'email unique.
