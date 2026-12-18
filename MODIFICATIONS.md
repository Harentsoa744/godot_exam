# Petit explorateur de Madagascar
Décompresser le dossier Jeu puis importer project.godot dans Godot 4 et lancer avec F5. Déplacements par flèches ou ZQSD. Entrée pour interagir ou lire la suite.

## Modifications du projet d’origine
- project.godot : nouveau titre et filtrage des textures pour le pixel art.
- art/ : quatre décors adaptés à 1280 × 720, six planches de personnages découpées et objets isolés depuis images.zip. Les témoins sont placés séparément du fond.
- carte.tscn : départ au camp, repositionnement des passages et des points de retour. Le marché débloque la rivière, puis la rivière débloque la colline.
- Scènes des trois lieux : ajout du fond, du témoin et du défi associé. Le dialogue du témoin se lance à la première arrivée, puis le défi commence.
- joueur.gd, joueur.tscn, pnj.gd : affichage du personnage et animation de marche de l’explorateur.
- dialogues/dialogues.json : enquête sur le lémurien et témoignages avant et après le défi.
- scripts/defi.gd et scenes/minijeux/ : adaptation des mécaniques Clicker, Esquive et Runner, intégrées à la classe Minijeu. Ajout des consignes, des résultats illustrés et du bouton Recommencer.
- Marché : 10 points en 30 s. Rivière : 5 cœurs au départ, défaite à 2 ou moins, médaillon requis avec au moins 3 cœurs à la fin des 30 s. Colline : 10 points et papier en 40 s. Au marché et à la colline, un score négatif termine la tentative.
- sons/ : quatre sons de jeu originaux pour les bonus, obstacles et résultats.
- fin.tscn et fin.gd : accès par la porte du refuge après le Runner, identification du voleur et libération du lémurien. Boutons Retour à la carte et Quitter.
- Le jeu utilise la gestion des dialogues, des transitions, des réussites et de l’inventaire du projet d’origine.

## Version 2
Les trois défis démarrent après le témoignage. Approchez le personnage, appuyez sur G pour parler, puis sur G pour lire la suite. Les anciennes bornes de lancement sont supprimées.
Dialogue couleur parchemin avec bordure bois, texte sombre et sprite animé du témoin au-dessus.
Mouvements de repos pour l’explorateur, les trois témoins, le voleur et le lémurien. Trois nouveaux fonds dédiés aux défis.

## Version 3
Nouveaux décors des trois mini-jeux : étal du marché, rivière et collines aux baobabs. Chaque fond utilise une grille de 256 × 144 pixels et une palette de 32 couleurs maximum, agrandie cinq fois sans lissage pour un affichage en 1280 × 720.

## Version 4
Entrée (clavier principal ou pavé numérique) permet de parler et de lire le dialogue. L’aide à proximité du témoin, le dialogue de départ et la consigne de lecture affichent la nouvelle touche.
Les passages utilisent des icônes en pixel art : étal, pont, colline, carte de retour et refuge. Marcher sur un passage active la destination selon la progression.

## Version 5
Les fonds du marché (Clicker) et de la rivière (Esquive) sont réexportés depuis le dessin original en 640 × 360, puis agrandis ×2. Les détails et couleurs du dessin sont conservés. Le Runner utilise le fond de la version 4.

## Version 6
Chaque témoin transmet son propre sprite au dialogue. Le portrait animé est agrandi et placé au-dessus du parchemin, y compris pour les échanges après la réussite du défi.

## Version 7
Le voleur affiche son portrait animé au-dessus du parchemin pendant son aveu au refuge. Le portrait disparaît lorsque le narrateur reprend la parole.


## Version 8
Le défi du marché n’est plus un Clicker : c’est le jeu des planches qui tombent (scripts/minijeu_cases.gd). Chaque planche touchée devient rouge puis disparaît ; il faut tenir 30 secondes. La scène clicker.tscn et le nom interne « clicker » sont conservés pour garder la progression.

## Version 8
Le Clicker du marché devient « La réserve du marché » : les planches touchées tombent ; il faut ramasser le gant, le masque et le levier, puis atteindre la cage.