# MAELSTROM — dossier d'audit, en un seul fichier (18 décembre 2026, soir)

Ce fichier rassemble toute la documentation à jour du jeu, pour un audit extérieur.

## Qui demande quoi

- **Le jeu** : Maelstrom (nom de travail), un party game de combat naval en local. De 1 à 4 joueurs ont chacun une manette, sur un même écran. Le jeu est fait avec Godot 4 pour Opening Worlds. Les bots complètent toujours jusqu'à quatre navires.
- **Ce qu'on attend de l'audit** : un regard critique de game designer, avant le premier test avec de vrais joueurs. Merci de :
  1. **Relever les contradictions** entre la bible (partie 2) et la fiche (partie 1), et tout ce qui paraît flou ou incohérent.
  2. **Juger la lisibilité du chaos** : quinze armes, barils à mèche, courant, bittes, ports de réparation, kraken automatique et points sensibles, sur un seul écran à quatre. Est-ce trop ? Que faudrait-il retirer ou simplifier en premier ?
  3. **Repérer les risques d'équilibre** : ce qui pourrait dominer une partie ou être ignoré (ports de réparation transformés en refuge, kraken trop punitif, barils trop forts, etc.).
  4. **Proposer le protocole du premier test à quatre** : quoi mesurer et quoi comparer, en une heure au plus.
  5. **Classer vos recommandations** en trois niveaux : avant le test, après le test, jamais.
- **Ce qu'il faut savoir avant de lire** :
  - **Ordre de priorité** : la fiche (partie 1) décrit le jeu tel qu'il est vraiment. La bible V3 (partie 2) est la référence de conception, adoptée le 18 décembre, avec des étiquettes : [ACQUIS] = dans le jeu, [TEST] = à mesurer en jouant, [V3] = proposé mais pas encore fait, [PLUS TARD] = hors du périmètre. Le journal (partie 3) raconte les décisions dans l'ordre.
  - **Aucun test avec de vrais joueurs n'a eu lieu.** Tout a été vérifié avec des bots, 113 tests automatiques, des captures et des mesures entre bots.
  - **Il n'y a pas de protection après une touche.** Seule une immunité de 3 s contre un nouveau grappin ou un nouveau nuage de soufre existe, plus 2 s de protection au retour après un naufrage.

## Ce qui a changé depuis le dernier audit de GPT (le matin du 18 décembre)

- **Suites de l'audit, faites** : barils de poudre, grappin physique (remorquage, pivot), soufre qui affole la barre au lieu de figer, fumée plus douce, kraken qui frappe de lui-même, Bassin de retour dans le menu, objectifs ramenés à 7 (chacun pour soi) et 8 (équipes).
- **Nouveautés demandées par Tanguy** :
  - le courant marin (maelström dans la Baie, tour des canaux dans le Port, boucle dans le Bassin) ;
  - les bittes d'amarrage (A sans arme d'avant : on pivote 2,5 s) ;
  - les ports de réparation (2,5 PV/s, sans protection).
