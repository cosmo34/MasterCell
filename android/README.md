# Master Cell — Android (phase 2)

Port prévu en **Kotlin + Jetpack Compose**, en reprenant les règles du module `MasterCell/Core/` (Swift).

## Stratégie de port

1. Extraire les règles en **Kotlin Multiplatform** ou réécrire `GameEngine` en Kotlin (tests miroir).
2. UI Compose : `HexGrid`, `GameScreen`, `HomeScreen`.
3. Google Play Games Services pour le classement daily/classic.

## Structure cible

```
android/
├── app/
│   └── src/main/java/com/mastercell/app/
│       ├── MainActivity.kt
│       ├── ui/
│       └── core/   # GameEngine.kt porté
└── build.gradle.kts
```

Le dossier `app/` sera initialisé lors de la phase Android dédiée.
