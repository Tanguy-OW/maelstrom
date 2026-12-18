# MAELSTROM
## Bible de conception V3 — Le chaos naval

**Opening Worlds · 18 décembre 2026 · Nom de travail**

**Statut : proposition de conception à valider par Tanguy.** Ce document consolide la documentation du 18 décembre et l'audit réalisé ensuite. Il décrit la cible V3 et non une version déjà livrée. Une fois approuvé, il remplace la bible V2 comme référence de design ; le code, la fiche d'état réel et les tests restent la référence de ce qui fonctionne effectivement.

### Comment utiliser cette bible

- **[ACQUIS]** : règle actuelle décrite dans la fiche du 18 décembre ou décision du commanditaire. Ne pas la réinterpréter silencieusement.
- **[V3]** : évolution proposée, à approuver puis implémenter par lots.
- **[TEST]** : paramètre de départ ou hypothèse à comparer in situ. Ne jamais présenter comme un équilibrage validé.
- **[PLUS TARD]** : hors du périmètre immédiat.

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
2. Prends les caisses : bleu devant (A), rouge derrière (B), jaune sur les flancs, blanc pour réparer.
3. Sers-toi des armes et du décor pour piéger les autres.
4. Coulé ? Ton navire revient presque aussitôt.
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
| Protection après touche | 3 s | Comparer 3 s, 1 s et aucune protection globale |
| Réapparition | 3 s | Comparer 3 s et 1 s |
| Protection de départ | 2 s | Conserver, tester interruption au tir |

Dérive latérale modérée, cap et vecteur de déplacement distincts, petit recul au tir, impulsion lors d'un choc. Les quais bloquent et font rebondir sans infliger de dégâts de coque. Aucun navire ne doit rester coincé indéfiniment, être éjecté de l'arène ou traverser un obstacle solide. Les collisions doivent correspondre à la géométrie visible.

[TEST] Après la première validation, tester un éperonnage de proue contre flanc où la victime subit jusqu'à 10 PV et l'attaquant un tiers. Un choc frontal reste symétrique. Ne changer ce réglage que si le pilotage et le combat standard sont compris.

### La protection après impact : chantier prioritaire

Une protection globale de 3 s peut empêcher les combos et neutraliser les dégâts continus. Pour 100 PV à 9 PV par impact, 12 impacts sont nécessaires ; même en supposant qu'ils atteignent tous la cible, 11 fenêtres de 3 s imposent 33 s entre le premier et le dernier. C'est un calcul théorique, pas une mesure de partie.

[TEST] Comparer d'abord, à dégâts et recharges identiques :

- P0 : protection actuelle de 3 s (témoin).
- P1 : protection globale de 1 s.
- P2 : pas de protection globale, mais cadence propre à chaque effet continu, dédoublonnage des impacts et limites des contrôles forcés.

**Cible de design préférée : P2**, si les tests humains confirment que les naufrages restent lisibles et que plusieurs joueurs ne peuvent pas rendre le quatrième impuissant. En P0/P1, mesurer si une faible touche peut annuler une forte attaque ou le feu. Ne pas compenser simultanément par une hausse des dégâts.

---

## 4. Armes et caisses

### Organisation [ACQUIS]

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

### Catalogue V3

Les valeurs ci-dessous sont **des candidats [TEST]**, pas les réglages actuels attestés. Quantité = charges pour les armes discrètes, durée cumulée d'activation pour les armes continues. Première session : utiliser les réglages constatés dans le code (avec instrumentations) ; expérimenter ces valeurs ensuite, par famille.

