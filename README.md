<div align="center">

<img src="screenshots/00-hero.png" alt="safefly.com" width="100%"/>

# ✈️ safefly.com

**Find your perfect stay.** Une app mobile Flutter de réservation (hôtels, vols, voitures, activités), en maquette complète et animée, sans backend.

[![Démo en ligne](https://img.shields.io/badge/Démo-safefly--app.vercel.app-1F8A4C?style=for-the-badge&logo=vercel)](https://safefly-app.vercel.app)
[![Télécharger l'APK](https://img.shields.io/badge/Android-APK%20v1.0.0-1F8A4C?style=for-the-badge&logo=android&logoColor=white)](https://github.com/Donchaminade/safefly/releases/latest)
[![Rejouer le reel](https://img.shields.io/badge/Rejouer-?demo=1-15398C?style=for-the-badge)](https://safefly-app.vercel.app/?demo=1)
![Flutter](https://img.shields.io/badge/Flutter-3.38-1F8A4C?logo=flutter)
![Licence MIT](https://img.shields.io/badge/licence-MIT-15398C)

</div>

> **Concept indépendant, non officiel.** Projet de démonstration, sans lien avec Booking.com ni avec les hôtels, compagnies et marques citées. Les données sont fictives et restent sur l'appareil.

---

## 🎬 Aperçu

<div align="center">
<img src="screenshots/demo.gif" alt="Démo animée" width="300"/>
</div>

| Accueil | Puces + bouton | Iris | Détail |
|:---:|:---:|:---:|:---:|
| <img src="screenshots/01-accueil.png" width="200"/> | <img src="screenshots/02-puces-vols.png" width="200"/> | <img src="screenshots/03-iris.png" width="200"/> | <img src="screenshots/04-detail.png" width="200"/> |
| **Réservé + confettis** | **Résultats hôtels** | **Vols** | **Détail d'un vol** |
| <img src="screenshots/05-reserve.png" width="200"/> | <img src="screenshots/06-hotels.png" width="200"/> | <img src="screenshots/07-vols.png" width="200"/> | <img src="screenshots/08-detail-vol.png" width="200"/> |
| **Voitures** | **Activités** | **Destination** | **Dates** |
| <img src="screenshots/09-voitures.png" width="200"/> | <img src="screenshots/10-activites.png" width="200"/> | <img src="screenshots/11-destination.png" width="200"/> | <img src="screenshots/12-dates.png" width="200"/> |
| **Voyageurs** | **Filtres** | **Réservations** | **Mon voyage** |
| <img src="screenshots/13-voyageurs.png" width="200"/> | <img src="screenshots/14-filtres.png" width="200"/> | <img src="screenshots/15-reservations.png" width="200"/> | <img src="screenshots/16-mon-voyage.png" width="200"/> |
| **Favoris** | **Plus** | **Notifications** | **Toutes les destinations** |
| <img src="screenshots/17-favoris.png" width="200"/> | <img src="screenshots/18-plus.png" width="200"/> | <img src="screenshots/19-notifications.png" width="200"/> | <img src="screenshots/20-destinations.png" width="200"/> |

🎞️ Vidéos : [`video/safefly-1920x1080.mp4`](video/safefly-1920x1080.mp4) (16:9) · [`video/safefly-1080x1920.mp4`](video/safefly-1080x1920.mp4) (9:16)

## 📲 Installer sur Android

L'APK est publié dans les [Releases GitHub](https://github.com/Donchaminade/safefly/releases/latest) (fichier `Safefly-v1.0.0.apk`, il n'est pas stocké dans le dépôt).

1. Téléchargez `Safefly-v1.0.0.apk` depuis la dernière Release.
2. Ouvrez-le sur le téléphone et autorisez l'installation depuis cette source.
3. Lancez **Safefly** depuis l'écran d'accueil.

Pour le construire vous-même : `flutter build apk --release` (Android 7.0+, JDK 17).

---

## 🎞️ Les animations (reprises du reel)

Le reel montre le code Dart à côté du simulateur. Les effets ont été reconstruits à partir de ce code :

1. **Horloge d'intro (`Stage`)** : chaque écran a une seule horloge en secondes. Chaque bloc lit `t` et calcule sa progression avec `span(t, début, fin, courbe)` et un ressort amorti `overshoot(p, damping: 7)`.
2. **Titre mot par mot** : « Find your perfect stay » monte de derrière un masque, avec un petit rebond.
3. **Trait au pinceau** : une courbe de Bézier cubique, plus épaisse au milieu et effilée aux bouts, se dessine sous « perfect stay ».
4. **Recherche** : la pilule s'étire depuis un rond, puis « Search destinations... » s'écrit lettre par lettre.
5. **Puces** : la pilule verte glisse de Hotels à Flights, Car Rentals et Attractions en s'étirant, et le bouton devient « Search Flights », « Search Cars »…
6. **Search → iris** : le bouton se rétracte en rond vert avec une roue de chargement, puis un cercle s'ouvre depuis ce point et révèle la fiche.
7. **Carte → fiche** : la photo d'une destination grandit jusqu'au cadre photo de la fiche ; le retour la ramène à sa place.
8. **Fiche** : la feuille monte, le titre se révèle, le sceau rebondit, la note, les avis et le prix défilent comme une machine à sous, puis les équipements et la chambre arrivent l'un après l'autre. Tirer la photo vers le bas l'agrandit.
9. **Reserve Now → Reserving → ✓ Reserved** : barre de progression, confettis, retour haptique.
10. **Dock** : l'onglet actif passe du contour au plein, devient vert et grossit sur un disque menthe. Retaper Home rejoue l'intro.

Avec « réduire les animations » activé sur l'appareil, la structure reste et les intros s'affichent directement.

## 🧩 Toutes les fonctions marchent (en local)

| Où | Ce qui marche |
|---|---|
| Accueil | recherche de destination, calendrier de dates, voyageurs et chambres, filtres (tri, prix max, note, annulation gratuite). Les choix sont **gardés en mémoire** |
| Hotels / Flights / Car Rentals / Attractions | formulaire adapté, recherche, liste de résultats, fiche détaillée et réservation |
| Fiche hôtel | galerie 1/12 à faire glisser, partage (copie du lien), favori, tous les équipements, choix de la chambre, avis, « More stays in Dubai » |
| Réservation | Reserve Now → Reserving → confettis → Reserved, et la réservation apparaît dans **Bookings** |
| Bookings | à venir / passées, détail, annulation avec confirmation |
| Mallette (centre du dock) | **My Trip** : prochain voyage avec compte à rebours, itinéraire, liste de bagages à cocher, outils (météo, devise, documents) |
| Saved | destinations et séjours aimés, retrait avec « Annuler » |
| More | profil modifiable, notifications (lues et préférences), devise (USD, EUR, F CFA, GBP : les prix se convertissent), langue, aide (FAQ), à propos |
| See all | toutes les destinations populaires |

`?demo=1` rejoue le parcours du reel, toujours de la même façon. `?screen=detail|hotels|flights|saved|…` ouvre un écran précis.

## 🛠️ Stack

- **Flutter 3.38** (Android, iOS, Web), Dart 3.10
- Animations faites avec `AnimationController`, `AnimatedBuilder`, `CustomPainter` et `CustomClipper`, sans package d'animation
- `phosphor_flutter` (icônes), police **Inter**, `shared_preferences` (sauvegarde locale)
- Déploiement web sur **Vercel** (Flutter installé au build, voir `vercel.json`)

```bash
flutter pub get
flutter run            # mobile
flutter run -d chrome  # web
flutter build web --release
```

## 🙏 Crédits

- Design et animations d'origine : **Zee Palm Labs** ([@zeepalm.labs](https://www.instagram.com/zeepalm.labs/)), reel « This Booking App UI is TOO SMOOTH » : https://www.instagram.com/reel/DgR0m89oEd9/
- Photos : [Unsplash](https://unsplash.com) (licence Unsplash)
- Icônes : [Phosphor](https://phosphoricons.com) · Police : [Inter](https://rsms.me/inter/) (OFL)
- Réalisation : **Chaminade** ([@Donchaminade](https://github.com/Donchaminade)), Lomé 🇹🇬

Concept indépendant, non officiel, sans lien avec Booking.com.

---

<div align="center">

### ⭐ Star & Fork

Si ce projet te plaît, laisse une **⭐ Star** et fais un **Fork** pour construire ta propre version.

</div>
