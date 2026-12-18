# Maelstrom : rapports de parties (bots), 18 décembre 2026 — version 2

Ce sont **40 parties jouées par 4 bots**, sans joueur humain : les 4 cartes × les 5 modes × 2 tirages. Elles mesurent le rythme, l'usage des armes et des éléments de décor, et vérifient que les règles se terminent. Elles **ne disent rien du plaisir de jeu** : les bots ne jouent pas comme des humains. Le premier test humain n'a pas encore eu lieu.

**Version 2** : comme demandé dans ton troisième audit, les causes sont séparées. On distingue la bordée de base et l'arme « bordées », les simples chocs et les charges au bélier. Les parties sont les mêmes (mêmes tirages, simulation déterministe).

## 1. Vue d'ensemble

- Parties terminées par les règles : **40 sur 40**.
- Durée : de 76 à 243 s (moyenne 154 s).
- Naufrages : 435 au total, soit 10.9 par partie.
- Premier naufrage : après 30 s en moyenne (de 9 à 97 s).

## 2. Ce qui coule les navires (cause du dernier dégât)

| Cause | Naufrages | Part | Dégâts infligés (points de coque) |
|---|---|---|---|
| bordée de base (toujours disponible) | 125 | 29 % | 17305 |
| simples chocs entre coques | 87 | 20 % | 12108 |
| feu grégeois | 58 | 13 % | 4463 |
| lance-flammes | 44 | 10 % | 3910 |
| charges au bélier | 36 | 8 % | 3784 |
| arme « bordées » | 34 | 8 % | 4869 |
| mines | 23 | 5 % | 1929 |
| javelots | 21 | 5 % | 2701 |
| mortier | 4 | 1 % | 866 |
| kraken | 2 | 0 % | 298 |
| barils de poudre | 1 | 0 % | 164 |

La cause retenue est celle du dernier dégât. Une explosion qui pousse un navire contre un autre compte donc comme un choc : les contributions indirectes du décor ne sont pas mesurées ici.

## 3. Armes ramassées

| Arme | Caisse | Fois | Part |
|---|---|---|---|
| bordées | ivoire (principale) | 105 | 16 % |
| mortier | ivoire (principale) | 104 | 15 % |
| lance-flammes | ivoire (principale) | 96 | 14 % |
| javelots | ivoire (principale) | 83 | 12 % |
| feu grégeois | violette (secondaire) | 81 | 12 % |
| grappin | violette (secondaire) | 76 | 11 % |
| bélier | violette (secondaire) | 66 | 10 % |
| mines | violette (secondaire) | 65 | 10 % |

## 4. Par mode

