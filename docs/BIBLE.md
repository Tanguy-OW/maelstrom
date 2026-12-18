# MAELSTROM
## Bible de conception V3.2 — Le chaos naval

**Opening Worlds · 18 décembre 2026 · Nom de travail**

**Statut : référence de conception, adoptée par Tanguy le 18 décembre 2026. V3.1 du même soir : clarifications après le deuxième audit de GPT (8,5/10), sans nouvelle mécanique.** Rédigée par GPT à partir de la documentation du 18 décembre, puis adaptée par Claude au jeu réel le même jour. Elle remplace la bible V2, archivée dans docs/archives/BIBLE-V2.md. Le code, la fiche d'état réel (docs/FICHE.md) et les tests restent la référence de ce qui fonctionne effectivement.

> **Ce que l'adaptation a changé par rapport au texte de GPT**
> - **Protection après touche.** GPT partait d'une protection globale de 3 s après chaque tir. Elle n'existe pas : c'était une erreur de la fiche, corrigée depuis. Le jeu applique déjà la variante que GPT préférait (« P2 »). La comparaison P0 / P1 / P2 est donc retirée.
> - **Ajouts du 18 décembre.** Barils explosifs, grappin physique, courant, bittes d'amarrage, kraken qui frappe de lui-même et ports de réparation sont faits. Tanguy a choisi de les faire avant le test humain. Ils passent de [V3] ou [PLUS TARD] à [ACQUIS], avec leurs valeurs réelles. Ils restent à valider en jouant.
> - **Nouveautés.** Les ports de réparation (idée de Tanguy) sont ajoutés. Les objectifs de référence sont ceux du jeu : 7 naufrages en chacun pour soi, 8 en équipes.
> - **V3.1 (deuxième audit de GPT)** : cas de règles qui touchent aux scores tranchés et faits (crédit des naufrages par le décor, chaînes de barils, deux grappins, prolongation bornée), pastille d'amarrage, disque de mèche, réglages d'essai F1 et F2, protocole de test de 60 minutes. GPT recommande d'arrêter d'ajouter des fonctionnalités jusqu'au test.
> - **V3.2 (après le premier essai de Tanguy et le troisième audit de GPT, 9/10)**. Les cartes sont agrandies de 35 %, et une quatrième carte s'ajoute, le Lagon des Marées. Le jeu passe à deux sortes de caisses, une seule arme secondaire sur un seul bouton, plus de caisse de réparation, et 8 armes actives (7 archivées). Les statistiques séparent désormais bordée de base et arme « bordées », simple choc et charge au bélier. Cette bible est consolidée en conséquence. GPT recommande de ne plus rien ajouter avant le premier test à quatre.
> - **Tranchés par Tanguy le 18 décembre** : la mèche des barils (2 s) et le déclenchement du kraken (les deux : frappe automatique et points sensibles). Il ne reste rien [À TRANCHER].

### Comment utiliser cette bible

- **[ACQUIS]** : règle actuelle décrite dans la fiche du 18 décembre ou décision du commanditaire. Ne pas la réinterpréter silencieusement.
- **[V3]** : évolution proposée, à approuver puis implémenter par lots.
- **[TEST]** : paramètre de départ ou hypothèse à comparer in situ. Ne jamais présenter comme un équilibrage validé.
- **[PLUS TARD]** : hors du périmètre immédiat.
- **[À TRANCHER]** : deux options possibles ; le jeu fait l'une, la décision revient à Tanguy.

Toute réalisation commence par un état des lieux du projet réel. En cas de divergence avec une règle acquise, signaler le conflit et vérifier le comportement du code avant de modifier quoi que ce soit. Archiver les anciens prompts, ne pas les cumuler avec cette bible.

---

## 1. Vision du jeu

> **Quatre capitaines, un seul écran, des navires-jouets et un océan de catastrophes. On se canonne, on tend des pièges, on retourne le décor contre ses adversaires et, quand tout explose, on repart immédiatement à la chasse.**

**Promesse :** un party game de combat naval où chaque joueur peut transformer un accident en opportunité et provoquer des situations que personne n'avait prévues.

- Genre : action arcade, combat naval et épreuves multijoueurs.
- 1 à 4 humains, manettes, écran commun. Les bots complètent jusqu'à quatre navires.
- Parties courtes, rejouables immédiatement ; cinq modes.
- Public : soirées entre amis, familles et joueurs expérimentés. Accessible sans connaissances navales.
- Plateformes : PC Windows et macOS en priorité ; web pour faciliter les essais, selon performances et compatibilité des manettes.
- Univers original : corsaires fantaisistes, ports miniatures, bois peint, créature marine et accessoires disproportionnés.
- Pas de simulation réaliste, pas de campagne obligatoire, pas de progression qui avantage un joueur.

### Positionnement

Le plaisir vient d'abord du pilotage et de la manœuvre, ensuite des interactions systémiques, enfin de la victoire. Maelstrom doit donner l'impression de manipuler des jouets dans un bassin rempli de pièges.

La référence historique du genre aide à communiquer la sensation de navigation : aucun niveau, personnage, nom, son, visuel ou agencement d'interface d'un jeu existant ne doit être reproduit.

### Les six piliers

1. **Manœuvrer est amusant.** Le navire possède de l'inertie, mais on ne lutte jamais contre les commandes.
2. **La position compte.** Tirer par les flancs oblige à anticiper et se placer.
3. **Le décor joue.** Un objet ou un obstacle peut être exploité, pas seulement évité.
4. **Le chaos est créatif.** Combiner, dévier, propager et improviser produit des incidents mémorables.
5. **Le chaos reste lisible et juste.** Toute menace importante est annoncée, compréhensible et, si possible, évitable.
6. **Personne ne regarde les autres jouer.** Pas d'élimination durable ; réapparition et revanche rapides.

### Les cinq règles affichées au joueur

1. Pousse le stick pour naviguer, les gâchettes pour tirer sur les côtés.
2. Prends les caisses : ivoire pour l'arme des flancs (gâchettes), violette pour l'arme secondaire (A).
3. Sers-toi des armes et du décor pour piéger les autres.
4. Coulé ? Ton navire revient presque aussitôt. Abîmé ? Répare-toi au port, si tu oses.
5. Le mode choisi te dit comment gagner.

Les règles fines existent pour que le jeu soit juste, pas pour que le joueur les mémorise. La priorité est de comprendre en jouant.

---

## 2. Boucle de jeu

**Rejoindre → choisir carte et mode → manœuvrer → tirer, récupérer des armes ou détourner un piège → marquer → recommencer.**

À chaque instant, trois décisions doivent être intéressantes :

- Vais-je chercher une meilleure position, poursuivre un objectif ou fuir ?
- Est-ce que j'utilise mon arme maintenant ou est-ce que je conserve le dernier tir ?
- Est-ce que je vise le bateau ou ce qui se trouve autour de lui ?

Le jeu récompense le placement, la prise de risque et l'improvisation. Un navire sans arme spéciale reste dangereux ; aucun équipement n'est nécessaire pour retrouver la partie après un naufrage.

---

## 3. Commandes et navigation [ACQUIS]

| Action | Manette | Clavier |
|---|---|---|
| Naviguer | Stick gauche / croix | ZQSD / flèches |
| Flanc gauche | LT ou LB | J |
| Flanc droit | RT ou RB | L |
| Arme secondaire (avant ou arrière) ; sans arme : amarre | A (ou B, même effet) | K (ou I) |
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
| Protection après touche | Aucune ; seule une immunité de 3 s au grappin après en avoir subi un | Conserver [ACQUIS] |
| Réapparition | 3 s | Comparer 3 s et 1 s |
| Protection de départ | 2 s | Conserver, tester interruption au tir |

