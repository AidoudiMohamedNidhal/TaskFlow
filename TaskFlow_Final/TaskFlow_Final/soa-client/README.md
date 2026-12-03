# Client Java SOAP — TP3

Le lanceur racine `04_Tester_Client_Java.cmd` compile les sources incluses et appelle réellement SOAP. Utiliser Java 8 et démarrer GlassFish avant l'exécution.

Pour régénérer depuis le serveur, ouvrir CMD dans `soa-client`, puis utiliser les outils du JDK 8 :

```bat
mkdir src
mkdir build
"%USERPROFILE%\.jdks\corretto-1.8.0_504\bin\wsimport.exe" -keep -Xnocompile -encoding UTF-8 -s src -d build -p generated.taskflow http://localhost:8090/taskflow-soap/PlanificationTacheService?wsdl
```

Le code généré contient le contrat, les messages JAXB et le proxy du service. Main appelle les trois opérations avec une échéance calculée à aujourd'hui + 2 jours.
