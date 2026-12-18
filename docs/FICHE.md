# Maelstrom — fiche du jeu (état au 18 décembre 2026, après l'audit de GPT)

Commanditaire : Opening Worlds. « Maelstrom » est un nom de travail.
Cette fiche décrit **le jeu tel qu'il existe aujourd'hui**, pas le jeu rêvé. La bible de conception (docs/BIBLE.md, V3 adoptée le 18 décembre) décrit l'intention. Quand les deux divergent, la fiche le signale.

---

## 1. Le jeu en une phrase

Jusqu'à quatre joueurs, une manette chacun, sur un même écran : de petits navires-jouets se canonnent par le flanc dans une arène en diorama, ramassent des caisses d'armes et se disputent la victoire dans cinq modes. L'ordinateur prend les places libres.

- **Genre** : party game de combat naval arcade, en vue de dessus inclinée, en local.
- **Joueurs** : de 1 à 4 humains. Les bots complètent toujours jusqu'à quatre navires.
- **Manche** : 3 minutes (4 en course, 5 en capture du drapeau).
- **Plateformes** : Mac, Windows et navigateur (version web plus simple). Le jeu tourne sous Godot 4.
- **Public visé** : des amis réunis pour une soirée, joueurs occasionnels comme expérimentés.
- **Référence de genre** : le combat naval arcade des années 1990. Elle sert seulement pour la sensation : rien n'est repris d'un jeu existant (nom, personnages, niveaux, images, sons).

## 2. Ce que fait un joueur, seconde par seconde

