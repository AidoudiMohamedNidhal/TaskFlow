# Construction Android

Configuration du projet : Android Gradle Plugin 8.11.1, Gradle 8.14.3, Kotlin 2.2.20, Java 17 pour les classes Android, SDK 36 et NDK choisi par Flutter. Le plugin Kotlin est explicitement appliqué dans le module app. JDK 21 est utilisé pour Gradle.

Le code Dart et les tests Flutter sont validés. La compilation Android n'a pas abouti dans cet environnement limité : le cache utilisateur est protégé et sa copie hors ligne ne conserve pas toutes les dépendances transitives nécessaires. Cette limite ne constitue pas une preuve de compilation Android réussie.

Depuis un terminal normal avec accès aux dépôts : lancer 06_Construire_APK.cmd ou, dans mobile, flutter pub get puis flutter build apk --debug. Dans Android Studio, choisir un JDK 21 pour Gradle si une ancienne version Java 8 est encore sélectionnée.
