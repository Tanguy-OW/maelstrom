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
