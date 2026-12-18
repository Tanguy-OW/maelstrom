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

## Le chaos du décor, après l'audit de GPT (18 déc.)

GPT a audité toute la documentation. Son reproche principal : le jeu a perdu le chaos promis par la bible. Les armes font des dégâts, mais le décor ne provoque rien. Tanguy a demandé d'améliorer le jeu tout de suite, sans attendre le test.

- **Barils de poudre** : les anciennes cibles d'entraînement sont devenues des barils. Un tir suffit à en faire sauter un, et l'explosion fait sauter les voisins, avec une mèche de 0,22 s entre chaque baril pour qu'on voie la chaîne. Dans le feu, la mèche dure 1,1 s. Dégâts : 30 au centre. Le naufrage est compté au tireur du premier baril. Un baril qui revient d'une explosion ou d'un grappin saute contre une coque. Les bots tirent sur un baril quand un ennemi est à côté.
- **Grappin** : le câble se raccourcit (5 unités par seconde) et tire la cible, qui garde la barre. Il peut aussi accrocher un baril pour le remorquer, puis le lâcher.
- **Soufre** : la barre s'affole, avec une oscillation et un virage 1,8 fois plus vif, au lieu de tourner en rond. **Fumée** : dispersion des tirs ramenée de 30° à 12°.
- **Kraken** : dans la Baie, il frappe de lui-même toutes les 14 s, là où les navires sont les plus serrés, après 2 s de bulles. Le fil de la partie affiche « Le kraken ».
- **Bassin d'essai** de retour au menu, à côté des deux autres cartes.
- **Objectifs** : 7 naufrages en chacun pour soi, 8 en équipes. Mesure sur 18 parties de 3 minutes entre bots : 8 à 16 naufrages par partie, 2 à 7 pour le meilleur joueur, 2 à 8 pour un camp.
- **Tests** : 99 réussis. Ceux du grappin et du soufre ont été réécrits pour les nouvelles règles, et des tests ont été ajoutés pour les barils (chaîne, attribution, retour, mèche dans le feu) et pour le kraken.

## Courant, bittes d'amarrage, ports de réparation (18 déc.)

Demande de Tanguy : ajouter le courant et les points d'amarrage de la bible, et des ports où l'on se répare lentement en restant vulnérable.

- **Courant** : boucles fermées dans l'ArenaDef. Le maelström autour du kraken (2,6 u/s), le tour des canaux du port (1,8 u/s) et une boucle en diagonale dans le Bassin (2,0 u/s). La dérive est ajoutée à la position de tout ce qui flotte, sans toucher à la barre. À l'écran, des traînées d'écume (MultiMesh) filent dans le sens du courant.
- **Bittes d'amarrage** : des rochers de type « bitte » (rayon 0,45), donc aussi des points d'ancrage pour le grappin. Sans arme d'avant, A lance une amarre à 7,5 u au plus, et le navire pivote 2,5 s. Dans le port, elles sont plantées sur les angles des quais, et l'amarre passe au-dessus du dernier mètre de quai.
- **Ports de réparation** : 2,5 PV/s à moins de 3 u/s, sans protection. L'annonce « Réparation au port » n'apparaît que quand la réparation commence. Les bots abîmés y vont quand personne n'est tout près.
- **Mesure entre bots** (18 parties de 3 min) : 8 à 16 naufrages, 2 à 24 amarres et 0 à 57 points de coque réparés au port par partie. Toutes les parties vont à leur terme.
- **Tests** : 106 réussis (courant, amarre, port).
- GPT a envoyé une bible V3, rangée dans docs/archives/BIBLE-V3-GPT-original.md. Elle n'était pas encore adoptée : elle a été écrite avant les ajouts du jour et reprend l'erreur sur la protection de 3 s.

## Bible V3 adoptée (18 déc.)

Tanguy a demandé d'adapter la bible V3 de GPT pour en faire la référence. Elle est dans docs/BIBLE.md. Le texte original de GPT et l'ancienne bible V2 sont dans docs/archives, avec le prompt et le plan de l'étape 1.