| Arme | Fonction cible | Candidat de test | Contre-jeu et interaction |
|---|---|---|---|
| Mines (B) | Larguer une mine arrière | 3 charges ; armement 1 s ; 30 PV au centre | Gerbe visible ; tir ou baril déclenche la mine ; max. 2 actives par joueur |
| Feu grégeois (B) | Laisser une traînée inflammable | 5 s d'activation ; flaques 4 s ; 4 PV/s, brûlure 2 s | Éviter la trace ; embrase l'huile et les barils |
| Mur (B) | Déployer un écran arrière mobile | 6 s, vitesse 80 % | Arrête les projectiles qui frappent l'écran ; flanquer ou attendre ; aucune invulnérabilité générale |
| Huile (B) | Créer une zone de dérive | 3 charges ; flaque 7 s | Freiner avant d'entrer, contourner ; devient feu si embrasée |
| Fumée (B) | Créer un nuage de confusion | 3 charges ; nuage 5 s | Réduit la précision des tirs dans le nuage (dispersion plafonnée, pas de perte de pilotage) |
| Javelots (LT/RT) | Projectile rapide et étroit | 6 charges partagées ; 14 PV | Anticiper / casser la ligne de vue ; toucher des objets explosifs |
| Lance-flammes (LT/RT) | Jet court et continu | 6 s cumulées ; 10 PV/s à portée | Prendre de la distance ; enflamme huile et barils |
| Bordées (LT/RT) | Éventail de trois projectiles | 5 tirs ; 5 PV par projectile | Forte couverture, moins de précision ; effet de zone par barils |
| Boulets ramés (LT/RT) | Ralentir la manœuvre adverse | 5 tirs ; 7 PV, vitesse 65 % pendant 1,5 s | Contourner ou rompre la ligne de tir ; ralentissement non cumulable |
| Mortier (LT/RT) | Obus en cloche, zone de chute annoncée | 3 tirs ; délai visible 1,1 s ; 25 PV au centre | Sortir du cercle ; détonation possible des mines et barils |
| Bélier (A) | Charge de proue et percussion | 3 charges ; 22 PV victime, 7 PV attaquant lors d'un choc valide | Esquiver ; ne pas doubler les dégâts de collision standard |
| Canon de proue (A) | Tir frontal rectiligne | 5 tirs ; 12 PV | Quitter l'axe ; pratique pour poursuivre mais ne remplace pas les flancs |
| Grappin physique (A) | Attirer, remorquer, pivoter | 3 charges ; câble max. 2 s ; recharge voir §5 | La cible conserve ses commandes ; traction bornée, rupture et ancrage |
| Soufre (A) | Brouiller la précision du virage | 3 charges ; nuage 4 s ; effet max. 1,5 s | Éviter le nuage ; rotation modifiée, jamais imposée ; immunité spécifique ensuite |
| Appât à kraken (A) | Déclencher un tentacule local | 2 charges ; alerte 1,5 s ; 28 PV au centre | Quitter le cercle ; effet de zone sur tous, lanceur compris |
| Réparation (blanc) | Restaurer la coque en passant dessus | +30 PV, plafond 100 PV, immédiat | Prévisible, disputable ; pas de stockage |

Les charges des deux flancs sont partagées, les recharges restent propres à chaque côté. Pour une arme continue, consommer le temps une fois par tick même si les deux gâchettes sont maintenues ; calibrer les dégâts par flanc et annoncer visuellement l'activité. Un emplacement épuisé revient à son fonctionnement standard sans input supplémentaire. Toute durée, recharge ou portée non spécifiée reste celle constatée dans le code jusqu'à décision explicite.

### Règles de dégâts et de contrôle [V3]

- Aucun empilement multiplicatif de ralentissements : garder l'effet le plus fort. Consolider l'effet de rotation du soufre sans le cumuler avec lui-même.
- Un effet continu possède une cadence stable (0,25 s candidat) et ne dépend pas du framerate. Les contacts d'un même jet ou d'une même flaque dans un tick ne multiplient pas les dégâts. Même type de feu : rafraîchie, pas de cumul ; huile embrasée et feu grégeois partagent l'état brûlure.
- Le grappin et le soufre accordent chacun 3 s d'immunité spécifique après relâchement/fin ; pas de nouvelle immobilisation ou de rotation forcée. Faire un test spécifique lorsque plusieurs adversaires ciblent le même navire.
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

### Barils flottants — premier ajout après playtest

- Barils distincts visuellement des caisses et mines. Poussables par les bateaux, remorquables au grappin.
- Un tir ou le feu allume la mèche. Alerte visuelle (mèche/volume de danger) et sonore, 2 s avant explosion.
- Explosion proposée : rayon 3,5 m, 30 PV au centre, 8 PV au bord, impulsion bornée. Dégâts sur tous, y compris le déclencheur.
- Un baril atteint par une explosion s'allume et explose après un délai visible (0,35 s candidat), permettant des chaînes. Chaque baril n'explose qu'une fois ; une chaîne a un budget de maillons et d'objets actifs.
- Attribuer une chaîne à son premier déclencheur, même s'il est déjà coulé.
- Réapparition 12 s après destruction, zone dégagée ; jamais directement sur un bateau. Candidat Bassin : 6 barils répartis équitablement, densité ajustable.
- Un joueur peut déplacer le baril allumé pour renvoyer le danger. Les mines peuvent aussi déclencher un baril et inversement.

