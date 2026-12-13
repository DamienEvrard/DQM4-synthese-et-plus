# Arbre de synthèse -- Dragon Quest Monsters 4

**Application :** outil interactif pour *Dragon Quest Monsters 4: The Withered World*.

Cet outil permet de préparer la synthèse d'un monstre cible, de visualiser les monstres et les recettes nécessaires pour l'obtenir, et de planifier la transmission ou la fusion de talents.

## Sommaire

-   [Démarrer](#démarrer)
-   [Onglet Arbre de synthèse](#onglet-arbre-de-synthèse)
-   [Comprendre les indications de l'arbre](#comprendre-les-indications-de-larbre)
-   [Explorer les monstres](#explorer-les-monstres)
-   [Consulter les traits](#consulter-les-traits)
-   [Consulter les talents](#consulter-les-talents)
-   [Navigation et affichage](#navigation-et-affichage)
-   [Conseils d'utilisation](#conseils-dutilisation)

## Démarrer

1.  Récupérez le fichier HTML du projet.
2.  Ouvrez `Arbre de synthèse DQM4 – v4.6.html` dans un navigateur web récent.
3.  Sélectionnez l'onglet **Arbre de synthèse**.
4.  Choisissez un monstre cible en saisissant son nom français ou anglais.
5.  Ajoutez éventuellement jusqu'à **3 talents voulus**.
6.  Sélectionnez les zones dans lesquelles vous pouvez recruter des monstres.
7.  Cliquez sur **Générer l'arbre**.

L'arbre affiche les étapes de synthèse permettant d'atteindre le monstre choisi, en tenant compte des zones et des préférences définies.

## Onglet Arbre de synthèse

### Choisir le monstre cible

Le champ **Monstre cible** accepte les noms français et anglais.
Saisissez quelques lettres puis sélectionnez le monstre dans les résultats proposés.

### Définir les talents voulus

Le champ **Ajouter un talent...** permet de rechercher et d'ajouter les talents à conserver sur le monstre final.

-   Il est possible de sélectionner jusqu'à **3 talents**.
-   Un talent sélectionné apparaît sous forme de pastille.
-   Cliquez sur la pastille (ou sur sa croix) pour retirer le talent.
-   Cette sélection est facultative : l'arbre peut être généré sans objectif de talent particulier.

### Options de planification des talents

  -----------------------------------------------------------------------
  Option                              Utilité
  ----------------------------------- -----------------------------------
  **Synthétisés : tous leurs talents  Prend en compte tous les talents
  naturels**                          naturels des monstres synthétisés
                                      dans la planification.

  **Privilégier la somme des points   Favorise les solutions où les deux
  des 2 parents (talents à niveau     parents apportent ensemble les
  max)**                              points nécessaires aux talents à
                                      faire évoluer.

  **Un seul talent à faire évoluer    Limite la planification à un seul
  par monstre**                       talent à faire évoluer sur chaque
                                      monstre.

  **Talents max par monstre**         Définit le nombre maximal de
                                      talents pris en compte pour un
                                      monstre. La valeur est comprise
                                      entre 1 et 5.
  -----------------------------------------------------------------------

Ces réglages influencent la solution calculée. Si vous les modifiez après avoir généré l'arbre, cliquez de nouveau sur **Générer l'arbre** pour recalculer le résultat.

### Choisir les zones de recrutement

Les zones sont regroupées par zone ou secteur dans le panneau latéral.

-   Cochez une zone pour l'inclure dans les possibilités de recrutement.
-   Cochez l'en-tête d'un groupe pour sélectionner ou désélectionner toutes ses zones.
-   **Toutes** sélectionne l'ensemble des zones.
-   **Aucune** désélectionne toutes les zones.
-   **Inclure les mini-boss** ajoute les mini-boss aux possibilités prises en compte.

Les zones sélectionnées servent à déterminer quels monstres peuvent être considérés comme recrutables plutôt que synthétisés.

## Comprendre les indications de l'arbre

Les cartes représentent les monstres et les liens représentent les étapes de synthèse.

Les indications utilisées dans les cartes et leurs détails sont les suivantes :

-   **★ Talent voulu** : talent demandé pour le monstre cible.
-   **→ Talent à transmettre** : talent à conserver sur un monstre afin de le transmettre à l'étape de synthèse supérieure.
-   **⚗ Fusion de talents** : combinaison de talents nécessaire pour fabriquer un autre talent.

### Examiner un monstre dans l'arbre

Cliquez sur une carte pour ouvrir son panneau de détails. Celui-ci peut présenter :

-   son nom français et anglais ;
-   son rang et sa famille ;
-   les talents naturels ;
-   ses statistiques de base ;
-   les talents à transmettre et les fusions de talents prévues ;
-   les possibilités de remplacement du monstre à ce nœud ;
-   les autres recettes disponibles pour ce nœud.

Quand plusieurs recettes sont proposées, sélectionnez celle que vous souhaitez utiliser. Le bouton **Réinitialiser ce nœud** annule les choix de remplacement ou de recette effectués sur ce nœud.

## Explorer les monstres

L'onglet **Monstres** donne accès à la base de données des monstres.

Vous pouvez combiner plusieurs filtres :

-   **Nom** : recherche par nom français ou anglais ;
-   **Rang** : filtre par rang ;
-   **Famille** : filtre par famille ;
-   **Talent naturel** : ajoute un ou plusieurs talents comme critères ;
-   **Trait** : ajoute un ou plusieurs traits comme critères.

Les filtres de talents et de traits peuvent être cumulés. Le bouton **Réinitialiser** efface les critères et rétablit la liste complète.

Sélectionnez un monstre dans la liste pour consulter sa fiche :

-   statistiques de base et maximales ;
-   talents naturels, avec indication du talent principal ;
-   traits et niveau auquel ils sont obtenus ;
-   résistances et faiblesses ;
-   recettes permettant de l'obtenir ;
-   monstres pour lesquels il peut servir d'ingrédient ;
-   zones de recrutement ;
-   objets lâchés et probabilités indiquées dans la base.

Les liens présents dans les fiches permettent de passer directement à la fiche d'un autre monstre, d'un trait ou d'un talent.

## Consulter les traits

L'onglet **Traits** permet de rechercher un trait par son nom, une partie de son effet ou le nom d'un talent qui peut l'accorder.

La fiche d'un trait peut afficher :

-   son nom français et anglais ;
-   la description de son effet ;
-   les bonus de caractéristiques ;
-   les effets chiffrés et résistances concernés ;
-   les talents qui accordent ce trait et les points requis ;
-   les monstres qui possèdent ce trait.

## Consulter les talents

L'onglet **Talents** permet de rechercher un talent par son nom ou par le nom d'une compétence qu'il contient.

La fiche d'un talent présente :

-   sa description ;
-   les compétences qu'il débloque et les points requis ;
-   le coût en PM et les informations associées lorsqu'ils sont renseignés ;
-   les traits accordés ;
-   les talents nécessaires pour le fabriquer par fusion ;
-   les talents qu'il permet de fabriquer ;
-   les monstres qui le possèdent naturellement.

Les compétences sont repliées par défaut : cliquez sur leur intitulé pour afficher leur description et leurs détails.

## Navigation et affichage

### Dans l'arbre

-   **Déplacer l'arbre** : cliquez-glissez dans la zone de l'arbre.
-   **Zoomer / dézoomer** : utilisez la molette de la souris.
-   **Afficher ou masquer le panneau latéral** : utilisez le bouton**Panneau**.
-   **Afficher les détails d'un monstre** : cliquez sur sa carte.
-   **Fermer les détails** : utilisez la croix du panneau.

Le zoom est limité afin de conserver une échelle de lecture exploitable.

### Thème

Le bouton **◐** permet de basculer entre le thème clair et le thème sombre. Le choix du thème est conservé dans le navigateur.

### Sur mobile

L'interface adapte l'affichage aux petits écrans. Le bouton **Panneau** permet d'ouvrir ou de fermer le panneau des paramètres. Dans les onglets Monstres, Traits et Talents, sélectionnez un élément pour afficher sa fiche ; le bouton **Liste** permet de revenir aux résultats.

## Conseils d'utilisation

-   Commencez par sélectionner le monstre cible et les zones réellement accessibles dans votre progression.
-   Ajoutez uniquement les talents indispensables à votre objectif :cela facilite la lecture de l'arbre.
-   Si une branche semble trop complexe, essayez de modifier les options de transmission des talents puis régénérez l'arbre.
-   Consultez les fiches des monstres pour vérifier leurs talents naturels, leurs zones de recrutement et leurs recettes.
-   Utilisez les onglets **Monstres**, **Traits** et **Talents** pour explorer les données sans avoir à générer un arbre.
-   Après toute modification des paramètres de calcul, régénérez l'arbre pour appliquer les nouveaux choix.

------------------------------------------------------------------------
## To Be Done

- Enregistrer des arbres de synthese
- Onglet pourun calculateur d'arbres d'optimisation de monstre (max stat)
- Affichage des conditions de syntheses
- ???

------------------------------------------------------------------------

Programme rendu possible grace au super travail de [MetalKid](https://github.com/MetalKid/Databases/tree/main/DragonQuestMonsters4) comme toujour.
On le remerci grandement et les autres également s'il y en a mais que ne sont pas cités!