Dérive latérale modérée, cap et vecteur de déplacement distincts, petit recul au tir, impulsion lors d'un choc. Les quais bloquent et font rebondir sans infliger de dégâts de coque. Aucun navire ne doit rester coincé indéfiniment, être éjecté de l'arène ou traverser un obstacle solide. Les collisions doivent correspondre à la géométrie visible.

[TEST] Après la première validation, tester un éperonnage de proue contre flanc où la victime subit jusqu'à 10 PV et l'attaquant un tiers. Un choc frontal reste symétrique. Ne changer ce réglage que si le pilotage et le combat standard sont compris.

### La protection après impact [ACQUIS]

Le jeu n'a pas de protection globale après une touche : chaque tir porte, et les tirs groupés et les dégâts continus s'additionnent. Seuls les contrôles forcés sont bornés. Après un grappin ou un nuage de soufre, la cible ne peut plus en subir pendant 3 s. C'est la variante « P2 » que GPT préférait. Le calcul des « 33 s pour couler un navire » venait d'une erreur de la fiche et ne s'applique pas.

[TEST] Au premier test humain, vérifier que plusieurs joueurs ne peuvent pas rendre un quatrième impuissant, et que les naufrages restent lisibles.

---

## 4. Armes et caisses

### Organisation [ACQUIS V3.2]

Deux emplacements par navire : **l'arme principale** (flancs) et **une seule arme secondaire**, qui est d'avant ou d'arrière. Deux sortes de caisses, posées sur un losange (les navires ont des anneaux ronds). L'arme précise est tirée au hasard dans la catégorie de la caisse et remplace la précédente. Il n'y a plus de caisse de réparation : seuls les ports réparent (§5).

| Caisse | Emplacement | Armes possibles | Commande |
|---|---|---|---|
| Ivoire | Principale (flancs) | javelots, lance-flammes, bordées, boulets ramés, couleuvrine | LT/RT |
| Violette | Secondaire | bélier, grappin (avant) ; mines, feu grégeois (arrière) | A (ou B) |

Le flanc vide conserve toujours la bordée standard. Sans arme secondaire, A sert d'amarre près d'une bitte.

La caisse revient à son emplacement après 8 s, seulement lorsque la zone est libre. [ACQUIS 18 déc.] 12 caisses par carte (6 de chaque sorte), 7 dans le Bassin : les anciennes places des caisses de réparation portent désormais des caisses d’armes. Les caisses ne doivent pas apparaître sous une coque ou dans une zone fermée.

Ne pas ajouter d'armes. **Neuf armes sont actives** ; les sept autres (mortier, canon de proue, soufre, appât à kraken, mur, huile, fumée) restent dans le code mais ne sortent plus des caisses. [ACQUIS 18 déc., après l'audit de Mistral] Le mortier, qui ne coulait qu'1 % des navires, est retiré ; trois armes principales étant trop peu (Tanguy), les boulets ramés reviennent, rendus lisibles, et la couleuvrine s'ajoute. L'huile ne revient pas : elle ferait double emploi avec le feu grégeois (Tanguy).

### Catalogue V3 (les 16 armes ; seules les 9 actives sortent des caisses)

Les armes archivées sont marquées *(archivée)*. Les valeurs ci-dessous sont **des candidats [TEST]**, pas les réglages actuels attestés. Quantité = charges pour les armes discrètes, durée cumulée d'activation pour les armes continues. Première session : utiliser les réglages constatés dans le code (avec instrumentations) ; expérimenter ces valeurs ensuite, par famille.

| Arme | Fonction cible | Candidat de test | Contre-jeu et interaction |
|---|---|---|---|
| Mines (B) | Larguer une mine arrière | 3 charges ; armement 1 s ; 30 PV au centre | Gerbe visible ; tir ou baril déclenche la mine ; max. 2 actives par joueur |
| Feu grégeois (B) | Laisser une traînée inflammable | 5 s d'activation ; flaques 4 s ; 4 PV/s, brûlure 2 s | Éviter la trace ; embrase l'huile et les barils |
| Mur (B) *(archivée)* | Déployer un écran arrière mobile | 6 s, vitesse 80 % | Arrête les projectiles qui frappent l'écran ; flanquer ou attendre ; aucune invulnérabilité générale |
| Huile (B) *(archivée)* | Créer une zone de dérive | 3 charges ; flaque 7 s | Freiner avant d'entrer, contourner ; devient feu si embrasée |
| Fumée (B) *(archivée)* | Créer un nuage de confusion | 3 charges ; nuage 5 s | Réduit la précision des tirs dans le nuage (dispersion plafonnée, pas de perte de pilotage). [ACQUIS] dispersion ajoutée de 12° |
| Javelots (LT/RT) | Projectile rapide et étroit | 6 charges partagées ; 14 PV | Anticiper / casser la ligne de vue ; toucher des objets explosifs |
| Lance-flammes (LT/RT) | Jet court et continu | 6 s cumulées ; 10 PV/s à portée | Prendre de la distance ; enflamme huile et barils |
| Bordées (LT/RT) | Éventail de trois projectiles | 5 tirs ; 5 PV par projectile | Forte couverture, moins de précision ; effet de zone par barils |
| Boulets ramés (LT/RT) | Ralentir la manœuvre adverse | 10 tirs ; 5 PV, vitesse 40 % pendant 4 s ; chaîne de laiton lestée autour de la cible | Contourner ou rompre la ligne de tir ; ralentissement non cumulable |
| Couleuvrine (LT/RT) [ACQUIS 18 déc.] | Le coup qui fait mal, à bien placer | 6 tirs ; 24 PV, recharge 2,6 s, portée 20 m ; repousse fort la cible, recul du tireur ; boulet deux fois plus gros | S'écarter de l'axe du flanc ; la recharge longue laisse une fenêtre |
| Mortier (LT/RT) *(archivée)* | Obus en cloche, zone de chute annoncée | 3 tirs ; délai visible 1,1 s ; 25 PV au centre | Sortir du cercle ; détonation possible des mines et barils |
| Bélier (A) | Charge de proue et percussion | 3 charges ; 22 PV victime, 7 PV attaquant lors d'un choc valide | Esquiver ; ne pas doubler les dégâts de collision standard |
| Canon de proue (A) *(archivée)* | Tir frontal rectiligne | 5 tirs ; 12 PV | Quitter l'axe ; pratique pour poursuivre mais ne remplace pas les flancs |
| Grappin physique (A) | Attirer, remorquer, pivoter | [ACQUIS] câble 3 s au plus, recharge 1 s ; candidat 2 s / 2 s | La cible conserve ses commandes ; traction bornée, rupture et ancrage (voir §5) |
| Soufre (A) *(archivée)* | Brouiller la précision du virage | [ACQUIS] barre affolée 4 s (le navire zigzague, garde à peu près son cap ; sans barre, il tourne) ; candidat 1,5 s | Éviter le nuage ; rotation modifiée, jamais imposée ; immunité spécifique de 3 s ensuite |
| Appât à kraken (A) *(archivée)* | Déclencher un tentacule local | 2 charges ; alerte 1,5 s ; 28 PV au centre | Quitter le cercle ; effet de zone sur tous, lanceur compris |
| Réparation (blanc) *(retirée)* | Remplacée par les ports de réparation | — | — |

