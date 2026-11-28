# 🇲🇦 SAWTY (صوتي) — Application Mobile Citoyenne

> **Plateforme citoyenne démocratique pour la participation civique locale au Maroc.**
> Développée avec Flutter (SDK 3.x), Riverpod 2.x, GoRouter, Dio et Socket.IO temps réel.

---

## 📱 Aperçu des Fonctionnalités

SAWTY connecte les citoyens aux consultations locales, pétitions et groupes thématiques de leur commune :

- **Authentification Sécurisée (Phase 2)** :
  - Inscription et connexion citoyenne avec validation Zod alignée backend.
  - Gestion automatique des tokens JWT : `accessToken` et `refreshToken` stockés de manière chiffrée avec `FlutterSecureStorage`.
  - Rafraîchissement transparent du token sur expiration (`401 / ACCESS_TOKEN_EXPIRED`) sans déconnexion de l'utilisateur.
  - Détection et redirection automatique en cas de compte suspendu (`ACCOUNT_SUSPENDED`).

- **Consultations & Sondages Citoyens (Phase 3 & Phase 6)** :
  - Liste paginée avec filtres (*Tous*, *Publics*, *Groupes*) et pull-to-refresh.
  - Vue détaillée avec métadonnées : date de clôture, visibilité du vote (*immédiate* ou *à la clôture*), participants.
  - Vote interactif avec protection contre le double-vote et affichage instantané des pourcentages.
  - Formulaire de création de sondage avec options dynamiques (2 à 10 options), sélecteur de date limite et paramètres de confidentialité.
  - Outils de gestion pour les créateurs et administrateurs (*Publier*, *Clôturer*, *Supprimer*).

- **Pétitions Citoyennes (Phase 4 & Phase 6)** :
  - Liste des pétitions avec badges d'état (*Actif*, *Clôturé*, *Objectif atteint*).
  - Barre de progression visuelle dynamique (nombre actuel vs objectif requis).
  - Signature citoyenne en un clic avec confirmation immédiate.
  - Formulaire de création de pétition avec description détaillée et objectif de signatures.
  - Outils d'administration pour les créateurs (*Publier*, *Clôturer*, *Supprimer*).

- **Temps Réel Socket.IO (Phase 5)** :
  - Connexion persistante authentifiée avec transport direct WebSocket.
  - Synchronisation automatique des résultats de vote (`poll:results_updated`).
  - Progression en direct des signatures de pétitions (`petition:signature_updated`).
  - Événements de cycle de vie en direct (`poll:published`, `poll:closed`, `petition:published`, `petition:closed`).
  - Invalidation et rechargement automatique du catalogue (`catalog:invalidate`).
  - Réception de notifications en direct (`notification:new`) avec badge visuel sur l'onglet Notifications.

- **Groupes & Notifications (Phase 6)** :
  - Onglet Groupes permettant de consulter les collectifs citoyens et de les rejoindre / quitter.
  - Onglet Notifications avec historique des alertes, indicateur de non-lu et marquage en un clic.

