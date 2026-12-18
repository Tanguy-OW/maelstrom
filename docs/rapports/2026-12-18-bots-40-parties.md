# Maelstrom : rapports de parties (bots), 18 décembre 2026 — version 2

Ce sont **40 parties jouées par 4 bots**, sans joueur humain : les 4 cartes × les 5 modes × 2 tirages. Elles mesurent le rythme, l'usage des armes et des éléments de décor, et vérifient que les règles se terminent. Elles **ne disent rien du plaisir de jeu** : les bots ne jouent pas comme des humains. Le premier test humain n'a pas encore eu lieu.

**Version 2** : comme demandé dans ton troisième audit, les causes sont séparées. On distingue la bordée de base et l'arme « bordées », les simples chocs et les charges au bélier. Les parties sont les mêmes (mêmes tirages, simulation déterministe).

## 1. Vue d'ensemble

- Parties terminées par les règles : **40 sur 40**.
- Durée : de 65 à 206 s (moyenne 145 s).
- Naufrages : 445 au total, soit 11.1 par partie.
- Premier naufrage : après 32 s en moyenne (de 10 à 87 s).

## 2. Ce qui coule les navires (cause du dernier dégât)

| Cause | Naufrages | Part | Dégâts infligés (points de coque) |
|---|---|---|---|
| simples chocs entre coques | 81 | 18 % | 10720 |
| bordée de base (toujours disponible) | 80 | 18 % | 12623 |
| feu grégeois | 55 | 12 % | 4873 |
| arme « bordées » | 49 | 11 % | 5058 |
| lance-flammes | 40 | 9 % | 2879 |
| couleuvrine | 39 | 9 % | 4620 |
| charges au bélier | 31 | 7 % | 3938 |
| mines | 28 | 6 % | 3084 |
| javelots | 28 | 6 % | 3994 |
| rame | 13 | 3 % | 1498 |
| kraken | 1 | 0 % | 266 |
| barils de poudre | 0 | 0 % | 119 |

La cause retenue est celle du dernier dégât. Une explosion qui pousse un navire contre un autre compte donc comme un choc : les contributions indirectes du décor ne sont pas mesurées ici.

## 3. Armes ramassées

| Arme | Caisse | Fois | Part |
|---|---|---|---|
| grappin | violette (secondaire) | 134 | 13 % |
| bordées | ivoire (principale) | 124 | 12 % |
| feu grégeois | violette (secondaire) | 118 | 12 % |
| javelots | ivoire (principale) | 113 | 11 % |
| rames | violette (secondaire) | 109 | 11 % |
| bélier | violette (secondaire) | 107 | 11 % |
| mines | violette (secondaire) | 106 | 11 % |
| couleuvrine | violette (secondaire) | 97 | 10 % |
| lance-flammes | ivoire (principale) | 92 | 9 % |

## 4. Par mode