Les charges des deux flancs sont partagées, les recharges restent propres à chaque côté. Pour une arme continue, consommer le temps une fois par tick même si les deux gâchettes sont maintenues ; calibrer les dégâts par flanc et annoncer visuellement l'activité. Un emplacement épuisé revient à son fonctionnement standard sans input supplémentaire. Toute durée, recharge ou portée non spécifiée reste celle constatée dans le code jusqu'à décision explicite.

### Règles de dégâts et de contrôle [V3]

- Aucun empilement multiplicatif de ralentissements : garder l'effet le plus fort. Consolider l'effet de rotation du soufre sans le cumuler avec lui-même.
- Un effet continu possède une cadence stable (0,25 s candidat) et ne dépend pas du framerate. Les contacts d'un même jet ou d'une même flaque dans un tick ne multiplient pas les dégâts. Même type de feu : rafraîchie, pas de cumul ; huile embrasée et feu grégeois partagent l'état brûlure.
- Le grappin (et le soufre, archivé) accordent chacun 3 s d'immunité spécifique après relâchement/fin ; pas de nouvelle immobilisation ou de rotation forcée. Faire un test spécifique lorsque plusieurs adversaires ciblent le même navire.
- Les effets de contrôle ne peuvent jamais supprimer la possibilité de tourner ou de tirer, hormis pause, décompte de départ et naufrage.
- Dégâts d'aire décroissants entre centre et bord, avec signal visible. Les impacts sont attribuables au joueur qui a déclenché l'action, voir §8.
- Le tir ami (équipes et CTF) inflige 50 % des dégâts, effets hostiles attribués compris. Les contrôles nuisibles sur équipier suivent les mêmes limites. Un accident ne rapporte pas de point.

Les armes doivent avoir des fonctions différentes (précision, zone, contrôle, protection, déplacement). « Toutes les armes sont aussi fortes » est une hypothèse à mesurer, pas un fait. Relever leur utilisation, leur efficacité, leurs interactions et le ressenti.

---

## 5. La signature : le décor est une arme [V3]

### Le système de propriétés

Modéliser les interactions par propriétés, pas par gags programmés un par un :

- **Flottant** : dérive, courant, poussée.
- **Poussable** : collision avec des navires, explosion.
- **Accrochable** : grappin et traction.
- **Inflammable** : feu grégeois, lance-flammes, huile embrasée.
- **Explosif** : mèche, rayon, impulsion et attribution.
- **Ancrable** : point fixe permettant un pivot.
- **Activable** : déclenche un événement d'arène annoncé.

Un objet possède seulement les propriétés lisibles dans son apparence. Un réceptacle explosif n'est pas une caisse de bonus. Ne pas créer un nouveau bouton pour chaque objet.

### Barils de poudre [ACQUIS le 18 décembre, à valider en jouant]

- Barils cerclés de rouge, mèche sur le couvercle, distincts des caisses et des mines. Il y en a 4 à 8 par carte (6 dans le Bassin). On les pousse avec la coque et on peut les remorquer au grappin.
- Un tir (boulet, javelot, flammes, mine, mortier, tentacule) ou le feu **allume la mèche : 2 s** (décision de Tanguy du 18 décembre). L'étincelle clignote de plus en plus vite, le baril tremble, et un cercle rouge sur l'eau montre la portée de l'explosion, de plus en plus net. [V3.1] Un disque rouge s'étend du baril jusqu'au cercle : quand il le touche, ça saute. On a le temps de fuir, ou de pousser ou remorquer le baril vers un autre.
- Explosion : rayon 3,6, 30 PV au centre et la moitié au bord, recul. Elle touche tout le monde, déclencheur compris.
- Un baril pris dans une explosion saute 0,35 s plus tard, même si sa mèche brûlait déjà : la chaîne se voit, un baril après l'autre. Chaque baril ne saute qu'une fois.
- Un baril lancé (au grappin, ou projeté par une explosion) saute s'il heurte une coque à plus de 8 u/s.
- La chaîne est attribuée au joueur qui a touché le premier baril, même s'il a coulé depuis. Titre de fin : « Artificier ».
- Un baril neuf revient à sa place 9 s après l'explosion, seulement si la place est libre.
- Les bots tirent sur un baril quand un ennemi est à côté.

**Tranché le 18 décembre (Tanguy) : mèche de 2 s.** [TEST] Trois explosions au centre font 90 PV, presque une coque : mesurer la part des naufrages dus aux chaînes avant de toucher à la puissance. Une mèche allumée garde son auteur, même si un autre joueur pousse ou remorque le baril ensuite. Un baril lancé qui heurte une coque à pleine vitesse saute aussitôt. Les bots s'éloignent d'un baril allumé.

[TEST] Un budget de maillons par chaîne n'est pas en place. Les chaînes sont limitées par le nombre de barils de la carte.

### Le grappin physique [ACQUIS le 18 décembre, à valider en jouant]

Il reste une arme bleue (A), et non un équipement permanent. Chaque lancer consomme une charge, même raté. Relâcher le câble ne coûte rien.