- **Profil, Sécurité & Paramètres (Phase 6)** :
  - Modification des informations du profil (nom, prénom, nom d'utilisateur, bio).
  - Changement de mot de passe sécurisé (règles de complexité strictes).
  - Écran "Mon contenu citoyen" regroupant tous les sondages et pétitions créés par l'utilisateur.
  - Sélecteur de langue multilingue avec support natif RTL (Français, العربية, English).
  - Sélecteur rapide d'URL serveur (USB ADB `127.0.0.1`, Wi-Fi LAN, Émulateur Android `10.0.2.2`).

---

## 🏗️ Architecture du Projet

Le projet suit les principes de **Clean Architecture** structurée en **Feature-First** :

```text
lib/
├── core/
│   ├── config/          # Configuration globale & ServerUrlNotifier
│   ├── errors/          # AppException & gestion centralisée des erreurs API
│   ├── l10n/            # Internationalisation ARB (app_fr, app_ar, app_en)
│   ├── navigation/      # Routage GoRouter & AppRoutes
│   ├── network/         # Client HTTP Dio, AuthInterceptor, SocketService & Events
│   ├── storage/         # SecureStorageService (chiffrement trousseau/keystore)
│   └── theme/           # AppColors (WCAG AA), typographies Google Fonts (Cairo & Inter)
└── features/
    ├── auth/            # Connexion, Inscription, Splash, Suspension
    ├── polls/           # Sondages : création, liste, détails, vote, résultats
    ├── petitions/       # Pétitions : création, liste, détails, signature, progression
    ├── groups/          # Groupes citoyens : adhésion, liste
    ├── notifications/   # Notifications citoyennes & temps réel
    ├── profile/         # Profil, Sécurité, Mon Contenu, Paramètres
    └── home/            # Shell principal avec NavigationBar et TabBar
```

---

## 🎨 Charte Graphique & Accessibilité

- **Couleurs de Marque** :
  - `AppColors.primary` : Navy `#174A78`
  - `AppColors.secondary` : Turquoise `#16A6A1`
  - `AppColors.background` : Gris doux `#F4F7FA`
  - `AppColors.surface` : Blanc pur `#FFFFFF`
- **Conformité WCAG AA** : Ratios de contraste strictement respectés sur tous les textes et boutons interactifs (cibles tactiles de minimum 48 dp).
- **Typographie** :
  - Textes latins (Français / Anglais) : **Inter**
  - Textes arabes : **Cairo** avec direction RTL automatique.

---

## 🚀 Installation & Lancement

### Prérequis
- Flutter SDK `^3.0.0`
- Android Studio ou VS Code avec extension Flutter
- Serveur backend SAWTY démarré sur le port `3000` (`C:\Sawty\backEnd`)

### Étapes de configuration

1. **Récupérer les dépendances** :
   ```bash
   cd c:\Sawty\mobile
   flutter pub get
   ```

2. **Générer les traductions (l10n)** :
   ```bash
   flutter gen-l10n
   ```

3. **Lancer sur appareil physique Android via USB** :
   Assurez-vous que le reverse de port ADB est actif afin que le smartphone communique avec le serveur local de la machine :
   ```bash
   adb reverse tcp:3000 tcp:3000
   flutter run
   ```

4. **Lancer sur Wi-Fi (sans câble USB)** :
   - Démarrer l'application.
   - Aller dans **Profil > Paramètres > Connexion Serveur SAWTY**.
   - Sélectionner le raccourci `Wi-Fi LAN (192.168.1.112)` ou saisir l'adresse IP de votre machine.

5. **Lancer sur Émulateur Android** :
   L'émulateur utilise par défaut `http://10.0.2.2:3000`.

---

## 🧪 Tests & Qualité de Code

Le projet comprend une suite complète de tests unitaires, de désérialisation DTO et de tests de widgets :

```bash
# Analyse statique (0 avertissement, 0 erreur)
flutter analyze

# Exécution de tous les tests unitaires et widgets
flutter test
```

### Parcours UI sur appareil
Le test d'intégration suit le parcours connexion → sondages/pétitions → création et assistant IA → groupes → notifications → profil, paramètres et activation admin. Utilisez un compte admin dédié et un backend de test :

```bash
flutter test integration_test/complete_user_journey_test.dart -d <device-id> --dart-define=API_HOST=http://<backend-host>:3000 --dart-define=SAWTY_TEST_ADMIN_EMAIL=<admin-email> --dart-define=SAWTY_TEST_ADMIN_PASSWORD=<admin-password>
```

Le parcours widget d'activation, indépendant du backend, s'exécute avec `flutter test test/auth_registration_ui_test.dart`.

### Comptes de Test Pré-configurés
Tous les comptes partagent le mot de passe : `Password123`

| Email | Rôle | Statut | Usage |
|-------|------|--------|-------|
| `admin@sawty.ma` | Admin | Actif | Gestion complète, publication, modération |
| `fatima@sawty.ma` | Citoyenne | Actif | Votes, signatures, création de propositions |
| `youssef@sawty.ma` | Citoyen | Actif | Votes, signatures, adhésion aux groupes |
| `suspended@sawty.ma` | Citoyen | Suspendu | Validation du flux de blocage / suspension |

---

## 📄 Licence
Projet réalisé dans le cadre de la plateforme citoyenne **SAWTY (صوتي)** — Tous droits réservés.