| Mode | Condition de fin | Parties | Durée moyenne | Naufrages par minute |
|---|---|---|---|---|
| Chacun pour soi | premier à 7 naufrages, 3 min (+ 30 s de prolongation au plus en cas d'égalité) | 8 | 164 s | 6.2 |
| Équipes | premier camp à 8 naufrages, 3 min | 8 | 149 s | 5.9 |
| L'Œil du kraken | premier à 60 s de contrôle de l'Œil, 3 min | 8 | 168 s | 5.5 |
| Course | 5 tours, 4 min | 8 | 130 s | 2.3 |
| Coffres volés | 3 coffres rapportés, 5 min | 8 | 113 s | 1.9 |

## 5. Éléments de décor, par carte

| Carte | Barils sautés | Frappes du kraken | Points sensibles touchés | Amarrages | Entrées au port | Ponts-levis baissés | Siphons empruntés | Changements de marée |
|---|---|---|---|---|---|---|---|---|
| Baie du Kraken | 17 | 134 | 37 | 36 | 13 | 0 | 0 | 0 |
| Port de contrebande | 20 | 0 | 0 | 138 | 63 | 28 | 0 | 0 |
| Lagon des Marées | 6 | 0 | 0 | 31 | 8 | 0 | 22 | 146 |
| Bassin d'essai | 28 | 0 | 0 | 34 | 26 | 0 | 0 | 0 |

(10 parties par carte.)

## 6. Partie par partie

| Carte | Mode | Durée | Fin | Naufrages | Scores (rouge, bleu, jaune, vert) | Équipes | Principales causes |
|---|---|---|---|---|---|---|---|
| Baie du Kraken | Chacun pour soi | 180 s | règles | 14 | 3, 5, 4, 2 | 7–7 | bordée de base 4, feu grégeois 3, lance-flammes 2 |
| Baie du Kraken | Chacun pour soi | 206 s | règles (prolongation) | 19 | 5, 4, 6, 3 | 11–7 | bordée de base 6, feu grégeois 4, mines 3 |
| Baie du Kraken | Équipes | 173 s | règles | 15 | 4, 7, 3, 1 | 7–8 | bordée de base 4, feu grégeois 4, arme « bordées » 3 |
| Baie du Kraken | Équipes | 154 s | règles | 15 | 4, 3, 4, 3 | 8–6 | bordée de base 5, lance-flammes 3, charges au bélier 2 |
| Baie du Kraken | L'Œil du kraken | 180 s | règles | 11 | 25, 13, 16, 5 | 0–0 | simples chocs entre coques 4, bordée de base 3, charges au bélier 1 |
| Baie du Kraken | L'Œil du kraken | 111 s | règles | 4 | 30, 3, 20, 1 | 0–0 | bordée de base 2, couleuvrine 1, lance-flammes 1 |
| Baie du Kraken | Course | 123 s | règles | 2 | 5, 4, 4, 3 | 0–0 | arme « bordées » 1, simples chocs entre coques 1 |
| Baie du Kraken | Course | 137 s | règles | 6 | 3, 4, 5, 4 | 0–0 | simples chocs entre coques 3, arme « bordées » 1, couleuvrine 1 |
| Baie du Kraken | Coffres volés | 116 s | règles | 6 | 1, 3, 0, 0 | 1–3 | couleuvrine 2, simples chocs entre coques 2, charges au bélier 1 |
| Baie du Kraken | Coffres volés | 95 s | règles | 3 | 1, 2, 0, 1 | 1–3 | feu grégeois 2, simples chocs entre coques 1 |
| Port de contrebande | Chacun pour soi | 171 s | règles | 15 | 0, 7, 4, 4 | 4–11 | lance-flammes 5, simples chocs entre coques 5, arme « bordées » 2 |
| Port de contrebande | Chacun pour soi | 170 s | règles | 17 | 4, 2, 4, 7 | 8–9 | bordée de base 4, feu grégeois 3, rame 3 |
| Port de contrebande | Équipes | 174 s | règles | 15 | 2, 4, 5, 4 | 7–8 | arme « bordées » 5, bordée de base 3, lance-flammes 3 |
| Port de contrebande | Équipes | 141 s | règles | 15 | 3, 4, 4, 4 | 7–8 | bordée de base 4, arme « bordées » 3, couleuvrine 3 |
| Port de contrebande | L'Œil du kraken | 180 s | règles | 15 | 23, 6, 3, 18 | 0–0 | bordée de base 7, simples chocs entre coques 6, arme « bordées » 1 |
| Port de contrebande | L'Œil du kraken | 180 s | règles | 13 | 10, 12, 0, 24 | 0–0 | simples chocs entre coques 5, bordée de base 4, javelots 2 |
| Port de contrebande | Course | 135 s | règles | 2 | 4, 4, 5, 4 | 0–0 | arme « bordées » 1, rame 1 |
| Port de contrebande | Course | 135 s | règles | 2 | 4, 4, 4, 5 | 0–0 | couleuvrine 2 |
| Port de contrebande | Coffres volés | 114 s | règles | 2 | 1, 3, 1, 0 | 2–3 | bordée de base 1, simples chocs entre coques 1 |
| Port de contrebande | Coffres volés | 146 s | règles | 4 | 1, 3, 0, 0 | 1–3 | arme « bordées » 1, couleuvrine 1, javelots 1 |
| Lagon des Marées | Chacun pour soi | 166 s | règles | 18 | 7, 2, 4, 4 | 11–6 | bordée de base 6, feu grégeois 3, arme « bordées » 2 |
| Lagon des Marées | Chacun pour soi | 157 s | règles | 17 | 4, 4, 2, 7 | 6–11 | charges au bélier 5, arme « bordées » 4, feu grégeois 3 |
| Lagon des Marées | Équipes | 153 s | règles | 14 | 2, 3, 6, 3 | 8–6 | arme « bordées » 5, bordée de base 3, charges au bélier 2 |
| Lagon des Marées | Équipes | 152 s | règles | 16 | 6, 3, 2, 4 | 8–7 | charges au bélier 5, bordée de base 3, arme « bordées » 2 |
| Lagon des Marées | L'Œil du kraken | 182 s | règles (prolongation) | 21 | 11, 10, 20, 19 | 0–0 | simples chocs entre coques 10, bordée de base 2, couleuvrine 2 |
| Lagon des Marées | L'Œil du kraken | 148 s | règles | 16 | 5, 30, 5, 17 | 0–0 | simples chocs entre coques 5, couleuvrine 3, bordée de base 2 |
| Lagon des Marées | Course | 164 s | règles | 12 | 2, 5, 3, 4 | 0–0 | charges au bélier 2, arme « bordées » 2, simples chocs entre coques 2 |
| Lagon des Marées | Course | 152 s | règles | 8 | 3, 5, 4, 4 | 0–0 | mines 3, couleuvrine 1, feu grégeois 1 |
| Lagon des Marées | Coffres volés | 108 s | règles | 3 | 2, 2, 1, 0 | 3–2 | charges au bélier 1, bordée de base 1, javelots 1 |
| Lagon des Marées | Coffres volés | 129 s | règles | 5 | 3, 2, 0, 0 | 3–2 | charges au bélier 2, arme « bordées » 1, lance-flammes 1 |
| Bassin d'essai | Chacun pour soi | 127 s | règles | 16 | 4, 1, 4, 7 | 8–8 | couleuvrine 4, feu grégeois 4, lance-flammes 2 |
| Bassin d'essai | Chacun pour soi | 134 s | règles | 19 | 5, 2, 7, 5 | 12–7 | arme « bordées » 3, feu grégeois 3, lance-flammes 3 |
| Bassin d'essai | Équipes | 146 s | règles | 15 | 3, 4, 4, 4 | 7–8 | javelots 4, feu grégeois 3, arme « bordées » 2 |
| Bassin d'essai | Équipes | 101 s | règles | 13 | 2, 3, 3, 5 | 5–8 | feu grégeois 5, arme « bordées » 3, mines 2 |
| Bassin d'essai | L'Œil du kraken | 180 s | règles | 24 | 8, 14, 8, 9 | 0–0 | simples chocs entre coques 5, bordée de base 4, feu grégeois 4 |
| Bassin d'essai | L'Œil du kraken | 180 s | règles | 19 | 10, 22, 4, 16 | 0–0 | bordée de base 4, simples chocs entre coques 4, couleuvrine 3 |
| Bassin d'essai | Course | 102 s | règles | 5 | 5, 4, 4, 4 | 0–0 | feu grégeois 2, arme « bordées » 1, javelots 1 |
| Bassin d'essai | Course | 96 s | règles | 3 | 4, 4, 4, 5 | 0–0 | mines 3 |
| Bassin d'essai | Coffres volés | 65 s | règles | 1 | 3, 1, 0, 0 | 3–1 | simples chocs entre coques 1 |
| Bassin d'essai | Coffres volés | 128 s | règles | 5 | 2, 3, 0, 0 | 2–3 | simples chocs entre coques 3, couleuvrine 1, mines 1 |

Les scores comptent selon le mode : des naufrages, des secondes de contrôle (Œil), des tours (Course) ou des coffres.

