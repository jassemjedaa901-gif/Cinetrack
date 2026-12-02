# 🎬 CineTrack

### Vos films. Votre univers.

CineTrack est une application multiplateforme de suivi de films et de séries TV développée avec **Flutter, Node.js, Express.js et MongoDB**.

Elle permet aux utilisateurs de découvrir des films et des séries, consulter leurs informations détaillées, gérer leur liste personnelle de visionnage et suivre leur progression à travers une interface moderne et intuitive.

---

## 📌 Sommaire

- [Présentation du projet](#-présentation-du-projet)
- [Fonctionnalités](#-fonctionnalités)
- [Technologies utilisées](#-technologies-utilisées)
- [Architecture du projet](#-architecture-du-projet)
- [Base de données](#-base-de-données)
- [Installation et configuration](#-installation-et-configuration)
- [Exécution de l'application](#-exécution-de-lapplication)
- [Endpoints API](#-endpoints-api)
- [Captures d'écran](#-captures-décran)
- [Améliorations futures](#-améliorations-futures)
- [Développeur](#-développeur)

---

## 🎯 Présentation du projet

CineTrack est une application destinée aux amateurs de cinéma et de séries télévisées qui souhaitent organiser et gérer leur expérience de visionnage.

L'application propose un système d'authentification permettant à chaque utilisateur de créer son compte et de gérer sa propre liste de films et de séries.

Les informations cinématographiques sont récupérées à partir de l'API **The Movie Database (TMDB)**.

---

## ✨ Fonctionnalités

### 🔐 Authentification
- Inscription des utilisateurs.
- Connexion sécurisée.
- Hachage des mots de passe avec bcryptjs.
- Authentification avec JSON Web Token (JWT).
- Gestion des sessions utilisateurs.
- Déconnexion sécurisée.

### 🎥 Films et séries
- Consultation des films et séries.
- Recherche de films et de séries.
- Affichage des informations détaillées.
- Affichage des affiches et images des films.
- Intégration de l'API TMDB.

### 📚 Liste personnelle de visionnage
- Ajout de films et de séries.
- Consultation de la liste personnelle.
- Modification des informations.
- Suppression de films et de séries.
- Suivi du statut de visionnage.
- Association des éléments de la liste à chaque utilisateur.

### 👤 Profil utilisateur
- Affichage des informations personnelles.
- Consultation des statistiques de visionnage.
- Gestion de la session.
- Déconnexion du compte.

### 🎨 Interface utilisateur
- Interface moderne avec thème sombre.
- Navigation intuitive.
- Identité visuelle rouge et noire.
- Affichage des affiches des films.
- Barre de navigation inférieure.

---

## 🛠 Technologies utilisées

### Frontend
- Flutter
- Dart
- Provider (gestion d'état)
- HTTP
- Cached Network Image
- Google Fonts
- Flutter Secure Storage
- Material UI

### Backend
- Node.js
- Express.js
- MongoDB
- Mongoose
- JSON Web Token (JWT)
- bcryptjs
- dotenv
- CORS

### API externe
- The Movie Database (TMDB) API

---

## 🏗 Architecture du projet

Le projet repose sur une architecture client-serveur.

```text
CineTrack/
│
├── backend/
│   ├── config/
│   ├── controllers/
│   ├── middleware/
│   ├── models/
│   │   ├── User.js
│   │   └── Movie.js
│   ├── routes/
│   │   ├── authRoutes.js
│   │   └── movieRoutes.js
│   ├── .env
│   ├── server.js
│   └── package.json
│
├── lib/
│   ├── models/
│   ├── providers/
│   ├── screens/
│   ├── services/
│   └── main.dart
│
├── assets/
├── pubspec.yaml
└── README.md
```

---

## 🗄 Base de données

CineTrack utilise **MongoDB** pour le stockage des données.

**Nom de la base de données :** `cinetrack`

### Collection Users

Cette collection contient les informations des utilisateurs inscrits.

| Champ | Description |
|---|---|
| _id | Identifiant unique |
| name | Nom de l'utilisateur |
| email | Adresse e-mail |
| password | Mot de passe haché |
| createdAt | Date de création |
| updatedAt | Date de modification |

### Collection Movies

Cette collection contient les films et les séries ajoutés aux listes personnelles.

| Champ | Description |
|---|---|
| _id | Identifiant unique |
| userId | Référence vers l'utilisateur |
| tmdbId | Identifiant TMDB |
| mediaType | Type de média : film ou série |
| title | Titre du média |
| status | Statut de visionnage |
| posterPath | Chemin de l'affiche |
| createdAt | Date d'ajout |

Chaque élément de la liste est associé à un utilisateur grâce à son identifiant.

---

## ⚙ Installation et configuration

### 1. Prérequis

Avant de commencer, il faut installer :

- Flutter SDK
- Dart SDK
- Node.js et npm
- MongoDB
- Visual Studio Code
- Google Chrome ou un émulateur Android

### 2. Cloner le projet

```bash
git clone YOUR_GITHUB_REPOSITORY_URL
```

Accéder au dossier du projet :

```bash
cd cinetrack
```

### 3. Configuration du Backend

Accéder au dossier backend :

```bash
cd backend
```

Installer les dépendances :

```bash
npm install
```

Créer un fichier `.env` contenant les variables d'environnement attendues par le backend :

- URI de connexion MongoDB.
- Clé secrète JWT.
- Port du serveur.

Exemple d'URI MongoDB :

```text
mongodb://localhost:27017/cinetrack
```

**Important :** Le fichier `.env` et les clés API privées ne doivent jamais être publiés sur GitHub.

### 4. Configuration du Frontend

Revenir à la racine du projet :

```bash
cd ..
```

Installer les dépendances Flutter :

```bash
flutter pub get
```

Vérifier que la clé API TMDB est correctement configurée dans le service correspondant.

---

## 🚀 Exécution de l'application

L'exécution nécessite le démarrage du serveur backend et de l'application Flutter.

### Étape 1 : Démarrer MongoDB

Vérifier que le serveur MongoDB local est actif.

### Étape 2 : Démarrer le Backend

Ouvrir un terminal :

```bash
cd backend
npm run dev
```

Le serveur API sera accessible à l'adresse :

```text
http://localhost:5000
```

### Étape 3 : Démarrer le Frontend

Ouvrir un deuxième terminal à la racine du projet :

```bash
flutter run -d chrome
```

Pour lancer l'application sur un émulateur Android :

```bash
flutter run
```

### Configuration de connexion

- Navigateur Chrome : `http://localhost:5000`
- Émulateur Android : `http://10.0.2.2:5000`

---

## 🌐 Endpoints API

URL de base :

```text
http://localhost:5000/api
```

### Authentification

| Méthode | Endpoint | Description |
|---|---|---|
| POST | `/auth/register` | Inscription d'un utilisateur |
| POST | `/auth/login` | Connexion d'un utilisateur |

### Gestion des films et séries

| Méthode | Endpoint | Description |
|---|---|---|
| GET | `/movies` | Récupérer la liste personnelle |
| GET | `/movies/:id` | Récupérer un élément par ID |
| POST | `/movies` | Ajouter un film ou une série |
| PUT | `/movies/:id` | Modifier un élément |
| DELETE | `/movies/:id` | Supprimer un élément |

**Sécurité :** Les routes de gestion des films nécessitent un token JWT valide transmis dans l'en-tête HTTP `Authorization: Bearer`.

---

## 🖼 Captures d'écran

Les captures d'écran suivantes peuvent être ajoutées afin de présenter les différentes interfaces de l'application :

- Écran de connexion.
- Écran d'inscription.
- Page d'accueil.
- Recherche de films et de séries.
- Page des détails d'un film.
- Liste personnelle de visionnage.
- Profil utilisateur.

---

## 🔮 Améliorations futures

Plusieurs fonctionnalités peuvent être ajoutées dans les prochaines versions :

- Réinitialisation du mot de passe.
- Système de recommandations personnalisées.
- Filtres et options de tri avancés.
- Système de notation et de commentaires.
- Statistiques détaillées de visionnage.
- Notifications.
- Amélioration de l'expérience utilisateur.

---

## 👨‍💻 Développeur

**Jassem Jedaa et achraf lachdhaf **

Étudiant en deuxième année de Technologie de l'Informatique.

Spécialité : Développement des Systèmes Informatiques.

**Projet académique : CineTrack**

---

## 📄 Licence et attribution

Ce projet a été réalisé dans un cadre pédagogique.

Les données et les images des films et des séries sont fournies par [The Movie Database (TMDB)](https://www.themoviedb.org/).

Ce produit utilise l'API TMDB, mais n'est ni approuvé ni certifié par TMDB.



remarque : tous les captures dans le dossier  IMAGES