### Le grappin physique — deuxième ajout

Ne pas réintroduire le grappin permanent de la V2 : il reste une arme bleue (A). Une utilisation consomme une charge au lancement, même en cas d'échec. Pas de charge consommée pour relâcher le câble.

- Lancer par la proue, accrocher le premier obstacle valide à portée (candidat 10 m).
- Sur navire : attraction entre les deux coques, qui restent pilotables. Ne jamais coller les coques au point d'empêcher tout dégagement.
- Sur baril ou mine : remorquer, déplacer et relâcher un danger. L'armement de l'objet reste visible.
- Sur point d'ancrage : pivoter autour d'une borne ou d'un élément marin identifié.
- Maximum un câble sortant et un câble entrant sur navire ; deux tentatives simultanées sont départagées équitablement par distance et graine. Sur un même objet, un seul câble.
- Rupture sur obstacle solide, distance max. (14 m candidat), durée max. 2 s, disparition d'une cible ou deuxième appui sur A.
- Recharge candidate 2 s à partir de la rupture. Traction limitée ; après rupture, immunité au grappin de 3 s pour la cible navire.

### Courants et amarrages [PLUS TARD, après validation des barils et du grappin]

Courants locaux, annoncés par lignes d'écume et objets dérivants, effet modéré (1,5 m/s candidat) sur navires et objets flottants. Ils créent des routes et des pièges sans confisquer le contrôle. Pas de courant caché ni de point de départ pris dedans. Les ancrages doivent donner des manœuvres utiles : virage serré, esquive ou bordée surprise.

### Situations de référence — critères qualitatifs

Ces situations ne sont pas des animations scriptées. Elles doivent pouvoir émerger naturellement :

1. Rouge allume un baril ; un deuxième explose ; Bleu coule, Vert s'échappe de justesse.
2. Bleu remorque un baril allumé, le lâche derrière lui et attire un poursuivant dans le rayon d'explosion.
3. Jaune dépose de l'huile ; Vert allume la traînée ; Rouge en sort de justesse mais déclenche une mine voisine.
4. Vert s'accroche à une borne, pivote, puis place une bordée inattendue.
5. Rouge et Bleu se percutent ; Jaune exploite leur perte de cap pour viser une zone explosive.
6. Un joueur attire un rival dans la zone annoncée par un appât à kraken. Le rival s'en échappe et la créature touche le lanceur.
7. Un pont-levis ferme un canal derrière un porteur de coffre, obligeant ses poursuivants à contourner le Grand Bassin.
8. En course, une mine force un joueur à prendre un virage plus large et un rival le dépasse.

**Critère de qualité :** les joueurs doivent être capables de raconter qui a déclenché l'événement et comment ils auraient pu l'éviter. La réaction en chaîne doit rester plus drôle que punitive.

---

## 6. Naufrage : personne n'est éliminé [ACQUIS]

**La chaloupe, l'abordage, le vol de navire, la victoire par sabotage et le « dernier capitaine vivant » sont définitivement retirés du périmètre V3.** Aucun retour à ces systèmes sans décision explicite de Tanguy.

À 0 PV, un navire coule une seule fois, lâche ses éventuels objectifs et cesse de bloquer le passage. Il revient coque pleine et emplacements vides après 3 s (référence). Afficher le compte à rebours. La protection de départ dure 2 s ; ne pas la confondre avec la protection après touche.

[TEST] Comparer 3 s / 1 s de délai, sans changer l'autre règle. Cible préférée : 1 s si l'annonce reste lisible. Protection visible ; elle cesse dès une action offensive effective (candidat), à tester contre les attaques opportunistes.

