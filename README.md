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