| Mode | Condition de fin | Parties | Durée moyenne | Naufrages par minute |
|---|---|---|---|---|
| Chacun pour soi | premier à 7 naufrages, 3 min (+ 30 s de prolongation au plus en cas d'égalité) | 8 | 179 s | 5.5 |
| Équipes | premier camp à 8 naufrages, 3 min | 8 | 161 s | 5.2 |
| L'Œil du kraken | premier à 60 s de contrôle de l'Œil, 3 min | 8 | 180 s | 5.9 |
| Course | 5 tours, 4 min | 8 | 137 s | 1.2 |
| Coffres volés | 3 coffres rapportés, 5 min | 8 | 113 s | 1.9 |

## 5. Éléments de décor, par carte

| Carte | Barils sautés | Frappes du kraken | Points sensibles touchés | Amarrages | Entrées au port | Ponts-levis baissés | Siphons empruntés | Changements de marée |
|---|---|---|---|---|---|---|---|---|
| Baie du Kraken | 23 | 135 | 38 | 48 | 12 | 0 | 0 | 0 |
| Port de contrebande | 14 | 0 | 0 | 96 | 55 | 28 | 0 | 0 |
| Lagon des Marées | 6 | 0 | 0 | 31 | 10 | 0 | 16 | 169 |
| Bassin d'essai | 34 | 0 | 0 | 117 | 16 | 0 | 0 | 0 |

(10 parties par carte.)

## 6. Partie par partie

| Carte | Mode | Durée | Fin | Naufrages | Scores (rouge, bleu, jaune, vert) | Équipes | Principales causes |
|---|---|---|---|---|---|---|---|
| Baie du Kraken | Chacun pour soi | 198 s | règles (prolongation) | 22 | 4, 7, 5, 6 | 9–13 | bordée de base 6, feu grégeois 6, charges au bélier 4 |
| Baie du Kraken | Chacun pour soi | 180 s | règles | 15 | 6, 4, 2, 3 | 8–7 | bordée de base 6, feu grégeois 3, lance-flammes 2 |
| Baie du Kraken | Équipes | 152 s | règles | 15 | 5, 6, 2, 2 | 7–8 | charges au bélier 5, bordée de base 3, simples chocs entre coques 3 |
| Baie du Kraken | Équipes | 166 s | règles | 15 | 5, 4, 3, 3 | 8–7 | bordée de base 7, charges au bélier 3, feu grégeois 3 |
| Baie du Kraken | L'Œil du kraken | 180 s | règles | 17 | 23, 1, 17, 6 | 0–0 | bordée de base 7, simples chocs entre coques 4, lance-flammes 2 |
| Baie du Kraken | L'Œil du kraken | 180 s | règles | 17 | 12, 8, 13, 34 | 0–0 | bordée de base 8, simples chocs entre coques 7, arme « bordées » 1 |
| Baie du Kraken | Course | 120 s | règles | 2 | 5, 3, 4, 4 | 0–0 | arme « bordées » 1, lance-flammes 1 |
| Baie du Kraken | Course | 127 s | règles | 3 | 4, 3, 4, 5 | 0–0 | simples chocs entre coques 2, arme « bordées » 1 |
| Baie du Kraken | Coffres volés | 76 s | règles | 1 | 2, 1, 1, 1 | 3–2 | lance-flammes 1 |
| Baie du Kraken | Coffres volés | 86 s | règles | 3 | 3, 1, 0, 1 | 3–2 | lance-flammes 1, javelots 1, simples chocs entre coques 1 |
| Port de contrebande | Chacun pour soi | 157 s | règles | 10 | 0, 7, 2, 1 | 2–8 | feu grégeois 4, arme « bordées » 2, bordée de base 2 |
| Port de contrebande | Chacun pour soi | 180 s | règles | 15 | 6, 4, 5, 0 | 11–4 | lance-flammes 4, arme « bordées » 2, bordée de base 2 |
| Port de contrebande | Équipes | 180 s | règles | 9 | 2, 0, 1, 6 | 3–6 | javelots 3, charges au bélier 2, simples chocs entre coques 2 |
| Port de contrebande | Équipes | 132 s | règles | 14 | 2, 2, 6, 4 | 8–6 | simples chocs entre coques 5, charges au bélier 3, bordée de base 2 |
| Port de contrebande | L'Œil du kraken | 180 s | règles | 14 | 11, 3, 4, 35 | 0–0 | bordée de base 8, simples chocs entre coques 3, lance-flammes 2 |
| Port de contrebande | L'Œil du kraken | 180 s | règles | 13 | 14, 7, 8, 30 | 0–0 | bordée de base 6, simples chocs entre coques 4, charges au bélier 1 |
| Port de contrebande | Course | 129 s | règles | 1 | 5, 4, 4, 4 | 0–0 | lance-flammes 1 |
| Port de contrebande | Course | 130 s | règles | 1 | 5, 4, 4, 4 | 0–0 | arme « bordées » 1 |
| Port de contrebande | Coffres volés | 130 s | règles | 2 | 3, 1, 0, 0 | 3–1 | bordée de base 1, simples chocs entre coques 1 |
| Port de contrebande | Coffres volés | 139 s | règles | 5 | 2, 3, 0, 0 | 2–3 | bordée de base 3, arme « bordées » 1, simples chocs entre coques 1 |
| Lagon des Marées | Chacun pour soi | 180 s | règles | 18 | 5, 5, 2, 6 | 7–11 | bordée de base 6, arme « bordées » 4, lance-flammes 4 |
| Lagon des Marées | Chacun pour soi | 180 s | règles | 16 | 6, 2, 5, 2 | 11–4 | mines 4, simples chocs entre coques 4, charges au bélier 3 |
| Lagon des Marées | Équipes | 165 s | règles | 13 | 5, 3, 3, 2 | 8–5 | bordée de base 4, arme « bordées » 3, feu grégeois 3 |
| Lagon des Marées | Équipes | 171 s | règles | 14 | 2, 2, 6, 4 | 8–6 | javelots 4, bordée de base 3, lance-flammes 2 |
| Lagon des Marées | L'Œil du kraken | 180 s | règles | 20 | 12, 2, 7, 13 | 0–0 | simples chocs entre coques 6, bordée de base 5, feu grégeois 3 |
| Lagon des Marées | L'Œil du kraken | 180 s | règles | 23 | 25, 5, 19, 4 | 0–0 | simples chocs entre coques 9, bordée de base 5, feu grégeois 4 |
| Lagon des Marées | Course | 150 s | règles | 7 | 2, 2, 5, 2 | 0–0 | lance-flammes 5, bordée de base 2 |
| Lagon des Marées | Course | 243 s | règles | 4 | 3, 3, 4, 3 | 0–0 | bordée de base 2, javelots 1, simples chocs entre coques 1 |
| Lagon des Marées | Coffres volés | 165 s | règles | 7 | 2, 3, 0, 0 | 2–3 | feu grégeois 2, mines 2, charges au bélier 1 |
| Lagon des Marées | Coffres volés | 115 s | règles | 3 | 3, 2, 0, 0 | 3–2 | charges au bélier 1, bordée de base 1, feu grégeois 1 |
| Bassin d'essai | Chacun pour soi | 180 s | règles | 19 | 2, 5, 6, 5 | 8–10 | bordée de base 5, feu grégeois 5, arme « bordées » 2 |
| Bassin d'essai | Chacun pour soi | 180 s | règles | 16 | 6, 1, 5, 4 | 11–5 | bordée de base 5, mines 4, charges au bélier 3 |
| Bassin d'essai | Équipes | 166 s | règles | 16 | 3, 3, 5, 4 | 8–7 | bordée de base 4, simples chocs entre coques 4, feu grégeois 3 |
| Bassin d'essai | Équipes | 153 s | règles | 16 | 3, 4, 5, 3 | 8–7 | mines 4, feu grégeois 3, charges au bélier 2 |
| Bassin d'essai | L'Œil du kraken | 180 s | règles | 20 | 17, 8, 5, 30 | 0–0 | bordée de base 8, arme « bordées » 3, feu grégeois 3 |
| Bassin d'essai | L'Œil du kraken | 180 s | règles | 18 | 14, 10, 5, 17 | 0–0 | bordée de base 8, feu grégeois 4, simples chocs entre coques 4 |
| Bassin d'essai | Course | 98 s | règles | 3 | 4, 3, 4, 5 | 0–0 | feu grégeois 2, bordée de base 1 |
| Bassin d'essai | Course | 94 s | règles | 1 | 5, 4, 4, 4 | 0–0 | simples chocs entre coques 1 |
| Bassin d'essai | Coffres volés | 102 s | règles | 3 | 3, 2, 0, 0 | 3–2 | simples chocs entre coques 2, feu grégeois 1 |
| Bassin d'essai | Coffres volés | 94 s | règles | 4 | 3, 1, 0, 0 | 3–1 | simples chocs entre coques 2, charges au bélier 1, arme « bordées » 1 |

Les scores comptent selon le mode : des naufrages, des secondes de contrôle (Œil), des tours (Course) ou des coffres.

