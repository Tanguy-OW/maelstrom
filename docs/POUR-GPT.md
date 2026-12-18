# MAELSTROM — toute la documentation du jeu, en un seul fichier (18 décembre 2026)

Ce fichier rassemble toute la documentation écrite du jeu, pour la partager avec un relecteur extérieur.

## Comment le lire

- **Le jeu** : Maelstrom (nom de travail), un party game de combat naval en local, de 1 à 4 joueurs avec une manette chacun, sur un même écran. Il est fait avec Godot 4 pour Opening Worlds.
- **Ordre de priorité** : quand deux documents se contredisent, la fiche (partie 1) décrit le jeu tel qu'il existe aujourd'hui. Le journal (partie 3) raconte comment on y est arrivé. La bible (partie 4) décrit l'intention de départ ; une partie de son contenu est dépassée, et c'est signalé en tête de la bible.
- **Décisions récentes** :
  - **18 décembre 2026** : la chaloupe est abandonnée. Un joueur coulé revient en navire au bout de 3 secondes, au lieu de continuer en chaloupe.
  - **Pas encore tranché** : le format de jeu. Soit une manche de 3 minutes (le jeu actuel), soit des rounds courts joués au meilleur de cinq (ce que prévoit la bible).
- **Ce qui n'a jamais eu lieu** : aucun test avec de vrais joueurs. Tout a été vérifié avec des bots, 88 tests automatiques et des captures d'écran.
- **Audit précédent** : Gemini a déjà audité la fiche (17 décembre). Ses deux erreurs, corrigées depuis dans la fiche, étaient de croire que le fil « qui a coulé qui » n'existait pas, et qu'une partie en équipes n'avait pas de limite de temps.

- **Correction du 18 décembre** : la version précédente de ce fichier affirmait à tort qu'un navire touché était protégé 3 secondes. Ce n'est pas vrai : les 3 secondes ne protègent que contre un nouveau grappin ou un nouveau nuage de soufre. Seul le retour après un naufrage donne 2 secondes de protection totale.

## Sommaire
1. La fiche du jeu : l'état réel aujourd'hui
2. La fiche des objets du décor (direction artistique)
3. Le journal de développement, du 15 au 17 décembre
4. La bible du jeu : l'intention de départ, annotée
5. Le plan et le prompt de l'étape 1 : le cadrage initial de la production


---

# PARTIE 1 — La fiche du jeu (fichier docs/FICHE.md)

# Maelstrom — fiche du jeu (état au 18 décembre 2026)

Commanditaire : Opening Worlds. « Maelstrom » est un nom de travail.
Cette fiche décrit **le jeu tel qu'il existe aujourd'hui**, pas le jeu rêvé. La bible de conception (docs/BIBLE.md) décrit l'intention. Quand les deux divergent, la fiche le signale.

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
| Arme d'avant | A | K |
| Arme d'arrière | B | I |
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

## 5. Les armes : 3 places, 15 armes

Chaque navire a trois places d'armes. Une caisse donne une arme **tirée au hasard dans sa catégorie**. Cette arme dure environ 10 coups ou 10 secondes, puis la place redevient vide. La couleur et la forme de la caisse annoncent la catégorie.

