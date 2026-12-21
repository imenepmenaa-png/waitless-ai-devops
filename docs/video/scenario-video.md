# Scénario de la vidéo de démonstration (≈ 4 min)

Projet ICA, WaitLess AI : pipeline CI/CD Jenkins.
Ce que la vidéo doit montrer : **un simple `git push` déclenche tout le pipeline, jusqu'au déploiement**.

À lire sur papier ou sur le téléphone, **pas à l'écran filmé**.

---

## Avant d'enregistrer (10 min de préparation)

1. **Ce qui doit tourner** : dans Docker Desktop, les conteneurs `jenkins`, `sonarqube`, `waitless-mysql` et `waitless-backend` sont en *Running*.
2. **ngrok** est lancé : `C:\Users\imenm\Downloads\ngrok\ngrok.exe http 8088`.
   - Si tu l'as relancé, l'adresse a changé. Il faut alors mettre la nouvelle adresse dans GitHub : Settings > Webhooks > Edit > Payload URL = `https://<nouvelle-adresse>/github-webhook/`.
   - **Ne filme pas la fenêtre ngrok** : elle affiche ton adresse e-mail.
3. **Ferme tout ce qui ne doit pas apparaître** :
   - l'application Claude et les conversations ;
   - le fichier `.env` et tout éditeur qui l'afficherait ;
   - les mails, WhatsApp, etc.
   - Active « Ne pas déranger » dans Windows (centre de notifications), pour qu'aucune notification n'apparaisse.
4. **Prépare tes onglets de navigateur**, dans cet ordre :
   1. GitHub : https://github.com/imenepmenaa-png/waitless-ai-devops
   2. Jenkins : http://localhost:8088/job/waitless-pipeline/ (déjà connecté)
   3. SonarQube : http://localhost:9000/dashboard?id=waitless-backend (déjà connecté)
   4. Docker Hub : https://hub.docker.com/r/imenepmenaa/waitless-backend/tags
5. **Prépare un terminal PowerShell** ouvert dans `C:\Users\imenm\projet1\waitless-ai-devops`. Agrandis la police (Ctrl + molette) pour que le texte soit lisible dans la vidéo.
6. **OBS** :
   - Source : **Capture de fenêtre** (une pour le navigateur et une pour le terminal), plutôt que l'écran entier. Comme ça, rien d'autre ne peut apparaître.
   - Format : Paramètres > Sortie > Format d'enregistrement **MP4**, en 1920x1080, 30 images/s.
   - Fais un essai de 10 secondes, puis vérifie le son et la lisibilité.

---

## Déroulé

| Temps | À l'écran | À dire (exemple) |
|---|---|---|
| 0:00 – 0:25 | **GitHub** : page du dépôt. Montre `Jenkinsfile`, `docker-compose.yml`, `backend/Dockerfile` et `tests/functional/`. | « Voici le dépôt de WaitLess AI. Il contient le Jenkinsfile qui décrit le pipeline, le Dockerfile multi-stage du backend, le docker-compose et les tests fonctionnels. » |
| 0:25 – 0:50 | **GitHub** : ouvre le `Jenkinsfile` et fais défiler lentement les `stage(...)`. | « Le pipeline enchaîne Checkout, Build, tests unitaires, tests d'intégration, analyse SonarQube avec Quality Gate, Package, construction de l'image, push sur Docker Hub, déploiement et tests fonctionnels. » |
| 0:50 – 1:05 | **Jenkins** : page du job, builds précédents verts. | « Dans Jenkins, le job est relié au dépôt. Il se déclenche automatiquement à chaque push, grâce à un webhook GitHub. » |
| 1:05 – 1:40 | **PowerShell** : `git status`, puis `git add ...`, puis `git commit -m "..."` (commandes ci-dessous). | « Je fais une modification et je la commite. » |
| 1:40 – 1:50 | **PowerShell** : `git push origin main` | « Je pousse sur GitHub. C'est tout ce que je fais. » |
| 1:50 – 2:05 | **Jenkins** : rafraîchis la page. Le build **#9** apparaît tout seul. Clique dessus pour montrer « **Started by GitHub push** ». | « Sans aucun clic, Jenkins a reçu le webhook et lance le build numéro 9. » |
| 2:05 – 2:40 | **Jenkins** : page du job, Stage View. Les étapes passent au vert une à une. | « Compilation, puis 5 tests unitaires et 30 tests d'intégration, sur une base MySQL de test créée puis supprimée par le pipeline. » |
| 2:40 – 3:00 | **SonarQube** : dashboard, Quality Gate **Passed**. | « Le code est analysé par SonarQube avec le rapport de couverture JaCoCo. La Quality Gate est validée, sinon le pipeline s'arrêterait. » |
| 3:00 – 3:25 | **Jenkins** : retour au Stage View. Build image, Push Docker Hub, Deploy, Tests fonctionnels passent au vert. | « L'image Docker est construite et publiée sur Docker Hub, puis déployée avec docker compose. » |
| 3:25 – 3:45 | **Docker Hub** : F5 sur la page des tags. Le tag **9** et **latest** apparaissent. | « Sur Docker Hub, l'image porte deux tags : le numéro du build, qui est immuable, et latest. » |
| 3:45 – 4:10 | **Jenkins** : Console Output du #9. Ctrl+F `Scénario 1` : les 4 lignes OK, puis **Finished: SUCCESS**. | « Après le déploiement, quatre scénarios fonctionnels vérifient l'application en marche : accès refusé sans authentification, connexion de l'administrateur, accès avec le jeton, refus d'un mauvais mot de passe. » |
| 4:10 – 4:30 | **PowerShell** : `docker ps --filter name=waitless`. On voit `waitless-backend` avec l'image `imenepmenaa/waitless-backend:9`. | « L'application tourne maintenant avec la nouvelle version. Un simple git push a suffi, du code jusqu'à la mise en production. Merci. » |

Durée totale : environ 4 min 30. Le build prend environ 2 min 45. Pendant l'attente, va sur SonarQube et Docker Hub comme indiqué. Si c'est trop long, tu pourras couper l'attente au montage.

---

## Commandes à taper pendant la vidéo

```powershell
git status
```
```powershell
git add docs/screenshots/47b-*.png docs/screenshots/50*.png docs/screenshots/51*.png docs/video/scenario-video.md
```
```powershell
git commit -m "Captures finales et scenario de la video"
```
```powershell
git push origin main
```
```powershell
docker ps --filter name=waitless
```

---

## Après l'enregistrement

1. Arrête ngrok : **Ctrl+C** dans sa fenêtre.
2. Enregistre la vidéo dans `docs\video\` sous le nom `demo-waitless-cicd.mp4`.
3. Ne la pousse pas sur GitHub (fichier trop lourd). On la remettra séparément.
