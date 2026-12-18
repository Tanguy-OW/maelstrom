# Plan court — étape 1

Référence : `docs/BIBLE.md` (le jeu) et `docs/PROMPT-ETAPE-1.md` (le périmètre).

| Sous-étape | Contenu | État |
|---|---|---|
| 1a | Bassin d'essai en greybox, navires, bordées, arcs de tir, cibles, collisions, 4 manettes + clavier, pause, lanceur `Jouer.command`, tests automatiques, essai d'export web | **Jouable**, test humain en attente ; export web et appli Mac vérifiés (manettes web non testées) |
| 1b | Barils, courant, bittes d'amarrage, grappin, événements avec auteur | À faire |
| 1c | Chaloupe, abordage (bac à sable sans score) | À faire |
| 1d | Rounds, Dernière chance, sabotage, tempête, partie au meilleur de cinq | À faire |
| 1e | Écran de rejoindre, bots, résultats, Rejouer, application autonome, export web complet | À faire |

## Architecture (prête pour le réseau, sans code réseau)
- `scripts/sim/` : simulation pure à pas fixe (60 ticks/s), sans nœud ni affichage. Elle reçoit un `PlayerCommand` par joueur et par tick, publie des événements avec auteur, cible, tick et position. Hasard à graine.
- `scripts/input/` : manettes et clavier → `PlayerCommand`. Les futurs bots et le futur réseau produiront le même paquet.
- `scripts/view/` et `scripts/ui/` : lisent l'état et les événements, ne décident de rien.
- `scripts/core/game_config.gd` + `resources/game_config.tres` : tous les réglages.
- `tests/run_tests.gd` : tests de la simulation sans affichage.