- **Décisions de Tanguy** :
  - la bible V3 de GPT est adoptée, après adaptation au jeu réel ;
  - les barils ont une mèche de 2 s ;
  - le kraken fait « les deux » : frappe automatique, plus six points sensibles au bout des bras (un tir déclenche une frappe sur l'ennemi le plus proche du bras, au crédit du tireur, puis 20 s de repos).
- **Correctifs** :
  - le câble du grappin ne s'étirait plus jusqu'à sa cible ;
  - les bots lâchaient leur grappin trop tôt.
- **Mesures entre bots** : sur 18 parties de 3 min, 8 à 16 naufrages par partie, 2 à 24 amarres, des réparations au port jusqu'à 57 points de coque et 1 à 6 réveils du kraken par tir dans la Baie. Toutes les parties vont à leur terme.

## Sommaire
1. La fiche du jeu : l'état réel
2. La bible de conception V3 : la référence
3. Le journal de développement (15 au 18 décembre)
4. La fiche des objets du décor (direction artistique)

---

# PARTIE 1 — La fiche du jeu (docs/FICHE.md)

## Maelstrom — fiche du jeu (état au 18 décembre 2026, après l'audit de GPT)

Commanditaire : Opening Worlds. « Maelstrom » est un nom de travail.
Cette fiche décrit **le jeu tel qu'il existe aujourd'hui**, pas le jeu rêvé. La bible de conception (docs/BIBLE.md, V3 adoptée le 18 décembre) décrit l'intention. Quand les deux divergent, la fiche le signale.

---

### 1. Le jeu en une phrase

Jusqu'à quatre joueurs, une manette chacun, sur un même écran : de petits navires-jouets se canonnent par le flanc dans une arène en diorama, ramassent des caisses d'armes et se disputent la victoire dans cinq modes. L'ordinateur prend les places libres.

- **Genre** : party game de combat naval arcade, en vue de dessus inclinée, en local.
- **Joueurs** : de 1 à 4 humains. Les bots complètent toujours jusqu'à quatre navires.
- **Manche** : 3 minutes (4 en course, 5 en capture du drapeau).
- **Plateformes** : Mac, Windows et navigateur (version web plus simple). Le jeu tourne sous Godot 4.
- **Public visé** : des amis réunis pour une soirée, joueurs occasionnels comme expérimentés.
- **Référence de genre** : le combat naval arcade des années 1990. Elle sert seulement pour la sensation : rien n'est repris d'un jeu existant (nom, personnages, niveaux, images, sons).

### 2. Ce que fait un joueur, seconde par seconde

1. Il pousse le stick : le navire accélère et tourne avec de l'inertie. Il dérive un peu dans les virages et tourne mal à l'arrêt.
2. Il se place de côté par rapport à un adversaire, puis appuie sur la gâchette gauche ou droite pour tirer de ce flanc.
3. Il fonce sur une caisse pour prendre une arme spéciale, puis l'utilise avec A (arme d'avant) ou B (arme d'arrière), ou avec les gâchettes si c'est une arme de flanc.
4. Pris au grappin ou dans le soufre, il ne peut plus l'être pendant 3 secondes : on ne peut pas l'immobiliser en boucle. Les tirs, eux, le touchent toujours (il n'y a pas de protection après un tir).
5. Quand sa coque cède, son navire coule. Il revient 3 secondes plus tard, à son point de départ, avec 2 secondes de protection.

### 3. Commandes

| Action | Manette | Clavier (un joueur) |
|---|---|---|
| Naviguer | stick gauche (ou croix) | Z Q S D ou flèches |
| Tirer du flanc gauche / droit | gâchettes (ou boutons de tranche) | J / L |
| Arme d'avant | A | K |
| Arme d'arrière | B | I |
| Pause | Start | Échap |
| Plein écran | — | Cmd + F (Mac), F11 |

### 4. Le navire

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

### 5. Les armes : 3 places, 15 armes

Chaque navire a trois places d'armes. Une caisse donne une arme **tirée au hasard dans sa catégorie**. Cette arme dure environ 10 coups ou 10 secondes, puis la place redevient vide. La couleur et la forme de la caisse annoncent la catégorie.

- **Caisse rouge, en tonneau** (arme d'arrière, bouton B) :
  - **mines** : posées derrière soi, elles font de gros dégâts ;
  - **feu grégeois** : une traînée de flaques de feu, et on continue de brûler après les avoir traversées ;
  - **mur** : arrête les tirs venus de l'arrière, mais ralentit ;
  - **huile** : fait glisser, et s'embrase au contact du feu ;
  - **fumée** : ceux qui sont dedans visent moins bien (leurs tirs s'écartent un peu).
- **Caisse jaune, carrée** (flancs, gâchettes) :
  - **javelots** : un trait rapide et précis ;
  - **lance-flammes** : un jet continu à très courte portée ;
  - **bordées** : trois boulets en éventail, faibles, à longue portée ;
  - **boulets ramés** : faibles, ils ralentissent la cible ;
  - **mortier** : un obus en cloche ; un cercle montre où il tombe.
- **Caisse bleue, en pointe** (avant, bouton A) :
  - **bélier** : une charge à gros dégâts de proue, qui abîme aussi l'attaquant ;
  - **canon de proue** : un boulet droit devant ;
  - **grappin** : le câble accroche un navire ou un baril et le tire vers soi pendant 3 s. La cible garde la barre : c'est un bras de fer. Un baril remorqué garde son élan quand on lâche le câble : on peut le lancer contre un navire. Accroché à un petit rocher, il sert de pivot pour virer serré ;
  - **soufre** : un baril lancé devant. Dans son nuage, la barre s'affole : le navire zigzague mais garde à peu près son cap ; si on lâche la barre, il tourne en rond ;
  - **appât à kraken** : il tombe, des bulles montent, puis un tentacule frappe tout le monde dans la zone.
- **Caisse blanche à croix verte** : elle répare la coque.

**Règles de combinaison** :
- l'huile s'enflamme au contact du feu grégeois ou du lance-flammes ;
- après un grappin ou du soufre, la cible ne peut plus en subir pendant un moment.

**Principe d'équilibrage** : aucune arme n'est plus forte que les autres. Chacune a un point fort et un point faible. Les caisses réapparaissent au bout de 12 s, et la caisse de réparation au bout de 20 s.

### 6. Les cinq modes

| Mode | Règle | Victoire |
|---|---|---|
| Chacun pour soi | tous contre tous | premier à 7 naufrages, sinon le meilleur au bout de 3 min ; en cas d'égalité, prolongation jusqu'au prochain naufrage |
| Équipes 2 contre 2 | le nord (rouge, orange) contre le sud (bleu, turquoise) ; les tirs sur un équipier font la moitié des dégâts | premier camp à 8 naufrages, sinon le meilleur camp au bout de 3 min |
| L'Œil du kraken (roi de la colline) | rester **seul** dans un cercle doré ; à plusieurs, il est disputé et personne ne marque ; il change de place toutes les 30 s, et sa prochaine place clignote avant | premier à 60 s de présence |
| Le tour du kraken (course) | 5 tours en passant des portes de bouées dans l'ordre, départ sur grille après « 3, 2, 1, Partez ! » ; une flèche montre la prochaine porte ; les armes restent ; un navire coulé repart de sa dernière porte | premier arrivé, 4 min au plus |
| Coffres volés (capture du drapeau) | rouges contre bleus ; on vole le coffre adverse au fond de son repaire et on le rapporte dans son propre cercle ; le porteur est plus lent et ne peut pas utiliser ses objets ; s'il coule, le coffre tombe à l'eau, un équipier qui le touche le renvoie chez lui, sinon il revient seul au bout de 20 s | premiers à 3 coffres, 5 min au plus |

### 6 bis. Les barils de poudre (sur toutes les cartes)

- Des barils de poudre flottent sur chaque carte (4 à 8). On les pousse avec la coque.
- **Un tir ou le feu allume leur mèche : 2 s** (boulet, javelot, flammes, mine, mortier, tentacule). L'étincelle clignote, le baril tremble et un cercle rouge montre jusqu'où l'explosion portera. On a le temps de fuir, ou de pousser le baril vers un autre. Une mèche allumée garde son auteur, même si quelqu'un d'autre déplace le baril.
- **L'explosion** fait 30 points de dégâts au centre (moins au bord), repousse les navires et **fait sauter les barils voisins 0,35 s plus tard** : les réactions en chaîne se voient, un baril après l'autre.
- **Un baril lancé** (au grappin, ou projeté par une explosion) saute s'il heurte une coque à pleine vitesse.
- Le naufrage est compté à celui qui a touché le premier baril de la chaîne. Titre de fin : « Artificier ».
- Un baril neuf revient à sa place 9 s plus tard.
- Les bots tirent sur un baril quand un ennemi est à côté.

### 6 ter. Courant, bittes d'amarrage, ports de réparation (18 décembre)

- **Courant marin** : des veines d'eau qui emportent tout ce qui flotte (navires, barils, mines), à 1,8 à 2,6 unités par seconde. On les voit à leurs traînées d'écume qui filent dans le sens du courant. On garde la barre : on peut lutter contre le courant ou s'en servir pour aller plus vite.
  - Baie : **le maelström**, un grand tourbillon autour du kraken, dans le sens des aiguilles d'une montre.
  - Port : le courant fait le tour des canaux, comme la course.
  - Bassin : une boucle en diagonale au milieu.
- **Bittes d'amarrage** (6 par carte) : un poteau de fonte avec un tour d'amarre. Sans arme à la proue, A lance une amarre sur la bitte la plus proche (7,5 unités au plus) et le navire pivote autour pendant 2,5 s. Ça sert à faire un virage en épingle, à semer un poursuivant ou à placer une bordée surprise. Le grappin s'y accroche aussi. Les bots s'en servent pour présenter le flanc.
- **Ports de réparation** (2 par carte, face à face) : un anneau sur l'eau, des pieux, une passerelle et un fanion vert à croix blanche. Presque immobile dedans (moins de 3 unités par seconde), on reprend 2,5 points de coque par seconde, soit 40 s pour une coque vide. On n'y est pas protégé. Les bots abîmés y vont quand le port est plus proche qu'une caisse de soin et que personne n'est tout près.

### 7. Les cartes

- **Baie du Kraken** : la grande carte de référence, environ trois fois plus grande que l'arène d'essai.
  - Au centre dort un kraken géant. Sa tête est une île, et ses six bras sortent de l'eau en arches sous lesquelles on passe.
  - Il y a des chenaux de récifs, quatre criques de contrebandiers et des îles à palmiers.
  - **Le kraken se réveille** : à partir de 12 s, puis toutes les 14 s, il frappe là où les navires se pressent. Des bulles et un cercle l'annoncent 2 s avant ; on a le temps de s'écarter. Le fil de la partie l'affiche : « Le kraken » a coulé quelqu'un.
  - **Ses points sensibles** : au bout des six bras brille un bulbe doré, entouré d'un anneau. Un tir dessus fait frapper le kraken (alerte de 1,5 s) sur l'ennemi le plus proche de ce bras, et le naufrage compte pour le tireur. Le bras se rendort ensuite 20 s. Les bots s'en servent.
- **Port de contrebande** : une ville de quais de pierre, sous une lumière de fin d'après-midi.
  - Ses canaux sont étroits, avec des culs-de-sac et des ponts en dos d'âne.
  - Au milieu s'ouvre le Grand Bassin, avec la Douane et son phare.
  - **Ponts-levis** : toutes les 24 s, la cloche sonne et des lanternes rouges clignotent. Les ponts des canaux de l'ouest et de l'est se baissent alors et ferment le passage pendant 16 s. En course, ils restent levés.
- **Bassin d'essai** : la petite arène (2 304 m², trois fois moins que la Baie). On la choisit de nouveau dans le menu : on s'y croise sans cesse, et elle permettra de comparer petite et grande carte au test.

### 8. Parcours d'une soirée (interface)

1. **Monter à bord** : chacun appuie sur A (ou Entrée au clavier), et son capitaine apparaît avec « Prêt ! ». B fait redescendre. Start (ou A une deuxième fois) passe à la suite. Les places libres seront prises par l'ordinateur.
2. **Où se bat-on ?** : on choisit l'une des trois cartes, présentées en grandes images, puis l'un des cinq modes, présentés en tuiles avec une icône. La règle du mode sélectionné s'affiche sur un parchemin. B ramène à l'écran précédent.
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

### 9. Direction artistique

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

### 10. Bots

Les bots jouent avec exactement les mêmes commandes qu'un joueur. Ils savent :
- naviguer en contournant les îles, et en tenant compte des ponts-levis baissés ;
- se placer de flanc pour tirer ;
- ramasser les caisses et utiliser toutes les armes ;
- jouer les cinq modes : tenir l'Œil, suivre les portes, voler et rapporter les coffres.

Lors des essais automatiques, toutes les manches se terminent normalement. Les bots restent bloqués 1 à 5 % du temps selon la carte.

Il n'y a pas de niveaux de difficulté.

### 11. Ce qui n'est pas fait, ou pas encore vérifié

- **La chaloupe est abandonnée (décision de Tanguy, 18 décembre 2026).** La bible en faisait la signature : le joueur coulé continuait en chaloupe, poussait des barils et pouvait voler un navire à l'abordage. On garde le retour rapide en navire (3 s, peut-être 1 s après le test). Les barils explosifs, le courant et les points d'amarrage sont faits depuis le 18 décembre (sections 6 bis et 6 ter).
- **Format de partie** : la bible prévoit des rounds de 60 à 90 s, joués au meilleur de cinq. Le jeu fait une seule manche de 3 minutes, sans enchaînement ni score cumulé.
- **Aucun test avec de vrais joueurs** : tout a été vérifié avec des bots, des tests automatiques (113) et des captures d'écran. Il n'y a jamais eu de soirée de test à quatre manettes.
- **Windows** : la version n'a jamais été lancée sur un vrai PC.
- **Mac** : la version n'est pas signée par Apple. Il faut passer par « Ouvrir quand même » au premier lancement.
- **Réglages jamais mesurés avec des humains** : nombre de tours de la course, durées des armes, puissance des barils, fréquence du kraken. Entre bots, sur 18 parties de 3 minutes (le 18 décembre), il y a 8 à 16 naufrages par partie ; le meilleur joueur en fait 2 à 7, un camp 2 à 8. D'où les objectifs ramenés à 7 (chacun pour soi) et 8 (équipes).
- **Pas de choix d'équipe** (les équipes sont fixes selon la place), pas de réglages (volume, durée), pas de musique, pas de jeu en ligne.
- **Version web** : rendu simplifié. Les silhouettes se réduisent à l'anneau coloré.

### 12. Questions ouvertes pour l'équipe

1. ~~Faut-il revenir à la chaloupe ?~~ Tranché le 18 décembre 2026 : non, on garde la réapparition rapide.
2. Une manche de 3 minutes, ou des rounds courts enchaînés au meilleur de cinq ?
3. Avec quinze armes, la promesse « on comprend en une minute » tient-elle ?
4. Comment se distinguer des autres party games de bateaux en local ?


---

# PARTIE 2 — La bible de conception V3 (docs/BIBLE.md)

## MAELSTROM
### Bible de conception V3 — Le chaos naval

**Opening Worlds · 18 décembre 2026 · Nom de travail**

**Statut : référence de conception, adoptée par Tanguy le 18 décembre 2026.** Rédigée par GPT à partir de la documentation du 18 décembre, puis adaptée par Claude au jeu réel le même jour. Elle remplace la bible V2, archivée dans docs/archives/BIBLE-V2.md. Le code, la fiche d'état réel (docs/FICHE.md) et les tests restent la référence de ce qui fonctionne effectivement.

> **Ce que l'adaptation a changé par rapport au texte de GPT**
> - **Protection après touche.** GPT partait d'une protection globale de 3 s après chaque tir. Elle n'existe pas : c'était une erreur de la fiche, corrigée depuis. Le jeu applique déjà la variante que GPT préférait (« P2 »). La comparaison P0 / P1 / P2 est donc retirée.
> - **Ajouts du 18 décembre.** Barils explosifs, grappin physique, courant, bittes d'amarrage, kraken qui frappe de lui-même et ports de réparation sont faits. Tanguy a choisi de les faire avant le test humain. Ils passent de [V3] ou [PLUS TARD] à [ACQUIS], avec leurs valeurs réelles. Ils restent à valider en jouant.
> - **Nouveautés.** Les ports de réparation (idée de Tanguy) sont ajoutés. Les objectifs de référence sont ceux du jeu : 7 naufrages en chacun pour soi, 8 en équipes.
> - **Tranchés par Tanguy le 18 décembre** : la mèche des barils (2 s) et le déclenchement du kraken (les deux : frappe automatique et points sensibles). Il ne reste rien [À TRANCHER].

#### Comment utiliser cette bible

- **[ACQUIS]** : règle actuelle décrite dans la fiche du 18 décembre ou décision du commanditaire. Ne pas la réinterpréter silencieusement.
- **[V3]** : évolution proposée, à approuver puis implémenter par lots.
- **[TEST]** : paramètre de départ ou hypothèse à comparer in situ. Ne jamais présenter comme un équilibrage validé.
- **[PLUS TARD]** : hors du périmètre immédiat.
- **[À TRANCHER]** : deux options possibles ; le jeu fait l'une, la décision revient à Tanguy.

Toute réalisation commence par un état des lieux du projet réel. En cas de divergence avec une règle acquise, signaler le conflit et vérifier le comportement du code avant de modifier quoi que ce soit. Archiver les anciens prompts, ne pas les cumuler avec cette bible.

---

### 1. Vision du jeu

> **Quatre capitaines, un seul écran, des navires-jouets et un océan de catastrophes. On se canonne, on tend des pièges, on retourne le décor contre ses adversaires et, quand tout explose, on repart immédiatement à la chasse.**

**Promesse :** un party game de combat naval où chaque joueur peut transformer un accident en opportunité et provoquer des situations que personne n'avait prévues.

- Genre : action arcade, combat naval et épreuves multijoueurs.
- 1 à 4 humains, manettes, écran commun. Les bots complètent jusqu'à quatre navires.
- Parties courtes, rejouables immédiatement ; cinq modes.
- Public : soirées entre amis, familles et joueurs expérimentés. Accessible sans connaissances navales.
- Plateformes : PC Windows et macOS en priorité ; web pour faciliter les essais, selon performances et compatibilité des manettes.
- Univers original : corsaires fantaisistes, ports miniatures, bois peint, créature marine et accessoires disproportionnés.
- Pas de simulation réaliste, pas de campagne obligatoire, pas de progression qui avantage un joueur.

#### Positionnement

Le plaisir vient d'abord du pilotage et de la manœuvre, ensuite des interactions systémiques, enfin de la victoire. Maelstrom doit donner l'impression de manipuler des jouets dans un bassin rempli de pièges.

La référence historique du genre aide à communiquer la sensation de navigation : aucun niveau, personnage, nom, son, visuel ou agencement d'interface d'un jeu existant ne doit être reproduit.

#### Les six piliers

1. **Manœuvrer est amusant.** Le navire possède de l'inertie, mais on ne lutte jamais contre les commandes.
2. **La position compte.** Tirer par les flancs oblige à anticiper et se placer.
3. **Le décor joue.** Un objet ou un obstacle peut être exploité, pas seulement évité.
4. **Le chaos est créatif.** Combiner, dévier, propager et improviser produit des incidents mémorables.
5. **Le chaos reste lisible et juste.** Toute menace importante est annoncée, compréhensible et, si possible, évitable.
6. **Personne ne regarde les autres jouer.** Pas d'élimination durable ; réapparition et revanche rapides.

#### Les cinq règles affichées au joueur

1. Pousse le stick pour naviguer, les gâchettes pour tirer sur les côtés.
2. Prends les caisses : bleu devant (A), rouge derrière (B), jaune sur les flancs, blanc pour réparer.
3. Sers-toi des armes et du décor pour piéger les autres.
4. Coulé ? Ton navire revient presque aussitôt. Abîmé ? Répare-toi au port, si tu oses.
5. Le mode choisi te dit comment gagner.

Les règles fines existent pour que le jeu soit juste, pas pour que le joueur les mémorise. La priorité est de comprendre en jouant.

---

### 2. Boucle de jeu

**Rejoindre → choisir carte et mode → manœuvrer → tirer, récupérer des armes ou détourner un piège → marquer → recommencer.**

À chaque instant, trois décisions doivent être intéressantes :

- Vais-je chercher une meilleure position, poursuivre un objectif ou fuir ?
- Est-ce que j'utilise mon arme maintenant ou est-ce que je conserve le dernier tir ?
- Est-ce que je vise le bateau ou ce qui se trouve autour de lui ?

Le jeu récompense le placement, la prise de risque et l'improvisation. Un navire sans arme spéciale reste dangereux ; aucun équipement n'est nécessaire pour retrouver la partie après un naufrage.

---

### 3. Commandes et navigation [ACQUIS]

| Action | Manette | Clavier |
|---|---|---|
| Naviguer | Stick gauche / croix | ZQSD / flèches |
| Flanc gauche | LT ou LB | J |
| Flanc droit | RT ou RB | L |
| Arme avant | A / bouton bas | K |
| Arme arrière | B / bouton droit | I |
| Pause | Start | Échap |
| Plein écran | — | Cmd+F / F11 |

Les glyphes visibles correspondent au type de manette reconnu. Pas de visée au stick droit, pas de combinaison de touches. Le stick indique la direction désirée dans le monde, pas un angle relatif au navire. Maintenir une gâchette tire à chaque recharge. La sensation de virage doit être cohérente au stick et à la croix.

| Paramètre | Référence actuelle | Décision V3 |
|---|---:|---|
| Coque | 100 PV | Conserver |
| Vitesse maximale | 10 m/s | Conserver au premier test |
| Accélération | 16 m/s² | Conserver |
| Freinage | 10 m/s² | Conserver |
| Rotation à pleine vitesse | 180°/s | Conserver |
| Rotation à l'arrêt | 55 % | Conserver, vérifier confort |
| Bordée normale | 1 boulet de 9 PV par flanc utilisé | Conserver comme référence |
| Recharge indépendante bâbord/tribord | 2 s | Conserver au premier test |
| Éperonnage | Jusqu'à 10 PV aux deux navires | Conserver comme référence |
| Protection après touche | Aucune ; seule une immunité de 3 s au grappin et au soufre après en avoir subi un | Conserver [ACQUIS] |
| Réapparition | 3 s | Comparer 3 s et 1 s |
| Protection de départ | 2 s | Conserver, tester interruption au tir |

Dérive latérale modérée, cap et vecteur de déplacement distincts, petit recul au tir, impulsion lors d'un choc. Les quais bloquent et font rebondir sans infliger de dégâts de coque. Aucun navire ne doit rester coincé indéfiniment, être éjecté de l'arène ou traverser un obstacle solide. Les collisions doivent correspondre à la géométrie visible.

[TEST] Après la première validation, tester un éperonnage de proue contre flanc où la victime subit jusqu'à 10 PV et l'attaquant un tiers. Un choc frontal reste symétrique. Ne changer ce réglage que si le pilotage et le combat standard sont compris.

#### La protection après impact [ACQUIS]

Le jeu n'a pas de protection globale après une touche : chaque tir porte, et les tirs groupés et les dégâts continus s'additionnent. Seuls les contrôles forcés sont bornés. Après un grappin ou un nuage de soufre, la cible ne peut plus en subir pendant 3 s. C'est la variante « P2 » que GPT préférait. Le calcul des « 33 s pour couler un navire » venait d'une erreur de la fiche et ne s'applique pas.

[TEST] Au premier test humain, vérifier que plusieurs joueurs ne peuvent pas rendre un quatrième impuissant, et que les naufrages restent lisibles.

---

### 4. Armes et caisses

#### Organisation [ACQUIS]

Trois emplacements indépendants par navire : avant, flancs, arrière. La caisse annonce sa catégorie par forme, couleur et symbole. L'arme précise est tirée au hasard parmi les cinq armes de cette catégorie. Une caisse blanche répare.

| Caisse | Emplacement | Commande |
|---|---|---|
| Bleue, en pointe | Avant | A |
| Jaune, carrée | Flancs | LT/RT |
| Rouge, tonneau | Arrière | B |
| Blanche, croix verte | Réparation | Automatique |

Le flanc vide conserve toujours la bordée standard (pas de réserve commune de boulets dans la V3). A/B vides n'attaquent pas.

[V3] Règles à uniformiser : une arme discrète possède des charges ; une arme continue ou défensive possède un temps d'utilisation. La prise d'une nouvelle caisse remplace immédiatement l'arme du même emplacement, sans interrompre les autres. Annoncer la prise et faire apparaître l'icône. Ne pas interrompre la navigation avec une sélection. Une caisse n'est consommée que par un joueur ; traiter les arrivées simultanées par distance au centre, puis règle d'égalité déterministe indépendante du numéro de joueur (tirage à graine).

La caisse revient à son emplacement après 12 s (réparation : 20 s), seulement lorsque la zone est libre. Les caisses ne doivent pas apparaître sous une coque ou dans une zone fermée. Les caisses voisines peuvent attirer plusieurs joueurs ; les points d'apparition ne doivent pas systématiquement favoriser un départ.

Ne pas ajouter d'armes. Les quinze suivantes constituent la boîte à jouets initiale.

#### Catalogue V3

Les valeurs ci-dessous sont **des candidats [TEST]**, pas les réglages actuels attestés. Quantité = charges pour les armes discrètes, durée cumulée d'activation pour les armes continues. Première session : utiliser les réglages constatés dans le code (avec instrumentations) ; expérimenter ces valeurs ensuite, par famille.

| Arme | Fonction cible | Candidat de test | Contre-jeu et interaction |
|---|---|---|---|
| Mines (B) | Larguer une mine arrière | 3 charges ; armement 1 s ; 30 PV au centre | Gerbe visible ; tir ou baril déclenche la mine ; max. 2 actives par joueur |
| Feu grégeois (B) | Laisser une traînée inflammable | 5 s d'activation ; flaques 4 s ; 4 PV/s, brûlure 2 s | Éviter la trace ; embrase l'huile et les barils |
| Mur (B) | Déployer un écran arrière mobile | 6 s, vitesse 80 % | Arrête les projectiles qui frappent l'écran ; flanquer ou attendre ; aucune invulnérabilité générale |
| Huile (B) | Créer une zone de dérive | 3 charges ; flaque 7 s | Freiner avant d'entrer, contourner ; devient feu si embrasée |
| Fumée (B) | Créer un nuage de confusion | 3 charges ; nuage 5 s | Réduit la précision des tirs dans le nuage (dispersion plafonnée, pas de perte de pilotage). [ACQUIS] dispersion ajoutée de 12° |
| Javelots (LT/RT) | Projectile rapide et étroit | 6 charges partagées ; 14 PV | Anticiper / casser la ligne de vue ; toucher des objets explosifs |
| Lance-flammes (LT/RT) | Jet court et continu | 6 s cumulées ; 10 PV/s à portée | Prendre de la distance ; enflamme huile et barils |
| Bordées (LT/RT) | Éventail de trois projectiles | 5 tirs ; 5 PV par projectile | Forte couverture, moins de précision ; effet de zone par barils |
| Boulets ramés (LT/RT) | Ralentir la manœuvre adverse | 5 tirs ; 7 PV, vitesse 65 % pendant 1,5 s | Contourner ou rompre la ligne de tir ; ralentissement non cumulable |
| Mortier (LT/RT) | Obus en cloche, zone de chute annoncée | 3 tirs ; délai visible 1,1 s ; 25 PV au centre | Sortir du cercle ; détonation possible des mines et barils |
| Bélier (A) | Charge de proue et percussion | 3 charges ; 22 PV victime, 7 PV attaquant lors d'un choc valide | Esquiver ; ne pas doubler les dégâts de collision standard |
| Canon de proue (A) | Tir frontal rectiligne | 5 tirs ; 12 PV | Quitter l'axe ; pratique pour poursuivre mais ne remplace pas les flancs |
| Grappin physique (A) | Attirer, remorquer, pivoter | [ACQUIS] câble 3 s au plus, recharge 1 s ; candidat 2 s / 2 s | La cible conserve ses commandes ; traction bornée, rupture et ancrage (voir §5) |
| Soufre (A) | Brouiller la précision du virage | [ACQUIS] barre affolée 4 s (le navire zigzague, garde à peu près son cap ; sans barre, il tourne) ; candidat 1,5 s | Éviter le nuage ; rotation modifiée, jamais imposée ; immunité spécifique de 3 s ensuite |
| Appât à kraken (A) | Déclencher un tentacule local | 2 charges ; alerte 1,5 s ; 28 PV au centre | Quitter le cercle ; effet de zone sur tous, lanceur compris |
| Réparation (blanc) | Restaurer la coque en passant dessus | +30 PV, plafond 100 PV, immédiat | Prévisible, disputable ; pas de stockage |

Les charges des deux flancs sont partagées, les recharges restent propres à chaque côté. Pour une arme continue, consommer le temps une fois par tick même si les deux gâchettes sont maintenues ; calibrer les dégâts par flanc et annoncer visuellement l'activité. Un emplacement épuisé revient à son fonctionnement standard sans input supplémentaire. Toute durée, recharge ou portée non spécifiée reste celle constatée dans le code jusqu'à décision explicite.

#### Règles de dégâts et de contrôle [V3]

- Aucun empilement multiplicatif de ralentissements : garder l'effet le plus fort. Consolider l'effet de rotation du soufre sans le cumuler avec lui-même.
- Un effet continu possède une cadence stable (0,25 s candidat) et ne dépend pas du framerate. Les contacts d'un même jet ou d'une même flaque dans un tick ne multiplient pas les dégâts. Même type de feu : rafraîchie, pas de cumul ; huile embrasée et feu grégeois partagent l'état brûlure.
- Le grappin et le soufre accordent chacun 3 s d'immunité spécifique après relâchement/fin ; pas de nouvelle immobilisation ou de rotation forcée. Faire un test spécifique lorsque plusieurs adversaires ciblent le même navire.
- Les effets de contrôle ne peuvent jamais supprimer la possibilité de tourner ou de tirer, hormis pause, décompte de départ et naufrage.
- Dégâts d'aire décroissants entre centre et bord, avec signal visible. Les impacts sont attribuables au joueur qui a déclenché l'action, voir §8.
- Le tir ami (équipes et CTF) inflige 50 % des dégâts, effets hostiles attribués compris. Les contrôles nuisibles sur équipier suivent les mêmes limites. Un accident ne rapporte pas de point.

Les armes doivent avoir des fonctions différentes (précision, zone, contrôle, protection, déplacement). « Toutes les armes sont aussi fortes » est une hypothèse à mesurer, pas un fait. Relever leur utilisation, leur efficacité, leurs interactions et le ressenti.

---

### 5. La signature : le décor est une arme [V3]

#### Le système de propriétés

Modéliser les interactions par propriétés, pas par gags programmés un par un :

- **Flottant** : dérive, courant, poussée.
- **Poussable** : collision avec des navires, explosion.
- **Accrochable** : grappin et traction.
- **Inflammable** : feu grégeois, lance-flammes, huile embrasée.
- **Explosif** : mèche, rayon, impulsion et attribution.
- **Ancrable** : point fixe permettant un pivot.
- **Activable** : déclenche un événement d'arène annoncé.

Un objet possède seulement les propriétés lisibles dans son apparence. Un réceptacle explosif n'est pas une caisse de bonus. Ne pas créer un nouveau bouton pour chaque objet.

#### Barils de poudre [ACQUIS le 18 décembre, à valider en jouant]

- Barils cerclés de rouge, mèche sur le couvercle, distincts des caisses et des mines. Il y en a 4 à 8 par carte (6 dans le Bassin). On les pousse avec la coque et on peut les remorquer au grappin.
- Un tir (boulet, javelot, flammes, mine, mortier, tentacule) ou le feu **allume la mèche : 2 s** (décision de Tanguy du 18 décembre). L'étincelle clignote de plus en plus vite, le baril tremble, et un cercle rouge sur l'eau montre la portée de l'explosion, de plus en plus net. On a le temps de fuir, ou de pousser ou remorquer le baril vers un autre.
- Explosion : rayon 3,6, 30 PV au centre et la moitié au bord, recul. Elle touche tout le monde, déclencheur compris.
- Un baril pris dans une explosion saute 0,35 s plus tard, même si sa mèche brûlait déjà : la chaîne se voit, un baril après l'autre. Chaque baril ne saute qu'une fois.
- Un baril lancé (au grappin, ou projeté par une explosion) saute s'il heurte une coque à plus de 8 u/s.
- La chaîne est attribuée au joueur qui a touché le premier baril, même s'il a coulé depuis. Titre de fin : « Artificier ».
- Un baril neuf revient à sa place 9 s après l'explosion, seulement si la place est libre.
- Les bots tirent sur un baril quand un ennemi est à côté.

**Tranché le 18 décembre (Tanguy) : mèche de 2 s.** Une mèche allumée garde son auteur, même si un autre joueur pousse ou remorque le baril ensuite. Un baril lancé qui heurte une coque à pleine vitesse saute aussitôt. Les bots s'éloignent d'un baril allumé.

[TEST] Un budget de maillons par chaîne n'est pas en place. Les chaînes sont limitées par le nombre de barils de la carte.

#### Le grappin physique [ACQUIS le 18 décembre, à valider en jouant]

Il reste une arme bleue (A), et non un équipement permanent. Chaque lancer consomme une charge, même raté. Relâcher le câble ne coûte rien.

- On le lance par la proue, et il accroche le premier obstacle valide dans les 10 u.
- **Sur un navire** : le câble se raccourcit (5 u/s, jusqu'à 3,2 u) et tire la cible vers soi. La traction se partage à 70 % sur la cible et 30 % sur le tireur. Les deux navires restent pilotables : c'est un bras de fer.
- **Sur un baril** : on le remorque, et il garde son élan quand on lâche le câble. On peut le lancer contre une coque.
- **Sur un point d'ancrage** (bitte, petit rocher, pied de tentacule) : on pivote autour.
- **Limites** : deux câbles au plus sur une même cible. Rupture en cas d'obstacle, au-delà de 14 u, au bout de 3 s, à la disparition de la cible ou au deuxième appui sur A. Après la rupture, la cible est immunisée 3 s contre le grappin.
- [TEST] Candidats de GPT : câble 2 s et recharge 2 s, contre 3 s et 1 s aujourd'hui. Un seul câble par objet.

#### Courant marin [ACQUIS le 18 décembre]

- Des boucles fermées, annoncées par des traînées d'écume qui filent dans leur sens. Tout ce qui flotte dérive : navires, barils, mines. La barre n'est jamais confisquée : on lutte contre le courant ou on s'en sert.
- Le courant est plein au milieu de la veine et faiblit vers les bords.
- Baie : **le maelström**, un tourbillon autour du kraken (2,6 u/s, large de 6). Port : le tour des canaux (1,8 u/s). Bassin : une boucle en diagonale (2,0 u/s).
- Aucun point de départ n'est dans un courant.
- [TEST] GPT proposait 1,5 u/s. À comparer au test si la dérive gêne plus qu'elle n'amuse.

#### Bittes d'amarrage [ACQUIS le 18 décembre]

- Des poteaux de fonte avec un tour d'amarre en attente, 6 par carte. Dans le port, ils sont plantés sur les angles des quais.
- Sans arme d'avant, A lance une amarre sur la bitte la plus proche (7,5 u au plus) : le navire pivote autour pendant 2,5 s. Le grappin s'y accroche aussi.
- Usage : virage en épingle, sortie du maelström, fuite ou bordée surprise. Aucun nouveau bouton : A sert déjà à l'arme d'avant.
- Les bots s'amarrent pour présenter le flanc à leur proie.

#### Ports de réparation [ACQUIS le 18 décembre, idée de Tanguy]

- Deux par carte, face à face. On les reconnaît à leur anneau sur l'eau, leurs pieux, leur passerelle et leur fanion vert à croix blanche.
- Presque immobile dedans (moins de 3 u/s), on reprend 2,5 PV/s : 40 s pour une coque vide. On n'y a aucune protection : l'idée est de reprendre de la vie pendant que les autres se battent, à ses risques.
- Dans le port, ils sont dans le Grand Bassin, au milieu de la bataille. Dans la Baie, sur les côtes ouest et est. Dans le Bassin, au pied des jetées.
- L'annonce « Réparation au port » apparaît quand la réparation commence, pas quand on passe devant.
- Les bots abîmés y vont si le port est plus proche qu'une caisse de soin et que personne n'est tout près.
- [TEST] Vérifier que ce n'est pas un refuge où l'on se cache trop longtemps. Leviers : la vitesse de réparation, ou un plafond (ne pas réparer au-delà de 60 %, par exemple).

#### Situations de référence — critères qualitatifs

Ces situations ne sont pas des animations scriptées. Elles doivent pouvoir émerger naturellement :

1. Rouge allume un baril ; un deuxième explose ; Bleu coule, Vert s'échappe de justesse.
2. Bleu remorque un baril allumé, le lâche derrière lui et attire un poursuivant dans le rayon d'explosion.
3. Jaune dépose de l'huile ; Vert allume la traînée ; Rouge en sort de justesse mais déclenche une mine voisine.
4. Vert s'amarre à une bitte, pivote, puis place une bordée inattendue.
9. Rouge se répare au port ; Bleu le voit, s'approche et tire le baril qui flotte à côté.
10. Jaune, pris dans le maelström, s'amarre à une bitte pour en sortir pendant que Vert, emporté, passe devant ses canons.
5. Rouge et Bleu se percutent ; Jaune exploite leur perte de cap pour viser une zone explosive.
6. Un joueur attire un rival dans la zone annoncée par un appât à kraken. Le rival s'en échappe et la créature touche le lanceur.
7. Un pont-levis ferme un canal derrière un porteur de coffre, obligeant ses poursuivants à contourner le Grand Bassin.
8. En course, une mine force un joueur à prendre un virage plus large et un rival le dépasse.

**Critère de qualité :** les joueurs doivent être capables de raconter qui a déclenché l'événement et comment ils auraient pu l'éviter. La réaction en chaîne doit rester plus drôle que punitive.

---

### 6. Naufrage : personne n'est éliminé [ACQUIS]

**La chaloupe, l'abordage, le vol de navire, la victoire par sabotage et le « dernier capitaine vivant » sont définitivement retirés du périmètre V3.** Aucun retour à ces systèmes sans décision explicite de Tanguy.

À 0 PV, un navire coule une seule fois, lâche ses éventuels objectifs et cesse de bloquer le passage. Il revient coque pleine et emplacements vides après 3 s (référence). Afficher le compte à rebours. La protection de départ dure 2 s (il n'y a pas de protection après une touche).

[TEST] Comparer 3 s / 1 s de délai, sans changer l'autre règle. Cible préférée : 1 s si l'annonce reste lisible. Protection visible ; elle cesse dès une action offensive effective (candidat), à tester contre les attaques opportunistes.

[V3] Prévenir le camping : choisir un emplacement navigable et dégagé parmi les points sûrs proches du départ du joueur ; préférer un point éloigné des menaces actives, de la zone immédiate d'un adversaire et des ponts fermés. Si aucune position idéale n'existe, utiliser le meilleur point valide avec protection. Pas de téléportation vers un objectif. En course, réapparaître au dernier point de contrôle validé, derrière l'axe de la prochaine porte, orienté vers celle-ci ; le progrès enregistré demeure inchangé.

---

### 7. Les cinq modes

Les modes partagent les mêmes commandes, navires et armes. Seuls changent les objectifs et les paramètres d'arène nécessaires à l'épreuve.

Les objectifs de référence ont été ramenés de 10 à 7 et de 15 à 8 le 18 décembre. Sur 18 parties de 3 min entre bots, il y a eu 8 à 16 naufrages par partie, 2 à 7 pour le meilleur joueur et 2 à 8 pour un camp. **Les formats suivants sont les candidats V3.** Le premier playtest utilise les durées originales et relève les résultats ; la durée et les seuils sont testés ensuite. Ne pas imposer un meilleur de cinq à tous les modes.

| Mode | Référence 18/12 | Candidat V3 |
|---|---|---|
| Chacun pour soi | 3 min, premier à 7 naufrages | 3 manches de 2 min, naufrages cumulés |
| Équipes | 3 min, premier camp à 8 | 90 s par manche, premier à 2 victoires, max. 3 manches |
| Œil du kraken | 60 s de contrôle, plafond 3 min selon journal | 2 min max., premier à 45 s de contrôle |
| Tour du kraken | 5 tours / 4 min max. | 3 à 5 tours selon la carte, 4 min max. |
| Coffres volés | 3 coffres / 5 min max. | 3 coffres, 4 min max. |

#### 7.1 Chacun pour soi — l'épreuve de référence

Chaque adversaire coulé donne 1 point au responsable. Auto-naufrage : aucun point pour soi. Aucun point pour un simple dommage.

En V3, trois manches courtes, remise à zéro du monde entre elles, conservation du score cumulé. La dernière manche reste intéressante même pour le dernier (titres de fin indépendants du classement). Pas d'élimination.

Alternative à comparer : manche unique de 3 min avec victoire au temps, sans seuil prématuré, si enchaîner des manches brise l'action.

#### 7.2 Équipes 2 contre 2

Deux camps : rouge/orange contre bleu/turquoise, symboles individuels. Tir ami à 50 % des dégâts, sans point. Un joueur peut aider son coéquipier à se dégager, détourner un baril ou tenir une route. [V3] Choix d'équipe avant lancement ; répartir les humains et compléter les camps par les bots, 2 navires par camp. Par défaut, garder les places actuelles.

Chaque manche se gagne aux naufrages ennemis, au chronomètre. Une manche nulle ne donne aucune victoire. Après trois manches au maximum, le camp avec le plus de victoires gagne. Égalité : prolongation unique bornée ou co-vainqueurs ; aucun joueur ne reste spectateur.

#### 7.3 L'Œil du kraken

Un cercle doré signale la zone à tenir. Seul navire vivant (et non protégé par une réapparition) dedans : marque 1 seconde de contrôle par seconde. Deux navires ou plus : zone disputée, personne ne marque. Un navire en train de couler ne compte pas.

Le cercle change de place toutes les 30 s. La destination suivante se signale 6 s avant. Pendant son déplacement, aucun point ; après arrivée, marquage reprend. Les emplacements sont navigables, équilibrés par carte et jamais dans un obstacle fermé. Les naufrages ne donnent pas de points. Premier à 45 s ou meilleur au bout de 120 s (candidats). Les armes de déplacement prennent ici toute leur valeur.

#### 7.4 Le tour du kraken

Tous les navires passent les portes de bouées dans l'ordre et dans le bon sens ; un passage valide ne peut être compté deux fois. Départ sur grille avec compte à rebours de 3 s, mouvements/tirs désactivés. La flèche indique la prochaine porte et le HUD le rang, le tour et la progression.

Les armes restent autorisées. Les ponts-levis du Port restent levés pour préserver le trajet. La réapparition se fait derrière le dernier passage validé ; couler volontairement ne doit jamais donner un raccourci. Aucune avance de porte due à une téléportation. Le premier arrivé gagne ; à l'expiration du chrono classer par tours, portes, puis progression le long du segment vers la prochaine porte (projection sur le tracé navigable, pas distance à vol d'oiseau à travers un obstacle). Égalité technique : co-vainqueurs.

Tester 3 et 5 tours. Si les combats disparaissent, travailler d'abord sur des portions larges et étroites alternées, des caisses sur trajectoires alternatives et les interactions du décor, pas sur un boost artificiel du dernier.

#### 7.5 Coffres volés

Chaque camp possède un coffre au fond de son repaire. Toucher le coffre ennemi le transporte automatiquement ; toucher le cercle de son propre camp marque 1 point, même si son coffre est absent. Le coffre capturé réapparaît chez les adversaires immédiatement et dans une position sûre.

Le porteur est à 85 % de sa vitesse. [V3] Pour simplifier la règle : bordées de base autorisées, armes spéciales suspendues pendant le transport (leurs charges sont conservées et reprennent après dépôt). Vérifier le comportement réel avant d'appliquer cette proposition.

S'il coule, le coffre tombe au point navigable le plus proche. Un joueur du camp propriétaire qui touche son coffre le renvoie chez lui ; un autre joueur du camp adverse peut le récupérer ; sinon il revient après 20 s, avec compte à rebours visible. Au moment où un porteur coule, résoudre la chute avant tout dépôt ce tick ; pas de point si le porteur est déjà mort. Un navire protégé à son retour ne peut ni voler ni déposer un coffre avant fin de protection.

Premier à 3 points ou meilleur camp à la limite du temps. Pas de point pour les naufrages.

#### Règle commune de fin [V3]

Résoudre tout un tick avant de comparer les scores. Éviter que l'ordre du tableau de joueurs décide d'une victoire.

À égalité finale, les modes de combat/contrôle/coffre peuvent passer à **une seule prolongation de 30 s maximum**. Seuls les ex æquo restent éligibles à la victoire ; tous les joueurs continuent de participer. En FFA/équipes/CTF : premier point qui départage ; KOTH : premier changement valide qui rompt l'égalité ; sinon classer co-vainqueurs. Si une prolongation reste nulle, pas de nouvelle prolongation. En course, appliquer le classement décrit plus haut, sans prolongation. Pas de tempête de mort subite tant que sa valeur n'est pas démontrée.

#### Mode Soirée [PLUS TARD]

Orchestration des cinq modes existants, pas une nouvelle mécanique. Trois épreuves de cartes/modes variés, classement général. Proposition de points : 1er 4, 2e 3, 3e 2, 4e 1 ; égalité : moyenne des places occupées ; un mode par équipes donne la même note à ses coéquipiers. Choisir seulement les combinaisons de modes/cartes déjà validées. Remise à zéro entre épreuves, transitions brèves, nouvelle partie immédiate.

---

### 8. Attribution et cohérence de la simulation [V3]

Un dégât est un événement avec identifiants stables, tick, auteur (joueur ou environnement), cible, cause, objet source et éventuelle racine de chaîne. Les statistiques distinguent tirs directs, collision, pièges, explosions, décor et auto-naufrages. Le fil des naufrages affiche le responsable et la cause.

- Le tir direct qui termine un navire attribue le point à son auteur ennemi. Si plusieurs ennemis le coulent sur le même tick, crédit au plus grand dommage hostile accepté sur ce tick ; égalité par tirage déterministe à graine et sans préférence de place.
- Un piège, une mine, ou un baril déclenché porte le crédit du joueur initiateur de sa chaîne causale, indépendamment de qui le déplace ensuite. Une nouvelle mèche ne remplace pas l'auteur de la première. Co-action enregistrée en assistance (statistique, pas de point).
- Un naufrage environnemental sans initiateur explicite crédite le dernier agresseur hostile valide dans les 5 s précédentes (candidat) ; sinon aucun point. Un auto-naufrage délibéré ne rapporte jamais de point à soi-même.
- Un tir ami/auto-dégât qui est le coup fatal ne crédite pas son auteur. Si un adversaire a récemment infligé un dégât valide dans la fenêtre d'attribution, créditer cet adversaire pour éviter les dénis de score ; sinon aucun point.
- Ne pas attribuer un point deux fois. Les dégâts sont bornés par les PV restants ; ne jamais laisser de coque négative.
- Assistance candidate : un autre adversaire ayant contribué par dégâts validés, traction sur la victime ou manipulation causale du danger dans les 5 s. Les titres humoristiques utilisent les événements observés, jamais une statistique inventée.

**Ordre du tick :** commandes et validations d'état → mouvements et collisions → tirs et dangers (chaînes différées) → application groupée des dégâts → naufrages et chutes d'objectifs → prises de caisses, passages de porte, dépôts et contrôle de zone des survivants → attribution, agrégation des scores → vérification de victoire. Les entités disparues ne peuvent pas agir sur la fin du tick. Au changement de manche, réinitialiser tous les états (projectiles, câbles, feux, protections, objectifs, chronos, graines de manche) sauf scores cumulés explicitement prévus.

---

### 9. Arènes

#### Règles communes

[ACQUIS] Vue d'ensemble inclinée ; une scène par carte et un seul espace de jeu partagé. Les trois cartes se choisissent dans le menu : Baie, Port et Bassin. Chacune a ses barils, son courant, ses bittes et ses deux ports de réparation.

[V3] Une arène doit produire un style de combat distinct : zones de confrontation, routes secondaires, passages risqués, au moins une alternative à chaque fermeture dynamique. Les culs-de-sac existants peuvent être des lieux de butin à risque, mais pas des pièges sans contre-jeu. Une fermeture ne peut emprisonner définitivement un bateau. Les combinaisons carte/mode doivent toutes avoir un parcours valide et des emplacements de départ sûrs.

| Carte | Dimensions | Identité | Modification V3 |
|---|---:|---|---|
| Bassin d'essai | 64 × 36 | Compact, affrontements immédiats | [ACQUIS] de retour dans le menu ; banc d'essai des systèmes |
| Baie du Kraken | 110 × 62 | Grands espaces, récifs, criques et arches | Kraken et raccourcis interactifs |
| Port de contrebande | 100 × 58 | Canaux étroits, ponts, Grand Bassin | Valoriser les ponts-levis et les pièges de chenaux |

**Bassin d'essai.** Carte de référence pour valider la jouabilité sans nouvel habillage. Comparer la densité de rencontres et la lisibilité à celle des grandes cartes ; ne pas augmenter la surface pour simplement accueillir plus de décor.

**Baie du Kraken.** Tête centrale, six arches de tentacules, récifs, îles, quatre criques et le maelström autour de la tête. [ACQUIS] Le kraken frappe de lui-même. À partir de 12 s, puis toutes les 14 s, il vise l'endroit où les navires sont le plus serrés. Des bulles et un cercle l'annoncent 2 s avant ; la frappe fait 30 PV au centre. Le fil de la partie affiche « Le kraken », et le naufrage ne compte pour personne.

**Points sensibles [ACQUIS, tranché par Tanguy le 18 décembre : les deux].** La frappe automatique reste. En plus, au bout de chacun des six bras brille un bulbe doré, avec un anneau sur l'eau. Un boulet ou un javelot qui touche un bulbe éveillé fait frapper le kraken, après une alerte de 1,5 s, sur l'ennemi du tireur le plus proche de ce bras (16 u au plus). Le naufrage compte pour le tireur, avec le titre « Ami du kraken ». Le bras se rendort ensuite 20 s : le bulbe s'éteint et l'anneau disparaît. Sans ennemi à portée, rien ne se passe, et le bulbe reste éveillé (« Personne à portée »). Les bots tirent sur un bulbe quand un ennemi rôde près du bras. Entre bots, il y a 1 à 6 réveils par partie.

**Port de contrebande.** Canaux, huit culs-de-sac, Grand Bassin, Douane, phare. [ACQUIS selon journal] Ponts ouest/est levés 24 s, alerte sonore/lumineuse 4 s avant descente, descente 2,5 s, baissés 16 s, remontée 2,5 s. Collision active à mi-course selon le comportement documenté ; vérifier dans le code. En course, ouverts en permanence. [ACQUIS] Un bateau sous le tablier au moment où il se baisse est repoussé aussitôt hors du pont, sans dégâts (vérifié le 18 décembre). Le courant du port fait le tour des canaux et passe sous les ponts-levis ; un baril emporté attend devant un pont baissé. Le Grand Bassin doit rester une route praticable. Priorité aux barils et au grappling dans les canaux, pas à une troisième carte.

---

### 10. Caméra, lisibilité et direction artistique

#### Caméra

[ACQUIS] Vue inclinée, perspective et caméra dynamique qui cadre les navires, selon le journal. Ce comportement existe malgré l'ancienne intention de caméra fixe.

[V3] Conserver une orientation stable. Ajustement doux de cadrage uniquement s'il améliore la lisibilité ; pas de zoom brutal à chaque mouvement. Ne jamais couper un joueur vivant, son point de réapparition immédiat ou un objectif critique hors champ. Si cela impose un recul excessif, adapter la carte, la taille visuelle des navires ou limiter le zoom. Les coordonnées de pilotage restent relatives au monde. Tester sur télévision à distance de canapé, pas seulement sur une fenêtre d'ordinateur.

Chaque joueur possède couleur, symbole de mât/anneau et profil de capitaine. Quand une coque disparaît derrière le décor, silhouette colorée sur ordinateur et anneau visible sur web ; le symbole reste identifiable. Les noms apparaissent au départ et à la réapparition. Les cinq planches de coque, le navire qui s'abîme, le pavillon, les sons et les effets expliquent son état sans devoir regarder constamment le HUD.

[TEST] Retour discret de recharge/latéralité : un bref flash sur le canon ou un petit repère uniquement lors du maintien de la gâchette, pas de grands arcs persistants. Comparer avec l'interface actuelle.

#### DA : diorama arcade maritime

- Navires-jouets trapus, canons et accessoires surdimensionnés, voile et fanion colorés ; bois peint, laiton, fer et pierre chaude.
- Formes facettées, arêtes chanfreinées, pas de contour noir systématique.
- Eau bleu profond / turquoise assourdi, écume claire, lumière chaude, ombres bleutées. Préserver le contraste des joueurs, pas de néon gratuit.
- Palette de référence : eau #0B5D7A vers #1CA3A8, écume #F4FAFC, bois #7A4B2A, laiton #F2B705, fer #2C2E33, voile #F5EFE6.
- Voile qui se bombe avec vitesse, gîte, animation informative, dégâts progressifs : brèches, voile déchirée, suie, feu sous 30 %. Ne pas ajouter de particules qui masquent la coque ou les zones dangereuses.
- Flammes facettées, gerbes, éclats de bois, explosion burlesque. Aucun gore.
- Décor moins contrasté que les bateaux et signaux de jeu. Tous les modèles/sons/éléments sont originaux ou utilisent une licence explicitement vérifiée ; documenter les licences des ressources importées, y compris les polices.

#### Sons

Canons, recharge, impact, coque, cloche, grappin, mèche et alerte kraken : sons courts et différenciables. Le joueur doit entendre un danger sans regarder au bon endroit, sans saturation lorsque plusieurs se déclenchent. [PLUS TARD] Musique originale pirate, chaleureuse et comique, davantage rythmée que dramatique ; mixage séparé musique/effets.

---

### 11. Expérience multijoueur et interface

[ACQUIS] « Monter à bord » → sélection cartes/modes → partie → podium et titres humoristiques → Rejouer. Places libres complétées automatiquement. En partie : chrono, scores, fil des naufrages et cartouches en bas ; commandes pendant 8 s au début. Thème bois verni, laiton, parchemin ; Pirata One et Alegreya Sans.

[V3] Rejoindre à la manette sans confusion : A rejoint, B quitte, puis Start de l'hôte lance lorsque les participants présents sont prêts. Un appui accidentel de la manette d'un autre joueur ne doit pas démarrer pour tous. L'hôte contrôle les choix de carte/mode ; les autres peuvent rejoindre ou quitter avant départ. En jeu, pas de changement de joueur ou de bot automatique sans confirmation.

- Pause par Start/Échap ; tous les menus utilisables à la manette.
- Déconnexion manette : pause et message au joueur concerné ; conserver score et place, reconnexion sur confirmation ; option hôte de remplacer par bot si nécessaire.
- Cartouche : coque, recharge indépendante des flancs, trois armes et charge/durée, score/progression. Afficher l'information près du navire si elle est indispensable dans la seconde.
- Annonces : « +1 », arme obtenue, coque réparée, ponts et coffres. Éviter de couvrir le centre de l'arène ; ordre de priorité (danger immédiat, objectif, récompense).
- Fin : podium et trois titres issus des événements — « Pilleur d'épaves », « Artificier involontaire », « Toujours à l'eau », « Largueur de mines », « Capitaine du chaos » (critères mesurables, pas de statistique inventée). Rejouer présélectionné ; changer carte, mode ou retour.
- Entre manches : 3 à 5 s de tableau succinct, départ rapide, remise à zéro sauf résultats cumulés ; pas de long cinéma.
- Réglages V3 après validation : audio, réduction des flashs/secousses, plein écran/fenêtre, difficulté des bots et possibilité de modifier la durée.

---

### 12. Bots

[ACQUIS] Les bots produisent les mêmes commandes que les humains. Ils pilotent, contournent les obstacles, se servent des armes et jouent les cinq modes. Le journal rapporte des blocages de 1 à 5 % du temps selon la carte ; aucune preuve de plaisir humain.

[V3] Les bots doivent être des partenaires et adversaires imparfaits et amusants :

- Vision et réaction cohérentes avec un humain, pas de connaissance des tirages ou dangers futurs non annoncés.
- Capacité à éviter un baril allumé, utiliser huile/feu et grappin ; éviter de viser un coéquipier.
- Objectifs prioritaires selon mode (course, capture, contrôle) ; rôles d'attaque/escorte/défense cohérents dans les camps.
- Temps de réaction, imprécision, agressivité et prise de risque configurables. Facile : erreurs lisibles ; Normal : intentions équilibrées ; Expert : meilleur placement, jamais de bonus caché.
- Mesurer % temps immobilisé, temps de récupération après collision, fréquence des actions valides, répartition des victoires selon spawn/carte/graine. Un bot ne doit pas avoir un profil de tir trop optimal qui masque les difficultés des débutants.
- Ne pas utiliser de modèle génératif dans la partie. Comportements à règles, testables.

---

### 13. Architecture et exigences techniques

Conserver Godot 4 et GDScript typé. La simulation à pas fixe 60 Hz séparée de la vue/son, les commandes communes clavier/manette/bots, les identifiants stables et le hasard à graine sont des décisions structurantes.

- Source de vérité unique dans la simulation ; les vues lisent l'état et les événements. Déplacements cinématiques, collision continue des projectiles.
- Réglages typés centralisés, configurations par mode/carte et presets de playtest ; aucun paramètre dispersé ni condition de victoire dupliquée dans l'interface.
- Même version/graine/commandes : reproductibilité à vérifier sur la même machine ; mesurer les écarts entre architectures avant de promettre le déterminisme réseau.
- Durées en ticks, pas dépendantes des FPS ; collisions, entrées et sorties de zones sans doubles événements.
- Limiter objets, particules, projectiles et chaînes. Désallouer proprement à chaque changement de mode ou carte. Traiter les effets simultanés selon §8.
- Le rendu ordinateur peut utiliser les effets avancés, le web reste en rendu léger. Garantie de lisibilité, pas de parité esthétique absolue.
- Toujours une version lançable sans éditeur. Export Windows et macOS ; web secondaire jusqu'à test des 4 manettes. Le Mac autonome a été essayé historiquement mais sans notarisation ; la version Windows exportée n'a pas été vérifiée sur un vrai PC au 18/12.
- Pas de développement réseau dans les prochains lots. [PLUS TARD] Hôte faisant autorité et synchronisation des commandes/états avec mesure des latences et reconnexions, pas de promesse de compatibilité déjà acquise.

#### Tests obligatoires à chaque lot

Maintenir les tests actuels (106 au 18/12 au soir, dont barils, grappin, soufre, kraken, courant, amarres et ports) et ajouter les régressions du lot :

- tirs indépendants, recharge, dégâts, coque bornée, unique naufrage, retour sûr, protection ;
- caisse disputée, remplacement, quantités, fin d'effet, attribution en chaîne même si initiateur coulé ;
- deux grappins simultanés, rupture par obstacle, immunité spécifique, aucun blocage durable ;
- barils et mines : réaction en chaîne bornée, aucun double événement, réapparition dégagée ;
- fin au tick limite, résultats simultanés, prolongation bornée, égalités, modes terminables ;
- course : porte dans le mauvais sens/double passage, naufrage au passage, suicide sans gain de rang ;
- CTF : deux prises concurrentes, dépôt et naufrage simultanés, restitution automatique, changement de manche ;
- port : fermeture sur bateau, objet flottant ou trajectoire de bot, navigation alternative ;
- entrées : 4 manettes, déconnexion/reconnexion, pause, pas de commande croisée, menu entièrement pilotable.

Automatiser les combinaisons 2 cartes × 5 modes et Bassin pour les essais, sur plusieurs graines ; vérifier les manches jusqu'à leur fin et le retour au menu/rejeu. Les durées, scores, événements et blocages doivent pouvoir être exportés dans un journal de test.

---

### 14. Playtest : la validation humaine est prioritaire

Ce prototype comporte suffisamment de fonctionnalités. Ne pas attendre un jeu « complet » pour le tester.

#### Session 1 — 40 minutes, 4 manettes

1. 5 min : découverte sans explication orale (observer prise en main).
2. 9 min : chacun pour soi sur les trois arènes, durée de référence si possible.
3. 9 min : comparer le retour après naufrage à 3 s et à 1 s, et la mèche des barils (2 s, à confirmer ou raccourcir), même carte, réglages identiques, ordre alterné si deuxième groupe.
4. 12 min : essayer équipes, Œil, course, coffres selon le temps (manches abrégées pour découverte, pas pour calibrer les durées).
5. 5 min : revanche libre, relever ce que les joueurs choisissent et pourquoi.

Tester le délai de retour et les formats lors d'une seconde session, sans les confondre avec la modification de protection. Idéalement : deux groupes distincts, novices et habitués, puis jeu libre de 30 minutes pour observer les problèmes de répétition. Noter les observations par joueur ; pas d'animation du test qui aide involontairement celui qui serait perdu.

| Indicateur | Cible initiale (hypothèse) |
|---|---|
| Compréhension des deux flancs et caisses | < 60 s sans tutoriel oral |
| Premier affrontement | < 15 s |
| Fréquence des naufrages | Assez de points pour rythmer la manche, pas de cible définitive |
| Temps hors contrôle | Minimal ; aucun blocage subi durablement |
| Lisibilité | Le joueur identifie son bateau, les menaces et les causes de naufrage |
| Situations émergentes | Plusieurs incidents spontanés par manche après lot décor |
| Revanche | Au moins 3 joueurs sur 4 veulent rejouer spontanément |

Questions après la partie : « Quel moment t'a le plus surpris ou fait rire ? », « Qu'est-ce qui t'a semblé injuste ? », « Quel objet ou quelle arme aurais-tu voulu utiliser autrement ? », « Quel mode et quelle carte choisirais-tu spontanément ? », « Tu veux en refaire une ? ».

**Les anecdotes spécifiques comptent davantage qu'une note globale.** Les tests automatiques démontrent une stabilité mesurée ; ils ne prouvent pas que le jeu est amusant.

#### Journal de télémétrie local, anonyme

Par manche, noter graine, version, carte, mode, réglages, nombre d'humains/bots, temps avant rencontre, dégâts par arme et par source, dégâts reçus pendant protections, prises/remplacements de caisses, naufrages, cause et assistance, points, temps de contrôle perdu, temps immobilisé, événements de décor, fin de manche. Aucun compte externe requis. Les joueurs ne sont identifiés que par joueur 1–4, pas de données personnelles.

---

### 15. Feuille de route et critères de passage

| Priorité | Lot | Livrable/test de passage |
|---|---|---|
| P0 | Stabiliser et observer | Version actuelle archivée et lançable ; quatre manettes réelles ; vérification sur Windows ; session 1 réalisée |
| P0 | Combat plus nerveux | Délai de retour, mèche des barils, densité de naufrages et confort ; décision argumentée, réglages centralisés |
| P1 | Clarifier les règles | Cas limites, attribution, fins bornées, réapparition sûre, caisses ; tests ajoutés ; formats A/B |
| P1 | Chaos créatif I | [FAIT le 18/12, à valider en jouant] Barils poussables, inflammables et explosifs ; chaînes lisibles |
| P1 | Chaos créatif II | [FAIT le 18/12, à valider en jouant] Grappin physique, courant, bittes, ports de réparation |
| P2 | Carte vivante | [FAIT en partie : kraken automatique, ponts-levis sans blocage] Trancher le déclenchement du kraken ; équilibrer tailles et routes ; valider 3 cartes × 5 modes |
| P2 | Soirée | Formats définitifs par mode, transitions, choix d'équipes, bots et mode Soirée si positif |
| P2 | Finition | Audio, réglages, exports, accessibilité et tests prolongés |
| Plus tard | Extension | Nouvelles cartes, nouveaux modes, réseau, directeur d'événements à règles seulement si le jeu local est validé |

Le 18 décembre, Tanguy a choisi de faire les lots « Chaos créatif » avant le premier test humain. Le test reste la priorité suivante.

**Interdit avant la validation du lot de base :** nouvelle carte commerciale, nouvelles armes, réseau, progression, monétisation, chantier graphique massif, IA générative en partie. Les nouvelles interactions de décor sont la seule expansion de gameplay prioritaire après l'observation du prototype.

---

### 16. Consignes pour Claude Code et l'équipe de production

1. Lire la fiche du jeu actuel, cette V3 et le code ; émettre un état des lieux réel. Si une règle est proposée, ne pas la traiter comme déjà validée.
2. Demander l'arbitrage du commanditaire sur la V3 ; proposer les lots dans l'ordre ci-dessus. Après approbation, n'implémenter que le lot autorisé. Les réglages de playtest sont configurables et réversibles.
3. Conserver une version témoin du prototype et les résultats des tests précédents. Écrire un court plan, modifier les sources, tester, lancer effectivement le jeu, vérifier les exports qui peuvent l'être.
4. Ne pas réintroduire la chaloupe, l'abordage, la réserve de boulets V2 ou la tempête de dernier survivant par lecture d'un ancien document. Ne pas remplacer un élément graphique validé sans raison.
5. À chaque fin de lot : comment lancer par double-clic ; ce qui change ; ce qui est effectivement testé ; ce qui reste non vérifié ; nouvelles valeurs exactes ; questions ouvertes ; capture de l'état réel. Mettre à jour une fiche d'état réel et un journal de décisions.
6. Ne jamais publier en ligne, acheter un asset, engager un service payant ou télécharger un gros outil sans accord.
7. Aucun résultat de playtest inventé, aucune mesure déduite d'un rendu, aucune annonce de lancement Windows si non exécuté sur Windows. Ne pas chercher à augmenter le nombre de fonctionnalités ou de tests pour masquer une absence de validation utilisateur.

#### Décisions

Prises par Tanguy le 18 décembre :
- La V3 est adoptée comme référence, adaptée au jeu réel.
- La chaloupe est supprimée ; le retour se fait en 3 s (1 s à tester).
- Le Bassin revient dans le menu.
- Barils, grappin physique, courant, bittes et ports de réparation sont faits avant le test humain.
- Les barils ont une mèche de 2 s.
- Le kraken frappe de lui-même, et aussi quand on tire sur un de ses points sensibles.

Encore à trancher :
- Les formats définitifs, à partir des comparaisons. Le mode Soirée viendra seulement ensuite.

**La réussite de Maelstrom se mesure au nombre de moments dont les joueurs se rappellent, pas au nombre de systèmes que le jeu contient.**

---

#### Source et limites

Adaptation : Claude, le 18 décembre 2026, d'après le code, la fiche et les tests du projet ; chaque valeur marquée [ACQUIS] a été vérifiée dans le code. Source de la proposition : *Maelstrom-documentation-pour-GPT.md* (18 décembre 2026), fiche de l'état réel, fiche DA, journal, bible V2 et prompt initial ; audit de conception associé. La fiche de l'état réel prime en cas de contradiction historique. Aucun lancement du jeu, examen du code source ni test humain n'a été réalisé pour rédiger cette proposition. Toutes les valeurs nouvelles sont des hypothèses ou règles proposées, non des résultats validés.


---

# PARTIE 3 — Le journal de développement (docs/JOURNAL.md)

## Journal de décisions

### 15 décembre 2026 — sous-étape 1a

**Décisions prises seul**
- **Rendu « Compatibilité » (OpenGL) dès le départ**, plutôt que le rendu avancé de Godot : c'est le seul qui s'exporte sur le web. Mieux vaut le savoir tout de suite que réécrire l'éclairage plus tard.
- **Simulation maison, sans le moteur physique de Godot** : navires en capsules, îlots en rectangles, résolution des collisions en deux passes. Résultat identique d'une machine à l'autre, ce qu'exigera le jeu en ligne.
- **Tir automatique en maintenant la gâchette** : un débutant tient la gâchette et la bordée part dès que le canon est prêt.
- **Les boulets héritent de la moitié de la vitesse du navire** : tirer en avançant reste naturel.
- **Virage plus lent à l'arrêt** (55 % de la vitesse de virage), pour qu'on ne pivote pas sur place comme une toupie.
- **Éperonnage : les deux navires prennent les mêmes dégâts.** Plus simple ; à revoir si le test montre qu'éperonner de face n'a aucun intérêt.
- **Pas de dégâts contre les quais et les îlots**, seulement un rebond.
- **Au naufrage (1a seulement)**, retour au coin de départ après 3 s, protégé 2 s. La chaloupe remplacera cela en 1c.
- **Cibles d'entraînement** : six bouées qu'on peut pousser et couler (deux bordées), qui reviennent après 3 s. Elles préfigurent les barils de 1b.
- **Cartouches des joueurs en bas d'écran**, pas dans les coins, pour ne pas cacher les coins de départ.
- **Sons fabriqués par le programme** (aucun fichier son) : placeholders sans souci de licence.
- **Secousses de caméra** : aucune pour l'instant, donc rien à désactiver.

**Questions pour Tanguy** : aucune bloquante.

**Commandes réellement exécutées**
- `Godot --headless --path . -s res://tests/run_tests.gd` → 23 réussis, 0 échoué.
- `tests/capture.sh captures/1a-demo.png` → jeu lancé avec quatre navires automatiques, capture enregistrée.

### 15 décembre 2026 — essai d'export (fin de 1a)

Modèles d'export officiels Godot 4.7.2 téléchargés avec l'accord de Tanguy (archive de 1,28 Go depuis la page GitHub de Godot). Seuls les modèles Web et macOS sont installés (environ 220 Mo), l'archive a été supprimée.

**Version web** (`build/web`, environ 40 Mo, mono-thread : compatible avec un hébergement statique de type GitHub Pages)
- Vérifié dans le navigateur intégré (Chromium, WebGL 2) : le jeu se lance sans erreur, l'arène s'affiche comme sur Mac, un joueur clavier rejoint et pilote.
- Corrigé : les symboles ● ▲ ■ ◯ ◀ ▶ s'affichaient en carrés vides, faute de police. Remplacés par des mots (« Rouge · boule ») et < >.
- **Non vérifié** : les manettes dans le navigateur (l'API des manettes est bien présente, mais aucune manette n'était branchée pour l'essai), les performances sur une machine modeste, Safari et Firefox. Dans un navigateur, une manette n'apparaît qu'après un premier appui sur l'un de ses boutons.
- Rien n'a été publié en ligne.

**Application Mac autonome** (`build/mac/Maelstrom.app`, 162 Mo, Intel et Apple Silicon ; `build/Maelstrom-1a-mac.zip` pour l'envoi)
- Vérifié : elle se lance sur ce Mac sans Godot.
- Signature « ad hoc » seulement, sans notarisation Apple : sur le Mac d'un testeur, il faudra faire clic droit > Ouvrir la première fois (ou Réglages Système > Confidentialité > « Ouvrir quand même »). Une notarisation demanderait un compte développeur Apple payant.
- Réglage ajouté : compression de textures ETC2/ASTC, exigée par Godot pour l'export Mac universel.

### 15 décembre 2026 — habillage et arène type (retour de Tanguy : « graphismes et cartes trop simplistes »)

**Arbitrages de Tanguy** : utiliser un pack gratuit et soigner la mise en scène ; construire une arène type exemplaire avant d'en faire d'autres.

**Fait**
- **Pack « Pirate Kit » de Kenney** (70 modèles 3D, licence CC0 / domaine public, crédit facultatif) dans `assets/kenney_pirate/`, licence jointe. Modèles de travail, à remplacer par notre direction artistique.
- **Navires** : modèle `ship-medium` réduit à 3,2 unités ; voiles recolorées à la couleur du joueur (bande blanche de la palette repeinte à la volée) ; marque de laiton en haut du mât (boule, pointe, cube, anneau) pour les daltoniens ; anneau de couleur sur l'eau. Rayon de collision porté à 0,68 pour coller à la coque visible.
- **Bassin redessiné** : obstacles ronds en plus des rectangles, ce qui permet des côtes irrégulières. Fort et remparts au nord, plage et palmiers au sud, rivages rocheux à l'est et à l'ouest ; deux îlots à tour de guet faits de quatre disques chacun ; deux épaves échouées qui créent des chenaux ; deux récifs près du centre ; quatre avancées rocheuses ; jetée de pierre et ponton de bois. Tout reste symétrique par rapport au centre (testé).
- **Ce qu'on voit est ce qui bloque** : chaque décor suit exactement son disque ou son rectangle de collision.
- **Eau** : hauts-fonds clairs et liseré d'écume le long de toutes les côtes, calculés à partir d'une carte des distances au rivage.
- **Caméra** inclinée à 50° au lieu de 60° : on voit le relief (tours, palmiers, épaves) sans perdre la lecture du bassin. Cibles d'entraînement : caisses flottantes.

**Vérifié** : 27 tests réussis (dont plan de l'arène, symétrie, départs dégagés, tir bloqué par un îlot et touché sans obstacle) ; jeu lancé avec quatre navires automatiques ; version web relancée dans le navigateur (voiles colorées comprises, aucune erreur) ; application Mac reconstruite.

**À surveiller au test** : les navires sont petits à l'écran (arène de 64 × 36 entièrement visible). Si on les juge trop petits, deux leviers : réduire l'arène ou grossir les navires.

### 15 décembre 2026 — passe « party game » après la revue visuelle de GPT (6/10)

- Eau : bleu profond, lagon discret près des côtes, petites vagues, écume fine et irrégulière ; bruit lu dans une texture précalculée (le bruit calculé à la volée faisait tomber le jeu à quelques images par seconde).
- Tanguy : « le côté néon est affligeant » → palette désaturée (réglage global de saturation 0,78), lagon et écume ternis, herbe et sable moins vifs. Règle retenue : jamais de couleurs fluo, sauf les couleurs des joueurs.
- Navires agrandis à l'écran d'environ 25 % (plus trapus), collisions inchangées ; voiles plus franches, symbole de mât plus gros, anneau plus épais.
- Rectangle cassé : avancées de côte en collision (dunes au sud, bastions à canon au nord, rochers à l'est et à l'ouest), toujours symétriques ; caméra resserrée sur le bassin.
- Personnalité : statue du Capitaine au bout de la jetée, canard géant à chapeau de pirate sur la plage, taverne, chasse au trésor, navire mis au sec, tours à drapeau pirate, canons sur le quai.
- Spectacle : éclair, boule de feu, grosse fumée, planches projetées en cloche, tonneaux et caisses qui flottent après un naufrage, navire qui se couche, feu à bord sous 30 % de coque, secousse de caméra.
- Cartouches redessinés : médaillon couleur + symbole, coque en cinq segments, deux canons qui se remplissent, grappin grisé.
- Perfs : ~95 images/s sur le Mac de travail ; ~38 images/s dans le panneau navigateur intégré (à mesurer sur une machine modeste).
- Manque, faute de modèles : portraits de capitaines, squelettes, animaux, voiles déchirées, équipages animés. À traiter avec la vraie direction artistique.

### 15 décembre 2026 — terrain et lumière (choix de Tanguy : « Terrain et lumière d'abord »)

- **Terrain modelé** (`arena_terrain.gd`) : une seule surface calculée à partir des obstacles ; le rivage (hauteur 0) suit exactement les collisions. Profils par zone : plage en pente douce qui passe à l'herbe, falaises abruptes qui s'abaissent vers la plage, îles bombées sable puis herbe, bancs de sable sous les épaves. Couleurs par sommet (sable mouillé, sable, herbe, roche sur les pentes). Le quai, la jetée et les bastions restent en maçonnerie.
- **Lumière de fin d'après-midi** : soleil chaud et rasant, ombres longues et adoucies, ambiance bleutée.
- **Ombrage en aplats** (toon) et **fin contour sombre** sur tous les modèles : aspect « jouet », meilleure lecture des navires.
- Perfs : ~115 images/s sur le Mac de travail, 60 images/s dans le navigateur intégré (plafond de l'écran).
- Restent génériques : les modèles Kenney (palmiers vert menthe, rochers), la statue et le canard en formes simples. Prochaine marche : planche de style et modèles faits pour nous.

### 16 déc. — Rendu complet et caméra vivante
- Ordinateur en rendu complet (Forward+) : occlusion ambiante, halo des explosions, flou « maquette » en haut et en bas de l'écran. Le web reste en rendu léger (réglage par plateforme), sans erreur.
- Caméra qui cadre les navires : elle se rapproche quand ils se regroupent, recule quand ils s'écartent, sans dépasser la vue d'ensemble.
- Eau un peu éclaircie pour le nouveau rendu. 120 images/s sur Mac (plafond de l'écran).
- Socle en bois écarté : avec la caméra vivante, les bords de la maquette ne sont jamais à l'écran.
- Captures : fenêtre rangée dans un coin de l'écran (macOS ne dessine pas une fenêtre entièrement cachée).

### 16 déc. — Peinture commune
- Un seul matériau pour tout le décor et les navires (scripts/view/toy_shader.gd) : couleurs des packs ramenées dans la palette de la planche, lumière en deux aplats, liseré chaud, contour d'épaisseur constante à l'écran.
- Couleurs des joueurs alignées sur la planche (#D9483B, #3B7DD8, #E8B82E, #3E9A5E).
- Reste : le fort du nord (Kenney) à remplacer par un modèle sur mesure.

### 16 déc. — Direction « diorama arcade »
- Caméra en perspective, inclinée à 53°, objectif serré (32°) : on voit la hauteur des tours, des voiles et des murailles.
- Plus de contour noir : le volume se lit par l'occlusion, les ombres franches et l'écume.
- Soleil #FFF2D6 haut et à 45°, lumière du ciel bleutée (ombres bleu-violet).
- Palette de la fiche : eau #0B5D7A → #1CA3A8, écume #F4FAFC, sable chaud, pierre chaude au lieu du blanc, bois #7A4B2A, végétation #4A8C3F ; fer et laiton métalliques.
- Écarté : arène « archipel organique » (le bassin du port est un choix de la bible), canons « 2 par flanc » (la bordée tire 3 boulets).

### 16 déc. — Objets de la fiche, faits maison
- Navire joueur trapu : un grand mât à hune, voile bombée rayée crème et couleur du joueur, voile d'étai, canons surdimensionnés, château arrière, lanterne et figure de proue dorées.
- Tours, rochers, ponton, caisses flottantes, épave enserrée par trois tentacules qui se balancent, remparts et porte du fort : tout en formes chanfreinées à facettes (scripts/view/diorama_models.gd). Le fort Kenney qui jurait a disparu.
- Fiche : docs/direction-artistique/fiche-objets.md.

### Ajustements : falaises, palmiers, buissons faits maison (16 déc.)
- Les falaises est/ouest (Quaternius, grises et anguleuses) deviennent des grappes de rochers chauds coiffés d'herbe, dans le style facetté des autres objets.
- Palmiers faits maison : tronc courbe en anneaux, sept palmes pliées en V, noix de coco ; la couronne se balance doucement.
- Les plantes turquoise (Kenney) sont remplacées par des buissons ronds dans les verts de la fiche ; buissons épars sur l'herbe des côtés.
- Herbe un peu assombrie. 27 tests passent, ~100-110 images/s.

### Le bateau qui parle : voile, gîte, fanion (16 déc.)
- Règle retenue avec Tanguy : n'animer que ce qui renseigne le joueur. Pas d'équipage animé (illisible vu de haut, brouille la silhouette).
- Voile : presque plate et frémissante à l'arrêt, elle se bombe avec la vitesse ; les vergues s'orientent un peu dans les virages.
- Gîte plus marquée dans les virages, d'autant plus qu'on va vite ; la proue se lève à l'accélération et plonge au freinage.
- Fanion de tête de mât : pend à l'arrêt, flotte vers l'arrière et claque plus vite en pleine course, s'écarte dans les virages.
- Outil : `--clip=N` enregistre N images successives (avec `--fixed-fps 30`) pour monter une courte vidéo.

### Dégâts visibles sur le navire (16 déc.)
- Quatre paliers (tous les 20 % de coque perdue) : brèche noire au plat-bord avec échardes, brûlure et planche cassée sur le pont.
- La coque noircit palier après palier (matériau propre à chaque navire).
- La voile se troue (carreaux de toile retirés), puis s'effiloche en bas et pend de travers aux deux derniers paliers.
- Le navire s'enfonce et donne de la bande à mesure qu'il s'abîme ; fumée sous 60 %, feu sous 30 % (déjà là).
- Planche de contrôle : `tests/damage_board.gd` (cinq navires de neuf à presque coulé).

### Zones de tir retirées (16 déc.)
- Décision de Tanguy : plus de bandes colorées de part et d'autre du navire. Le rechargement reste rapide (1,5 s) sans être matérialisé sur l'eau.
- Les petites icônes de canons des cartes joueurs (en bas) montrent encore l'état de chaque flanc.

### La Baie du Kraken (16 déc.)
- Demande de Tanguy : une carte trois fois plus grande, à l'identité forte. Univers choisi : la Baie du Kraken.
- 110 × 62 (≈ 3 fois la surface du Bassin d'essai, 64 × 36). Devient l'arène par défaut ; `--arena=bassin` rend l'ancienne.
- Au centre, la tête du kraken (île), deux grands yeux dorés qui suivent le navire le plus proche et clignent.
- Six bras en arches : on passe dessous, seuls les pieds posés dans l'eau bloquent ; les pointes se dressent en spirale et ondulent.
- Récifs-ventouses, deux paires d'îles (une tour de guet), une épave prise dans un bras, côte découpée aux coins arrondis.
- Falaises mauves au nord, à l'est et à l'ouest ; plage du sud avec palmiers et barques ; grands tentacules qui sortent de la terre au loin.
- Couleurs du kraken assourdies (prune, ventre rose pâle), matières unies pour un rendu identique sur Mac et sur le web.
- 10 caisses d'entraînement ; la démo tourne en ellipse proportionnelle à la carte.
- À surveiller : un navire sous une arche est caché quelques instants ; les joueurs sont plus petits à l'écran quand ils s'écartent.

### Bots (16 déc.)
- Demande de Tanguy : jouer contre l'ordinateur. Dès qu'un joueur entre (A ou Entrée), l'ordinateur prend les places libres ; un nouveau joueur remplace un bot. `--sans-bots` pour jouer seul.
- Le bot produit les mêmes commandes qu'un joueur (stick + gâchettes), sans information cachée : il choisit une proie, s'approche de flanc, tourne autour, tire quand elle est dans l'axe d'un flanc chargé (avec un peu d'anticipation et d'imprécision), contourne obstacles et bords, recule en braquant s'il est coincé.
- La démo (`--demo`) fait maintenant s'affronter quatre bots.
- Contrôle sans affichage : `tests/bot_check.gd` (90 s simulées : ~100 bordées, 9 à 12 navires coulés, moins de 3 % du temps à l'arrêt).

### Armes et recoins (16 déc.)
- Demande de Tanguy : « il manque les nombreuses armes et plus de recoins dans la carte ». Armes de la bible, section 4, toutes en place :
  - réserve de boulets (15, bordée 3, mine 5, +1 toutes les 1,3 s) et caisses de boulets (retour en 12 s) ;
  - grappin (A / K) : navire tiré vers le lanceur, ou ancrage sur pieds du kraken et petits rochers (pivot) ; casse à 3 s, 14 u ou derrière un obstacle ; deux câbles au plus par cible ;
  - mines (B / I) : armement 1 s, explosion pour tous, réaction en chaîne, un boulet les fait sauter, deux par joueur ;
  - éperon : l'attaquant (proue dans le flanc) prend un tiers des dégâts ;
  - objets (X / O), tonneaux qui reviennent en 15 s : flammes 6 s et réparation (immédiats), vitesse 3 s et bouclier 4 s (gardés).
- Cartouche : réserve en petits boulets, grappin qui s'éclaire, objet ou effet en cours avec son temps.
- Baie du Kraken : quatre criques à jetées recourbées (caisse de boulets au fond, une près de chaque départ), deux chenaux entre murs de récifs, objets au creux des bras du kraken. Récifs à la roche du kraken.
- Bots : grappin, mines quand on les colle, objets, flammes au plus près, éperon à sec, détour par les caisses (par l'entrée des criques).

### Caisses d'armes (16 déc.)
- Demande de Tanguy : « il faut aussi les caisses d'armes ». Partage : tonneaux = bonus (réparation, vitesse, bouclier) ; caisses d'armes = armes spéciales sur X / O (flammes, mortier ×3, boulets ramés 8 s). Retour des caisses en 18 s.
- Mortier : obus en cloche droit devant (15 u, 1,1 s de vol), cercle de chute visible, 28 dégâts au centre, fait sauter les mines. Boulets ramés : la cible touchée va moitié moins vite pendant 2,5 s (chaîne autour d'elle).
- Baie : quatre chenaux de récifs (un par coin), élargis (le premier jet était infranchissable), caisse d'armes au milieu.
- Bots : nouvel évitement par caps candidats (plus de blocage long mesuré) ; ils vont chercher les caisses et se servent des trois armes.

### Versions à partager (16 déc.)
- `Maelstrom-mac.zip` (jeu + LISEZ-MOI) et `Maelstrom-windows.zip` (Maelstrom.exe, bibliothèque Effekseer, LISEZ-MOI), à la racine, hors git.
- Modèle d'export Windows 64 bits téléchargé avec l'accord de Tanguy : seul ce fichier (109 Mo) a été extrait de l'archive officielle Godot 4.7.2 par requêtes partielles, somme de contrôle vérifiée. Préréglage « Windows » ajouté (pck intégré à l'exe).
- Version Windows non essayée sur un PC.

### Modes de jeu : socle et Équipes (17 déc.)
- Proposition validée par Tanguy : socle commun (manche de 3 min, scores, victoire, choix du mode), puis Chacun pour soi et Équipes ; ensuite Roi de la colline, Course, Capture du drapeau (grisés « bientôt » dans le menu).
- Menu au lancement, la baie tourne derrière avec quatre bots ; celui qui choisit le mode entre aussitôt, l'ordinateur prend les autres places. « Changer de mode » dans la pause et sur l'écran de victoire.
- Chacun pour soi : premier à 10 naufrages infligés, sinon le meilleur au bout du temps ; égalité = prolongation, le prochain naufrage gagne. Se couler soi-même ne rapporte rien.
- Équipes : nord (Rouge, Orange) contre sud (Bleu, Turquoise), premier camp à 15 ; tir ami à 50 %, sans point. Bots : ne visent pas les équipiers, retiennent la bordée si un équipier est dans la ligne.
- 8 nouveaux tests (35 en tout). Partie de bots en équipes : 5 à 2 au bout des 3 min, aucun équipier coulé.
- Options : `--mode=ffa|equipes` (sans menu), `--chrono=S`.

### Roi de la colline : « L'Œil du kraken » (17 déc.)
- Cercle doré de 6,5 u (pupille fendue dessinée sur l'eau, colonne de lumière légère) ; seul dedans = 1 point par seconde ; à plusieurs = disputé, personne ne marque. Il glisse vers une nouvelle place toutes les 30 s ; la place suivante clignote 6 s avant. Premier à 60 s, sinon le meilleur au bout des 3 min (prolongation en cas d'égalité). Les naufrages ne rapportent rien.
- Six places dans la Baie, par paires symétriques (même distance pour tous les départs).
- Couleur du cercle : celle du joueur qui le tient, blanc clignotant quand il est disputé.
- Bots : rejoignent l'Œil, y tournent en rond, se battent quand il est disputé, partent vers la place suivante juste avant qu'il bouge.
- 3 nouveaux tests (38 en tout). Partie de bots : Œil tenu 53 % du temps, disputé 33 %, vainqueur à 57 s.

### Course : « Le tour du kraken » (17 déc.)
- Huit portes de bouées autour de la tête du kraken, dans le sens des aiguilles d'une montre ; deux passent sous les arches des bras. Circuit symétrique par rapport au centre. Une porte ne compte que franchie dans l'ordre et dans le bon sens (croisement du segment entre les deux bouées).
- Départ sur une grille de quatre places derrière la ligne d'arrivée (bouées blanches, drapeaux à damier), compte à rebours de 3 s pendant lequel personne ne bouge ni ne tire, puis « PARTEZ ! ».
- 5 tours pour gagner (3 tours bouclés en ~1 min par les bots : trop court), 4 min au plus, sinon le plus avancé gagne. Armes permises ; un navire coulé repart de la dernière porte passée, tourné vers la suivante.
- Affichage : flèche de la couleur du joueur devant son navire, vers sa prochaine porte ; lignes de flotteurs rouges et blancs entre les bouées ; rang dans le médaillon du cartouche ; bandeau « Rouge en tête · tour 2 / 5 » ; écran de fin avec tours et portes de chacun.
- Bots : visent le point de la porte qui coupe vers la suivante, ne se détournent que pour une caisse toute proche, utilisent la vitesse en ligne droite ; ils tirent toujours sur qui passe à portée.
- 7 nouveaux tests (45 en tout). Courses de bots : 111 s et 129 s dans la Baie, arrivées serrées. Également un tracé de 6 portes dans le Bassin d'essai.

### Capture du drapeau : « Coffres volés » (17 déc.)
- Rouges (nord : Rouge, Orange) contre bleus (sud : Bleu, Turquoise). Chaque coffre dort au fond d'une crique de son camp, dans un cercle de sa couleur ; une colonne de lumière le signale de loin.
- On touche le coffre adverse pour l'emporter (il tourne sur le pont du porteur) ; on le rapporte dans son propre cercle : un point. Pas besoin que son propre coffre soit chez soi (règle la plus simple).
- Le porteur va à 85 % de sa vitesse et ne peut pas se servir de ses objets (canons, grappin et mines restent). Coulé, il lâche le coffre à l'eau ; un équipier qui le touche le renvoie chez lui, un adversaire le reprend ; sinon il rentre seul en 20 s (cercle blanc qui se resserre).
- Premiers à 3 coffres, sinon les meilleurs au bout de 5 min ; égalité : le prochain coffre gagne. Les naufrages ne rapportent rien.
- Flèche de couleur : vers le coffre adverse, vers son propre coffre s'il est volé ou à l'eau, vers chez soi quand on porte.
- Bots : places 0 et 1 attaquent (volent, escortent le porteur), 2 et 3 gardent l'entrée de leur crique. Nouveau : BotNav, quadrillage de points d'eau libre tous les 4 u et plus court chemin, pour sortir des criques et contourner les jetées (avant, les attaquants restaient coincés contre leur propre crique).
- 9 nouveaux tests (54 en tout). Manches de bots dans la Baie : 248 et 265 s, 3 à 1, une douzaine de vols, une vingtaine de naufrages.

### Deuxième carte : le Port de contrebande (17 déc.)
- Demande de Tanguy : une autre carte, « très différente ». Choix parmi quatre univers : Port de contrebande.
- Tout l'inverse de la Baie du Kraken : une ville serrée de pâtés de maisons sur quais de pierre, des canaux de 6,5 à 7 m, quatre culs-de-sac au nord et quatre au sud, des ponts en dos d'âne sous lesquels on passe, et au milieu le Grand Bassin (44 × 26) avec la Douane et son phare rayé, deux pontons, quatre faisceaux de pieux. 100 × 58, symétrie centrale.
- Les cinq modes y ont leur place : portes de course qui ferment chaque canal (arrivée juste après un pont), six places de l'Œil, coffres au fond de deux culs-de-sac opposés sous un pont, caisses de boulets et d'armes au fond des culs-de-sac.
- Maisons faites maison (PortModels) : basses, toits à rangs de tuiles ou d'ardoise, pignons sur rue pour les étroites, volets colorés, fenêtres parfois allumées, cheminées. Lanternes aux coins des quais, grues sur les quais du Bassin. Lumière d'heure dorée, eau de port vert-bleu.
- Bots : le calcul de chemin (BotNav) sert maintenant dans tous les modes dès que le but est caché derrière un quai. Partie de 90 s dans le port : 1 à 3 % du temps à l'arrêt ; une manche complète dans chaque mode se termine normalement (tests/mode_check.gd).
- Menu : bouton « Carte » au-dessus des modes ; la partie de démonstration change de carte derrière. Option d'essai `--changer-carte`.

### Navires visibles à travers le décor (17 déc.)
- Problème vu dans le port : un navire disparaît derrière une rangée de maisons ou sous un pont.
- Silhouette : quand un pâté de maisons ou un pont se trouve juste au sud du navire (la caméra regarde vers le nord), la coque et le cercle se redessinent en couleur du joueur, mais seulement sur la partie cachée (test de profondeur inversé + stencil pour que le navire ne se masque pas lui-même). Apparition et disparition en douceur.
- Version navigateur (rendu Compatibilité, sans stencil) : seul le cercle passe par-dessus le décor.
- Nom du joueur au-dessus du mât pendant 3 s à l'entrée en jeu et après chaque naufrage.

### Pont-levis (17 déc.)
- Idée validée par Tanguy : donner au port sa propre façon de jouer.
- Les ponts des canaux de l'ouest et de l'est (x ±35 à ±42, y ∓9) deviennent des ponts-levis à deux volées de bois, avec un portique, des chaînes et des lanternes rouges. Levés pendant 24 s, ils laissent passer. La cloche sonne 4 s avant la descente, puis ils se baissent en 2,5 s. Baissés pendant 16 s, ils ferment le passage nord-sud par les côtés : il faut passer par le Grand Bassin. Ils se relèvent ensuite en 2,5 s.
- Simulation : `solid_rects` (îles + ponts baissés) sert à toutes les collisions (navires, boulets, objets flottants, ligne de visée). Le canal est fermé dès que le tablier est à mi-course. En course, les ponts restent levés, parce que les portes de bouées passent par ces canaux.
- Bots : BotNav reçoit les ponts baissés et coupe les liens qui les traversent. mode_check sur le port : tous les modes se terminent, 1 à 2 % du temps à l'arrêt.
- Annonces sous le bandeau, son de cloche et grincement de la manœuvre (synthétisés). 7 tests.
- Réglages dans GameConfig, groupe « Pont-levis ».

### Flammes refaites (17 déc.)
- Demande de Tanguy : « améliore les graphismes des flammes ». Avant, les flammes étaient des cônes orange plats et semi-transparents, qui faisaient des taches.
- Nouveau module FlameFx (scripts/view/flame_fx.gd). Les flammes sont des particules à facettes, comme le reste du diorama. Leur couleur suit une rampe : cœur blanc-jaune qui dépasse le seuil du halo (il brille), puis jaune, orange, rouge sombre et fumée brune. Une lumière orange qui vacille éclaire l'eau et les coques.
- Lance-flammes : traits de feu étirés dans le sens de la vitesse, avec un cœur chaud et un corps qui gonfle et vire au rouge. Les particules vivent dans le monde : le jet traîne quand le navire tourne. Ajout d'une buse de fer qui rougeoie.
- Feu grégeois et huile qui brûle : braises sur l'eau, langues de feu qui montent, fumée brune.
- Navire qui brûle et coque presque perdue : flammes sur le pont.
- Option de capture `--vitrine-feu` : les navires restent immobiles dans le Bassin pour montrer tous les feux.

### Nouvelle interface : bois verni, laiton, parchemin (17 déc.)
- Demande de Tanguy : « comment améliorer l'interface ». Maquettes validées sur la page d'aperçus, puis « applique-le ».
- Polices Google Fonts (licence OFL, dans assets/fonts avec leurs licences) : Pirata One pour les titres, Alegreya Sans pour le reste. Thème commun dans scripts/ui/ui_theme.gd (planches de bois, plaques de parchemin, bouton doré pour la sélection, pastilles de boutons de manette).
- Menu en deux pages. « Monter à bord » : chacun appuie sur A (Entrée au clavier) et son capitaine apparaît avec « Prêt ! » ; B pour redescendre ; Start, A encore ou Entrée pour passer à la suite. « Où se bat-on ? » : les deux cartes en grandes images, cinq tuiles de mode à icône, la règle du mode choisi sur un parchemin, l'équipage en haut à droite. B revient à l'équipage. L'équipage monte dans l'ordre des places au lancement de la manche.
- En partie : le bandeau noir et l'aide des touches disparaissent. Un médaillon de bois porte le chrono (et les scores des camps en équipes) ; les annonces passent sur un parchemin ; l'aide des commandes n'apparaît que 8 secondes au début. Cartouches plus grands : médaillon du capitaine, pièce d'or du score, coque en cinq planches, deux boulets de recharge, trois tuiles d'armes en parchemin.
- Ce qui arrive : le nom de l'arme ramassée monte au-dessus du navire, « +1 » doré à chaque naufrage, et un fil « qui a coulé qui » (avec l'arme) en haut à droite.
- Écran de fin : podium des capitaines, trois titres tirés de la manche (l'arme qui a le plus coulé, le pilleur d'épaves, toujours à l'eau), boutons Rejouer, Changer de carte, Menu.
- Pause en planche de bois, avec le rappel des commandes.
- Options de capture : `--sans-hud`, `--equipage=N`, `--ecran=modes`. Outil tools/portraits.gd pour rendre les capitaines en PNG.

### Le chaos du décor, après l'audit de GPT (18 déc.)

GPT a audité toute la documentation. Son reproche principal : le jeu a perdu le chaos promis par la bible. Les armes font des dégâts, mais le décor ne provoque rien. Tanguy a demandé d'améliorer le jeu tout de suite, sans attendre le test.

- **Barils de poudre** : les anciennes cibles d'entraînement sont devenues des barils. Un tir suffit à en faire sauter un, et l'explosion fait sauter les voisins, avec une mèche de 0,22 s entre chaque baril pour qu'on voie la chaîne. Dans le feu, la mèche dure 1,1 s. Dégâts : 30 au centre. Le naufrage est compté au tireur du premier baril. Un baril qui revient d'une explosion ou d'un grappin saute contre une coque. Les bots tirent sur un baril quand un ennemi est à côté.
- **Grappin** : le câble se raccourcit (5 unités par seconde) et tire la cible, qui garde la barre. Il peut aussi accrocher un baril pour le remorquer, puis le lâcher.
- **Soufre** : la barre s'affole, avec une oscillation et un virage 1,8 fois plus vif, au lieu de tourner en rond. **Fumée** : dispersion des tirs ramenée de 30° à 12°.
- **Kraken** : dans la Baie, il frappe de lui-même toutes les 14 s, là où les navires sont les plus serrés, après 2 s de bulles. Le fil de la partie affiche « Le kraken ».
- **Bassin d'essai** de retour au menu, à côté des deux autres cartes.
- **Objectifs** : 7 naufrages en chacun pour soi, 8 en équipes. Mesure sur 18 parties de 3 minutes entre bots : 8 à 16 naufrages par partie, 2 à 7 pour le meilleur joueur, 2 à 8 pour un camp.
- **Tests** : 99 réussis. Ceux du grappin et du soufre ont été réécrits pour les nouvelles règles, et des tests ont été ajoutés pour les barils (chaîne, attribution, retour, mèche dans le feu) et pour le kraken.

### Courant, bittes d'amarrage, ports de réparation (18 déc.)

Demande de Tanguy : ajouter le courant et les points d'amarrage de la bible, et des ports où l'on se répare lentement en restant vulnérable.

- **Courant** : boucles fermées dans l'ArenaDef. Le maelström autour du kraken (2,6 u/s), le tour des canaux du port (1,8 u/s) et une boucle en diagonale dans le Bassin (2,0 u/s). La dérive est ajoutée à la position de tout ce qui flotte, sans toucher à la barre. À l'écran, des traînées d'écume (MultiMesh) filent dans le sens du courant.
- **Bittes d'amarrage** : des rochers de type « bitte » (rayon 0,45), donc aussi des points d'ancrage pour le grappin. Sans arme d'avant, A lance une amarre à 7,5 u au plus, et le navire pivote 2,5 s. Dans le port, elles sont plantées sur les angles des quais, et l'amarre passe au-dessus du dernier mètre de quai.
- **Ports de réparation** : 2,5 PV/s à moins de 3 u/s, sans protection. L'annonce « Réparation au port » n'apparaît que quand la réparation commence. Les bots abîmés y vont quand personne n'est tout près.
- **Mesure entre bots** (18 parties de 3 min) : 8 à 16 naufrages, 2 à 24 amarres et 0 à 57 points de coque réparés au port par partie. Toutes les parties vont à leur terme.
- **Tests** : 106 réussis (courant, amarre, port).
- GPT a envoyé une bible V3, rangée dans docs/archives/BIBLE-V3-GPT-original.md. Elle n'était pas encore adoptée : elle a été écrite avant les ajouts du jour et reprend l'erreur sur la protection de 3 s.

### Bible V3 adoptée (18 déc.)

Tanguy a demandé d'adapter la bible V3 de GPT pour en faire la référence. Elle est dans docs/BIBLE.md. Le texte original de GPT et l'ancienne bible V2 sont dans docs/archives, avec le prompt et le plan de l'étape 1.

- **La comparaison des protections après touche est retirée.** Le jeu n'a pas de protection globale après une touche : c'était l'erreur de la fiche dont GPT était parti.
- **Passent en [ACQUIS], avec les valeurs du code** : barils, grappin physique, courant, bittes, ports de réparation (nouvelle section), kraken automatique, pont-levis qui repousse, objectifs 7 et 8, Bassin dans le menu.
- **Deux points [À TRANCHER] pour Tanguy** : la mèche des barils (immédiate ou 2 s), et le déclenchement du kraken (automatique, par un tir, ou les deux).
- **Ajouts** : deux situations de référence (le port de réparation guetté, la sortie du maelström à l'amarre). Le premier test compare le retour à 3 s ou 1 s et la mèche des barils.

### Mèche de 2 s pour les barils (18 déc.)

Tanguy a tranché : un tir ou le feu allume la mèche d'un baril pour 2 s. Pris dans une explosion, un baril saute 0,35 s plus tard. Pendant la mèche, l'étincelle clignote de plus en plus vite, le baril tremble, et un cercle rouge de la portée de l'explosion apparaît sur l'eau, de plus en plus net. Une mèche allumée garde son auteur, même si un autre pousse ou remorque le baril. Les bots s'éloignent d'un baril allumé. 109 tests. Bible et fiche à jour.

### Grappin : câble visible et bots qui le gardent (18 déc.)

Signalé par la session « Ressources graphiques » : sur deux parties filmées, 3 grappins seulement, tous rompus en moins de 0,6 s, et un « petit bloc beige » à l'écran.

- **Le câble ne s'étirait plus** : look_at remettait l'échelle à 1, et il restait un bout de corde de 1 u devant la proue. La base est maintenant posée à la main. Le câble est goudronné, sombre et teinté de la couleur du joueur. Il part en arc au lancer (0,18 s), et le croc mord le bordage côté tireur.
- **Le croc** a quatre branches en fer sombre et un anneau de la couleur du joueur.
- **Bots** : ils lâchaient dès qu'une cible passait sur un flanc, après 0,8 s. Désormais, sur un navire, ils tirent au moins 1,2 s et lâchent quand la cible est sur un flanc dont le canon est prêt. Un baril, ils le remorquent jusqu'à la cible. Mesure sur 12 parties : les câbles tiennent 1 à 3 s (avant : 0,8 s pour la plupart).
- Option de capture --vitrine-grappin.

### Kraken : les deux (18 déc.)

Tanguy a tranché : la frappe automatique reste, et des points sensibles s'y ajoutent. Au bout des six bras brille un bulbe doré, avec un anneau sur l'eau. Un tir dessus fait frapper le kraken (alerte de 1,5 s) sur l'ennemi du tireur le plus proche du bras, à 16 u au plus. Le naufrage est crédité au tireur. Le bras dort ensuite 20 s : le bulbe s'éteint et l'anneau disparaît. Sans ennemi à portée, « Personne à portée » s'affiche et le bulbe reste éveillé. Les bots tirent sur les bulbes. Mesure : 1 à 6 réveils par partie de 3 min dans la Baie. 113 tests. La bible n'a plus de point à trancher.


---

# PARTIE 4 — La fiche des objets du décor (docs/direction-artistique/fiche-objets.md)

## Fiche objets — « diorama arcade » (16 déc.)

Retour de direction artistique reçu par Tanguy, appliqué dans `scripts/view/diorama_models.gd` et `toy_models.gd`.

- Formes trapues, arêtes chanfreinées, facettes nettes ; aucun contour noir.
- 1 unité = 1 mètre, pivot en bas au centre.

| Objet | Taille | Couleurs |
|---|---|---|
| Navire joueur | 2,2 × 4,2 × 3,8 ; un grand mât à hune, grande voile bombée, voile d'étai ; canons surdimensionnés (3 par flanc, décision de Tanguy) | coque #7A4B2A, laiton #F2B705, fer #2C2E33, voile crème #F5EFE6 rayée à la couleur du joueur |
| Tour | base 1,4, sommet 1,15, haut 3,2 ; 6 créneaux, canon pivotant, pierres en relief | pierre chaude, accents plus sombres |
| Rocher / récif | 3–4 blocs facettés inclinés, base sombre sous l'eau | sec #8F877B, mouillé #5C5852 |
| Ponton | pilotis irréguliers, planches espacées d'épaisseurs variées, 2 tonneaux, borne et corde | bois #8C5835, corde #D4B483 |
| Caisse flottante | 0,9 m, cadre en relief, planche en diagonale, coins dorés, de travers | bois #C98A4B |
| Épave et kraken | coque brisée inclinée, mât cassé, 3 tentacules en spirale qui se balancent, ventouses | bois pourri #594332, tentacule #7A286B, ventouses #D98CB3 |
| Remparts et porte | mur chaud, créneaux massifs, pierres en relief ; porte à deux tours | pierre chaude |

Écarté : arène « archipel organique » (le bassin du port reste l'arène de référence).

