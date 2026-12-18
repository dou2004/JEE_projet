# UniTicket

Application web de gestion des tickets et des repas d'un restaurant universitaire.

## Présentation

UniTicket remplace les tickets papier du restaurant universitaire. L'étudiant réserve son repas en ligne, son solde est débité automatiquement et il présente un code unique ou un QR code au guichet, où un agent valide le ticket.

Projet réalisé dans le cadre du Master Professionnel en Sécurité des Systèmes et des Réseaux Informatiques (MPSSIR), Faculté des Sciences de Gabès.

## Fonctionnalités

**Étudiant**
- Inscription, connexion et gestion du compte (profil, mot de passe)
- Consultation des menus et réservation (contrôle du quota et du solde)
- Tickets avec code unique et QR code, historique filtrable par statut

**Agent du guichet et responsable**
- Validation d'un ticket par saisie ou scan du code (réponse AJAX)
- Liste de tous les tickets : recherche, tri, filtres par statut, export CSV
- Annulation d'un ticket avec remboursement de l'étudiant

**Automatique**
- Annulation et remboursement des tickets dont le jour de réservation est dépassé

## Cycle de vie d'un ticket

| Statut | Description |
|--------|-------------|
| `RESERVE` | Ticket réservé, en attente d'utilisation |
| `VALIDE` | Ticket utilisé au guichet (uniquement le jour de la réservation) |
| `ANNULE` | Ticket annulé par le guichet ou expiré, solde remboursé |

## Rôles

| Action | Étudiant | Agent | Responsable |
|--------|:--------:|:-----:|:-----------:|
| Réserver un ticket | ✔ | | |
| Voir ses tickets | ✔ | | |
| Voir tous les tickets | | ✔ | ✔ |
| Valider / annuler un ticket | | ✔ | ✔ |
| Exporter en CSV | | ✔ | ✔ |

## Architecture

Application MVC en couches, sans framework.

| Couche | Technologies |
|--------|--------------|
| Vue | JSP, JSTL, HTML/CSS/JavaScript |
| Contrôleur | Servlets Jakarta (`@WebServlet`) |
| Accès aux données | DAO en JDBC (requêtes préparées, transactions) |
| Base de données | MySQL |

```
src/main/java/com/uniticket/
├── dao/        TicketDAO, UtilisateurDAO
├── model/      Ticket, Utilisateur
├── servlet/    TicketServlet, ValidationServlet, AnnulationServlet, CompteServlet, ...
└── util/       DBConnection
src/main/webapp/
├── *.jsp, header.jspf
└── js/qrcode.js
```

## Installation

**Prérequis :** JDK 17+, Apache Tomcat 10+ (namespace `jakarta.*`), MySQL ou MariaDB.

1. Cloner le dépôt :
   ```bash
   git clone <url-du-depot>
   ```
2. Créer la base de données et les tables `utilisateur`, `menu` et `ticket`.
3. Renseigner l'URL, l'utilisateur et le mot de passe de la base dans `DBConnection.java`.
4. Vérifier que le driver `mysql-connector-j` est présent dans `WEB-INF/lib`.
5. Déployer le projet sur Tomcat, puis ouvrir `http://localhost:8080/UniTicket/`.

## Règles métier

- Une réservation exige un solde suffisant et un quota non atteint ; elle débite le solde.
- Un ticket n'est validable que le jour de sa réservation.
- Seuls les tickets `RESERVE` peuvent être annulés ; l'annulation rembourse l'étudiant.
- Les tickets `VALIDE` et `ANNULE` ne changent plus de statut.

## Améliorations prévues

- Hachage des mots de passe (BCrypt)
- Filtre d'authentification centralisé et protection CSRF
- Statistiques de fréquentation pour le responsable
- Tests unitaires et d'intégration

## Auteur

Dhouha, Master 1 MPSSIR, Faculté des Sciences de Gabès

Année universitaire 2026–2027