1. Il pousse le stick : le navire accélère et tourne avec de l'inertie. Il dérive un peu dans les virages et tourne mal à l'arrêt.
2. Il se place de côté par rapport à un adversaire, puis appuie sur la gâchette gauche ou droite pour tirer de ce flanc.
3. Il fonce sur une caisse pour prendre une arme spéciale, puis l'utilise avec A (arme d'avant) ou B (arme d'arrière), ou avec les gâchettes si c'est une arme de flanc.
4. Pris au grappin ou dans le soufre, il ne peut plus l'être pendant 3 secondes : on ne peut pas l'immobiliser en boucle. Les tirs, eux, le touchent toujours (il n'y a pas de protection après un tir).
5. Quand sa coque cède, son navire coule. Il revient 3 secondes plus tard, à son point de départ, avec 2 secondes de protection.

## 3. Commandes

| Action | Manette | Clavier (un joueur) |
|---|---|---|
| Naviguer | stick gauche (ou croix) | Z Q S D ou flèches |
| Tirer du flanc gauche / droit | gâchettes (ou boutons de tranche) | J / L |
| Arme secondaire (d'avant ou d'arrière, même bouton) ; sans arme secondaire, amarre sur la bitte la plus proche | A (B fait la même chose) | K (ou I) |
| Pause | Start | Échap |
| Plein écran | — | Cmd + F (Mac), F11 |

## 4. Le navire

- **Vitesse maximale** : 10 m/s. Accélération : 16 m/s². Freinage : 10 m/s².
- **Virage** : 180° par seconde à pleine vitesse, 55 % de ce virage à l'arrêt.
- **Dérive** : la glissade latérale est amortie, sans l'être complètement.
- **Coque** : 100 points. Elle s'affiche en cinq planches sur le cartouche. Le navire montre ses dégâts : voile déchirée, suie, flammes sur le pont sous 30 %.
- **Éperonnage** : un choc rapide abîme les deux navires, jusqu'à 10 points chacun.
- **Bordée de base** (sans arme de flanc) : un boulet de chaque côté, 9 points, rechargé en 2 s.
- **Lisibilité** :
  - chaque navire a un anneau de sa couleur et un symbole pour les daltoniens ;
  - quand un navire passe derrière une maison ou sous un pont, sa silhouette colorée reste visible ;
  - son nom flotte 3 s au-dessus du mât à chaque départ.

## 5. Les armes : 2 places, 9 armes

Chaque navire porte **une arme principale** (aux flancs) et **une seule arme secondaire** (d'avant ou d'arrière). Il n'y a que deux sortes de caisses, posées sur un losange. Une caisse donne une arme **tirée au hasard dans sa catégorie**, qui remplace la précédente. Cette arme dure environ 10 coups ou 10 secondes, puis la place redevient vide. Il n'y a plus de caisse de réparation : on se répare dans les ports.

Il y a 9 armes, chacune avec une action franche (Tanguy, 18 déc. : « un peu trop chaotique »). Après l'audit de Mistral, le mortier a laissé sa place à la couleuvrine et aux boulets ramés.

- **Caisse ivoire : arme principale** (flancs, gâchettes) :
  - **javelots** : un trait rapide et précis, pour viser loin ;
  - **lance-flammes** : un jet continu à très courte portée ;
  - **bordées** : trois boulets en éventail, faibles, à longue portée ;
  - **boulets ramés** : deux boulets reliés par une chaîne de laiton, qui tournoient. Ils font peu de dégâts, mais la chaîne s'enroule autour du navire touché, lestée de deux boulets : il avance à 40 % de sa vitesse pendant 4 s. Pour couper une fuite ;
  - **couleuvrine** : un seul gros boulet, deux fois plus gros que les autres, rechargé en 2,6 s. Il fait de gros dégâts (24 points sur 100) et repousse violemment la cible ; le tireur recule aussi. 6 coups par caisse.
- **Caisse violette : arme secondaire**, déclenchée par un seul bouton (A, ou B) :
  - **bélier** (avant) : une charge à gros dégâts de proue, qui abîme aussi l'attaquant ;
  - **grappin** (avant) : le câble accroche un navire ou un baril et le tire vers soi pendant 3 s. La cible garde la barre : c'est un bras de fer. Un baril remorqué garde son élan quand on lâche le câble : on peut le lancer contre un navire. Accroché à un petit rocher, il sert de pivot pour virer serré ;
  - **mines** (arrière) : posées derrière soi, elles font de gros dégâts ;
  - **feu grégeois** (arrière) : une traînée de flaques de feu, et on continue de brûler après les avoir traversées.

Retirées des caisses (le code reste, pour plus tard) : mortier, canon de proue, soufre, appât à kraken, mur, huile, fumée. L'huile ne reviendra pas : elle ferait double emploi avec le feu grégeois (Tanguy).

**Règle** : après un grappin, la cible ne peut plus en subir pendant un moment.

**Objectif d'équilibrage** (pas encore vérifié avec des joueurs) : qu'aucune arme ne soit plus forte que les autres. Chacune a un point fort et un point faible. Les caisses réapparaissent au bout de 8 s. Il y en a 12 par carte (6 ivoire, 6 violettes), 7 dans le Bassin.

## 6. Les cinq modes

| Mode | Règle | Victoire |
|---|---|---|
| Chacun pour soi | tous contre tous | premier à 7 naufrages, sinon le meilleur au bout de 3 min ; en cas d'égalité, prolongation jusqu'au prochain naufrage, 30 s au plus, sinon « Égalité ! » |
| Équipes 2 contre 2 | le nord (rouge, orange) contre le sud (bleu, turquoise) ; les tirs sur un équipier font la moitié des dégâts | premier camp à 8 naufrages, sinon le meilleur camp au bout de 3 min |
| L'Œil du kraken (roi de la colline) | rester **seul** dans un cercle doré ; à plusieurs, il est disputé et personne ne marque ; il change de place toutes les 30 s, et sa prochaine place clignote avant | premier à 30 s de présence (60 s jusqu'au 18 déc. : jamais atteint), sinon le meilleur au bout de 3 min |
| Le tour du kraken (course) | 5 tours en passant des portes de bouées dans l'ordre, départ sur grille après « 3, 2, 1, Partez ! » ; une flèche montre la prochaine porte ; les armes restent ; un navire coulé repart de sa dernière porte | premier arrivé, 4 min au plus |
| Coffres volés (capture du drapeau) | rouges contre bleus ; on vole le coffre adverse au fond de son repaire et on le rapporte dans son propre cercle ; le porteur est plus lent et ne peut pas utiliser ses objets ; s'il coule, le coffre tombe à l'eau, un équipier qui le touche le renvoie chez lui, sinon il revient seul au bout de 20 s | premiers à 3 coffres, 5 min au plus |

## 6 bis. Les barils de poudre (sur toutes les cartes)

- Des barils de poudre flottent sur chaque carte (4 à 8). On les pousse avec la coque.
- **Un tir ou le feu allume leur mèche : 2 s** (boulet, javelot, flammes, mine, mortier, tentacule). L'étincelle clignote, le baril tremble et un cercle rouge montre jusqu'où l'explosion portera. On a le temps de fuir, ou de pousser le baril vers un autre. Une mèche allumée garde son auteur, même si quelqu'un d'autre déplace le baril.
- **L'explosion** fait 30 points de dégâts au centre (moins au bord), repousse les navires et **fait sauter les barils voisins 0,35 s plus tard** : les réactions en chaîne se voient, un baril après l'autre.
- **Un baril lancé** (au grappin, ou projeté par une explosion) saute s'il heurte une coque à pleine vitesse.
- Le naufrage est compté à celui qui a touché le premier baril de la chaîne. Titre de fin : « Artificier ».
- Un baril neuf revient à sa place 9 s plus tard.
- Les bots tirent sur un baril quand un ennemi est à côté.

## 6 ter. Courant, bittes d'amarrage, ports de réparation (18 décembre)

- **Courant marin** : des veines d'eau qui emportent tout ce qui flotte (navires, barils, mines), à 1,8 à 2,6 unités par seconde. On les voit à leurs traînées d'écume qui filent dans le sens du courant. On garde la barre : on peut lutter contre le courant ou s'en servir pour aller plus vite.
  - Baie : **le maelström**, un grand tourbillon autour du kraken, dans le sens des aiguilles d'une montre.
  - Port : le courant fait le tour des canaux, comme la course.
  - Bassin : une boucle en diagonale au milieu.
- **Bittes d'amarrage** (6 par carte) : un poteau de fonte avec un tour d'amarre. Sans arme à la proue, A lance une amarre sur la bitte la plus proche (7,5 unités au plus) et le navire pivote autour pendant 2,5 s. Ça sert à faire un virage en épingle, à semer un poursuivant ou à placer une bordée surprise. Le grappin s'y accroche aussi. Les bots s'en servent pour présenter le flanc.
- **Ports de réparation** (2 par carte, face à face) : un anneau sur l'eau, des pieux, une passerelle et un fanion vert à croix blanche. Presque immobile dedans (moins de 3 unités par seconde), on reprend 2,5 points de coque par seconde, soit 40 s pour une coque vide. On n'y est pas protégé. Les bots abîmés y vont quand le port est plus proche qu'une caisse de soin et que personne n'est tout près.
- **Pastille d'amarrage** : quand un joueur sans arme d'avant a une bitte à portée, un « A » à sa couleur flotte au-dessus, avec un anneau sur l'eau.

## 6 quater. Qui marque, et réglages d'essai (18 décembre, après le deuxième audit de GPT)

- **Coulé par le décor** (frappe automatique du kraken, son propre baril, son propre feu) : le point va au dernier adversaire qui t'a touché dans les 5 s. Sinon, personne ne marque.
- **Deux grappins sur un même navire** se partagent la traction : il n'est jamais tiré plus fort qu'avec un seul.
- **Réglages d'essai au clavier**, en pleine partie, avec une annonce à l'écran : **F1** fait passer le retour après naufrage de 3 s à 1 s, et inversement ; **F2** coupe ou remet les frappes automatiques du kraken (les points sensibles restent).

## 7. Les cartes

Toutes les cartes sont agrandies de 35 % depuis le 18 décembre (les navires gardent leur taille). Dimensions réelles : Baie 149 × 84, Port 135 × 78, Lagon 130 × 76, Bassin 86 × 49.

- **Baie du Kraken** : la grande carte de référence, environ trois fois plus grande que l'arène d'essai.
  - Au centre dort un kraken géant. Sa tête est une île, et ses six bras sortent de l'eau en arches sous lesquelles on passe.
  - Il y a des chenaux de récifs, quatre criques de contrebandiers et des îles à palmiers.
  - **Le kraken se réveille** : à partir de 12 s, puis toutes les 14 s, il frappe là où les navires se pressent. Des bulles et un cercle l'annoncent 2 s avant ; on a le temps de s'écarter. Le fil de la partie l'affiche : « Le kraken » a coulé quelqu'un.
  - **Ses points sensibles** : au bout des six bras brille un bulbe doré, entouré d'un anneau. Un tir dessus fait frapper le kraken (alerte de 1,5 s) sur l'ennemi le plus proche de ce bras, et le naufrage compte pour le tireur. Le bras se rendort ensuite 20 s. Les bots s'en servent.
- **Port de contrebande** : une ville de quais de pierre, sous une lumière de fin d'après-midi.
  - Ses canaux sont étroits, avec des culs-de-sac et des ponts en dos d'âne.
  - Au milieu s'ouvre le Grand Bassin, avec la Douane et son phare.
  - **Ponts-levis** : toutes les 24 s, la cloche sonne et des lanternes rouges clignotent. Les ponts des canaux de l'ouest et de l'est se baissent alors et ferment le passage pendant 16 s. En course, ils restent levés.
- **Lagon des Marées** : un lagon tropical qui change avec la marée.
  - La mer reste haute 26 s ; pendant les 4 dernières, les hauts-fonds (sable et turquoise) clignotent et une note prévient.
  - Elle descend en 3 s, reste basse 16 s, puis remonte en 3 s. À marée basse, de grandes étendues de sable sortent et coupent le lagon en quatre bassins reliés par six chenaux. Ce qui flotte au-dessus glisse vers l'eau profonde pendant la descente.
  - À marée basse, deux paires de siphons s'ouvrent (rose à carrés, menthe à ronds). On plonge dans l'un, on ressort par son jumeau, de l'autre côté, avec son cap et sa vitesse ; un baril allumé aussi. Il faut 3 s avant d'en reprendre un.
- **Bassin d'essai** : la petite arène (86 × 49, trois fois moins que la Baie). On la choisit de nouveau dans le menu : on s'y croise sans cesse, et elle permettra de comparer petite et grande carte au test.

## 8. Parcours d'une soirée (interface)

1. **Monter à bord** : chacun appuie sur A (ou Entrée au clavier), et son capitaine apparaît avec « Prêt ! ». B fait redescendre. Start (ou A une deuxième fois) passe à la suite. Les places libres seront prises par l'ordinateur.
2. **Où se bat-on ?** : on choisit l'une des quatre cartes, présentées en grandes images, puis l'un des cinq modes, présentés en tuiles avec une icône. La règle du mode sélectionné s'affiche sur un parchemin. B ramène à l'écran précédent.
3. **En partie** :
   - le chrono est dans un médaillon en haut (avec les scores des camps en équipes) ;
   - les annonces (ponts-levis, coffres) s'affichent sur un parchemin ;
   - un fil en haut à droite dit qui a coulé qui, et avec quelle arme ;
   - au-dessus des navires apparaissent le nom de l'arme ramassée, « Coque réparée » et « +1 » doré à chaque naufrage ;
   - en bas, un cartouche par joueur : portrait du capitaine, score sur une pièce, coque, recharge des deux flancs, trois tuiles d'armes avec leurs munitions ;
   - les commandes s'affichent seulement pendant les 8 premières secondes.
4. **Fin de manche** : un podium des capitaines, puis trois titres tirés de la manche (« Roi du lance-flammes », « Pilleur d'épaves », « Toujours à l'eau »…). Trois boutons : Rejouer (déjà sélectionné), Changer de carte, Menu.
5. **Pause** : Reprendre, Recommencer, Changer de carte ou de mode, Quitter, avec le rappel des commandes.
6. **Manette débranchée** : le jeu se met en pause et demande de la rebrancher.

## 9. Direction artistique

- **Un « diorama arcade »** :
  - un port-jouet en bois peint, aux formes simples et facettées ;
  - des navires-jouets avec voile, foc et fanion ;
  - des capitaines-figurines au chapeau propre à chacun.
- **Lumière** : chaude, avec un vrai soleil, des ombres et un léger halo. L'eau est stylisée, avec de l'écume.
- **Couleurs des joueurs** : rouge, bleu, jaune et vert (en équipes : rouge et orange contre bleu et turquoise).
- **Effets** : flammes en particules facettées qui éclairent l'eau, gerbes d'eau, éclats de bois, fumée, tremblement de caméra sur les gros chocs.
- **Interface** : bois verni, ferrures de laiton et plaques de parchemin. Les titres sont en Pirata One et le reste en Alegreya Sans (deux polices libres).
- **Sons** : synthétisés pour l'instant (canons, impacts, cloche, grincements). Il n'y a pas de musique.
- **Modèles** : faits maison, en code ou avec un modeleur par script (Sculta) pour les caisses et les navires. Aucun contenu payant ni généré par IA dans le jeu.

## 10. Bots

Les bots jouent avec exactement les mêmes commandes qu'un joueur. Ils savent :
- naviguer en contournant les îles, et en tenant compte des ponts-levis baissés ;
- se placer de flanc pour tirer ;
- ramasser les caisses et utiliser toutes les armes ;
- jouer les cinq modes : tenir l'Œil, suivre les portes, voler et rapporter les coffres.

Lors des essais automatiques, toutes les manches se terminent normalement. Les bots restent bloqués 1 à 5 % du temps selon la carte.

Il n'y a pas de niveaux de difficulté.

## 11. Ce qui n'est pas fait, ou pas encore vérifié

- **La chaloupe est abandonnée (décision de Tanguy, 18 décembre 2026).** La bible en faisait la signature : le joueur coulé continuait en chaloupe, poussait des barils et pouvait voler un navire à l'abordage. On garde le retour rapide en navire (3 s, peut-être 1 s après le test). Les barils explosifs, le courant et les points d'amarrage sont faits depuis le 18 décembre (sections 6 bis et 6 ter).
- **Format de partie** : le jeu fait une seule manche de 3 minutes, sans enchaînement ni score cumulé. La bible V3 a abandonné le « meilleur de cinq » comme format unique : les formats se compareront mode par mode, après le premier test.
- **Aucun test avec de vrais joueurs** : tout a été vérifié avec des bots, des tests automatiques (116) et des captures d'écran. Il n'y a jamais eu de soirée de test à quatre manettes.
- **Windows** : la version n'a jamais été lancée sur un vrai PC.
- **Mac** : la version n'est pas signée par Apple. Il faut passer par « Ouvrir quand même » au premier lancement.
- **Réglages jamais mesurés avec des humains** : nombre de tours de la course, durées des armes, puissance des barils, fréquence du kraken. Entre bots, sur 18 parties de 3 minutes (le 18 décembre), il y a 8 à 16 naufrages par partie ; le meilleur joueur en fait 2 à 7, un camp 2 à 8. D'où les objectifs ramenés à 7 (chacun pour soi) et 8 (équipes).
- **Pas de choix d'équipe** (les équipes sont fixes selon la place), pas de réglages (volume, durée), pas de musique, pas de jeu en ligne.
- **Version web** : rendu simplifié. Les silhouettes se réduisent à l'anneau coloré.

## 12. Questions ouvertes pour l'équipe

1. ~~Faut-il revenir à la chaloupe ?~~ Tranché le 18 décembre 2026 : non, on garde la réapparition rapide.
2. Une manche de 3 minutes, ou des rounds courts enchaînés au meilleur de cinq ?
3. Avec quinze armes, la promesse « on comprend en une minute » tient-elle ?
4. Comment se distinguer des autres party games de bateaux en local ?
