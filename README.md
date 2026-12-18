# Rendu de ALIX Matthieu

## Niveau 1
### 1. CAPTURE 1-01 
 - 1.1 Création du network
 - 1.2 Tentative de lancement de mySQL mais je n'avais pas donner l'image en parametre (confondu avec le nommage --name)
 - 1.3 Tentative de creation de volume sans mot clef create
 - 1.4 Création du volume avec create en plus 

![epsi-docker](docs/1-01.png) 

### 2. CAPTURE 1-02
 - 2.1 Création du conteneur mysql avec montage de volume et mot de passe
  - 2.2 Connection du conteneur au reseaux (wp-network)

![epsi-docker](docs/1-02.png) 

### 3. CAPTURE 1-03
 - démarrage du conteneur mysql et vérification 
  - Download de l'image wordpress


![epsi-docker](docs/1-03.png) 

### 4. CAPTURE 1-04
  - 4.1 Problème de lancement du docker run car déjà wp créer, recheche et suppression 
  - 4.2 docker run pour create faire le connect et et faire le start 


![epsi-docker](docs/1-04.png) 


### 5. CAPTURE 1-05
- 5.1 Erreur « Error establishing a database connection » en ouvrant http://localhost:3000
 - 5.2 Vérification que `wp` et `mysql` sont bien sur le même réseau 
 - 5.3 Vérification des variables du conteneur mysql il n'y a pas de `MYSQL_DATABASE`
   - Cause : j'ai créé le conteneur MySQL sans `-e MYSQL_DATABASE=wordpress`, donc la base que WordPress cherche n'existait pas
   - Correction : création de la base 

![epsi-docker](docs/1-05.png) 

### 6. CAPTURE 1-06


 - 6.1 Installation de WordPress sur http://localhost:3000 (site « epsi-docker »)
 - 6.2 Création et publication d'un article de test, avec un code de vérification unique (EPSI-DOCKER-1608) pour prouver la persistance après suppression des conteneurs

![epsi-docker](docs/1-06.png) 

### 7. CAPTURES 1-07 : suppression, relance et persistance

#### 1-07-1
 - 7.1 Relance du démon
 - 7.2 `wp` et `mysql` sont en `Exited (255)`, arrêtés par l'extinction du PC car lancés sans `--restart`
 - 7.3 `docker inspect mysql | grep -A 10 Mounts` : la base est dans un volume anonyme (long ID) monté sur `/var/lib/mysql`
   - Erreur : à la création, j'avais monté `mysql-volume` sur `/data/var/lib/mysql`, un dossier que MySQL n'utilise pas
   - Conséquence : `mysql-volume` était vide, et l'article aurait été perdu au `docker rm`

![epsi-docker](docs/1-07-1.png) 

#### 1-07-2
 - 7.4 Correction : copie des données du volume anonyme vers `mysql-volume` avec un conteneur alpine jetable :
   `docker run --rm --volumes-from mysql -v mysql-volume:/cible alpine cp -a /var/lib/mysql/. /cible/`
 - 7.5 docker rm des conteneurs wp et mysql

![epsi-docker](docs/1-07-2.png) 

#### 1-07-3
 - 7.6 Suppression dU volume anonyme 
 - 7.7 Relance de MySQL 
 - 7.8 Relance de WordPress 
 - 7.9 docker ps : les deux nouveaux conteneurs sont up

![epsi-docker](docs/1-07-3.png) 

#### 1-07-4
 - 7.10 'article « Test de persistance » avec le code EPSI-DOCKER-1608 est toujours là
 - Les conteneurs ont été supprimés et recréés, mais les données ont survécu grâce aux volumes nommés : la persistance est validée

![epsi-docker](docs/1-07-4.png) 

## Niveau 2

### 1. CAPTURE 2-01
 - 1.1 Création du Dockerfile basé sur l'image wordpress:latest
 - 1.2 Ajout d'un HEALTHCHECK
 - 1.3 Erreur au build  `'docker buildx build' requires 1 argument`
   - Cause : j'avais oublié le `.` à la fin de la commande
   - Correction : docker build -t wp-2 .

![epsi-docker](docs/2-01.png) 

### 2. CAPTURE 2-02
 - 2.1 docker images wp-2
 - 2.2 Arrêt de l'ancien conteneur wp pour libérer le port 3000
 - 2.3 Lancement de wp-2-container depuis l'image `wp-2`, avec la restart policy --restart unless-stopped et la limite mémoire --memory 512m

![epsi-docker](docs/2-02.png) 

### 3. CAPTURES 2-03 et 2-04

 - 3.1 Section Containers : mysql (172.18.0.2) et wp-2-container (172.18.0.3) sont bien sur le même réseau

![epsi-docker](docs/2-03.png) 



![epsi-docker](docs/2-04.png) 

### 4. CAPTURE 2-05
 - 4.1 Création d'un fichier .env pour regrouper les mots de passe et variables de connexion
 - 4.2 Ajout de .env au .gitignore
 - 4.3 Suppression de l'ancien wp et de mysql, puis relance de MySQL avec --env-file .env
 - 4.4 Erreur au lancement de WordPress : `pull access denied for wp-custom`
   - Cause : mauvais nom d'image, wp-custom n'existe pas, mon image s'appelle wp-2. Docker a donc tenté de la télécharger sur Docker Hub
   - Correction : suppression de wp-2-container et relance avec --env-file .env sur l'image wp-2

![epsi-docker](docs/2-05.png) 

### 5. CAPTURE 2-06
 - 5.1 docker ps  wp-2-container est healthy, le health check passe
 - 5.2 mysql et wp-2-container tournent avec la configuration lue depuis le .env

![epsi-docker](docs/2-06.png) 

## Niveau 3
### 1. CAPTURES 3-01 et 3-02
 - 1.1 Création de docker-compose.yml : services mysql et wp, avec restart, .env, port 3000, volumes et limite de 512M
 - 1.2 wp est construit depuis  Dockerfile 
 - 1.3 Volumes déclarés `external: true` : Compose réutilise `mysql-volume` et `wp-volume`, l'article est conservé

  - 1.4 docker compose up -d --build => l'image est construite et Compose crée son propre réseau epsi-docker_default

![epsi-docker](docs/3-01.png) 

![epsi-docker](docs/3-02.png) 

### 2. CAPTURE 3-03
 - 2.1 `docker compose ps` : mysql et wp sont up et healthy
 - 2.2 `docker compose down` : conteneurs et réseau supprimés, mais pas les volumes
 - 2.3 `docker compose up -d` : toute la stack repart en une seule commande

![epsi-docker](docs/3-03.png) 

### 3. CAPTURE 3-04
 - 3.1 Ajout du service phpmyadmin sur port 8081
 - 3.2 `docker compose up -d` : seul phpMyAdmin est téléchargé et démarré

![epsi-docker](docs/3-04.png) 

### 4. CAPTURE 3-05
 - 4.1 http://localhost:8081 : connexion en root, la base wordpress est visible
 - 4.2 root@172.19.0.4 : phpMyAdmin passe par le réseau Compose (172.19), pas par l'ancien (172.18)

![epsi-docker](docs/3-05.png) 

### 5. CAPTURE 3-06
 - 5.1 docker compose ps : les trois services sont ok
 - 5.2 mysql affiche 3306/tcp sans 0.0.0.0: : aucun port publié sur l'hôte, seul le réseau Compose y accède
 - 5.3 La stack complète est décrite dans un seul fichier

![epsi-docker](docs/3-06.png) 


