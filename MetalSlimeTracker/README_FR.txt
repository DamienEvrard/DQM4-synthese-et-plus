METAL SLIME TRACKER - v0.7.1-alpha
Mod indépendant pour DRAGON QUEST MONSTERS: The Withered World

CHANGEMENT PRINCIPAL DE LA VERSION 0.6.0
- Intégration au Mod Hub : le mod est listé dans le menu en jeu (F4) et ses réglages sont modifiables sans éditer config.ini.
- Réglages en jeu : fréquence du scan, journal détaillé, activation de l’indicateur, direction, distance et nom de l’espèce.
- La portée reste illimitée côté mod : sélection du monstre métallique chargé le plus proche.
- La distance affichée reste calculée depuis le personnage joueur.
- Le suivi s'applique à tous les monstres métalliques actuellement instanciés/chargés par le jeu, et non uniquement à ceux proches du joueur.

FONCTIONNALITÉS
- Détection des monstres sauvages via FindAllOf("FieldEnemyComponent") puis GetOwner().
- Identification des trois espèces à partir de leurs préfixes d'acteurs : Gluant de métal, Gluant de mercure et Roi gluant de métal.
- Calcul de la distance et de la direction relative au personnage joueur.
- Indicateur texte UMG indépendant ajouté sous la mini-carte.
- Mise à jour de la cible la plus proche et de sa distance.

LIMITE IMPORTANTE LIÉE AU CHARGEMENT DU MONDE
« Sans limite de portée » ne signifie pas que le mod peut connaître la position d'un monstre que le jeu n'a pas encore créé/chargé. Le scanner interroge les FieldEnemyComponent présents dans la mémoire du jeu. Si DQM4 décharge les acteurs éloignés ou ne fait apparaître les monstres qu'à proximité, ces monstres ne seront pas visibles par le scanner tant que le jeu ne les aura pas chargés. Cette version supprime donc le filtre de distance du mod, mais ne contourne pas le système de streaming/spawn du jeu.

INSTALLATION
1. Fermer le jeu.
2. Remplacer le dossier MetalSlimeTracker existant par celui de cette archive dans :
   DragonQuestMonsters4\Binaries\Win64\ue4ss\Mods\
3. Vérifier la présence de :
   ue4ss\Mods\MetalSlimeTracker\enabled.txt
4. Lancer le jeu et consulter UE4SS.log ; rechercher [MetalSlimeTracker].

CONFIGURATION
Ouvrir le Mod Hub avec F4, choisir « Metal Slime Tracker », puis modifier les onglets « Détection » et « HUD ». Les réglages sont enregistrés par le Mod Hub.
- Fréquence du scan : 5 à 120 frames.
- Journal détaillé : active les diagnostics dans UE4SS.log.
- HUD : activation globale, flèche, distance et nom de l’espèce.
- Il n’existe plus de paramètre max_distance : la portée est illimitée côté mod.

DÉPENDANCE
Le Mod Hub doit être installé et activé dans UE4SS. Sans lui, le tracker continue de fonctionner avec les valeurs par défaut/config.ini, mais ses options ne sont pas disponibles dans le menu.

DÉSINSTALLATION
Supprimer ue4ss\Mods\MetalSlimeTracker.

NOTE DE DÉVELOPPEMENT
Cette archive est une version alpha. La détection du Pawn, la direction et la distance ont été validées dans les logs fournis par l'utilisateur. La portée illimitée côté mod est une modification du filtre de sélection ; la visibilité des acteurs reste dépendante du chargement des entités par le jeu.