- **Caisse rouge, en tonneau** (arme d'arrière, bouton B) :
  - **mines** : posées derrière soi, elles font de gros dégâts ;
  - **feu grégeois** : une traînée de flaques de feu, et on continue de brûler après les avoir traversées ;
  - **mur** : arrête les tirs venus de l'arrière, mais ralentit ;
  - **huile** : fait glisser, et s'embrase au contact du feu ;
  - **fumée** : ceux qui sont dedans tirent au hasard.
- **Caisse jaune, carrée** (flancs, gâchettes) :
  - **javelots** : un trait rapide et précis ;
  - **lance-flammes** : un jet continu à très courte portée ;
  - **bordées** : trois boulets en éventail, faibles, à longue portée ;
  - **boulets ramés** : faibles, ils ralentissent la cible ;
  - **mortier** : un obus en cloche ; un cercle montre où il tombe.
- **Caisse bleue, en pointe** (avant, bouton A) :
  - **bélier** : une charge à gros dégâts de proue, qui abîme aussi l'attaquant ;
  - **canon de proue** : un boulet droit devant ;
  - **grappin** : immobilise la cible, et le tireur, pendant quelques secondes ;
  - **soufre** : un baril lancé devant, dont le nuage fait tourner en rond ;
  - **appât à kraken** : il tombe, des bulles montent, puis un tentacule frappe tout le monde dans la zone.
- **Caisse blanche à croix verte** : elle répare la coque.

**Règles de combinaison** :
- l'huile s'enflamme au contact du feu grégeois ou du lance-flammes ;
- après un grappin ou du soufre, la cible ne peut plus en subir pendant un moment.

**Principe d'équilibrage** : aucune arme n'est plus forte que les autres. Chacune a un point fort et un point faible. Les caisses réapparaissent au bout de 12 s, et la caisse de réparation au bout de 20 s.

## 6. Les cinq modes

| Mode | Règle | Victoire |
|---|---|---|
| Chacun pour soi | tous contre tous | premier à 10 naufrages, sinon le meilleur au bout de 3 min ; en cas d'égalité, prolongation jusqu'au prochain naufrage |
| Équipes 2 contre 2 | le nord (rouge, orange) contre le sud (bleu, turquoise) ; les tirs sur un équipier font la moitié des dégâts | premier camp à 15 naufrages, sinon le meilleur camp au bout de 3 min |
| L'Œil du kraken (roi de la colline) | rester **seul** dans un cercle doré ; à plusieurs, il est disputé et personne ne marque ; il change de place toutes les 30 s, et sa prochaine place clignote avant | premier à 60 s de présence |
| Le tour du kraken (course) | 5 tours en passant des portes de bouées dans l'ordre, départ sur grille après « 3, 2, 1, Partez ! » ; une flèche montre la prochaine porte ; les armes restent ; un navire coulé repart de sa dernière porte | premier arrivé, 4 min au plus |
| Coffres volés (capture du drapeau) | rouges contre bleus ; on vole le coffre adverse au fond de son repaire et on le rapporte dans son propre cercle ; le porteur est plus lent et ne peut pas utiliser ses objets ; s'il coule, le coffre tombe à l'eau, un équipier qui le touche le renvoie chez lui, sinon il revient seul au bout de 20 s | premiers à 3 coffres, 5 min au plus |

## 7. Les cartes

- **Baie du Kraken** : la grande carte de référence, environ trois fois plus grande que l'arène d'essai.
  - Au centre dort un kraken géant. Sa tête est une île, et ses six bras sortent de l'eau en arches sous lesquelles on passe.
  - Il y a des chenaux de récifs, quatre criques de contrebandiers et des îles à palmiers.
- **Port de contrebande** : une ville de quais de pierre, sous une lumière de fin d'après-midi.
  - Ses canaux sont étroits, avec des culs-de-sac et des ponts en dos d'âne.
  - Au milieu s'ouvre le Grand Bassin, avec la Douane et son phare.
  - **Ponts-levis** : toutes les 24 s, la cloche sonne et des lanternes rouges clignotent. Les ponts des canaux de l'ouest et de l'est se baissent alors et ferment le passage pendant 16 s. En course, ils restent levés.
- **Bassin d'essai** : une petite arène d'entraînement. On ne peut plus la choisir depuis le menu.

## 8. Parcours d'une soirée (interface)

1. **Monter à bord** : chacun appuie sur A (ou Entrée au clavier), et son capitaine apparaît avec « Prêt ! ». B fait redescendre. Start (ou A une deuxième fois) passe à la suite. Les places libres seront prises par l'ordinateur.
2. **Où se bat-on ?** : on choisit l'une des deux cartes, présentées en grandes images, puis l'un des cinq modes, présentés en tuiles avec une icône. La règle du mode sélectionné s'affiche sur un parchemin. B ramène à l'écran précédent.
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

- **La chaloupe est abandonnée (décision de Tanguy, 18 décembre 2026).** La bible en faisait la signature : le joueur coulé continuait en chaloupe, poussait des barils et pouvait voler un navire à l'abordage. On garde le retour rapide en navire (3 s, peut-être 1 s après le test). La bible prévoit aussi des barils explosifs, du courant et des points d'amarrage : ils ne sont pas faits.
- **Format de partie** : la bible prévoit des rounds de 60 à 90 s, joués au meilleur de cinq. Le jeu fait une seule manche de 3 minutes, sans enchaînement ni score cumulé.
- **Aucun test avec de vrais joueurs** : tout a été vérifié avec des bots, des tests automatiques (88) et des captures d'écran. Il n'y a jamais eu de soirée de test à quatre manettes.
- **Windows** : la version n'a jamais été lancée sur un vrai PC.
- **Mac** : la version n'est pas signée par Apple. Il faut passer par « Ouvrir quand même » au premier lancement.
- **Réglages jamais mesurés** : nombre de tours de la course, cible de 15 naufrages en équipes, durées des armes, rythme des naufrages (2 à 4 en 90 s entre bots dans la Baie).
- **Pas de choix d'équipe** (les équipes sont fixes selon la place), pas de réglages (volume, durée), pas de musique, pas de jeu en ligne.
- **Version web** : rendu simplifié. Les silhouettes se réduisent à l'anneau coloré.

## 12. Questions ouvertes pour l'équipe

1. ~~Faut-il revenir à la chaloupe ?~~ Tranché le 18 décembre 2026 : non, on garde la réapparition rapide.
2. Une manche de 3 minutes, ou des rounds courts enchaînés au meilleur de cinq ?
3. Avec quinze armes, la promesse « on comprend en une minute » tient-elle ?
4. Comment se distinguer des autres party games de bateaux en local ?

---

# PARTIE 2 — La fiche des objets du décor (fichier docs/direction-artistique/fiche-objets.md)

# Fiche objets — « diorama arcade » (16 déc.)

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

---

# PARTIE 3 — Le journal de développement (fichier docs/JOURNAL.md)

# Journal de décisions

## 15 décembre 2026 — sous-étape 1a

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

## 15 décembre 2026 — essai d'export (fin de 1a)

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

## 15 décembre 2026 — habillage et arène type (retour de Tanguy : « graphismes et cartes trop simplistes »)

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

## 15 décembre 2026 — passe « party game » après la revue visuelle de GPT (6/10)

- Eau : bleu profond, lagon discret près des côtes, petites vagues, écume fine et irrégulière ; bruit lu dans une texture précalculée (le bruit calculé à la volée faisait tomber le jeu à quelques images par seconde).
- Tanguy : « le côté néon est affligeant » → palette désaturée (réglage global de saturation 0,78), lagon et écume ternis, herbe et sable moins vifs. Règle retenue : jamais de couleurs fluo, sauf les couleurs des joueurs.
- Navires agrandis à l'écran d'environ 25 % (plus trapus), collisions inchangées ; voiles plus franches, symbole de mât plus gros, anneau plus épais.
- Rectangle cassé : avancées de côte en collision (dunes au sud, bastions à canon au nord, rochers à l'est et à l'ouest), toujours symétriques ; caméra resserrée sur le bassin.
- Personnalité : statue du Capitaine au bout de la jetée, canard géant à chapeau de pirate sur la plage, taverne, chasse au trésor, navire mis au sec, tours à drapeau pirate, canons sur le quai.
- Spectacle : éclair, boule de feu, grosse fumée, planches projetées en cloche, tonneaux et caisses qui flottent après un naufrage, navire qui se couche, feu à bord sous 30 % de coque, secousse de caméra.
- Cartouches redessinés : médaillon couleur + symbole, coque en cinq segments, deux canons qui se remplissent, grappin grisé.
- Perfs : ~95 images/s sur le Mac de travail ; ~38 images/s dans le panneau navigateur intégré (à mesurer sur une machine modeste).
- Manque, faute de modèles : portraits de capitaines, squelettes, animaux, voiles déchirées, équipages animés. À traiter avec la vraie direction artistique.

## 15 décembre 2026 — terrain et lumière (choix de Tanguy : « Terrain et lumière d'abord »)

- **Terrain modelé** (`arena_terrain.gd`) : une seule surface calculée à partir des obstacles ; le rivage (hauteur 0) suit exactement les collisions. Profils par zone : plage en pente douce qui passe à l'herbe, falaises abruptes qui s'abaissent vers la plage, îles bombées sable puis herbe, bancs de sable sous les épaves. Couleurs par sommet (sable mouillé, sable, herbe, roche sur les pentes). Le quai, la jetée et les bastions restent en maçonnerie.
- **Lumière de fin d'après-midi** : soleil chaud et rasant, ombres longues et adoucies, ambiance bleutée.
- **Ombrage en aplats** (toon) et **fin contour sombre** sur tous les modèles : aspect « jouet », meilleure lecture des navires.
- Perfs : ~115 images/s sur le Mac de travail, 60 images/s dans le navigateur intégré (plafond de l'écran).
- Restent génériques : les modèles Kenney (palmiers vert menthe, rochers), la statue et le canard en formes simples. Prochaine marche : planche de style et modèles faits pour nous.

## 16 déc. — Rendu complet et caméra vivante
- Ordinateur en rendu complet (Forward+) : occlusion ambiante, halo des explosions, flou « maquette » en haut et en bas de l'écran. Le web reste en rendu léger (réglage par plateforme), sans erreur.
- Caméra qui cadre les navires : elle se rapproche quand ils se regroupent, recule quand ils s'écartent, sans dépasser la vue d'ensemble.
- Eau un peu éclaircie pour le nouveau rendu. 120 images/s sur Mac (plafond de l'écran).
- Socle en bois écarté : avec la caméra vivante, les bords de la maquette ne sont jamais à l'écran.
- Captures : fenêtre rangée dans un coin de l'écran (macOS ne dessine pas une fenêtre entièrement cachée).

## 16 déc. — Peinture commune
- Un seul matériau pour tout le décor et les navires (scripts/view/toy_shader.gd) : couleurs des packs ramenées dans la palette de la planche, lumière en deux aplats, liseré chaud, contour d'épaisseur constante à l'écran.
- Couleurs des joueurs alignées sur la planche (#D9483B, #3B7DD8, #E8B82E, #3E9A5E).
- Reste : le fort du nord (Kenney) à remplacer par un modèle sur mesure.

## 16 déc. — Direction « diorama arcade »
- Caméra en perspective, inclinée à 53°, objectif serré (32°) : on voit la hauteur des tours, des voiles et des murailles.
- Plus de contour noir : le volume se lit par l'occlusion, les ombres franches et l'écume.
- Soleil #FFF2D6 haut et à 45°, lumière du ciel bleutée (ombres bleu-violet).
- Palette de la fiche : eau #0B5D7A → #1CA3A8, écume #F4FAFC, sable chaud, pierre chaude au lieu du blanc, bois #7A4B2A, végétation #4A8C3F ; fer et laiton métalliques.
- Écarté : arène « archipel organique » (le bassin du port est un choix de la bible), canons « 2 par flanc » (la bordée tire 3 boulets).

## 16 déc. — Objets de la fiche, faits maison
- Navire joueur trapu : un grand mât à hune, voile bombée rayée crème et couleur du joueur, voile d'étai, canons surdimensionnés, château arrière, lanterne et figure de proue dorées.
- Tours, rochers, ponton, caisses flottantes, épave enserrée par trois tentacules qui se balancent, remparts et porte du fort : tout en formes chanfreinées à facettes (scripts/view/diorama_models.gd). Le fort Kenney qui jurait a disparu.
- Fiche : docs/direction-artistique/fiche-objets.md.

## Ajustements : falaises, palmiers, buissons faits maison (16 déc.)
- Les falaises est/ouest (Quaternius, grises et anguleuses) deviennent des grappes de rochers chauds coiffés d'herbe, dans le style facetté des autres objets.
- Palmiers faits maison : tronc courbe en anneaux, sept palmes pliées en V, noix de coco ; la couronne se balance doucement.
- Les plantes turquoise (Kenney) sont remplacées par des buissons ronds dans les verts de la fiche ; buissons épars sur l'herbe des côtés.
- Herbe un peu assombrie. 27 tests passent, ~100-110 images/s.

## Le bateau qui parle : voile, gîte, fanion (16 déc.)
- Règle retenue avec Tanguy : n'animer que ce qui renseigne le joueur. Pas d'équipage animé (illisible vu de haut, brouille la silhouette).
- Voile : presque plate et frémissante à l'arrêt, elle se bombe avec la vitesse ; les vergues s'orientent un peu dans les virages.
- Gîte plus marquée dans les virages, d'autant plus qu'on va vite ; la proue se lève à l'accélération et plonge au freinage.
- Fanion de tête de mât : pend à l'arrêt, flotte vers l'arrière et claque plus vite en pleine course, s'écarte dans les virages.
- Outil : `--clip=N` enregistre N images successives (avec `--fixed-fps 30`) pour monter une courte vidéo.

## Dégâts visibles sur le navire (16 déc.)
- Quatre paliers (tous les 20 % de coque perdue) : brèche noire au plat-bord avec échardes, brûlure et planche cassée sur le pont.
- La coque noircit palier après palier (matériau propre à chaque navire).
- La voile se troue (carreaux de toile retirés), puis s'effiloche en bas et pend de travers aux deux derniers paliers.
- Le navire s'enfonce et donne de la bande à mesure qu'il s'abîme ; fumée sous 60 %, feu sous 30 % (déjà là).
- Planche de contrôle : `tests/damage_board.gd` (cinq navires de neuf à presque coulé).

## Zones de tir retirées (16 déc.)
- Décision de Tanguy : plus de bandes colorées de part et d'autre du navire. Le rechargement reste rapide (1,5 s) sans être matérialisé sur l'eau.
- Les petites icônes de canons des cartes joueurs (en bas) montrent encore l'état de chaque flanc.

## La Baie du Kraken (16 déc.)
- Demande de Tanguy : une carte trois fois plus grande, à l'identité forte. Univers choisi : la Baie du Kraken.
- 110 × 62 (≈ 3 fois la surface du Bassin d'essai, 64 × 36). Devient l'arène par défaut ; `--arena=bassin` rend l'ancienne.
- Au centre, la tête du kraken (île), deux grands yeux dorés qui suivent le navire le plus proche et clignent.
- Six bras en arches : on passe dessous, seuls les pieds posés dans l'eau bloquent ; les pointes se dressent en spirale et ondulent.
- Récifs-ventouses, deux paires d'îles (une tour de guet), une épave prise dans un bras, côte découpée aux coins arrondis.
- Falaises mauves au nord, à l'est et à l'ouest ; plage du sud avec palmiers et barques ; grands tentacules qui sortent de la terre au loin.
- Couleurs du kraken assourdies (prune, ventre rose pâle), matières unies pour un rendu identique sur Mac et sur le web.
- 10 caisses d'entraînement ; la démo tourne en ellipse proportionnelle à la carte.
- À surveiller : un navire sous une arche est caché quelques instants ; les joueurs sont plus petits à l'écran quand ils s'écartent.

## Bots (16 déc.)
- Demande de Tanguy : jouer contre l'ordinateur. Dès qu'un joueur entre (A ou Entrée), l'ordinateur prend les places libres ; un nouveau joueur remplace un bot. `--sans-bots` pour jouer seul.
- Le bot produit les mêmes commandes qu'un joueur (stick + gâchettes), sans information cachée : il choisit une proie, s'approche de flanc, tourne autour, tire quand elle est dans l'axe d'un flanc chargé (avec un peu d'anticipation et d'imprécision), contourne obstacles et bords, recule en braquant s'il est coincé.
- La démo (`--demo`) fait maintenant s'affronter quatre bots.
- Contrôle sans affichage : `tests/bot_check.gd` (90 s simulées : ~100 bordées, 9 à 12 navires coulés, moins de 3 % du temps à l'arrêt).

## Armes et recoins (16 déc.)
- Demande de Tanguy : « il manque les nombreuses armes et plus de recoins dans la carte ». Armes de la bible, section 4, toutes en place :
  - réserve de boulets (15, bordée 3, mine 5, +1 toutes les 1,3 s) et caisses de boulets (retour en 12 s) ;
  - grappin (A / K) : navire tiré vers le lanceur, ou ancrage sur pieds du kraken et petits rochers (pivot) ; casse à 3 s, 14 u ou derrière un obstacle ; deux câbles au plus par cible ;
  - mines (B / I) : armement 1 s, explosion pour tous, réaction en chaîne, un boulet les fait sauter, deux par joueur ;
  - éperon : l'attaquant (proue dans le flanc) prend un tiers des dégâts ;
  - objets (X / O), tonneaux qui reviennent en 15 s : flammes 6 s et réparation (immédiats), vitesse 3 s et bouclier 4 s (gardés).
- Cartouche : réserve en petits boulets, grappin qui s'éclaire, objet ou effet en cours avec son temps.
- Baie du Kraken : quatre criques à jetées recourbées (caisse de boulets au fond, une près de chaque départ), deux chenaux entre murs de récifs, objets au creux des bras du kraken. Récifs à la roche du kraken.
- Bots : grappin, mines quand on les colle, objets, flammes au plus près, éperon à sec, détour par les caisses (par l'entrée des criques).

## Caisses d'armes (16 déc.)
- Demande de Tanguy : « il faut aussi les caisses d'armes ». Partage : tonneaux = bonus (réparation, vitesse, bouclier) ; caisses d'armes = armes spéciales sur X / O (flammes, mortier ×3, boulets ramés 8 s). Retour des caisses en 18 s.
- Mortier : obus en cloche droit devant (15 u, 1,1 s de vol), cercle de chute visible, 28 dégâts au centre, fait sauter les mines. Boulets ramés : la cible touchée va moitié moins vite pendant 2,5 s (chaîne autour d'elle).
- Baie : quatre chenaux de récifs (un par coin), élargis (le premier jet était infranchissable), caisse d'armes au milieu.
- Bots : nouvel évitement par caps candidats (plus de blocage long mesuré) ; ils vont chercher les caisses et se servent des trois armes.

## Versions à partager (16 déc.)
- `Maelstrom-mac.zip` (jeu + LISEZ-MOI) et `Maelstrom-windows.zip` (Maelstrom.exe, bibliothèque Effekseer, LISEZ-MOI), à la racine, hors git.
- Modèle d'export Windows 64 bits téléchargé avec l'accord de Tanguy : seul ce fichier (109 Mo) a été extrait de l'archive officielle Godot 4.7.2 par requêtes partielles, somme de contrôle vérifiée. Préréglage « Windows » ajouté (pck intégré à l'exe).
- Version Windows non essayée sur un PC.

## Modes de jeu : socle et Équipes (17 déc.)
- Proposition validée par Tanguy : socle commun (manche de 3 min, scores, victoire, choix du mode), puis Chacun pour soi et Équipes ; ensuite Roi de la colline, Course, Capture du drapeau (grisés « bientôt » dans le menu).
- Menu au lancement, la baie tourne derrière avec quatre bots ; celui qui choisit le mode entre aussitôt, l'ordinateur prend les autres places. « Changer de mode » dans la pause et sur l'écran de victoire.
- Chacun pour soi : premier à 10 naufrages infligés, sinon le meilleur au bout du temps ; égalité = prolongation, le prochain naufrage gagne. Se couler soi-même ne rapporte rien.
- Équipes : nord (Rouge, Orange) contre sud (Bleu, Turquoise), premier camp à 15 ; tir ami à 50 %, sans point. Bots : ne visent pas les équipiers, retiennent la bordée si un équipier est dans la ligne.
- 8 nouveaux tests (35 en tout). Partie de bots en équipes : 5 à 2 au bout des 3 min, aucun équipier coulé.
- Options : `--mode=ffa|equipes` (sans menu), `--chrono=S`.

## Roi de la colline : « L'Œil du kraken » (17 déc.)
- Cercle doré de 6,5 u (pupille fendue dessinée sur l'eau, colonne de lumière légère) ; seul dedans = 1 point par seconde ; à plusieurs = disputé, personne ne marque. Il glisse vers une nouvelle place toutes les 30 s ; la place suivante clignote 6 s avant. Premier à 60 s, sinon le meilleur au bout des 3 min (prolongation en cas d'égalité). Les naufrages ne rapportent rien.
- Six places dans la Baie, par paires symétriques (même distance pour tous les départs).
- Couleur du cercle : celle du joueur qui le tient, blanc clignotant quand il est disputé.
- Bots : rejoignent l'Œil, y tournent en rond, se battent quand il est disputé, partent vers la place suivante juste avant qu'il bouge.
- 3 nouveaux tests (38 en tout). Partie de bots : Œil tenu 53 % du temps, disputé 33 %, vainqueur à 57 s.

## Course : « Le tour du kraken » (17 déc.)
- Huit portes de bouées autour de la tête du kraken, dans le sens des aiguilles d'une montre ; deux passent sous les arches des bras. Circuit symétrique par rapport au centre. Une porte ne compte que franchie dans l'ordre et dans le bon sens (croisement du segment entre les deux bouées).
- Départ sur une grille de quatre places derrière la ligne d'arrivée (bouées blanches, drapeaux à damier), compte à rebours de 3 s pendant lequel personne ne bouge ni ne tire, puis « PARTEZ ! ».
- 5 tours pour gagner (3 tours bouclés en ~1 min par les bots : trop court), 4 min au plus, sinon le plus avancé gagne. Armes permises ; un navire coulé repart de la dernière porte passée, tourné vers la suivante.
- Affichage : flèche de la couleur du joueur devant son navire, vers sa prochaine porte ; lignes de flotteurs rouges et blancs entre les bouées ; rang dans le médaillon du cartouche ; bandeau « Rouge en tête · tour 2 / 5 » ; écran de fin avec tours et portes de chacun.
- Bots : visent le point de la porte qui coupe vers la suivante, ne se détournent que pour une caisse toute proche, utilisent la vitesse en ligne droite ; ils tirent toujours sur qui passe à portée.
- 7 nouveaux tests (45 en tout). Courses de bots : 111 s et 129 s dans la Baie, arrivées serrées. Également un tracé de 6 portes dans le Bassin d'essai.

## Capture du drapeau : « Coffres volés » (17 déc.)
- Rouges (nord : Rouge, Orange) contre bleus (sud : Bleu, Turquoise). Chaque coffre dort au fond d'une crique de son camp, dans un cercle de sa couleur ; une colonne de lumière le signale de loin.
- On touche le coffre adverse pour l'emporter (il tourne sur le pont du porteur) ; on le rapporte dans son propre cercle : un point. Pas besoin que son propre coffre soit chez soi (règle la plus simple).
- Le porteur va à 85 % de sa vitesse et ne peut pas se servir de ses objets (canons, grappin et mines restent). Coulé, il lâche le coffre à l'eau ; un équipier qui le touche le renvoie chez lui, un adversaire le reprend ; sinon il rentre seul en 20 s (cercle blanc qui se resserre).
- Premiers à 3 coffres, sinon les meilleurs au bout de 5 min ; égalité : le prochain coffre gagne. Les naufrages ne rapportent rien.
- Flèche de couleur : vers le coffre adverse, vers son propre coffre s'il est volé ou à l'eau, vers chez soi quand on porte.
- Bots : places 0 et 1 attaquent (volent, escortent le porteur), 2 et 3 gardent l'entrée de leur crique. Nouveau : BotNav, quadrillage de points d'eau libre tous les 4 u et plus court chemin, pour sortir des criques et contourner les jetées (avant, les attaquants restaient coincés contre leur propre crique).
- 9 nouveaux tests (54 en tout). Manches de bots dans la Baie : 248 et 265 s, 3 à 1, une douzaine de vols, une vingtaine de naufrages.

## Deuxième carte : le Port de contrebande (17 déc.)
- Demande de Tanguy : une autre carte, « très différente ». Choix parmi quatre univers : Port de contrebande.
- Tout l'inverse de la Baie du Kraken : une ville serrée de pâtés de maisons sur quais de pierre, des canaux de 6,5 à 7 m, quatre culs-de-sac au nord et quatre au sud, des ponts en dos d'âne sous lesquels on passe, et au milieu le Grand Bassin (44 × 26) avec la Douane et son phare rayé, deux pontons, quatre faisceaux de pieux. 100 × 58, symétrie centrale.
- Les cinq modes y ont leur place : portes de course qui ferment chaque canal (arrivée juste après un pont), six places de l'Œil, coffres au fond de deux culs-de-sac opposés sous un pont, caisses de boulets et d'armes au fond des culs-de-sac.
- Maisons faites maison (PortModels) : basses, toits à rangs de tuiles ou d'ardoise, pignons sur rue pour les étroites, volets colorés, fenêtres parfois allumées, cheminées. Lanternes aux coins des quais, grues sur les quais du Bassin. Lumière d'heure dorée, eau de port vert-bleu.
- Bots : le calcul de chemin (BotNav) sert maintenant dans tous les modes dès que le but est caché derrière un quai. Partie de 90 s dans le port : 1 à 3 % du temps à l'arrêt ; une manche complète dans chaque mode se termine normalement (tests/mode_check.gd).
- Menu : bouton « Carte » au-dessus des modes ; la partie de démonstration change de carte derrière. Option d'essai `--changer-carte`.

## Navires visibles à travers le décor (17 déc.)
- Problème vu dans le port : un navire disparaît derrière une rangée de maisons ou sous un pont.
- Silhouette : quand un pâté de maisons ou un pont se trouve juste au sud du navire (la caméra regarde vers le nord), la coque et le cercle se redessinent en couleur du joueur, mais seulement sur la partie cachée (test de profondeur inversé + stencil pour que le navire ne se masque pas lui-même). Apparition et disparition en douceur.
- Version navigateur (rendu Compatibilité, sans stencil) : seul le cercle passe par-dessus le décor.
- Nom du joueur au-dessus du mât pendant 3 s à l'entrée en jeu et après chaque naufrage.

## Pont-levis (17 déc.)
- Idée validée par Tanguy : donner au port sa propre façon de jouer.
- Les ponts des canaux de l'ouest et de l'est (x ±35 à ±42, y ∓9) deviennent des ponts-levis à deux volées de bois, avec un portique, des chaînes et des lanternes rouges. Levés pendant 24 s, ils laissent passer. La cloche sonne 4 s avant la descente, puis ils se baissent en 2,5 s. Baissés pendant 16 s, ils ferment le passage nord-sud par les côtés : il faut passer par le Grand Bassin. Ils se relèvent ensuite en 2,5 s.
- Simulation : `solid_rects` (îles + ponts baissés) sert à toutes les collisions (navires, boulets, objets flottants, ligne de visée). Le canal est fermé dès que le tablier est à mi-course. En course, les ponts restent levés, parce que les portes de bouées passent par ces canaux.
- Bots : BotNav reçoit les ponts baissés et coupe les liens qui les traversent. mode_check sur le port : tous les modes se terminent, 1 à 2 % du temps à l'arrêt.
- Annonces sous le bandeau, son de cloche et grincement de la manœuvre (synthétisés). 7 tests.
- Réglages dans GameConfig, groupe « Pont-levis ».

## Flammes refaites (17 déc.)
- Demande de Tanguy : « améliore les graphismes des flammes ». Avant, les flammes étaient des cônes orange plats et semi-transparents, qui faisaient des taches.
- Nouveau module FlameFx (scripts/view/flame_fx.gd). Les flammes sont des particules à facettes, comme le reste du diorama. Leur couleur suit une rampe : cœur blanc-jaune qui dépasse le seuil du halo (il brille), puis jaune, orange, rouge sombre et fumée brune. Une lumière orange qui vacille éclaire l'eau et les coques.
- Lance-flammes : traits de feu étirés dans le sens de la vitesse, avec un cœur chaud et un corps qui gonfle et vire au rouge. Les particules vivent dans le monde : le jet traîne quand le navire tourne. Ajout d'une buse de fer qui rougeoie.
- Feu grégeois et huile qui brûle : braises sur l'eau, langues de feu qui montent, fumée brune.
- Navire qui brûle et coque presque perdue : flammes sur le pont.
- Option de capture `--vitrine-feu` : les navires restent immobiles dans le Bassin pour montrer tous les feux.

## Nouvelle interface : bois verni, laiton, parchemin (17 déc.)
- Demande de Tanguy : « comment améliorer l'interface ». Maquettes validées sur la page d'aperçus, puis « applique-le ».
- Polices Google Fonts (licence OFL, dans assets/fonts avec leurs licences) : Pirata One pour les titres, Alegreya Sans pour le reste. Thème commun dans scripts/ui/ui_theme.gd (planches de bois, plaques de parchemin, bouton doré pour la sélection, pastilles de boutons de manette).
- Menu en deux pages. « Monter à bord » : chacun appuie sur A (Entrée au clavier) et son capitaine apparaît avec « Prêt ! » ; B pour redescendre ; Start, A encore ou Entrée pour passer à la suite. « Où se bat-on ? » : les deux cartes en grandes images, cinq tuiles de mode à icône, la règle du mode choisi sur un parchemin, l'équipage en haut à droite. B revient à l'équipage. L'équipage monte dans l'ordre des places au lancement de la manche.
- En partie : le bandeau noir et l'aide des touches disparaissent. Un médaillon de bois porte le chrono (et les scores des camps en équipes) ; les annonces passent sur un parchemin ; l'aide des commandes n'apparaît que 8 secondes au début. Cartouches plus grands : médaillon du capitaine, pièce d'or du score, coque en cinq planches, deux boulets de recharge, trois tuiles d'armes en parchemin.
- Ce qui arrive : le nom de l'arme ramassée monte au-dessus du navire, « +1 » doré à chaque naufrage, et un fil « qui a coulé qui » (avec l'arme) en haut à droite.
- Écran de fin : podium des capitaines, trois titres tirés de la manche (l'arme qui a le plus coulé, le pilleur d'épaves, toujours à l'eau), boutons Rejouer, Changer de carte, Menu.
- Pause en planche de bois, avec le rappel des commandes.
- Options de capture : `--sans-hud`, `--equipage=N`, `--ecran=modes`. Outil tools/portraits.gd pour rendre les capitaines en PNG.

---

# PARTIE 4 — La bible du jeu (fichier docs/BIBLE.md)

# PROJECT MAELSTROM — BIBLE DU JEU (V2)

**Commanditaire : Opening Worlds** · Nom de travail provisoire, pas un nom commercial.
**Statut : document permanent.** Il décrit le jeu visé et les règles qui ne changent pas d'une étape à l'autre. Chaque étape de production a son propre prompt court, qui renvoie à cette bible. En cas de conflit, le prompt d'étape décide du périmètre et la bible de l'intention.

> **Décision du 18 décembre 2026 (Tanguy) : la chaloupe est abandonnée.** Un joueur coulé revient en navire, vite, au lieu de continuer en chaloupe. L'audit de Gemini l'a recommandé : en soirée, le joueur coulé veut repartir tout de suite, pas ramer pendant que les autres se battent. La section 5 et les règles qui supposaient une chaloupe (abordage, sabotage, « la chaloupe qui coule le dernier navire ») sont retirées ou marquées comme abandonnées. Le format des manches (une manche de 3 minutes ou des rounds courts au meilleur de cinq) reste à trancher.

---

## 1. Le jeu en une phrase

> Jusqu'à quatre amis, une manette chacun, un seul écran : de petits navires corsaires se canonnent par le flanc, s'accrochent au grappin et font sauter les barils du port. Celui qui coule n'est pas éliminé : il revient quelques secondes plus tard et repart à la chasse.

**Personne n'est jamais éliminé.** Couler coûte quelques secondes, pas la partie : on revient vite pour se venger. (Jusqu'au 18 décembre 2026, la signature prévue était la chaloupe ; elle est abandonnée. La signature à confirmer au test : les sensations du diorama-jouet et les armes qui se combinent.)

### Toutes les règles en cinq phrases
C'est l'écran de chargement du jeu. Si une règle ne peut pas s'y ajouter en une phrase, elle n'entre pas dans le jeu.
1. Pousse le stick pour naviguer ; les gâchettes tirent à gauche et à droite.
2. Ouvre les caisses : rouge pour l'arrière (B), jaune pour les flancs (gâchettes), bleue pour l'avant (A), blanche pour réparer.
3. Pris au grappin ou dans le soufre ? Tu ne peux plus l'être pendant trois secondes.
4. Coulé ? Tu reviens trois secondes plus tard.
5. Le mode choisi dit comment gagner : naufrages, l'Œil, la course ou les coffres.

**La référence de genre** est le combat naval arcade vu de dessus des années 1990 (navigation à inertie, tirs latéraux, arènes pleines de pièges). Elle sert à transmettre une sensation, jamais un contenu : aucun nom, personnage, niveau, image, son ou interface d'un jeu existant n'est repris.

### Ce que le jeu n'est pas
- Un simulateur de navigation, un jeu de gestion ou une aventure narrative.
- Un jeu de tir à deux sticks déguisé en bateau.
- Une collection d'armes sans interactions entre elles.
- Un jeu dont l'intérêt dépend de graphismes coûteux ou d'une IA générative.

### Public et format
- 2 à 4 joueurs sur le même écran, une manette chacun ; des bots complètent les places vides. Le jeu en ligne viendra plus tard (section 9).
- Joueurs occasionnels comme expérimentés, réunis pour une soirée. On comprend en une minute, on progresse pendant des mois.
- **Rounds de 60 à 90 secondes. Une partie se joue au meilleur de cinq rounds**, soit environ six minutes. Rejouer prend quelques secondes.

---

## 2. Les piliers

1. **Naviguer est amusant.** Le navire a du poids, de l'inertie, des réactions lisibles. Il n'est ni un char ni une savonnette.
2. **On tire par le flanc.** Pour toucher, il faut se placer. La manœuvre compte plus que la précision.
3. **Le décor joue.** Barils, courant, points d'amarrage : l'arène est un ensemble de systèmes que les joueurs utilisent.
4. **Les interactions s'enchaînent.** Un tir peut allumer un baril, qui en allume un autre, qui projette un navire vers une chaloupe en embuscade.
5. **Tout le monde voit tout.** L'arène entière tient à l'écran. Chacun voit venir le malheur du voisin, et c'est là qu'on rit.
6. **Le chaos se comprend.** Après chaque perte, le joueur sait ce qui lui est arrivé et qui l'a provoqué.
7. **Personne n'attend.** Couler fait revenir vite, pas sur la touche. Le temps mort est minimal du menu jusqu'à la revanche.
8. **On comprend en jouant.** Aucune règle n'oblige le joueur à compter ou à se souvenir de quelque chose : tout état important se voit à l'écran (navire abordable, mèche allumée, recharge, protection). Les règles fines (ordre de résolution, limites du grappin, cas simultanés) existent pour que le jeu soit juste, mais le joueur n'a jamais besoin de les connaître.

### Règle de décision pour toute nouvelle fonction
- Est-ce amusant à quatre, sur un même écran ?
- Peut-on s'en servir d'au moins deux façons ?
- Permet-elle de provoquer une situation qui implique un autre joueur ?
- Est-elle annoncée, lisible et contrable ?
- Fait-elle ressortir la navigation et la physique ?
- Améliore-t-elle vraiment le jeu actuel, ou ajoute-t-elle seulement de la complexité ?

Une fonction qui échoue à ces questions n'est pas prioritaire.

---

## 3. Contrôles et navigation

### Manette (référence)
| Entrée | Navire | Chaloupe |
|---|---|---|
| Stick gauche | Cap et puissance voulus (relatifs au monde : on pousse vers où l'on veut aller) | Idem, plus lent |
| Gâchette gauche | Bordée bâbord | — |
| Gâchette droite | Bordée tribord | — |
| Bouton A (bas) | Grappin, lancé par la proue | Allumer la mèche d'un baril au contact |
| Bouton B (droite) | Larguer une mine derrière soi | — |
| Bouton X (gauche) | Utiliser l'objet ramassé (une seule case, un nouvel objet remplace l'ancien ; flammes et réparation agissent seules) | — |
| Start | Pause | Pause |

Aucune visée au stick droit. Aucune combinaison de boutons. **Boutons fixes, pas de défilement d'armes** (décision du 16 déc.) : chaque action a son bouton. Le clavier sert au développement et à un joueur d'appoint ; la manette est la référence d'équilibrage.

### Sensation visée
Un hybride arcade : accélération progressive, vitesse de pointe vite atteinte, décélération par frottement, virage fluide avec un taux de rotation limité, légère dérive en virage (le cap visuel et le vecteur de déplacement se séparent un peu), recul court au tir et au choc, récupération rapide après collision, impossibilité de rester coincé.

### Valeurs de départ (hypothèses à mesurer, centralisées dans une seule ressource)
| Paramètre | Navire | Chaloupe |
|---|---|---|
| Longueur | 3 unités | 1,6 unité |
| Vitesse max | 10 u/s | 5,5 u/s |
| Accélération | 16 u/s² | 12 u/s² |
| Décélération sans entrée | 10 u/s² | 10 u/s² |
| Rotation max | 180°/s | 300°/s (plus maniable, plus lente) |
| Coque | 100 | 1 seule touche (revient 3 s plus tard) |

Arène de référence : environ **64 × 36 unités** (format 16:9), afin qu'elle tienne entièrement à l'écran avec des navires lisibles. La traverser en ligne droite prend 6 à 7 secondes.

### Retours visuels et sonores
**Arcs de tir toujours visibles** : deux fins éventails sur l'eau, de part et d'autre du navire, pleins quand le canon est prêt, vides pendant la recharge, absents quand la réserve de boulets est vide. C'est la première chose qu'un débutant doit comprendre.
**Un son distinct** pour : mèche qui s'allume, abordage qui commence, navire qui devient abordable, « Dernière chance ! ». On doit entendre le danger sans regarder au bon endroit.
Roulis léger, sillage, éclaboussures. Fumée courte au tir. Navire endommagé visible (fumée, voile déchirée). Explosions cartoon, jamais gore. Secousses de caméra discrètes et désactivables. Chaque joueur a une couleur **et** une forme de figure de proue, pour les daltoniens.

---

## 4. Le navire

### Bordées
- Deux batteries latérales indépendantes, recharge visible de chaque côté (**1,5 s** au départ), qui puisent dans **la réserve de boulets** du navire (ci-dessous).
- Une bordée tire 3 boulets **en même temps**, en éventail serré, perpendiculaires à la coque. Les boulets sont neutres (pas de couleur de joueur : on voit de quel navire ils partent). Un boulet qui rate tombe dans l'eau avec une gerbe, **sans ricochet**. Portée **14 unités**, vitesse **23 u/s** (environ 0,6 s de vol à portée maximale : il faut anticiper un peu ; à surveiller si les débutants ratent tout).
- Chaque boulet retire **7 points**, une bordée complète **21** : il faut environ cinq bonnes bordées pour couler un navire, ce qui tient dans un round de 60 à 90 secondes à quatre joueurs.
- Les boulets ont un temps de vol, s'arrêtent sur les obstacles et ne traversent rien. Détection continue pour ne pas « passer au travers ».

### Réserve de boulets
- Chaque navire a **une seule réserve**, commune aux bordées et aux mines : **15 boulets** au départ (réserve pleine).
- **Une bordée coûte 3 boulets, une mine en coûte 5.** Une mine vaut plus qu'une bordée, pour qu'on ne sème pas le bassin de mines.
- La réserve **se remplit seule** : **1 boulet toutes les 1,3 s** (environ une bordée toutes les 4 s).
- **Les caisses de boulets** flottent dans le bassin : en passer dessus remplit la réserve d'un coup. **3 caisses** à des positions symétriques, qui réapparaissent **12 s** après avoir été prises.
- **À sec, on n'est jamais désarmé** : il reste l'éperon et le grappin. C'est le moment de l'éperon.
- Lisible sans compter : dans le cartouche, une rangée de boulets qui se vide ; sur le pont, un tas de boulets qui diminue ; à sec, les éventails de tir disparaissent de l'eau et la vague d'étrave s'éclaire pour rappeler qu'on peut charger.
- Toutes ces valeurs sont des réglages, à ajuster pendant la soirée de test.

### Éperonnage
- Une collision donne une impulsion aux deux coques et peut faire perdre un bon cap.
- **L'éperon est une vraie arme** : les deux navires prennent des dégâts, mais **l'attaquant (celui dont la proue frappe le flanc de l'autre) en prend moins** que la victime (point de départ : un tiers). Deux proues qui se percutent : dégâts égaux.
- Dégâts seulement au-dessus de **4 u/s** de vitesse relative, proportionnels, au maximum **10** pour la victime (valeur à mesurer : l'éperon doit valoir le risque). Ensuite, les deux mêmes navires ne peuvent plus se blesser par collision pendant **0,5 s**.
- Personne ne reste bloqué : un mécanisme de dégagement sûr existe, sans téléportation exploitable. Aucun empilement de forces ne peut éjecter un navire hors de l'arène.

### Le grappin — l'outil d'interaction principal
Le grappin fait partie de l'équipement de base de chaque navire (pas d'objet à ramasser au départ).
- Lancé droit devant, par la proue : les canons sont sur les flancs, le grappin à l'avant. Portée **10 unités**, recharge **6 s**.
- Il s'accroche à la première chose rencontrée :
  - **un navire** : **le lanceur tire sa cible vers lui** ; la cible garde ses commandes et peut lutter ; pour un pirate qui veut mettre une cible dans sa bordée, ou éloigner un navire d'une chaloupe qui l'aborde ;
  - **une chaloupe** : on la remorque, utile pour l'éloigner, ou pour la traîner vers un baril allumé ;
  - **un baril** : on le remorque, puis on le lâche dans le courant ou sur un adversaire ;
  - **une bitte d'amarrage** (point fixe du décor) : le navire pivote autour, ce qui donne un virage serré, une fuite spectaculaire ou un placement de bordée imprévu.
- Le câble casse après **3 s**, à une distance de **14 unités**, ou quand il traverse un obstacle. On peut aussi le relâcher en rappuyant. La recharge de 6 s **commence à la rupture**, pas au lancement.
- **Le grappin dévie, il ne paralyse pas** : un navire accroché garde ses commandes et ses canons. Un seul câble sortant par navire, au plus deux câbles accrochés à une même cible, force de traction plafonnée. Trois joueurs ne doivent jamais pouvoir immobiliser le quatrième.
- Le câble est bien visible : tout le monde voit qui tire qui.

### Mines
- Une arme de base, pas un objet à ramasser : **bouton B**, la mine tombe dans le sillage, derrière la poupe.
- Elle s'arme après **1 s** (on ne saute pas sur sa propre mine en la posant), puis explose au contact de n'importe quel bateau, **y compris le sien**.
- Elle se comporte comme un petit baril : elle dérive dans le courant, déclenche les barils voisins et peut être remorquée au grappin ou poussée par une chaloupe.
- Elle coûte **5 boulets** de la réserve. **Deux mines** au plus sur l'eau par joueur ; une troisième fait disparaître la plus ancienne (valeurs à mesurer).

### Couler
Quand la coque atteint 0, le navire coule et le joueur revient en navire (section 5). L'épave sombre en quelques secondes et ne bloque rien.

---

## 5. Après un naufrage : retour rapide (la chaloupe est abandonnée)

**Décision du 18 décembre 2026 (Tanguy).** La chaloupe, l'abordage et le sabotage sont abandonnés.

### Règles vues par le joueur
- **Coulé ?** Tu reviens en navire **3 secondes** plus tard, à ton point de départ, coque pleine, armes vides.
- À ton retour, tu es protégé **2 secondes** (le navire clignote).

### À mesurer au test
- Le délai de retour : 3 s aujourd'hui ; Gemini propose 1 s. On essaie les deux en soirée.
- Revenir au point de départ, ou plutôt loin du danger.

### Pourquoi
En soirée, le joueur coulé veut rejouer tout de suite. Ramer en chaloupe pendant que les autres se battent l'aurait mis sur la touche, à l'inverse du pilier « Personne n'attend ».

---

## 6. Gagner un round

### Pour le joueur
> Section écrite pour la chaloupe (abandonnée le 18 décembre 2026) : les règles « Dernier capitaine », « Dernière chance » et « Sabotage » ne s'appliquent plus. Aujourd'hui, chaque mode a sa propre condition de victoire (docs/FICHE.md, section 6). Le format des manches reste à trancher.

**Le dernier capitaine gagne le round… ou la chaloupe qui coule le dernier navire.** *(abandonné)*

### Déroulement exact
- **Dernière chance** : dès qu'il ne reste qu'un seul navire, une annonce « Dernière chance ! » lance un compte à rebours de **8 s**.
  - S'il tient jusqu'au bout, **son capitaine gagne**.
  - S'il est abordé, le nouveau capitaine reçoit un **nouveau compte à rebours de 8 s** pour défendre sa prise.
  - Si une chaloupe le coule (baril allumé ou poussé par elle, y compris par réaction en chaîne), **ce saboteur gagne**, avec une annonce spéciale (« Sabotage ! »).
  - S'il coule par la tempête, par sa propre faute ou par un baril que personne n'a allumé : round nul.
- **Si les deux derniers navires coulent au même instant** : round nul.
- **Attribution** : le mérite revient au joueur qui a déclenché l'action (celui qui a allumé la mèche du premier baril d'une chaîne), même si ce joueur a changé de bateau entre-temps.
- **Tempête** : à **60 s**, elle commence à resserrer l'arène vers une zone centrale entièrement navigable d'environ **24 × 14 unités**, atteinte à **90 s**. Elle est annoncée et lisible. Hors de la zone, un navire perd **8 points de coque par seconde** et une chaloupe sombre après **1 s**.
- **Fin absolue à 90 s**, prioritaire sur « Dernière chance » : s'il reste un seul navire, son capitaine gagne ; s'il en reste plusieurs, la plus grande coque gagne ; à égalité exacte, round nul. (Si le test montre que des joueurs fuient le combat pour garder leur coque, on tiendra aussi compte des dégâts infligés.)

### Partie
- Au meilleur de cinq rounds : le premier à **3 victoires** gagne.
- Après 5 rounds sans personne à 3, celui qui en a le plus gagne. À égalité, **un seul** round de mort subite entre les ex æquo ; s'il est nul, ils sont co-vainqueurs.
- Entre deux rounds, tout est remis à zéro (navires, chaloupes, barils, recharges).
---

## 7. Interactions émergentes — priorité de design

Ne pas programmer chaque gag comme une scène scriptée. Construire des composants génériques (peut être poussé, peut être accroché, peut s'enflammer, peut exploser, subit le courant) et des événements de jeu qui les relient.

| Cause | Effet | Contre-jeu |
|---|---|---|
| Boulet → baril | Mèche allumée (2 s, visible), puis explosion | S'écarter, pousser ou remorquer le baril |
| Chaloupe → baril | Elle le pousse, ou allume sa mèche | Couler la chaloupe avant, s'éloigner |
| Explosion → baril voisin | Réaction en chaîne (0,25 s par maillon) | Ne pas stationner près d'un tas de barils |
| Explosion → navire / chaloupe | Rayon 3,5 u ; navire : 35 au centre, 10 au bord ; projection | Lire la mèche, fuir |
| Navire → navire | Impulsion, perte de cap | Anticiper, freiner |
| Grappin → navire / chaloupe / baril / bitte | Traction, remorquage, pivot | Rupture par distance, obstacle ou temps |
| Courant → tout ce qui flotte | Dérive cohérente | Contre-braquer, autre route |
| Navire abordable → chaloupe | Tentative d'abordage | Fuir, bordée, grappin, baril |

**Événements de jeu** : dégâts, impulsion, collision, mèche allumée, explosion, accroche / rupture de grappin, naufrage, passage en chaloupe, chaloupe touchée / revenue, abordage (début, échec, réussite), entrée / sortie de zone, victoire de round (capitaine ou sabotage). Chaque événement porte son **auteur**, sa cible, son instant et sa position. Ils servent aux dégâts, aux effets, aux statistiques, aux tests, et à l'**attribution** : quand un baril allumé par Rouge coule Bleu, c'est Rouge qui est crédité.

Borner : nombre de barils, longueur des chaînes d'explosions, projectiles actifs. Aucun événement traité deux fois, aucune récursion infinie.

**Ordre de résolution à chaque tick**, toujours le même : 1) commandes des joueurs ; 2) mouvements et collisions ; 3) tirs, explosions et dégâts, tous appliqués ensemble ; 4) naufrages, puis abordages encore valides ; 5) vérification de la victoire. Le résultat ne dépend jamais de l'ordre dans lequel les joueurs sont rangés dans le code. Un navire qui coule pendant le tick où son abordage se termine coule : l'abordage échoue.

### Situations de référence (doivent pouvoir se produire en jeu)
1. Rouge tire sur un baril, qui en fait sauter un deuxième ; Bleu, à côté, coule ; Vert s'échappe de justesse.
2. Jaune, en chaloupe, allume un baril et le pousse dans le courant ; le baril dérive vers deux navires en plein duel.
3. Bleu, abordable, fuit une chaloupe ; Rouge l'accroche au grappin et le ramène vers elle ; la chaloupe l'aborde.
4. Vert accroche une bitte d'amarrage, pivote et place une bordée surprise dans le flanc de Rouge.
5. Deux navires se percutent sans rester bloqués ; un troisième profite de leur mauvais placement.
6. Pendant la « Dernière chance », Bleu, en chaloupe, pousse un baril allumé contre le dernier navire : « Sabotage ! », Bleu gagne le round.

---

## 8. Arène de référence : le Bassin d'essai

Création originale : un vieux bassin portuaire fantaisiste, tenant entièrement à l'écran (environ 64 × 36, dimensions réglables sans reconstruire la scène).
- Quatre positions de départ dans les coins, symétriques et sûres : aucun baril ni courant à proximité, 3 s de calme au début du round.
- Deux îlots (quais en ruine) qui créent des chenaux et des abris. Chaque chenal a deux sorties : aucun ne devient un piège.
- Un **courant** de **1,5 u/s** qui traverse le centre en diagonale, avec des stries visibles.
- **3 caisses de boulets** flottantes, à des positions symétriques (voir la réserve de boulets).
- **8 à 10 barils** à des positions symétriques, qui réapparaissent **7 s** après avoir explosé, à leur point d'origine, avec un signal visible ; jamais sous un bateau ou contre un autre baril, jamais hors de la zone de tempête.
- **4 bittes d'amarrage** placées pour permettre des pivots intéressants (premier élément à retirer si le calendrier se tend).
- Des bords d'arène visibles et solides.

L'arène doit être amusante en formes primitives. La géométrie et les systèmes passent avant le décor.

**Plus tard** (pas avant que le Bassin d'essai soit validé avec de vrais joueurs) : barrage destructible qui modifie le courant, archipel volcanique à geysers, baie habitée par une créature marine.

---

## 9. Caméra, réseau et architecture

### Caméra
**Un écran commun, une vue d'ensemble fixe ou presque** (vue plongeante en biais ou orthographique), qui montre toute l'arène. Le haut de l'écran reste stable, aucun mouvement de caméra pendant le combat. **Ce principe vaut aussi pour le futur mode en ligne** : chaque joueur verra toute l'arène, pas une caméra qui le suit.

### Préparer le réseau sans l'implémenter
Aucun code réseau tant qu'une étape ne le demande pas. En revanche, l'architecture doit rendre l'ajout possible sans réécrire les règles :
- **Simulation à pas fixe** (60 ticks/s), séparée du rendu et du son, exécutable sans affichage (mode headless) pour les tests.
- **Les joueurs agissent uniquement par des « commandes »** (un petit paquet par joueur et par tick : direction, tirs, bouton A). Manettes, clavier et bots produisent les mêmes commandes. Plus tard, le réseau transmettra ces commandes.
- **Une seule source de vérité** pour l'état du monde : mouvements, collisions, dégâts, chaloupes, abordages, scores. L'affichage lit cet état, il ne décide de rien.
- **Identifiants stables** pour chaque entité ; hasard à graine. Avec la même version, le même état de départ, la même graine et la même suite de commandes, la simulation doit reproduire la même partie, autant que possible ; les limites sont documentées.
- Déplacements en contrôleur cinématique avec réactions approximées, plutôt qu'une physique moteur non reproductible.

### Technique
- **Godot 4 et GDScript typé** (Godot 4.7.2 est installé sur le Mac de développement). Rendu 3D stylisé, jeu sur un plan horizontal.
- Plateformes : macOS et Windows en priorité. **Export web** pour le site des testeurs d'Opening Worlds : faisabilité à démontrer (manettes dans le navigateur, export mono-thread compatible GitHub Pages, performances).
- Aucun service payant, compte externe, clé d'API ni asset sous licence commerciale sans accord.
- Tous les réglages dans des ressources typées, en un seul endroit. Pas de valeurs magiques dispersées.

---

## 10. Bots

Ils complètent les places vides et permettent de tester sans quatre humains. Ils utilisent **les mêmes commandes** que les joueurs, sans aucune règle spéciale.
Comportement simple et lisible : se placer de flanc, tirer quand la cible est dans l'arc, éviter les bords et les barils allumés, fuir quand ils sont abordables, viser les barils près d'un adversaire, et en chaloupe, chercher un navire abordable ou un baril à allumer. Délais de réaction et imprécision réglables. Ils ne sont jamais présentés comme une IA intelligente.

---

## 11. Direction artistique et interface

**Univers** : des flottes de corsaires fantaisistes dans un monde maritime bricolé, légèrement absurde et chaleureux. Navires courts et trapus, voiles rapiécées, cheminées tordues, figures de proue caricaturales. Eau turquoise, bois chaud, cuivre, tissus colorés. Le fond n'est jamais plus contrasté que l'action. Les formes primitives sont acceptées et préférées au début.

**Écran de jeu** : pour chaque joueur, un cartouche dans un coin de l'écran (couleur, figure de proue, coque, recharge bâbord / tribord / grappin, victoires dans la partie). Le chrono du round et les annonces courtes (« Dernière chance ! », « La tempête se resserre ») au centre en haut. Pas de longs textes : une règle qui ne tient pas en une phrase doit être revue.

**Menus** : écran titre → « Appuyez sur A pour rejoindre » (chaque manette rejoint, choisit sa couleur et se déclare prête ; les places vides deviennent des bots si on le souhaite) → partie → résultats → **Rejouer** en un bouton.

**Fin de partie** : vainqueur, score, et deux ou trois titres humoristiques **calculés sur ce qui s'est vraiment passé** (« Artificier involontaire » : a fait couler quelqu'un avec un baril allumé par un autre ; « Voleur de navire » : abordage réussi ; « Revenant » : a gagné un round après être passé en chaloupe ; « Saboteur » : a gagné un round par sabotage ; « Pivot du port » : touche juste après un pivot sur une bitte). Jamais de statistique inventée.

**Manettes** : chaque manette ne pilote que son joueur ; le clavier pilote au plus un joueur d'appoint ; une manette débranchée met le jeu en pause et peut se rebrancher ; une manette qui s'allume en cours de partie ne rejoint pas le round ; tous les menus se font à la manette. Un mode **Entraînement** permet de naviguer seul, sans round ni victoire.

**Confort** : réduction des secousses et des flashs, volume, plein écran ou fenêtre.

---

## 12. Feuille de route

| Étape | Contenu | Condition pour passer à la suivante |
|---|---|---|
| **1 — La preuve du fun** | Bassin d'essai, navires, bordées, grappin, barils, courant, chaloupe et abordage, rounds « Dernier capitaine », 1 à 4 manettes, bots simples, version jouable sans éditeur, test d'export web | Une soirée à quatre vrais joueurs où les interactions produisent spontanément des situations drôles et mémorables |
| 2 — Ce que le test a appris | Corrections issues du test, réglages, bots améliorés, export web publié sur le site des testeurs si faisable | Second test positif |
| 3 — Profondeur | Dégâts localisés (voile, flancs), objets à ramasser (accélération, réparation, bouclier, chaîne qui barre un passage ; **flammes** : pendant 6 s les gâchettes crachent des jets de feu courts et continus sur les flancs au lieu des boulets, petits dégâts tant que la cible reste dedans, barils et mines s'enflamment ; leurre et transformations sous-marin / montgolfière à trancher, une seule transformation à l'essai), deuxième arène, barrage destructible | Les nouveaux éléments enrichissent les interactions au lieu de les noyer |
| 4 — En ligne | Parties en ligne avec code de salle, vue globale conservée, hôte faisant autorité | Quatre joueurs à distance finissent une partie et rejouent |
| 5 — Meneur de jeu | Directeur d'événements à règles (caisses à la dérive, courant changeant…), réglable désactivé / standard / chaos, à graine | Il crée de la variété sans injustice perçue |

Le directeur IA suit les règles d'équité de la V1 : dangers annoncés et évitables, aucun handicap ni bonus caché, aucune donnée personnelle, aucune IA générative pendant la partie.

---

## 13. Pièges à éviter (vérifiés à chaque étape)
- Le tir par le flanc frustre parce que le joueur ne comprend pas son cap.
- Un joueur tourne en rond loin de tout sans jamais être inquiété.
- Le gagnant est presque toujours celui qui apparaît au meilleur endroit.
- On reste bloqué après une collision.
- Trop d'effets visuels : on ne sait plus d'où vient le danger.
- **La chaloupe s'ennuie** (rien à faire) ou **la chaloupe énerve** (abordages trop faciles, sabotage sans contre-jeu).
- Un joueur immobilisé au grappin par les autres.
- Une règle qu'il faut expliquer de vive voix pendant la partie.
- **Couler exprès devient une stratégie.**
- Une mort que le joueur juge incompréhensible ou injuste.
- Beaucoup de fonctions, aucune interaction drôle entre elles.

## 14. Honnêteté des résultats
Ne jamais annoncer un test comme réussi s'il n'a pas été exécuté. Distinguer ce qui a été lancé et vérifié, ce qui a seulement été relu, et ce qui n'a pas pu être testé. N'inventer aucun rendu, aucune mesure, aucun retour de joueur.

> Le succès ne se mesure pas au nombre d'armes ni de modes. Il se mesure aux moments où les joueurs se gênent, se sauvent sans le vouloir, se volent leur navire, éclatent de rire et disent tout de suite : « On en refait une ? »

---

# PARTIE 5 — Le plan de l'étape 1 (fichier docs/PLAN.md)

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

---

# PARTIE 5 — Le prompt de l'étape 1 (fichier docs/PROMPT-ETAPE-1.md)

> **ARCHIVÉ (18 décembre 2026) : ce prompt n'est plus une consigne de production.** Il date du début du projet. La chaloupe, les barils et les rounds « Dernier capitaine » qu'il décrit ne sont plus d'actualité (la chaloupe est abandonnée). La référence est docs/FICHE.md pour l'état du jeu, puis la bible pour l'intention.

# PROJECT MAELSTROM — PROMPT ÉTAPE 1 : LA PREUVE DU FUN

**Destinataire : Claude Code.** À lire avec `BIBLE.md`, qui décrit le jeu visé. Ce prompt fixe le périmètre de l'étape : ce qui n'y figure pas est hors périmètre, même si la bible en parle.

## Objectif unique
Démontrer, **avec quatre vrais joueurs sur un même écran**, que les interactions entre navires, chaloupes, grappins et barils produisent spontanément des situations drôles et mémorables.

Le commanditaire est concepteur, pas développeur : il ne lira pas le code et n'ouvrira pas l'éditeur Godot. **Chaque sous-étape se termine par une version qu'il lance d'un double-clic**, avec sur une page ce qu'il doit essayer.

## Cadre technique
- Nouveau projet dans `~/Documents/maelstrom/`. Copie `BIBLE.md` dans `docs/`.
- Godot 4.7.2 est installé dans `/Applications/Godot.app`. Vérifie la version réelle avant de choisir les API. GDScript typé.
- **Lancement sans éditeur**, trois niveaux à bien distinguer dans tes comptes rendus :
  1. `Jouer.command` à la racine : lance le jeu d'un double-clic avec le binaire Godot installé (`--path`), sans ouvrir l'éditeur. Il ne marche que sur un Mac où Godot est installé. Obligatoire à chaque sous-étape, vérifié par un vrai lancement.
  2. Une application macOS autonome, à envoyer aux testeurs. Nécessite les modèles d'export Godot : s'ils manquent, **demande avant de les télécharger** (plusieurs centaines de Mo).
  3. La version web, si elle fonctionne.
- Architecture prête pour le réseau, mais **aucun code réseau** : simulation à pas fixe séparée de l'affichage, joueurs et bots qui agissent uniquement par des commandes par tick, une seule source de vérité, entités à identifiant stable, hasard à graine (bible, section 9).
- Tous les réglages dans une ressource de configuration unique. Aucun service externe, aucun asset sous licence. Formes primitives et placeholders originaux.

## Hors périmètre de l'étape 1
Réseau et jeu en ligne, directeur IA, objets à ramasser, bouclier, dégâts localisés, barrage destructible, deuxième arène, écran partagé en plusieurs vues, campagne, progression, habillage final.

## Sous-étapes (chacune se termine par une version jouable)

### 1a — Le navire est amusant
- Bassin d'essai en greybox (64 × 36, îlots, bords, vue d'ensemble fixe), un à quatre navires pilotés à la manette, clavier en appoint.
- Navigation à inertie, bordées bâbord et tribord avec **arcs de tir visibles** et recharge, cibles d'entraînement flottantes, collisions et dégagement.
- Gestion des quatre manettes (bible, section 11) et mode Entraînement.
- **Test d'export web minimal dès maintenant** (mono-thread, compatible hébergement statique de type GitHub Pages) : le navire se lance-t-il dans le navigateur, plusieurs manettes y sont-elles reconnues, est-ce fluide ? Rapporte ce qui coince. Ne publie rien en ligne. Si l'outillage manque, signale-le et ne laisse pas ce test bloquer la suite.
- **À faire essayer** : dix virages, s'aligner et toucher une cible des deux côtés, se percuter à deux.
- **Critère** : piloter, s'aligner et toucher est intuitif en moins d'une minute. Ne rien ajouter tant que ce n'est pas le cas.

### 1b — Le port s'en mêle
- Barils (mèche visible et sonore, explosion avec dégâts décroissants, réaction en chaîne bornée, réapparition sûre), courant, bittes d'amarrage.
- Grappin sur navire, baril et bitte : traction, remorquage, pivot, rupture, limites anti-immobilisation (bible, section 4).
- Système d'événements avec auteur, attribution, ordre de résolution par tick (bible, section 7).
- **À faire essayer** : les situations de référence 1, 4 et 5.

### 1c — Couler n'est pas perdre (bac à sable, sans score)
- Naufrage → chaloupe : invulnérabilité, fragilité, retour après 3 s, poussée de barils, mèche.
- Navire abordable, zone de proximité, jauge, changement de capitaine, protection de 2 s, une tentative à la fois (bible, section 5).
- Grappin sur chaloupe.
- Pas encore de rounds : on joue librement pour juger si la chaloupe et l'abordage sont amusants.
- **À faire essayer** : les situations de référence 2 et 3 ; passer une minute en chaloupe et dire si l'on s'est ennuyé.

### 1d — Gagner un round
- Rounds : départs sûrs, « Dernière chance ! » et son nouveau compte à rebours après abordage, victoire par sabotage, tempête de 60 à 90 s, fin absolue, départage, partie au meilleur de cinq, mort subite unique (bible, section 6).
- Annonces et sons des moments clés.
- **À faire essayer** : la situation de référence 6, une partie complète de cinq rounds.

### 1e — Prêt pour la soirée
- Écran « Appuyez sur A pour rejoindre », choix de couleur, prêt, bots pour les places vides.
- Bots simples, y compris en chaloupe (bible, section 10).
- Résultats avec deux ou trois titres calculés, **Rejouer** en un bouton.
- Application macOS autonome si possible, et nouvel essai d'export web avec le jeu complet.
- **À faire essayer** : une partie à quatre, puis une revanche immédiate.

Si le calendrier se tend, retirer d'abord les bittes d'amarrage, puis les titres de fin. Jamais la chaloupe ni le grappin.

## Vérifications obligatoires
- **Tests automatiques sans affichage**, sur la simulation : la recharge des bordées est respectée ; la coque n'est jamais négative ; un naufrage ne se produit qu'une fois ; l'abordage est impossible au-dessus de 40 % et pendant les protections ; une chaîne de barils reste bornée ; un round se termine toujours ; rien n'est hérité d'un round à l'autre ; même version, même état de départ, même graine et mêmes commandes donnent la même partie (limites documentées).
- **Cas limites ciblés** : deux chaloupes tentent le même abordage au même instant ; un navire coule pendant le tick où son abordage se termine ; le dernier navire est coulé par un baril allumé par une chaloupe (sabotage), par un baril que personne n'a allumé (nul), par la tempête (nul) ; un abordage se termine à la 90e seconde ; une chaloupe revient alors que la tempête est minimale ; trois grappins visent le même navire.
- **Parties de bots accélérées** : au moins 50 rounds à quatre bots sans blocage. Relève la durée moyenne des rounds, le nombre de naufrages, d'abordages réussis, de victoires par sabotage et de victoires « revenant ». Signale ce qui paraît déséquilibré.
- Le jeu lancé réellement à chaque sous-étape, avec capture d'écran. Les bots ne remplacent pas le test humain : ne présente jamais leurs résultats comme une preuve de fun.

## Protocole de la soirée test (à préparer dans `PLAYTEST.md`)
Quatre joueurs, 30 minutes, pas de tutoriel parlé : on donne les manettes, l'écran des cinq phrases suffit. Les mesures en gras sont celles qui départageront les versions suivantes.
- **Temps avant que chacun comprenne les deux flancs et le grappin.**
- **Temps avant le premier vrai affrontement de chaque round.**
- **Part des naufrages qui viennent du décor** (baril, courant) plutôt que d'un tir direct.
- **Ce que font les joueurs en chaloupe** : s'amusent-ils, attendent-ils, agacent-ils ? Combien de temps y passent-ils ?
- Abordages tentés, réussis, déjoués, et ceux rendus possibles par un troisième joueur. Victoires par sabotage. Quelqu'un a-t-il coulé exprès ?
- Morts jugées injustes ou incompréhensibles.
- Une règle a-t-elle dû être expliquée de vive voix ? Laquelle ?
- À chaque joueur : « Quelle situation t'a fait rire ou surpris ? » et **« Tu veux en refaire une, pourquoi ? »** (la mesure la plus importante).
Prévois une fiche d'une page imprimable pour noter tout cela pendant la soirée.

## Ce que tu rends à la fin de chaque sous-étape
En quelques lignes, en français simple :
1. Comment lancer la version (le double-clic) et quoi essayer.
2. Ce qui fonctionne réellement et a été vérifié, ce qui a seulement été relu, ce qui n'a pas pu être testé.
3. Les décisions prises seul, et pourquoi (également consignées dans `docs/JOURNAL.md`).
4. Les questions qui demandent un arbitrage du commanditaire, s'il y en a.

En fin d'étape, ajoute les trois changements qui, selon toi, rendraient la soirée test la plus drôle.

## Commence maintenant
Crée le projet, écris un plan court dans `docs/PLAN.md`, puis attaque la sous-étape 1a. Les règles des sous-étapes suivantes sont fixées dans la bible : n'attends pas d'autre arbitrage pour commencer.