- On le lance par la proue, et il accroche le premier obstacle valide dans les 10 u.
- **Sur un navire** : le câble se raccourcit (5 u/s, jusqu'à 3,2 u) et tire la cible vers soi. La traction se partage à 70 % sur la cible et 30 % sur le tireur. Les deux navires restent pilotables : c'est un bras de fer.
- **Sur un baril** : on le remorque, et il garde son élan quand on lâche le câble. On peut le lancer contre une coque.
- **Sur un point d'ancrage** (bitte, petit rocher, pied de tentacule) : on pivote autour.
- **Limites** : deux câbles au plus sur une même cible. [ACQUIS V3.1] Ils se partagent la traction : la cible n'est jamais tirée plus fort qu'avec un seul câble. Quand un câble se rompt, l'autre tient ; l'immunité de 3 s empêche seulement un nouvel accrochage. Rupture en cas d'obstacle, au-delà de 14 u, au bout de 3 s, à la disparition de la cible ou au deuxième appui sur A. Après la rupture, la cible est immunisée 3 s contre le grappin.
- [TEST] Candidats de GPT : câble 2 s et recharge 2 s, contre 3 s et 1 s aujourd'hui. Un seul câble par objet.

### Courant marin [ACQUIS le 18 décembre]

- Des boucles fermées, annoncées par des traînées d'écume qui filent dans leur sens. Tout ce qui flotte dérive : navires, barils, mines. La barre n'est jamais confisquée : on lutte contre le courant ou on s'en sert.
- Le courant est plein au milieu de la veine et faiblit vers les bords.
- Baie : **le maelström**, un tourbillon autour du kraken (2,6 u/s, large de 6). Port : le tour des canaux (1,8 u/s). Bassin : une boucle en diagonale (2,0 u/s).
- Aucun point de départ n'est dans un courant.
- [TEST] GPT proposait 1,5 u/s. À comparer au test si la dérive gêne plus qu'elle n'amuse.

### Bittes d'amarrage [ACQUIS le 18 décembre]

- Des poteaux de fonte avec un tour d'amarre en attente, 6 par carte. Dans le port, ils sont plantés sur les angles des quais.
- Sans arme d'avant, A lance une amarre sur la bitte la plus proche (7,5 u au plus) : le navire pivote autour pendant 2,5 s. Le grappin s'y accroche aussi.
- Usage : virage en épingle, sortie du maelström, fuite ou bordée surprise. Aucun nouveau bouton : A sert déjà à l'arme d'avant.
- [ACQUIS V3.1] **Pastille d'amarrage** : quand un joueur humain sans arme d'avant a une bitte à portée, un « A » à sa couleur flotte au-dessus de la bitte, avec un anneau sur l'eau. Pas de texte. L'aide du début de partie dit « A : arme d'avant (sans arme : amarre) ».
- Les bots s'amarrent pour présenter le flanc à leur proie.

### Ports de réparation [ACQUIS le 18 décembre, idée de Tanguy]

- Deux par carte, face à face. On les reconnaît à leur anneau sur l'eau, leurs pieux, leur passerelle et leur fanion vert à croix blanche.
- Presque immobile dedans (moins de 3 u/s, vitesse propre du navire, la dérive du courant ne compte pas), on reprend 2,5 PV/s : 40 s pour une coque vide. On n'y a aucune protection : l'idée est de reprendre de la vie pendant que les autres se battent, à ses risques.
- Dans le port, ils sont dans le Grand Bassin, au milieu de la bataille. Dans la Baie, sur les côtes ouest et est. Dans le Bassin, au pied des jetées.
- L'annonce « Réparation au port » apparaît quand la réparation commence, pas quand on passe devant.
- Les bots abîmés y vont si le port est plus proche qu'une caisse de soin et que personne n'est tout près.
- [TEST] Vérifier que ce n'est pas un refuge où l'on se cache trop longtemps. GPT conseille de ne rien changer avant le test. Leviers, si les humains en abusent : un plafond de réparation à 60 % de coque (les caisses de soin gardent alors leur intérêt), puis la place des ports.

### Situations de référence — critères qualitatifs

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

## 6. Naufrage : personne n'est éliminé [ACQUIS]

**La chaloupe, l'abordage, le vol de navire, la victoire par sabotage et le « dernier capitaine vivant » sont définitivement retirés du périmètre V3.** Aucun retour à ces systèmes sans décision explicite de Tanguy.

À 0 PV, un navire coule une seule fois, lâche ses éventuels objectifs et cesse de bloquer le passage. Il revient coque pleine et emplacements vides après 3 s (référence). Afficher le compte à rebours. La protection de départ dure 2 s (il n'y a pas de protection après une touche).

[TEST] Comparer 3 s / 1 s de délai, sans changer l'autre règle. Cible préférée : 1 s si l'annonce reste lisible. Protection visible ; elle cesse dès une action offensive effective (candidat), à tester contre les attaques opportunistes.

[V3] Prévenir le camping : choisir un emplacement navigable et dégagé parmi les points sûrs proches du départ du joueur ; préférer un point éloigné des menaces actives, de la zone immédiate d'un adversaire et des ponts fermés. Si aucune position idéale n'existe, utiliser le meilleur point valide avec protection. Pas de téléportation vers un objectif. En course, réapparaître au dernier point de contrôle validé, derrière l'axe de la prochaine porte, orienté vers celle-ci ; le progrès enregistré demeure inchangé.

---

## 7. Les cinq modes

Les modes partagent les mêmes commandes, navires et armes. Seuls changent les objectifs et les paramètres d'arène nécessaires à l'épreuve.

Les objectifs de référence ont été ramenés de 10 à 7 et de 15 à 8 le 18 décembre. Sur 18 parties de 3 min entre bots, il y a eu 8 à 16 naufrages par partie, 2 à 7 pour le meilleur joueur et 2 à 8 pour un camp. **Les formats suivants sont les candidats V3.** Le premier playtest utilise les durées originales et relève les résultats ; la durée et les seuils sont testés ensuite. Ne pas imposer un meilleur de cinq à tous les modes.

| Mode | Référence 18/12 | Candidat V3 |
|---|---|---|
| Chacun pour soi | 3 min, premier à 7 naufrages | 3 manches de 2 min, naufrages cumulés |
| Équipes | 3 min, premier camp à 8 | 90 s par manche, premier à 2 victoires, max. 3 manches |
| Œil du kraken | 30 s de contrôle (60 s jusqu'au 18 déc.), plafond 3 min | 2 min max., premier à 45 s de contrôle |
| Tour du kraken | 5 tours / 4 min max. | 3 à 5 tours selon la carte, 4 min max. |
| Coffres volés | 3 coffres / 5 min max. | 3 coffres, 4 min max. |

### 7.1 Chacun pour soi — l'épreuve de référence

Chaque adversaire coulé donne 1 point au responsable. Auto-naufrage : aucun point pour soi. Aucun point pour un simple dommage.

En V3, trois manches courtes, remise à zéro du monde entre elles, conservation du score cumulé. La dernière manche reste intéressante même pour le dernier (titres de fin indépendants du classement). Pas d'élimination.

Alternative à comparer : manche unique de 3 min avec victoire au temps, sans seuil prématuré, si enchaîner des manches brise l'action.

### 7.2 Équipes 2 contre 2

Deux camps : rouge/orange contre bleu/turquoise, symboles individuels. Tir ami à 50 % des dégâts, sans point. Un joueur peut aider son coéquipier à se dégager, détourner un baril ou tenir une route. [V3] Choix d'équipe avant lancement ; répartir les humains et compléter les camps par les bots, 2 navires par camp. Par défaut, garder les places actuelles.

Chaque manche se gagne aux naufrages ennemis, au chronomètre. Une manche nulle ne donne aucune victoire. Après trois manches au maximum, le camp avec le plus de victoires gagne. Égalité : prolongation unique bornée ou co-vainqueurs ; aucun joueur ne reste spectateur.

### 7.3 L'Œil du kraken

Un cercle doré signale la zone à tenir. Seul navire vivant (et non protégé par une réapparition) dedans : marque 1 seconde de contrôle par seconde. Deux navires ou plus : zone disputée, personne ne marque. Un navire en train de couler ne compte pas.

Le cercle change de place toutes les 30 s. La destination suivante se signale 6 s avant. Pendant son déplacement, aucun point ; après arrivée, marquage reprend. Les emplacements sont navigables, équilibrés par carte et jamais dans un obstacle fermé. Les naufrages ne donnent pas de points. Premier à 45 s ou meilleur au bout de 120 s (candidats). Les armes de déplacement prennent ici toute leur valeur.

### 7.4 Le tour du kraken

Tous les navires passent les portes de bouées dans l'ordre et dans le bon sens ; un passage valide ne peut être compté deux fois. Départ sur grille avec compte à rebours de 3 s, mouvements/tirs désactivés. La flèche indique la prochaine porte et le HUD le rang, le tour et la progression.

Les armes restent autorisées. Les ponts-levis du Port restent levés pour préserver le trajet. La réapparition se fait derrière le dernier passage validé ; couler volontairement ne doit jamais donner un raccourci. Aucune avance de porte due à une téléportation. Le premier arrivé gagne ; à l'expiration du chrono classer par tours, portes, puis progression le long du segment vers la prochaine porte (projection sur le tracé navigable, pas distance à vol d'oiseau à travers un obstacle). Égalité technique : co-vainqueurs.

Tester 3 et 5 tours. Si les combats disparaissent, travailler d'abord sur des portions larges et étroites alternées, des caisses sur trajectoires alternatives et les interactions du décor, pas sur un boost artificiel du dernier.

### 7.5 Coffres volés

Chaque camp possède un coffre au fond de son repaire. Toucher le coffre ennemi le transporte automatiquement ; toucher le cercle de son propre camp marque 1 point, même si son coffre est absent. Le coffre capturé réapparaît chez les adversaires immédiatement et dans une position sûre.

Le porteur est à 85 % de sa vitesse. [V3] Pour simplifier la règle : bordées de base autorisées, armes spéciales suspendues pendant le transport (leurs charges sont conservées et reprennent après dépôt). Vérifier le comportement réel avant d'appliquer cette proposition.

S'il coule, le coffre tombe au point navigable le plus proche. Un joueur du camp propriétaire qui touche son coffre le renvoie chez lui ; un autre joueur du camp adverse peut le récupérer ; sinon il revient après 20 s, avec compte à rebours visible. Au moment où un porteur coule, résoudre la chute avant tout dépôt ce tick ; pas de point si le porteur est déjà mort. Un navire protégé à son retour ne peut ni voler ni déposer un coffre avant fin de protection.

Premier à 3 points ou meilleur camp à la limite du temps. Pas de point pour les naufrages.

### Règle commune de fin

Résoudre tout un tick avant de comparer les scores. Éviter que l'ordre du tableau de joueurs décide d'une victoire.

À égalité finale, les modes de combat/contrôle/coffre passent à **une seule prolongation de 30 s maximum** [ACQUIS V3.1 : le chrono affiche « Prolongation » et les secondes restantes ; sans départage, la manche finit sur « Égalité ! »]. Seuls les ex æquo restent éligibles à la victoire ; tous les joueurs continuent de participer. En FFA/équipes/CTF : premier point qui départage ; KOTH : premier changement valide qui rompt l'égalité ; sinon classer co-vainqueurs. Si une prolongation reste nulle, pas de nouvelle prolongation. En course, appliquer le classement décrit plus haut, sans prolongation. Pas de tempête de mort subite tant que sa valeur n'est pas démontrée.

### Mode Soirée [PLUS TARD]

Orchestration des cinq modes existants, pas une nouvelle mécanique. Trois épreuves de cartes/modes variés, classement général. Proposition de points : 1er 4, 2e 3, 3e 2, 4e 1 ; égalité : moyenne des places occupées ; un mode par équipes donne la même note à ses coéquipiers. Choisir seulement les combinaisons de modes/cartes déjà validées. Remise à zéro entre épreuves, transitions brèves, nouvelle partie immédiate.

---

## 8. Attribution et cohérence de la simulation

Un dégât est un événement avec identifiants stables, tick, auteur (joueur ou environnement), cible, cause, objet source et éventuelle racine de chaîne. Les statistiques distinguent tirs directs, collision, pièges, explosions, décor et auto-naufrages. Le fil des naufrages affiche le responsable et la cause.

- Le tir direct qui termine un navire attribue le point à son auteur ennemi. Si plusieurs ennemis le coulent sur le même tick, crédit au plus grand dommage hostile accepté sur ce tick ; égalité par tirage déterministe à graine et sans préférence de place.
- Un piège, une mine, ou un baril déclenché porte le crédit du joueur initiateur de sa chaîne causale, indépendamment de qui le déplace ensuite. Une nouvelle mèche ne remplace pas l'auteur de la première. Co-action enregistrée en assistance (statistique, pas de point).
- [ACQUIS V3.1] **Coup fatal sans auteur adverse** (frappe automatique du kraken, son propre baril, son propre feu, un équipier) : le point va au dernier adversaire qui a touché la victime dans les 5 s précédentes. Sinon, personne ne marque, et le fil affiche « Le kraken » pour une frappe automatique. Un auto-naufrage ne rapporte jamais de point à soi-même. Cette règle vaut aussi pour le §9 : une frappe automatique ne rapporte rien par elle-même, mais elle ne vole pas le point d'un adversaire qui venait de toucher.
- [ACQUIS V3.1] **Chaînes de barils** : chaque baril garde l'auteur qui a allumé sa mèche, même si quelqu'un le pousse ensuite. Un baril pris dans l'explosion d'un autre saute plus tôt (0,35 s), mais garde son auteur s'il brûlait déjà ; sinon, il prend l'auteur du baril qui l'a fait sauter. Quand deux chaînes se rejoignent, chaque explosion compte pour l'auteur de son propre baril.
- Ne pas attribuer un point deux fois. Les dégâts sont bornés par les PV restants ; ne jamais laisser de coque négative.
- Assistance candidate : un autre adversaire ayant contribué par dégâts validés, traction sur la victime ou manipulation causale du danger dans les 5 s. Les titres humoristiques utilisent les événements observés, jamais une statistique inventée.

**Ordre du tick :** commandes et validations d'état → mouvements et collisions → tirs et dangers (chaînes différées) → application groupée des dégâts → naufrages et chutes d'objectifs → prises de caisses, passages de porte, dépôts et contrôle de zone des survivants → attribution, agrégation des scores → vérification de victoire. Les entités disparues ne peuvent pas agir sur la fin du tick. Au changement de manche, réinitialiser tous les états (projectiles, câbles, feux, protections, objectifs, chronos, graines de manche) sauf scores cumulés explicitement prévus.

---

## 9. Arènes

### Règles communes

[ACQUIS] Vue d'ensemble inclinée ; une scène par carte et un seul espace de jeu partagé. Les quatre cartes se choisissent dans le menu : Baie, Port, Lagon et Bassin. Chacune a ses barils, ses bittes et ses ports de réparation. [ACQUIS 18 déc.] Toutes sont agrandies de 35 % (réglage `arena_scale` = 1,35), les navires gardant leur taille : la surface augmente d'environ 82 %. [TEST] Vérifier que les quatre joueurs se retrouvent, et ne jouent pas deux duels isolés (GPT).

[V3] Une arène doit produire un style de combat distinct : zones de confrontation, routes secondaires, passages risqués, au moins une alternative à chaque fermeture dynamique. Les culs-de-sac existants peuvent être des lieux de butin à risque, mais pas des pièges sans contre-jeu. Une fermeture ne peut emprisonner définitivement un bateau. Les combinaisons carte/mode doivent toutes avoir un parcours valide et des emplacements de départ sûrs.

| Carte | Dimensions | Identité | Modification V3 |
|---|---:|---|---|
| Bassin d'essai | 86 × 49 | Compact, affrontements immédiats | [ACQUIS] de retour dans le menu ; banc d'essai des systèmes |
| Baie du Kraken | 149 × 84 | Grands espaces, récifs, criques et arches | Kraken et raccourcis interactifs |
| Port de contrebande | 135 × 78 | Canaux étroits, ponts, Grand Bassin | Valoriser les ponts-levis et les pièges de chenaux |
| Lagon des Marées | 130 × 76 | La carte change avec la marée : grand large, puis quatre bassins et des siphons | [ACQUIS 18 déc.] |

**Bassin d'essai.** Carte de référence pour valider la jouabilité sans nouvel habillage. Comparer la densité de rencontres et la lisibilité à celle des grandes cartes ; ne pas augmenter la surface pour simplement accueillir plus de décor.

**Baie du Kraken.** Tête centrale, six arches de tentacules, récifs, îles, quatre criques et le maelström autour de la tête. [ACQUIS] Le kraken frappe de lui-même. À partir de 12 s, puis toutes les 14 s, il vise l'endroit où les navires sont le plus serrés. Des bulles et un cercle l'annoncent 2 s avant ; la frappe fait 30 PV au centre. Le fil de la partie affiche « Le kraken », et le naufrage ne compte pour personne.

**Points sensibles [ACQUIS, tranché par Tanguy le 18 décembre : les deux].** La frappe automatique reste. En plus, au bout de chacun des six bras brille un bulbe doré, avec un anneau sur l'eau. Un boulet ou un javelot qui touche un bulbe éveillé fait frapper le kraken, après une alerte de 1,5 s, sur l'ennemi du tireur le plus proche de ce bras (16 u au plus). Le naufrage compte pour le tireur, avec le titre « Ami du kraken ». Le bras se rendort ensuite 20 s : le bulbe s'éteint et l'anneau disparaît. Sans ennemi à portée, rien ne se passe, et le bulbe reste éveillé (« Personne à portée »). Les bots tirent sur un bulbe quand un ennemi rôde près du bras. Entre bots, il y a 1 à 6 réveils par partie.

[ACQUIS V3.1] **Visée** : dans les deux cas, la cible est choisie au moment du déclenchement (sa position prévue un demi-instant plus tard), puis la zone de frappe reste fixe pendant l'alerte. On peut donc toujours s'écarter. Pour un point sensible, l'ennemi doit être à 16 u du bras au moment du tir.

[TEST] **Kraken automatique** (vigilance de GPT) : il vise les regroupements, qui sont les meilleures situations du jeu. Il ne faut pas que l'Œil du kraken punisse ceux qui jouent l'objectif. Au test, comparer la version A (automatique et points sensibles) à la version B (points sensibles seulement) avec la touche F2. Si B donne plus de combats directs, réduire la fréquence des frappes automatiques ou les réserver à certains modes.

**Lagon des Marées [ACQUIS 18 déc., demande de Tanguy : « des concepts originaux »].** C'est un lagon tropical. La mer reste haute 26 s (dont 4 s d'alerte : les hauts-fonds clignotent et une note l'annonce), descend en 3 s, reste basse 16 s, puis remonte en 3 s. À marée basse, de grandes étendues de sable sortent : la barre centrale, les barres d'ouest et d'est, une plage autour de chaque île et deux langues de sable. Le lagon se coupe alors en quatre bassins reliés par six chenaux. Pendant la descente, ce qui flotte au-dessus du sable glisse vers l'eau profonde. À marée basse, deux paires de siphons s'ouvrent, l'une rose à carrés, l'autre menthe à ronds ; elles relient les bassins opposés en diagonale. Un navire ou un baril qui atteint le cœur d'un siphon ressort par son jumeau, avec son cap et sa vitesse ; le grappin lâche, et il faut 3 s avant de reprendre un siphon. Les bots ont deux cartes des chemins, une par marée. [TEST] Les siphons ne doivent pas permettre d'abuser des raccourcis en course ni rendre impossible l'interception d'un porteur de coffre (GPT). [PLUS TARD] Des plages moins géométriques et une aspiration plus marquée à l'ouverture des siphons.

**Port de contrebande.** Canaux, huit culs-de-sac, Grand Bassin, Douane, phare. [ACQUIS selon journal] Ponts ouest/est levés 24 s, alerte sonore/lumineuse 4 s avant descente, descente 2,5 s, baissés 16 s, remontée 2,5 s. Collision active à mi-course selon le comportement documenté ; vérifier dans le code. En course, ouverts en permanence. [ACQUIS] Un bateau sous le tablier au moment où il se baisse est repoussé aussitôt hors du pont, sans dégâts (vérifié le 18 décembre). Le courant du port fait le tour des canaux et passe sous les ponts-levis ; un baril emporté attend devant un pont baissé. Le Grand Bassin doit rester une route praticable. Priorité aux barils et au grappling dans les canaux, pas à une troisième carte.

---

## 10. Caméra, lisibilité et direction artistique

### Caméra

[ACQUIS] Vue inclinée, perspective et caméra dynamique qui cadre les navires, selon le journal. Ce comportement existe malgré l'ancienne intention de caméra fixe.

[V3] Conserver une orientation stable. Ajustement doux de cadrage uniquement s'il améliore la lisibilité ; pas de zoom brutal à chaque mouvement. Ne jamais couper un joueur vivant, son point de réapparition immédiat ou un objectif critique hors champ. Si cela impose un recul excessif, adapter la carte, la taille visuelle des navires ou limiter le zoom. Les coordonnées de pilotage restent relatives au monde. Tester sur télévision à distance de canapé, pas seulement sur une fenêtre d'ordinateur.

Chaque joueur possède couleur, symbole de mât/anneau et profil de capitaine. Quand une coque disparaît derrière le décor, silhouette colorée sur ordinateur et anneau visible sur web ; le symbole reste identifiable. Les noms apparaissent au départ et à la réapparition. Les cinq planches de coque, le navire qui s'abîme, le pavillon, les sons et les effets expliquent son état sans devoir regarder constamment le HUD.

[TEST] Retour discret de recharge/latéralité : un bref flash sur le canon ou un petit repère uniquement lors du maintien de la gâchette, pas de grands arcs persistants. Comparer avec l'interface actuelle.

[ACQUIS 18 déc.] **Deux armes, deux caisses** (Tanguy) : chaque navire porte une arme principale (flancs, caisse ivoire) et une seule arme secondaire, d'avant ou d'arrière (caisse violette), déclenchée par un seul bouton (A, ou B). Plus de caisse de réparation : seuls les ports réparent. Les caisses donnent 9 armes : javelots, lance-flammes, bordées, boulets ramés et couleuvrine (principale) ; bélier, grappin, mines et feu grégeois (secondaire). Quand une règle ancienne de ce document parle de trois places d'armes ou de quatre caisses, c'est cette règle qui prévaut.

### DA : diorama arcade maritime

[ACQUIS V3.1] **Hiérarchie visuelle** (deuxième audit de GPT) : 1. mon navire (couleur, silhouette, cap) ; 2. le danger immédiat (mèche, frappe du kraken, projectile) ; 3. les autres joueurs ; 4. les opportunités (caisses, barils éteints, bittes) ; 5. le décor d'ambiance (écume, végétation, eau, rochers). Passe du 18 décembre : eau atténuée, courant en rubans doux, navires 15 % plus grands à l'écran, caisses sur losange (les navires ont des anneaux), HUD agrandi, câble en corde torsadée. Plus tard : visage du kraken, falaises et végétation moins répétitives.

- Navires-jouets trapus, canons et accessoires surdimensionnés, voile et fanion colorés ; bois peint, laiton, fer et pierre chaude.
- Formes facettées, arêtes chanfreinées, pas de contour noir systématique.
- Eau bleu profond / turquoise assourdi, écume claire, lumière chaude, ombres bleutées. Préserver le contraste des joueurs, pas de néon gratuit.
- Palette de référence : eau #0B5D7A vers #1CA3A8, écume #F4FAFC, bois #7A4B2A, laiton #F2B705, fer #2C2E33, voile #F5EFE6.
- Voile qui se bombe avec vitesse, gîte, animation informative, dégâts progressifs : brèches, voile déchirée, suie, feu sous 30 %. Ne pas ajouter de particules qui masquent la coque ou les zones dangereuses.
- Flammes facettées, gerbes, éclats de bois, explosion burlesque. Aucun gore.
- Décor moins contrasté que les bateaux et signaux de jeu. Tous les modèles/sons/éléments sont originaux ou utilisent une licence explicitement vérifiée ; documenter les licences des ressources importées, y compris les polices.

### Sons

Canons, recharge, impact, coque, cloche, grappin, mèche et alerte kraken : sons courts et différenciables. Le joueur doit entendre un danger sans regarder au bon endroit, sans saturation lorsque plusieurs se déclenchent. [PLUS TARD] Musique originale pirate, chaleureuse et comique, davantage rythmée que dramatique ; mixage séparé musique/effets.

---

## 11. Expérience multijoueur et interface

[ACQUIS] « Monter à bord » → sélection cartes/modes → partie → podium et titres humoristiques → Rejouer. Places libres complétées automatiquement. En partie : chrono, scores, fil des naufrages et cartouches en bas ; commandes pendant 8 s au début. Thème bois verni, laiton, parchemin ; Pirata One et Alegreya Sans.

[V3] Rejoindre à la manette sans confusion : A rejoint, B quitte, puis Start de l'hôte lance lorsque les participants présents sont prêts. Un appui accidentel de la manette d'un autre joueur ne doit pas démarrer pour tous. L'hôte contrôle les choix de carte/mode ; les autres peuvent rejoindre ou quitter avant départ. En jeu, pas de changement de joueur ou de bot automatique sans confirmation.

- Pause par Start/Échap ; tous les menus utilisables à la manette.
- Déconnexion manette : pause et message au joueur concerné ; conserver score et place, reconnexion sur confirmation ; option hôte de remplacer par bot si nécessaire.
- Cartouche : coque, recharge indépendante des flancs, deux cases d'armes (principale ivoire, secondaire violette) avec leur charge ou leur durée, score ou progression. Afficher l'information près du navire si elle est indispensable dans la seconde.
- Annonces : « +1 », arme obtenue, coque réparée, ponts et coffres. Éviter de couvrir le centre de l'arène ; ordre de priorité (danger immédiat, objectif, récompense).
- Fin : podium et trois titres issus des événements — « Pilleur d'épaves », « Artificier involontaire », « Toujours à l'eau », « Largueur de mines », « Capitaine du chaos » (critères mesurables, pas de statistique inventée). Rejouer présélectionné ; changer carte, mode ou retour.
- Entre manches : 3 à 5 s de tableau succinct, départ rapide, remise à zéro sauf résultats cumulés ; pas de long cinéma.
- Réglages V3 après validation : audio, réduction des flashs/secousses, plein écran/fenêtre, difficulté des bots et possibilité de modifier la durée.

---

## 12. Bots

[ACQUIS] Les bots produisent les mêmes commandes que les humains. Ils pilotent, contournent les obstacles, se servent des armes et jouent les cinq modes. Le journal rapporte des blocages de 1 à 5 % du temps selon la carte ; aucune preuve de plaisir humain.

[V3] Les bots doivent être des partenaires et adversaires imparfaits et amusants :

- Vision et réaction cohérentes avec un humain, pas de connaissance des tirages ou dangers futurs non annoncés.
- Capacité à éviter un baril allumé, utiliser huile/feu et grappin ; éviter de viser un coéquipier.
- Objectifs prioritaires selon mode (course, capture, contrôle) ; rôles d'attaque/escorte/défense cohérents dans les camps.
- Temps de réaction, imprécision, agressivité et prise de risque configurables. Facile : erreurs lisibles ; Normal : intentions équilibrées ; Expert : meilleur placement, jamais de bonus caché.
- Mesurer % temps immobilisé, temps de récupération après collision, fréquence des actions valides, répartition des victoires selon spawn/carte/graine. Un bot ne doit pas avoir un profil de tir trop optimal qui masque les difficultés des débutants.
- Ne pas utiliser de modèle génératif dans la partie. Comportements à règles, testables.

---

## 13. Architecture et exigences techniques

Conserver Godot 4 et GDScript typé. La simulation à pas fixe 60 Hz séparée de la vue/son, les commandes communes clavier/manette/bots, les identifiants stables et le hasard à graine sont des décisions structurantes.

- Source de vérité unique dans la simulation ; les vues lisent l'état et les événements. Déplacements cinématiques, collision continue des projectiles.
- Réglages typés centralisés, configurations par mode/carte et presets de playtest ; aucun paramètre dispersé ni condition de victoire dupliquée dans l'interface.
- Même version/graine/commandes : reproductibilité à vérifier sur la même machine ; mesurer les écarts entre architectures avant de promettre le déterminisme réseau.
- Durées en ticks, pas dépendantes des FPS ; collisions, entrées et sorties de zones sans doubles événements.
- Limiter objets, particules, projectiles et chaînes. Désallouer proprement à chaque changement de mode ou carte. Traiter les effets simultanés selon §8.
- Le rendu ordinateur peut utiliser les effets avancés, le web reste en rendu léger. Garantie de lisibilité, pas de parité esthétique absolue.
- Toujours une version lançable sans éditeur. Export Windows et macOS ; web secondaire jusqu'à test des 4 manettes. Le Mac autonome a été essayé historiquement mais sans notarisation ; la version Windows exportée n'a pas été vérifiée sur un vrai PC au 18/12.
- Pas de développement réseau dans les prochains lots. [PLUS TARD] Hôte faisant autorité et synchronisation des commandes/états avec mesure des latences et reconnexions, pas de promesse de compatibilité déjà acquise.

### Tests obligatoires à chaque lot

Maintenir les tests actuels (126 au 18/12 au soir, dont deux caisses et secondaire unique, marée et siphons, barils, grappin, soufre, kraken et points sensibles, courant, amarres, ports, crédit des naufrages et prolongation bornée) et ajouter les régressions du lot :

- tirs indépendants, recharge, dégâts, coque bornée, unique naufrage, retour sûr, protection ;
- caisse disputée, remplacement, quantités, fin d'effet, attribution en chaîne même si initiateur coulé ;
- deux grappins simultanés, rupture par obstacle, immunité spécifique, aucun blocage durable ;
- barils et mines : réaction en chaîne bornée, aucun double événement, réapparition dégagée ;
- fin au tick limite, résultats simultanés, prolongation bornée, égalités, modes terminables ;
- course : porte dans le mauvais sens/double passage, naufrage au passage, suicide sans gain de rang ;
- CTF : deux prises concurrentes, dépôt et naufrage simultanés, restitution automatique, changement de manche ;
- port : fermeture sur bateau, objet flottant ou trajectoire de bot, navigation alternative ;
- entrées : 4 manettes, déconnexion/reconnexion, pause, pas de commande croisée, menu entièrement pilotable.

Automatiser les combinaisons 3 cartes × 5 modes, sur plusieurs graines ; vérifier les manches jusqu'à leur fin et le retour au menu/rejeu. Les durées, scores, événements et blocages doivent pouvoir être exportés dans un journal de test.

---

## 14. Playtest : la validation humaine est prioritaire

Ce prototype comporte suffisamment de fonctionnalités. Ne pas attendre un jeu « complet » pour le tester.

### Session 1 — 60 minutes, 4 manettes (protocole de GPT, V3.1)

Deux joueurs habitués aux jeux vidéo et deux joueurs occasionnels. Ils découvrent le jeu sans explication orale des mécaniques avancées.

| Minutes | Séance | Objectif |
|---|---|---|
| 0–5 | Installation et connexion des manettes | Valider le parcours à plusieurs |
| 5–11 | Découverte dans le Bassin | Compréhension des commandes |
| 11–23 | Chacun pour soi sur les quatre cartes | Comparer les arènes |
| 23–29 | Retour après naufrage en 3 s, puis en 1 s (touche F1) | Comparer le rythme |
| 29–35 | Baie avec puis sans frappes automatiques du kraken (touche F2) | Comparer les comportements du décor |
| 35–50 | Les quatre autres modes | Évaluer leur intérêt |
| 50–55 | Revanche libre et retours | Préférences spontanées |
| 55–60 | Marge | Transitions et problèmes techniques |

Pour les comparaisons, garder la même carte et les mêmes réglages, sauf la variable testée. Les touches F1 et F2 (clavier) changent le réglage en pleine partie, avec une annonce à l'écran.

**Grille de validation** :
- navigation comprise par chacun ;
- tirs volontaires des deux côtés ;
- chacun retrouve son navire après un zoom ;
- les deux sortes de caisses comprises, et le bouton unique de l'arme secondaire ;
- la marée anticipée au Lagon, et les siphons empruntés volontairement ;
- mèche et danger des barils identifiés ;
- au moins un usage créatif du grappin ;
- dérive du courant comprise ;
- frappe automatique et frappe déclenchée distinguées ;
- les ports ne deviennent pas des refuges ;
- au moins trois joueurs veulent rejouer spontanément.

**À relever** : naufrages par arme et par élément du décor, en séparant bordée de base et arme « bordées », simple choc et charge au bélier, dégâts directs et contributions indirectes (une explosion qui pousse vers un choc) ; la couleuvrine (trop forte ?) et les boulets ramés (le ralentissement se comprend-il ?) ; les collisions (servent-elles à désorienter avant une bordée, ou remplacent-elles le tir ?) ; dans l'Œil du kraken, le temps pour gagner (passé de 60 à 30 s après l'audit de Mistral ; entre bots, 3 parties sur 8 finissent avant les 3 min) ; part des naufrages par le décor qui ne rapportent rien ; chaînes de plusieurs barils ; temps passé au port par joueur ; amarrages et grappins volontaires réussis ; temps passé loin des autres ; fois où un joueur perd son navire de vue ; naufrages jugés injustes.

**Trois questions à chacun, après la séance** : quel est le moment le plus drôle ? Qu'est-ce qui t'a le plus frustré ? À quel mode et sur quelle carte veux-tu rejouer ?

Les formats de manche se testeront lors d'une seconde séance. Idéalement, deux groupes distincts (novices et habitués), puis 30 minutes de jeu libre pour observer la répétition. Noter les observations par joueur, sans aider celui qui serait perdu.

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

### Journal de télémétrie local, anonyme

Par manche, noter graine, version, carte, mode, réglages, nombre d'humains/bots, temps avant rencontre, dégâts par arme et par source, dégâts reçus pendant protections, prises/remplacements de caisses, naufrages, cause et assistance, points, temps de contrôle perdu, temps immobilisé, événements de décor, fin de manche. Aucun compte externe requis. Les joueurs ne sont identifiés que par joueur 1–4, pas de données personnelles.

---

## 15. Feuille de route et critères de passage

| Priorité | Lot | Livrable/test de passage |
|---|---|---|
| P0 | Stabiliser et observer | Version actuelle archivée et lançable ; quatre manettes réelles ; vérification sur Windows ; session 1 réalisée |
| P0 | Combat plus nerveux | Délai de retour, mèche des barils, densité de naufrages et confort ; décision argumentée, réglages centralisés |
| P1 | Clarifier les règles | Cas limites, attribution, fins bornées, réapparition sûre, caisses ; tests ajoutés ; formats A/B |
| P1 | Chaos créatif I | [FAIT le 18/12, à valider en jouant] Barils poussables, inflammables et explosifs ; chaînes lisibles |
| P1 | Chaos créatif II | [FAIT le 18/12, à valider en jouant] Grappin physique, courant, bittes, ports de réparation |
| P2 | Carte vivante | [FAIT en partie : kraken automatique et points sensibles, ponts-levis sans blocage] Comparer avec et sans frappes automatiques ; équilibrer tailles et routes ; valider 3 cartes × 5 modes |
| P2 | Soirée | Formats définitifs par mode, transitions, choix d'équipes, bots et mode Soirée si positif |
| P2 | Finition | Audio, réglages, exports, accessibilité et tests prolongés |
| Plus tard | Extension | Nouvelles cartes, nouveaux modes, réseau, directeur d'événements à règles seulement si le jeu local est validé |

Le 18 décembre, Tanguy a choisi de faire les lots « Chaos créatif » avant le premier test humain. Le test reste la priorité suivante.

**Interdit avant la validation du lot de base :** nouvelle carte commerciale, nouvelles armes, réseau, progression, monétisation, chantier graphique massif, IA générative en partie. Les nouvelles interactions de décor sont la seule expansion de gameplay prioritaire après l'observation du prototype.

---

## 16. Consignes pour Claude Code et l'équipe de production

1. Lire la fiche du jeu actuel, cette V3 et le code ; émettre un état des lieux réel. Si une règle est proposée, ne pas la traiter comme déjà validée.
2. Demander l'arbitrage du commanditaire sur la V3 ; proposer les lots dans l'ordre ci-dessus. Après approbation, n'implémenter que le lot autorisé. Les réglages de playtest sont configurables et réversibles.
3. Conserver une version témoin du prototype et les résultats des tests précédents. Écrire un court plan, modifier les sources, tester, lancer effectivement le jeu, vérifier les exports qui peuvent l'être.
4. Ne pas réintroduire la chaloupe, l'abordage, la réserve de boulets V2 ou la tempête de dernier survivant par lecture d'un ancien document. Ne pas remplacer un élément graphique validé sans raison.
5. À chaque fin de lot : comment lancer par double-clic ; ce qui change ; ce qui est effectivement testé ; ce qui reste non vérifié ; nouvelles valeurs exactes ; questions ouvertes ; capture de l'état réel. Mettre à jour une fiche d'état réel et un journal de décisions.
6. Ne jamais publier en ligne, acheter un asset, engager un service payant ou télécharger un gros outil sans accord.
7. Aucun résultat de playtest inventé, aucune mesure déduite d'un rendu, aucune annonce de lancement Windows si non exécuté sur Windows. Ne pas chercher à augmenter le nombre de fonctionnalités ou de tests pour masquer une absence de validation utilisateur.

### Décisions

Prises par Tanguy le 18 décembre :
- La V3 est adoptée comme référence, adaptée au jeu réel.
- La chaloupe est supprimée ; le retour se fait en 3 s (1 s à tester).
- Le Bassin revient dans le menu.
- Barils, grappin physique, courant, bittes et ports de réparation sont faits avant le test humain.
- Les barils ont une mèche de 2 s.
- Le kraken frappe de lui-même, et aussi quand on tire sur un de ses points sensibles.
- Après le deuxième audit de GPT : plus de nouvelle fonctionnalité avant le test humain ; une V3.1 de clarification suffit, pas de V4.

Encore à trancher :
- Les formats définitifs, à partir des comparaisons. Le mode Soirée viendra seulement ensuite.

**La réussite de Maelstrom se mesure au nombre de moments dont les joueurs se rappellent, pas au nombre de systèmes que le jeu contient.**

---

### Source et limites

Adaptation : Claude, le 18 décembre 2026, d'après le code, la fiche et les tests du projet ; chaque valeur marquée [ACQUIS] a été vérifiée dans le code. Source de la proposition : *Maelstrom-documentation-pour-GPT.md* (18 décembre 2026), fiche de l'état réel, fiche DA, journal, bible V2 et prompt initial ; audit de conception associé. La fiche de l'état réel prime en cas de contradiction historique. Aucun lancement du jeu, examen du code source ni test humain n'a été réalisé pour rédiger cette proposition. Toutes les valeurs nouvelles sont des hypothèses ou règles proposées, non des résultats validés.