[V3] Prévenir le camping : choisir un emplacement navigable et dégagé parmi les points sûrs proches du départ du joueur ; préférer un point éloigné des menaces actives, de la zone immédiate d'un adversaire et des ponts fermés. Si aucune position idéale n'existe, utiliser le meilleur point valide avec protection. Pas de téléportation vers un objectif. En course, réapparaître au dernier point de contrôle validé, derrière l'axe de la prochaine porte, orienté vers celle-ci ; le progrès enregistré demeure inchangé.

---

## 7. Les cinq modes

Les modes partagent les mêmes commandes, navires et armes. Seuls changent les objectifs et les paramètres d'arène nécessaires à l'épreuve.

**Les formats suivants sont les candidats V3.** Le premier playtest utilise les durées originales et relève les résultats ; la durée et les seuils sont testés ensuite. Ne pas imposer un meilleur de cinq à tous les modes.

| Mode | Référence 18/12 | Candidat V3 |
|---|---|---|
| Chacun pour soi | 3 min, premier à 10 naufrages | 3 manches de 2 min, naufrages cumulés |
| Équipes | 3 min, premier camp à 15 | 90 s par manche, premier à 2 victoires, max. 3 manches |
| Œil du kraken | 60 s de contrôle, plafond 3 min selon journal | 2 min max., premier à 45 s de contrôle |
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

### Règle commune de fin [V3]

Résoudre tout un tick avant de comparer les scores. Éviter que l'ordre du tableau de joueurs décide d'une victoire.

À égalité finale, les modes de combat/contrôle/coffre peuvent passer à **une seule prolongation de 30 s maximum**. Seuls les ex æquo restent éligibles à la victoire ; tous les joueurs continuent de participer. En FFA/équipes/CTF : premier point qui départage ; KOTH : premier changement valide qui rompt l'égalité ; sinon classer co-vainqueurs. Si une prolongation reste nulle, pas de nouvelle prolongation. En course, appliquer le classement décrit plus haut, sans prolongation. Pas de tempête de mort subite tant que sa valeur n'est pas démontrée.

### Mode Soirée [PLUS TARD]

Orchestration des cinq modes existants, pas une nouvelle mécanique. Trois épreuves de cartes/modes variés, classement général. Proposition de points : 1er 4, 2e 3, 3e 2, 4e 1 ; égalité : moyenne des places occupées ; un mode par équipes donne la même note à ses coéquipiers. Choisir seulement les combinaisons de modes/cartes déjà validées. Remise à zéro entre épreuves, transitions brèves, nouvelle partie immédiate.

---

## 8. Attribution et cohérence de la simulation [V3]

Un dégât est un événement avec identifiants stables, tick, auteur (joueur ou environnement), cible, cause, objet source et éventuelle racine de chaîne. Les statistiques distinguent tirs directs, collision, pièges, explosions, décor et auto-naufrages. Le fil des naufrages affiche le responsable et la cause.

- Le tir direct qui termine un navire attribue le point à son auteur ennemi. Si plusieurs ennemis le coulent sur le même tick, crédit au plus grand dommage hostile accepté sur ce tick ; égalité par tirage déterministe à graine et sans préférence de place.
- Un piège, une mine, ou un baril déclenché porte le crédit du joueur initiateur de sa chaîne causale, indépendamment de qui le déplace ensuite. Une nouvelle mèche ne remplace pas l'auteur de la première. Co-action enregistrée en assistance (statistique, pas de point).
- Un naufrage environnemental sans initiateur explicite crédite le dernier agresseur hostile valide dans les 5 s précédentes (candidat) ; sinon aucun point. Un auto-naufrage délibéré ne rapporte jamais de point à soi-même.
- Un tir ami/auto-dégât qui est le coup fatal ne crédite pas son auteur. Si un adversaire a récemment infligé un dégât valide dans la fenêtre d'attribution, créditer cet adversaire pour éviter les dénis de score ; sinon aucun point.
- Ne pas attribuer un point deux fois. Les dégâts sont bornés par les PV restants ; ne jamais laisser de coque négative.
- Assistance candidate : un autre adversaire ayant contribué par dégâts validés, traction sur la victime ou manipulation causale du danger dans les 5 s. Les titres humoristiques utilisent les événements observés, jamais une statistique inventée.

