# PROJECT MAELSTROM — BIBLE DU JEU (V2)

**Commanditaire : Opening Worlds** · Nom de travail provisoire, pas un nom commercial.
**Statut : document permanent.** Il décrit le jeu visé et les règles qui ne changent pas d'une étape à l'autre. Chaque étape de production a son propre prompt court, qui renvoie à cette bible. En cas de conflit, le prompt d'étape décide du périmètre et la bible de l'intention.

---

## 1. Le jeu en une phrase

> Jusqu'à quatre amis, une manette chacun, un seul écran : de petits navires corsaires se canonnent par le flanc, s'accrochent au grappin et font sauter les barils du port. Celui qui coule n'est pas éliminé : il continue en chaloupe, sabote, et peut voler le navire d'un autre à l'abordage.

**La signature du jeu, c'est la chaloupe.** Couler n'est pas une fin, c'est un changement de rôle. C'est ce qui crée les vengeances, les retournements et les rires, et ce qui supprime l'ennui de l'éliminé : **personne n'est jamais éliminé d'un round.**

### Toutes les règles en cinq phrases
C'est l'écran de chargement du jeu. Si une règle ne peut pas s'y ajouter en une phrase, elle n'entre pas dans le jeu.
1. Pousse le stick pour naviguer, les gâchettes tirent à gauche et à droite, A lance le grappin.
2. Coulé ? Tu continues en chaloupe : pousse les barils et allume leur mèche.
3. Un navire qui fume peut être abordé : colle-toi à lui pour le voler.
4. Ta chaloupe est touchée ? Elle revient trois secondes plus tard.
5. Le dernier capitaine gagne le round… ou la chaloupe qui coule le dernier navire.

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
7. **Personne n'attend.** Couler fait passer en chaloupe, pas sur la touche. Le temps mort est minimal du menu jusqu'à la revanche.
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
Quand la coque atteint 0, le navire coule et le joueur passe **en chaloupe** (section 5). L'épave sombre en quelques secondes et ne bloque rien.

---

## 5. La chaloupe — mécanique signature

### Intention
Le joueur qui coule reste dans la partie avec un rôle différent : plus faible, plus agile, saboteur. Il peut changer l'issue du round, sans jamais être plus avantagé qu'un capitaine. Couler exprès ne doit jamais être un bon calcul.

### Règles vues par le joueur
- **Coulé ?** Tu apparais en chaloupe à l'endroit du naufrage.
- **La chaloupe** est lente, agile et fragile : pas de canon, pas de grappin. Elle **pousse les barils** au contact et peut **allumer leur mèche** (bouton A). C'est l'arme du saboteur.
- **Touchée** par un boulet ou une explosion, elle sombre et **revient 3 s plus tard** à un endroit sûr, à l'intérieur de la zone de tempête. Les collisions avec un navire ne la détruisent pas : elles la repoussent.
- **Un navire qui fume est abordable** (coque à **40 % ou moins** : fumée, pavillon en berne, son distinct). Une chaloupe qui reste **tout près de lui** remplit une jauge visible au-dessus des deux bateaux ; quand elle est pleine, le joueur de la chaloupe prend le navire et l'ancien capitaine passe en chaloupe.
- **Le capitaine se défend** : fuir (il va plus vite), tirer, arracher la chaloupe au grappin, ou la faire sauter avec un baril.

### Règles fines (le joueur n'a pas besoin de les connaître)
- **Proximité, pas contact exact** : l'abordage se joue dans une petite zone autour de la coque (environ **1,2 unité**), pour que les collisions ne repoussent pas la chaloupe à chaque tentative. Jauge pleine en **1,5 s**. Si la chaloupe sort brièvement de la zone, la jauge redescend doucement au lieu de repartir à zéro.
- **Une seule tentative d'abordage à la fois par navire.** Si deux chaloupes arrivent ensemble, la première arrivée aborde ; l'autre attend.
- **Changement de capitaine** : le navire reste le même objet, seul son pilote change. Il garde sa coque (sans soin), sa vitesse, son cap et ses recharges. Son grappin sortant casse ; les grappins adverses déjà accrochés restent. L'ancien capitaine apparaît en chaloupe juste à côté.
- **Navire fraîchement pris : 2 s sans abordage possible** (signal visible), pour empêcher la reprise immédiate. Il reste vulnérable aux tirs.
- **Invulnérabilité** : 2 s à l'apparition d'une chaloupe, visibles. Pendant ce temps, elle ne peut ni allumer de mèche ni aborder.
- Aucun nombre maximal d'abordages : la durée du round suffit à éviter les boucles. Un plafond (un abordage réussi par joueur et par round) existe en réglage, **désactivé par défaut**, à activer seulement si le test montre des prises en chaîne pénibles.

### Garde-fous d'équilibre
- Un navire volé reste faible (40 % ou moins) : l'abordage est une seconde chance, pas un jackpot.
- La chaloupe ne gagne un round que dans un cas rare et spectaculaire (section 6).
- À mesurer au test : vitesse de la chaloupe, taille de la zone d'abordage, seuil de 40 %. Observer combien d'abordages viennent d'une **aide involontaire d'un troisième joueur** (un grappin qui ramène le navire vers la chaloupe) : c'est exactement la situation recherchée.
- Si les chaloupes deviennent pénibles plutôt que drôles, on resserre d'abord le seuil d'abordage.

---

## 6. Gagner un round

### Pour le joueur
**Le dernier capitaine gagne le round… ou la chaloupe qui coule le dernier navire.**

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