- **La comparaison des protections après touche est retirée.** Le jeu n'a pas de protection globale après une touche : c'était l'erreur de la fiche dont GPT était parti.
- **Passent en [ACQUIS], avec les valeurs du code** : barils, grappin physique, courant, bittes, ports de réparation (nouvelle section), kraken automatique, pont-levis qui repousse, objectifs 7 et 8, Bassin dans le menu.
- **Deux points [À TRANCHER] pour Tanguy** : la mèche des barils (immédiate ou 2 s), et le déclenchement du kraken (automatique, par un tir, ou les deux).
- **Ajouts** : deux situations de référence (le port de réparation guetté, la sortie du maelström à l'amarre). Le premier test compare le retour à 3 s ou 1 s et la mèche des barils.

## Mèche de 2 s pour les barils (18 déc.)

Tanguy a tranché : un tir ou le feu allume la mèche d'un baril pour 2 s. Pris dans une explosion, un baril saute 0,35 s plus tard. Pendant la mèche, l'étincelle clignote de plus en plus vite, le baril tremble, et un cercle rouge de la portée de l'explosion apparaît sur l'eau, de plus en plus net. Une mèche allumée garde son auteur, même si un autre pousse ou remorque le baril. Les bots s'éloignent d'un baril allumé. 109 tests. Bible et fiche à jour.

## Grappin : câble visible et bots qui le gardent (18 déc.)

Signalé par la session « Ressources graphiques » : sur deux parties filmées, 3 grappins seulement, tous rompus en moins de 0,6 s, et un « petit bloc beige » à l'écran.

- **Le câble ne s'étirait plus** : look_at remettait l'échelle à 1, et il restait un bout de corde de 1 u devant la proue. La base est maintenant posée à la main. Le câble est goudronné, sombre et teinté de la couleur du joueur. Il part en arc au lancer (0,18 s), et le croc mord le bordage côté tireur.
- **Le croc** a quatre branches en fer sombre et un anneau de la couleur du joueur.
- **Bots** : ils lâchaient dès qu'une cible passait sur un flanc, après 0,8 s. Désormais, sur un navire, ils tirent au moins 1,2 s et lâchent quand la cible est sur un flanc dont le canon est prêt. Un baril, ils le remorquent jusqu'à la cible. Mesure sur 12 parties : les câbles tiennent 1 à 3 s (avant : 0,8 s pour la plupart).
- Option de capture --vitrine-grappin.

## Kraken : les deux (18 déc.)

Tanguy a tranché : la frappe automatique reste, et des points sensibles s'y ajoutent. Au bout des six bras brille un bulbe doré, avec un anneau sur l'eau. Un tir dessus fait frapper le kraken (alerte de 1,5 s) sur l'ennemi du tireur le plus proche du bras, à 16 u au plus. Le naufrage est crédité au tireur. Le bras dort ensuite 20 s : le bulbe s'éteint et l'anneau disparaît. Sans ennemi à portée, « Personne à portée » s'affiche et le bulbe reste éveillé. Les bots tirent sur les bulbes. Mesure : 1 à 6 réveils par partie de 3 min dans la Baie. 113 tests. La bible n'a plus de point à trancher.

## Deuxième audit de GPT : V3.1 (18 déc., soir)

GPT donne 8,5/10 (7 au premier audit). Il conseille d'arrêter d'ajouter des fonctionnalités jusqu'au test humain. Ses points de règles ont été vérifiés dans le code, puis réglés :
- **Crédit des naufrages** : un coup fatal sans auteur adverse (kraken automatique, son propre baril, un équipier) compte pour le dernier adversaire qui a touché la victime dans les 5 s. Avant, personne ne marquait.
- **Prolongation** : 30 s au plus, puis « Égalité ! ». Avant, elle pouvait ne jamais finir.
- **Deux grappins sur une même cible** : la traction est partagée.
- **Chaînes de barils, ports, visée du kraken** : la règle était déjà nette dans le code. Elle est maintenant écrite dans la bible.
- **Lisibilité** : pastille « A » et anneau à la couleur du joueur sur une bitte à portée (humains seulement), aide « A : arme d'avant (sans arme : amarre) », disque rouge qui s'étend jusqu'au cercle de danger pendant la mèche.
- **Réglages d'essai F1 et F2** (retour en 1 s ou 3 s, kraken automatique oui ou non) pour les comparaisons du test. Le protocole de 60 minutes de GPT est repris dans la bible.
- 116 tests.

## Passe de lisibilité (18 déc., soir, demandée par Tanguy avant le test)

Il s'agit de la liste graphique du deuxième audit de GPT : mieux hiérarchiser ce qui est déjà visible, sans rien ajouter au décor.
- **Eau** : crêtes, écume et reflets atténués. Le relief des vagues est deux fois moins marqué.
- **Courant** : rubans fins aux bouts fondus, d'un bleu d'écume pâle, plus longs et moins nombreux (2 rangs au lieu de 3). On ne les confond plus avec les sillages.
- **Navires** : 15 % plus grands à l'écran, et leur anneau aussi. La coque de collision ne change pas.
- **Caisses** : un losange sur l'eau au lieu d'un anneau rond, avec un liseré sombre. Les navires ont des anneaux, les caisses des losanges : la caisse jaune ne se confond plus avec le navire jaune.
- **HUD** : pièce du score plus grosse (chiffre 32 au lieu de 24), barre de coque plus haute, boulets et tuiles d'armes plus grands.
- **Câble** : corde torsadée (torons clairs et sombres en spirale), qui luit un instant quand le croc mord.
- **Pas fait** : visage du kraken, falaises et végétation (passe artistique future, après le test).

## Cartes agrandies (18 déc., après le premier essai de Tanguy)

Tanguy : « les cartes sont vraiment trop petites ». Les trois cartes sont agrandies de 35 % (réglage `arena_scale` = 1,35) : la mer, les îles, les quais, les canaux, les courants et les bras du kraken. Les navires, les bittes et les ports de réparation gardent leur taille. La caméra suit déjà les navires : elle se rapproche quand ils se regroupent et ne montre la carte entière que s'ils s'éparpillent. Avec les bots (18 parties), toutes les parties vont à leur terme, avec 9 à 16 naufrages.

Caméra (même jour) : elle zoomait trop quand tous les navires se regroupaient. Largeur minimale cadrée portée de 34 à 64 unités, soit environ 40 % de la largeur de la Baie.

## Quatrième carte : le Lagon des Marées (18 déc.)

Tanguy : « Ajoute une nouvelle carte avec des concepts originaux ». C'est un lagon tropical coupé en deux par une barre de sable, avec deux idées liées :
- **La marée.** La mer reste haute 26 s ; pendant les 4 dernières, les hauts-fonds clignotent et une note l'annonce. Elle descend en 3 s, reste basse 16 s, puis remonte en 3 s. À marée basse, la barre centrale et quatre bancs en croissant sortent de l'eau : ce sont de vrais obstacles pour les navires, les boulets, les barils et les câbles. Il ne reste que deux passes, aux extrémités de la barre.
- **Les siphons jumeaux.** Il y a deux paires, une violette et une menthe, et ils ne s'ouvrent qu'à marée basse. Ils aspirent ce qui passe près d'eux ; qui atteint le cœur ressort par le jumeau, de l'autre côté de la barre, avec son cap et sa vitesse. Les barils allumés passent aussi. Le grappin lâche, et il faut 3 s avant de reprendre un siphon.
- **Le jeu que ça crée.** Mer haute, c'est le grand large : tout est ouvert. Mer basse, c'est un labyrinthe à deux passes, avec des raccourcis risqués.
- **Les bots** évitent toujours les bancs dans leurs trajets. Ils prennent les siphons quand ils passent à côté (11 fois en 3 parties de 2 min) et ne restent jamais coincés. Sur 6 parties de 3 min, toutes vont à leur terme, avec 8 à 14 naufrages.
- **Tests** : 8 nouveaux, 124 au total. Le décor reprend la terre tropicale de la Baie, sans les tentacules.

Lagon des Marées, deuxième version (même jour). Tanguy : « les bancs de sable sont trop petits : il faut que la carte change drastiquement avec la marée ».
- **À marée basse**, de grandes étendues de sable sortent : la barre centrale large, les barres d'ouest et d'est, une grande plage autour de chaque île à tour et deux langues de sable. Le lagon se coupe en quatre bassins, reliés par six chenaux étroits. Les siphons relient les bassins opposés en diagonale.
- **Pendant que la mer descend**, ce qui flotte au-dessus du sable glisse vers l'eau profonde (`tide_slide`), au lieu d'être éjecté d'un coup.
- **Les bots** ont deux cartes des chemins, une pour la mer haute et une pour la mer basse ; ils passent à la seconde dès l'alerte.
- **La course** a des portes dans les chenaux.

## Deux caisses, une arme secondaire (18 déc.)

Tanguy : « pas assez lisible, il y a des coffres et des couleurs partout ; se limiter à 2 types d'armes (et donc de coffres) : l'une principale et les autres secondaires (avant ou arrière) ». Ses réponses : retirer la caisse de réparation ; une seule secondaire, déclenchée par le même bouton qu'elle soit d'avant ou d'arrière.
- **Caisses** : il n'en reste que deux sortes. L'**ivoire** donne l'arme principale (flancs) ; la **violette** donne l'arme secondaire, tirée parmi les 10 armes d'avant et d'arrière, qui remplace la précédente. La caisse de réparation est retirée : on se répare dans les ports.
- **Un bouton** : A et B (K et I au clavier) font la même chose, quelle que soit la secondaire. Sans secondaire, A sert d'amarre près d'une bitte.
- **Cartouche** : deux cases au lieu de trois, aux couleurs des deux caisses.
- **Couleurs** : les siphons du Lagon passent au rose et au menthe, pour ne pas se confondre avec la caisse violette.
- **Tests et parties** : 125 tests passent. Les bots jouent sur les quatre cartes, et les parties vont à leur terme.

## Huit armes (18 déc.)

Tanguy : « un peu chaotique en termes de nombre d'armes et de leur fonctionnement ; on n'est néanmoins pas loin du chaos génial ». Je lui ai proposé 7 armes ; il a voulu garder aussi les bordées.
- **Ce qui reste dans les caisses** : javelots, lance-flammes, bordées et mortier (principale) ; bélier, grappin, mines et feu grégeois (secondaire).
- **Ce qui sort des caisses** : boulets ramés, canon de proue, soufre, appât à kraken, mur, huile, fumée. Leur code reste en place.
- **Tests et parties** : 126 tests passent. Avec les bots, les parties sont un peu plus meurtrières (10 à 22 naufrages) et vont toutes à leur terme.

## Troisième audit de GPT : 9/10 (18 déc.)

GPT recommande de ne plus rien ajouter avant le premier test à quatre, et de consolider la documentation. Ce que j'en ai appliqué :
- **Statistiques séparées.** La bordée de base se distingue de l'arme « bordées » (cause `bordee`), un simple choc d'une charge au bélier (cause `belier`). Sur 40 parties de bots : bordée de base 29 %, chocs 20 %, feu grégeois 13 %, lance-flammes 10 %, bélier 8 %, bordées 8 % des naufrages. Rapport complet dans docs/rapports/2026-12-18-bots-40-parties.md.
- **Lagon.** Les hauts-fonds sont sable au centre et turquoise au bord, au lieu de nappes de brume. Chaque paire de siphons a son symbole (carrés pour la rose, ronds pour la menthe), pour qui ne distingue pas les couleurs.
- **Bible V3.2.** Elle reprend :
  - les deux caisses, le bouton unique et les 8 armes actives (7 archivées) ;
  - la réparation dans les ports seulement ;
  - les quatre cartes avec leurs dimensions réelles, et le Lagon documenté ;
  - le HUD à deux cases et l'immunité limitée au grappin ;
  - 126 tests, et le protocole de test sur quatre cartes ;
  - de nouvelles choses à relever pendant le test : le mortier, les collisions, le score de l'Œil (35 s au mieux entre bots, contre 60 demandées) et les duels isolés sur les cartes agrandies.
- **Pas fait, car GPT conseille de l'attendre après le test** : musique, décors moins répétitifs, kraken plus expressif, plages moins géométriques.

## Plus de caisses (18 déc.)

Tanguy : « il manque un tout petit peu de caisses d'armes, non ? ». Retirer la caisse blanche avait supprimé une caisse sur trois, et les cartes agrandies avaient 82 % de surface en plus : on trouvait près de trois fois moins de caisses par surface de mer qu'au matin.
- **Caisses ajoutées.** Les anciennes places des caisses de réparation portent des caisses d'armes, une paire symétrique sur deux de chaque sorte. Il y a maintenant 12 caisses par carte (6 ivoire, 6 violettes), et 7 dans le Bassin (4 ivoire, 3 violettes).
- **Retour plus rapide.** Une caisse ramassée revient en 8 s au lieu de 12.
- **Effet.** Entre bots, les parties sont plus vives : 13 à 22 naufrages, et le score de 7 est plus souvent atteint avant la fin du temps. 126 tests passent.

## Audit de Mistral, et ce que Tanguy en a retenu (18 déc.)

Mistral donne 7/10 (docs/audits/2026-12-18-audit-mistral.md). Tanguy : « ok pour ses avis », puis :
- **Mortier retiré** (1 % des naufrages). L'huile ne revient pas : « ça fait double emploi avec le feu grégeois ».
- **« 3 armes principales c'est trop peu »** : deux armes à la place du mortier, ce qui fait 9 armes.
  - **Boulets ramés, rendus lisibles.** La chaîne est deux fois plus longue et en laiton. Autour du navire touché, une chaîne de laiton lestée de deux boulets tourne et pulse. Le ralentissement est plus net : 40 % de la vitesse pendant 4 s.
  - **Couleuvrine (nouvelle).** Un seul gros boulet, deux fois plus gros, rechargé en 2,6 s : 24 points de dégâts, la cible est fortement repoussée et le tireur recule. 6 coups par caisse. Gros éclair au tir, double explosion et gerbe d'eau à l'impact.
- **L'Œil du kraken se gagne à 30 s** de contrôle au lieu de 60 (les bots ne dépassaient jamais 35).
- **Effet sur 40 parties de bots** :
  - la couleuvrine coule 9 % des navires et les boulets ramés 3 % (ils ralentissent plus qu'ils ne coulent) ;
  - les 9 armes sont ramassées à parts égales (de 92 à 134 fois) ;
  - 3 parties de l'Œil sur 8 finissent avant les 3 minutes.
- Option de capture `--vitrine-canons`. 133 tests passent, dont un nouveau test de la couleuvrine.