**Ordre du tick :** commandes et validations d'état → mouvements et collisions → tirs et dangers (chaînes différées) → application groupée des dégâts → naufrages et chutes d'objectifs → prises de caisses, passages de porte, dépôts et contrôle de zone des survivants → attribution, agrégation des scores → vérification de victoire. Les entités disparues ne peuvent pas agir sur la fin du tick. Au changement de manche, réinitialiser tous les états (projectiles, câbles, feux, protections, objectifs, chronos, graines de manche) sauf scores cumulés explicitement prévus.

---

## 9. Arènes

### Règles communes

[ACQUIS] Vue d'ensemble inclinée ; une scène par carte et un seul espace de jeu partagé. Les cartes principales restent la Baie et le Port.

[V3] Une arène doit produire un style de combat distinct : zones de confrontation, routes secondaires, passages risqués, au moins une alternative à chaque fermeture dynamique. Les culs-de-sac existants peuvent être des lieux de butin à risque, mais pas des pièges sans contre-jeu. Une fermeture ne peut emprisonner définitivement un bateau. Les combinaisons carte/mode doivent toutes avoir un parcours valide et des emplacements de départ sûrs.

| Carte | Dimensions | Identité | Modification V3 |
|---|---:|---|---|
| Bassin d'essai | 64 × 36 | Compact, affrontements immédiats | Réintroduire dans un menu test ; banc d'essai des systèmes |
| Baie du Kraken | 110 × 62 | Grands espaces, récifs, criques et arches | Kraken et raccourcis interactifs |
| Port de contrebande | 100 × 58 | Canaux étroits, ponts, Grand Bassin | Valoriser les ponts-levis et les pièges de chenaux |

**Bassin d'essai.** Carte de référence pour valider la jouabilité sans nouvel habillage. Comparer la densité de rencontres et la lisibilité à celle des grandes cartes ; ne pas augmenter la surface pour simplement accueillir plus de décor.

**Baie du Kraken.** Tête centrale, six arches de tentacules, récifs, îles et quatre criques. [V3] Premier événement propre à la carte : une zone de tentacule est activable par un tir réussi sur un signal visuel identifié ; alerte 1,5 s et frappe locale, puis temps de repos (candidat 20 s par zone). Le danger est identique pour tous et le joueur déclencheur est crédité des conséquences. L'appât à kraken reste une arme disponible sur toutes les cartes, distincte de cet événement. Ne pas bloquer les routes pendant l'animation. [PLUS TARD] Tester une arche qui s'ouvre ou des remous, un seul nouveau système par itération.

**Port de contrebande.** Canaux, huit culs-de-sac, Grand Bassin, Douane, phare. [ACQUIS selon journal] Ponts ouest/est levés 24 s, alerte sonore/lumineuse 4 s avant descente, descente 2,5 s, baissés 16 s, remontée 2,5 s. Collision active à mi-course selon le comportement documenté ; vérifier dans le code. En course, ouverts en permanence. [V3] Si un bateau est dans le tablier lors de la fermeture, empêcher la fermeture effective localement jusqu'à sa sortie (alerte prolongée) ou l'éjecter doucement vers la zone d'eau libre la plus proche ; choisir et tester un seul comportement, sans dégâts ni téléportation exploitable. Le Grand Bassin doit rester une route praticable. Priorité aux barils et au grappling dans les canaux, pas à une troisième carte.

---

## 10. Caméra, lisibilité et direction artistique

### Caméra

[ACQUIS] Vue inclinée, perspective et caméra dynamique qui cadre les navires, selon le journal. Ce comportement existe malgré l'ancienne intention de caméra fixe.

[V3] Conserver une orientation stable. Ajustement doux de cadrage uniquement s'il améliore la lisibilité ; pas de zoom brutal à chaque mouvement. Ne jamais couper un joueur vivant, son point de réapparition immédiat ou un objectif critique hors champ. Si cela impose un recul excessif, adapter la carte, la taille visuelle des navires ou limiter le zoom. Les coordonnées de pilotage restent relatives au monde. Tester sur télévision à distance de canapé, pas seulement sur une fenêtre d'ordinateur.

