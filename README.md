# Master Cell

Jeu de puzzle tactique hexagonal pour **iOS** (prioritaire) et **Android** (phase 2).

Fusionnez des cellules d'énergie, déclenchez des réactions en chaîne, éliminez les parasites et survivez à 10 vagues.

## Prérequis

- Xcode 16+ (iOS 17+)
- Compte développeur Apple (signing automatique)

## Lancer le projet iOS

```bash
open MasterCell.xcodeproj
```

Cible : **MasterCell** → simulateur iPhone ou iPad.

Tests unitaires : `Cmd+U` ou :

```bash
xcodebuild -scheme MasterCell -destination 'platform=iOS Simulator,name=iPhone 17' test
```

## Structure

```
MasterCell/
├── App/           # Point d'entrée SwiftUI
├── Core/          # Moteur de jeu (grille hex, règles, RNG)
├── Game/          # Session de partie
├── Meta/          # Progression, biomes
├── UI/            # Écrans SwiftUI
├── Services/      # Game Center, haptics, sons
└── Resources/     # Assets

MasterCellTests/   # Tests XCTest
android/           # Squelette Kotlin (phase 2)
docs/              # GDD
```

## Game Center

Configurer dans App Store Connect un classement avec l'ID :

`com.mastercell.leaderboard.classic`

Puis activer la capacité **Game Center** dans Xcode (Signing & Capabilities).

## Android (phase 2)

Voir [android/README.md](android/README.md) — port Compose prévu avec logique partagée (KMM ou port manuel du module Core).

## Licence

Propriétaire — © Cécile Candau
