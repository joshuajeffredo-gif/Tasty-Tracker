# CAHIER DES CHARGES & DOCUMENT DE VISION
## Projet : Tasty-Tracker
**Formation :** BTS SIO (Option SLAM) — AP SLAM2 <br>
**Groupe :** Groupe 3 <br>
**Auteurs :** FOUGEROUX Emma-Gabrielle, JEFFREDO Joshua, AWAIYE Jad <br>
**Date :** Décembre 2026

---

## Sommaire

- [1. Présentation générale du projet](#presentation-generale)
  - [1.1 Contexte](#contexte)
  - [1.2 Solution proposée](#solution-proposee)
- [2. Définitions des notions clés du projet](#notions-cles)
- [3. Périmètre du projet et identification des acteurs](#perimetre-et-acteurs)
  - [3.1 Identification des acteurs](#acteurs)
  - [3.2 Répartition fonctionnelle](#repartition-fonctionnelle)
- [4. Contraintes du projet](#contraintes)
  - [4.1 Contraintes techniques](#contraintes-techniques)
  - [4.2 Contraintes de sécurité et conformité](#contraintes-securite)
- [5. Architecture technique](#architecture-technique)
  - [5.1 Schéma d'architecture applicative](#schema-architecture)
- [6. Schémas de conception](#schemas-conception)
  - [6.1 Carte mentale des fonctionnalités](#carte-mentale)
  - [6.2 Diagramme des cas d'utilisation (UML)](#diagramme-uml)
  - [6.3 Modélisation de la base de données (MCD / MLD)](#schema-bdd)

---

## <a id="presentation-generale"></a>1. Présentation générale du projet

### <a id="contexte"></a>1.1 Contexte
Avec l'essor fulgurant de l'enseigne **Tasty Crousty** partout en France, les amateurs de restauration rapide souhaitent pouvoir localiser facilement les différents points de vente du territoire et connaître la qualité réelle de chaque établissement avant de s'y rendre. Actuellement, les retours d'expérience sont éparpillés sur les réseaux sociaux (TikTok, Instagram) ou des plateformes généralistes, sans critère précis adapté aux produits phares de l'enseigne (crousty poulet, sauces, générosité des portions, temps d'attente).

### <a id="solution-proposee"></a>1.2 Solution proposée
**Tasty-Tracker** est une application lourde (Desktop C# .NET) connectée à une base de données relationnelle centralisée. Elle répertorie l'ensemble des établissements Tasty Crousty de France (par ville, région et adresse) et permet à tout utilisateur inscrit de consulter les fiches des restaurants, de publier des avis détaillés avec notation, et de visualiser les classements des meilleurs établissements.

---

## <a id="notions-cles"></a>2. Définitions des notions clés du projet

- **Un établissement (Restaurant Tasty Crousty) :** C'est un point de vente officiel répertorié en France, caractérisé par son nom, son adresse, son code postal, sa ville, son département/région, ses horaires d'ouverture et sa note moyenne calculée automatiquement à partir des retours de la communauté.
- **Un avis / Une évaluation :** C'est le retour d'expérience publié par un utilisateur suite à une visite dans un établissement. Il comprend une note globale sur 5 (ainsi que des critères détaillés : qualité du crousty, accueil, rapidité), la date de visite, les produits commandés (ex. *Crousty Classique, Tenders, Sauce Algérienne*), le montant dépensé et un commentaire libre.

---

## <a id="perimetre-et-acteurs"></a>3. Périmètre du projet et identification des acteurs

### <a id="acteurs"></a>3.1 Identification des acteurs

- **Visiteur (Non connecté) :** Peut consulter l'annuaire des restaurants *Tasty Crousty* de France, filtrer par ville ou note moyenne, et lire les avis publics sans pouvoir en publier.
- **Utilisateur inscrit (Membre) :** Peut s'authentifier, ajouter un avis et une note sur un restaurant visité, modifier ou supprimer ses propres avis, gérer sa liste d'établissements favoris et exporter son historique personnel.
- **Administrateur (Modérateur) :** Gère le référentiel national des établissements (ajout d'une nouvelle ouverture de restaurant en France, mise à jour des adresses/horaires), modère les avis inappropriés et gère les comptes utilisateurs.

### <a id="repartition-fonctionnelle"></a>3.2 Répartition fonctionnelle

#### Application Lourde (Desktop — C# .NET / MariaDB)
- **Cible :** Visiteurs, Utilisateurs inscrits et Administrateurs.
- **Justification :** Interface desktop réactive et ergonomique permettant de parcourir rapidement l'annuaire national via des grilles filtrables, d'afficher des synthèses statistiques et de générer des exports locaux (PDF/CSV).
- **Périmètre fonctionnel :**
  - **Module 1 — Authentification & Gestion des Utilisateurs :** Inscription, connexion sécurisée, gestion du profil membre et administration des comptes/rôles.
  - **Module 2 — Annuaire des Restaurants & Évaluations :** Recherche et filtrage des *Tasty Crousty* de France (par ville, région ou note), consultation des fiches détaillées, ajout/modification/suppression d'avis et administration des établissements.
  - **Module 3 — Synthèse, Classements & Exports :** Tableau de bord statistique (Top 10 des meilleurs *Tasty Crousty* de France, moyenne nationale, budget moyen par visite), suivi des favoris et export de fiches ou bilans au format **PDF** et **CSV**.

---

## <a id="contraintes"></a>4. Contraintes du projet

### <a id="contraintes-techniques"></a>4.1 Contraintes techniques
- **Base de données unique :** : MariaDB / MySQL (`tasty_tracker_db`) hébergée de façon centralisée.
- **Technologies imposées :**
  - Client Lourd : C# (.NET) avec Windows Forms (WinForms) ou Windows Presentation Foundation (WPF) sous Visual Studio.
  - Accès aux données : Bibliothèque `MySqlConnector` / ADO.NET avec requêtes SQL préparées.
- **Environnement et versioning :** Dépôt Git hébergé sur GitHub avec gestion des branches (`main`, `dev`, branches de fonctionnalités).

### <a id="contraintes-securite"></a>4.2 Contraintes de sécurité et conformité
- **Authentification et contrôle d'accès (RBAC) :** Cloisonnement strict des droits selon le profil (un utilisateur ne peut modifier ou supprimer que ses propres avis ; les fonctionnalités d'ajout/suppression d'établissements et de modération sont réservées au rôle Administrateur).
- **Protection des données sensibles :** Hachage systématique des mots de passe en base de données (BCrypt / SHA-256 salé). Utilisation obligatoire de requêtes paramétrées (`MySqlCommand` avec paramètres) pour prévenir les injections SQL.
- **Intégrité des notes :** Un utilisateur ne peut publier qu'un seul avis par visite/établissement (ou mise à jour de son avis existant) et les notes sont bornées entre `1` et `5`.

---

## <a id="architecture-technique"></a>5. Architecture technique

### <a id="schema-architecture"></a>5.1 Schéma d'architecture applicative

![Schéma architecture]()

---

## <a id="schemas-conception"></a>6. Schémas de conception

### <a id="carte-mentale"></a>6.1 Carte mentale des fonctionnalités
![Carte mentale des fonctionnalités](Carte_mentale_des_fonctionnalites.png)

### <a id="diagramme-uml"></a>6.2 Diagramme des cas d'utilisation (UML)
![Diagramme des cas d'utilisation](UML_StageLog.png)

### <a id="schema-bdd"></a>6.3 Modélisation de la base de données (MCD / MLD)
![BDD](Schema_de_baseV3.png)
* **Note de conception :** La base s'articule autour de 4 entités principales : `UTILISATEUR` (`id_utilisateur`, `pseudo`, `email`, `mot_de_passe`, `role`), `RESTAURANT` (`id_restaurant`, `nom`, `adresse`, `code_postal`, `ville`, `region`, `horaires`), `AVIS` (id_avis, note, commentaire, date_visite, prix_paye, id_utilisateur, id_restaurant) et `PRODUIT` (id_produit, nom_produit, categorie) relié aux avis via une table d'association `COMMANDER` (`0,n - 0,n`).
