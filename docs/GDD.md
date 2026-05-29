# Master Cell — Game Design Document (MVP)

## Vision

Puzzle tactique hexagonal, sessions 3–8 minutes, progression méta légère.

## Boucle

1. Sélectionner une cellule mobile
2. Glisser/tapper vers case vide ou fusion (même niveau énergie)
3. Score + stabilité + ondes de chaîne
4. Fin de vague : objectif score ou parasites éliminés
5. 10 vagues = victoire

## Cellules

| Type | Comportement |
|------|----------------|
| Énergie | Niveaux 1–5, fusionnables |
| Sauvage | Fusionne avec énergie |
| Parasite | Bloque, détruit par fusion adjacente |
| Bloqueur | Immobile (boss) |

## Reliques (MVP)

- Noyau stable — +20 stabilité
- Amplificateur — chaîne +1 rayon
- Répulsif — −30 % parasites
- Graine sauvage — 1 wild au départ
- Multiplicateur — +15 % score

## Biomes

- Nébuleuse (défaut)
- Magma (200 fragments)
- Aurore (350 fragments)

## Modes

- **Classique** — seed aléatoire
- **Défi du jour** — seed date UTC calendrier

## Défaite

- Stabilité ≤ 0
- Grille pleine sans coup légal

## Roadmap

- [ ] Icône App Store 1024×1024
- [ ] Musique & SFX dédiés
- [ ] 20 reliques, achievements Game Center
- [ ] Port Android Jetpack Compose
- [ ] iCloud sync stats
