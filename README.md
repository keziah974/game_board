# 🎮 Game Board - Projet Flutter

Application mobile multi-jeux réalisée en **Flutter** dans le cadre de notre projet académique.

---

## 👥 Équipe et Répartition des Rôles

* **Keziah** — *Backend & Logique Métier* :
  * Architecture des données (Clean Architecture : couches Domain & Data).
  * Intégration **Firebase** (Auth pour la connexion/inscription & Firestore pour la base de données).
  * Moteurs de règles de jeux (Morpion, Puissance 4, Dames) et algorithmes d'IA (facile, moyen, difficile).
  * Stockage et cache local via **SharedPreferences**.

* **Valentin** — *Frontend & Interface Utilisateur* :
  * Conception de l'interface graphique (UI/UX) et des thèmes dynamiques (mode sombre / clair).
  * Gestion de l'état UI avec **BLoC / Cubit**.
  * Navigation et routage avec **GoRouter** (transitions d'écrans et gestion des erreurs).
  * Effets sonores et intégration visuelle des grilles de jeux.

---

## 🛠️ Stack Technique & Librairies

* **Framework** : Flutter / Dart
* **State Management** : `flutter_bloc`, `equatable`
* **Backend & Base de données** : `firebase_auth`, `cloud_firestore`
* **Navigation** : `go_router`
* **Stockage Local** : `shared_preferences`
* **Design & Audio** : `google_fonts`, `audioplayers`

---

## 🎯 Fonctionnalités & Jeux Inclus

1. **Authentification & Profil** :
   * Inscription, connexion et déconnexion.
   * Suivi des statistiques du joueur (victoires, défaites, égalités) synchronisé sur Cloud Firestore et disponible hors-ligne.

2. **Jeux** :
   * **Morpion (Tic-Tac-Toe)** : 1v1 local ou vs IA (sélection du camp et de la difficulté).
   * **Puissance 4** : 1v1 local ou vs IA.
   * **Jeu de Dames** : 1v1 local ou vs IA (gestion des règles, déplacements, prises et dames).

3. **Personnalisation** :
   * Thème dynamique (clair/sombre).
   * Retours sonores interactifs.

---

## 📁 Arborescence du Projet

```text
lib/
├── core/             # Configuration, thème, navigation et gestion des erreurs
├── features/         # Modules fonctionnels (Clean Architecture)
│   ├── auth/         # Authentification
│   ├── checkers/     # Jeu de Dames
│   ├── connect4/     # Puissance 4
│   ├── tictactoe/    # Morpion
│   ├── home/         # Écran d'accueil et choix des jeux
│   ├── profile/      # Profil utilisateur
│   └── profile_stats/# Statistiques du joueur
└── shared/           # Enums et widgets partagés
```

---

## 🚀 Lancer le projet

1. Récupérer les dépendances :
   ```bash
   flutter pub get
   ```

2. Lancer l'application :
   ```bash
   flutter run
   ```
