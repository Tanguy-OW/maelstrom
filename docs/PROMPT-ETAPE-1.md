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