Chaque joueur possède couleur, symbole de mât/anneau et profil de capitaine. Quand une coque disparaît derrière le décor, silhouette colorée sur ordinateur et anneau visible sur web ; le symbole reste identifiable. Les noms apparaissent au départ et à la réapparition. Les cinq planches de coque, le navire qui s'abîme, le pavillon, les sons et les effets expliquent son état sans devoir regarder constamment le HUD.

[TEST] Retour discret de recharge/latéralité : un bref flash sur le canon ou un petit repère uniquement lors du maintien de la gâchette, pas de grands arcs persistants. Comparer avec l'interface actuelle.

### DA : diorama arcade maritime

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
- Cartouche : coque, recharge indépendante des flancs, trois armes et charge/durée, score/progression. Afficher l'information près du navire si elle est indispensable dans la seconde.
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

Maintenir les tests actuels (88 déclarés au 18/12, nombre et couverture à vérifier dans le projet réel) et ajouter les régressions du lot :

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

## 14. Playtest : la validation humaine est prioritaire

Ce prototype comporte suffisamment de fonctionnalités. Ne pas attendre un jeu « complet » pour le tester.

### Session 1 — 40 minutes, 4 manettes

1. 5 min : découverte sans explication orale (observer prise en main).
2. 9 min : chacun pour soi sur les trois arènes, durée de référence si possible.
3. 9 min : comparer P0/P1/P2 (protection après touche), même carte, réglages identiques, ordre alterné si deuxième groupe.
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

### Journal de télémétrie local, anonyme

Par manche, noter graine, version, carte, mode, réglages, nombre d'humains/bots, temps avant rencontre, dégâts par arme et par source, dégâts reçus pendant protections, prises/remplacements de caisses, naufrages, cause et assistance, points, temps de contrôle perdu, temps immobilisé, événements de décor, fin de manche. Aucun compte externe requis. Les joueurs ne sont identifiés que par joueur 1–4, pas de données personnelles.

---

## 15. Feuille de route et critères de passage

| Priorité | Lot | Livrable/test de passage |
|---|---|---|
| P0 | Stabiliser et observer | Version actuelle archivée et lançable ; quatre manettes réelles ; vérification sur Windows ; session 1 réalisée |
| P0 | Combat plus nerveux | Comparaisons des protections, délai de retour, densité de naufrages et confort ; décision argumentée, réglages centralisés |
| P1 | Clarifier les règles | Cas limites, attribution, fins bornées, réapparition sûre, caisses ; tests ajoutés ; formats A/B |
| P1 | Chaos créatif I | Barils poussables/inflammables/explosifs ; chaînes lisibles et bornées ; refaire un playtest |
| P1 | Chaos créatif II | Grappin physique sur navires/barils/ancrages, sans blocage ou immobilité forcée ; playtest des combos |
| P2 | Carte vivante | Événement du Kraken et ponts-levis sûrs ; équilibrer tailles et routes ; valider 2 cartes × 5 modes |
| P2 | Soirée | Formats définitifs par mode, transitions, choix d'équipes, bots et mode Soirée si positif |
| P2 | Finition | Audio, réglages, exports, accessibilité et tests prolongés |
| Plus tard | Extension | Nouvelles cartes, nouveaux modes, réseau, directeur d'événements à règles seulement si le jeu local est validé |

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

### Décisions à faire valider

- Approuver le repositionnement et la consolidation V3.
- Tester la protection post-impact 3 s / 1 s / contrôle spécifique plutôt que la modifier d'office.
- Maintenir la décision acquise de supprimer la chaloupe ; tester retour 3 s / 1 s.
- Autoriser le rétablissement du Bassin en mode test.
- Autoriser les barils explosifs et le grappin physique après le premier test humain.
- Choisir les formats définitifs à partir des comparaisons ; mode Soirée seulement ensuite.

**La réussite de Maelstrom se mesure au nombre de moments dont les joueurs se rappellent, pas au nombre de systèmes que le jeu contient.**

---

### Source et limites

Source : *Maelstrom-documentation-pour-GPT.md* (18 décembre 2026), fiche de l'état réel, fiche DA, journal, bible V2 et prompt initial ; audit de conception associé. La fiche de l'état réel prime en cas de contradiction historique. Aucun lancement du jeu, examen du code source ni test humain n'a été réalisé pour rédiger cette proposition. Toutes les valeurs nouvelles sont des hypothèses ou règles proposées, non des résultats validés.
