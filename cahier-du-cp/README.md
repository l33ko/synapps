# Mon cahier du CP

Application web éducative pour les enfants de CP (6-7 ans). Elle s'ouvre dans n'importe quel navigateur (iPhone, iPad, ordinateur), tient dans un seul fichier `index.html` et n'a besoin ni d'installation ni de compte.

L'interface imite un cahier à lignes Seyès, avec de gros boutons faciles à toucher, des sons et une voix qui lit les mots à voix haute. Les activités s'inspirent du programme de CP (cycle 2) du ministère de l'Éducation nationale. Le tableau ci-dessous dit honnêtement ce qui correspond au programme et ce qui reste à faire.

## Les activités

**Lecture et écriture**
- **Lecture** : retrouver le mot qui correspond à une image, ou écouter un mot et le retrouver. Aux niveaux 1 à 6 uniquement.
  Aux niveaux 7 à 10, la Lecture ne propose plus que l'exercice « Lis et réponds » : un texte de 2 à 3 phrases en écriture bâton, une question et quatre réponses, sans image. L'app dit seulement « Lis le texte et réponds à la question » : le texte et la question ne sont pas lus à voix haute, pour que l'enfant lise lui-même. Deux essais, avec l'indice « Relis le texte ».
- **Écriture** : exercices variés selon le niveau. Reconnaître un mot en écriture attachée (cursive) ou bâton ; **écrire un mot** en piochant dans des lettres mélangées (niveaux 1 à 6) puis avec un clavier à l'écran, accents compris (niveaux 7 à 10), soit en le recopiant, soit à partir d'une image, soit en l'écoutant (dictée).
- **Mots à compléter** : retrouver la ou les lettres manquantes d'un mot, avec des sons comme ou, on, ch ou oi aux niveaux avancés.
- **Phrases** : remettre des étiquettes dans l'ordre pour construire une phrase, avec la majuscule au début et le point à la fin. Chaque étiquette touchée est lue à voix haute.

**Mathématiques**
- **Nombres** : l'enfant fabrique la réponse en touchant, puis valide avec le bouton vert. Quatre activités : mettre le bon nombre de fruits dans le panier (niveaux 1 à 4), ranger des étiquettes du plus petit au plus grand, fabriquer un nombre avec des barres de dix et des cubes, toucher le plus grand pour le crocodile. Nombres jusqu'à 10 (niveaux 1-2), 20 (3-4), 59 (5-6), 99 (7) ; défis aux niveaux 8 à 10 (nombres proches, chiffres inversés comme 46 et 64, rangement du plus grand au plus petit).
- **Calcul** (additions et soustractions) : un seul exercice. Que des additions simples aux niveaux 1 à 3, puis des soustractions faciles mélangées dès le niveau 4 (de plus en plus difficiles ensuite). De 0 à 5 jusqu'à 99, avec le passage de la dizaine aux niveaux avancés.
- **Compléments** : 7 + ? = 10, puis jusqu'à 20 et 100 ; dès le niveau 5, une partie des questions se fait en soustraction (20 − ? = 13).
- **Problèmes** : petites histoires de la vie courante (donner des pommes, la monnaie rendue par la marchande, des boîtes qui contiennent le même nombre d'objets, et à partir du niveau 5 des paquets de dix et des unités à dénombrer : « Combien y en a-t-il ? »), lues lentement, phrase par phrase, avec des pauses. Aux niveaux avancés, certaines demandent deux étapes et d'autres un partage équitable.
- **Doubles et moitiés** : doubles, moitiés, groupes égaux, puis les tables de 2, 3, 4, 5 et 10 aux derniers niveaux seulement.

**Jeux**
- **Memory** : associer chaque image à son mot. Une erreur par paire est permise sans perdre de point, puis un point de moins toutes les deux erreurs : jusqu'à « nombre de paires + 2 » erreurs, c'est 3 étoiles et la série compte pour monter de niveau.
- **Suites** : trouver ce qui vient ensuite dans une suite d'images ou de nombres.
- **Mini-jeux bonus** : Morpion, Puissance 4 et Attrape les étoiles, contre l'ordinateur ou le chronomètre. Par défaut, ils sont visibles en bas de l'accueil (grisés, avec un cadenas) et s'ouvrent dans un coffre à la fin de la séance : 4 ou 5 parties bonus, hors temps de séance. Dans l'espace parents, on peut aussi les laisser toujours accessibles (sans bonus). Sans limite de temps, il n'y a pas de fin de séance : les jeux restent accessibles.
- **Voix enregistrée** : les mots, les phrases, les consignes, les encouragements et les nombres de 0 à 50 sont lus par une voix naturelle (ElevenLabs, voix « Alice », modèle Eleven v4), à partir des sons du dossier `voix/` (`index.json` fait le lien entre un texte et son fichier ; les phrases sont recomposées à partir de petits extraits). Les énoncés des problèmes sont aussi recomposés à partir de morceaux enregistrés (prénoms, objets, nombres jusqu'à 99, bouts de phrases). Ce qui n'est pas enregistré reste lu par la voix de l'appareil. Dans Mots à compléter, Calcul, Compléments, Suites, Phrases et Intrus, la consigne n'est dite qu'au premier exercice de la série ; ensuite, seul le mot (Mots à compléter) est dit.
- **Échelle commune des niveaux** : dans tous les modules, 1-2 = début de CP, 3-4 = avant Noël, 5-6 = milieu d'année, 7 = fin de CP, 8 à 10 = défis au-delà. Lecture : mots (1-3), phrase à associer à une image (4-6, avec un premier texte au 6), textes (7-10). Écriture : banque de lettres jusqu'au 6, copie de mémoire dès le 5, clavier au 7. Phrases : 3, 4, 5, 6-7 mots puis questions. Suites : nombres dès le niveau 3. Problèmes : dessin des objets aux niveaux 1 à 3.
- **Montée de niveau en deux séries** : il faut réussir deux séries à son niveau pour monter (la barre du menu montre un demi-cran après la première) ; réussir un niveau plus haut le valide tout de suite ; une série ratée fait redescendre d'un niveau.
- **Exercices ajoutés (lot 2)** : en Lecture, « par quelle syllabe commence le mot ? » (niveaux 1-2) et « vrai ou faux : l'image va-t-elle avec la phrase ? » (4-6) ; en Écriture, écrire la première syllabe du mot entendu (1-4) ; dans Mots à compléter, la lettre muette de la fin (3-6) et des sons qui se ressemblent comme on/om ou an/en (7 et plus) ; dans Phrases, un mot en trop à laisser de côté (à partir du 7).
- **Séries qui rassurent** : à partir du niveau 4, 4 questions sur 10 sont plus faciles (dont les 2 dernières), pour que l'enfant finisse sur une réussite. Le niveau ne monte ou ne baisse qu'en fonction des 6 questions du vrai niveau. À la fin, un message d'encouragement et au moins 2 étoiles quand l'enfant a tenté un niveau au-dessus du sien.
- **Niveaux difficiles (réglage parents)** : les niveaux 8 à 10 peuvent être désactivés ; les exercices s'arrêtent alors au niveau 7 (sauf Problèmes, Doubles et moitiés et Compléments). Activés par défaut.
- **Intrus** : trouver l'élément qui n'est pas comme les autres.

## Lien avec le programme de CP

| Domaine du programme | Ce que fait l'application | État |
| --- | --- | --- |
| Lire des mots, mots fréquents | Lecture de mots à partir d'images ou d'un mot entendu | Couvert en partie |
| Écrire en cursive | L'enfant reconnaît les mots en cursive et en bâton, mais il ne les trace pas | Partiel |
| Encoder et orthographier des mots | Lettres manquantes dans un mot | Partiel |
| Phrase : majuscule, ponctuation, ordre des mots | Reconstruction de phrases avec étiquettes | Couvert en partie |
| Nombres jusqu'à 100 | Additions et soustractions jusqu'à 99, compter par dizaines et unités | Couvert en partie |
| Problèmes additifs en une ou deux étapes | Problèmes en une étape, puis en deux étapes aux derniers niveaux | Couvert en partie |
| Problèmes multiplicatifs en une étape (nombres jusqu'à 30, sans les signes × et :) | Problèmes de boîtes à contenu égal, boîtes et partages, avec des nombres jusqu'à 30 | Couvert en partie |
| Compléments à 10, doubles, moitiés | Activités « Compléments » et « Doubles et moitiés » | Couvert |
| Tables de multiplication | Tables de 2, 3, 4, 5 et 10 aux derniers niveaux | Au-delà du programme de CP |

Les attendus de fin de CP en mathématiques ne mentionnent pas les tables de multiplication : le champ multiplicatif y apparaît seulement sous forme de problèmes. Cette activité est donc un bonus pour les enfants en avance, pas un attendu.

## Niveaux et progression

- Chaque activité a **10 niveaux** (🌱 1 à 3 facile, 🌿 4 à 7 moyen, 🌳 8 à 10 difficile). La difficulté monte toute seule, sans lien avec les semaines des manuels : l'enfant avance à son rythme, en complément de la classe.
- Tous les niveaux restent accessibles : l'enfant peut aller plus vite ou reprendre un niveau plus facile quand il veut. Rejouer un niveau plus facile ne fait pas baisser son niveau.
- Les anciens profils et codes de sauvegarde (3 niveaux) sont convertis automatiquement.
- Une série compte 10 questions. Les étoiles (1 à 3) dépendent des bonnes réponses du premier coup.
- Le niveau s'adapte aux résultats : il monte avec 9 bonnes réponses ou plus, et baisse avec 4 ou moins.
- À partir du niveau 4 en maths, l'enfant tape la réponse sur un clavier de chiffres au lieu de choisir parmi des propositions.

## Confort et audio

- **Consignes orales** : chaque exercice annonce sa consigne à voix haute, pour les enfants qui ne lisent pas encore, par exemple « Trouve le mot qui correspond à l'image » ou « Complète la suite ». En Lecture et en Écriture, le mot à trouver n'est pas dit dans la consigne ; dans Mots à compléter, le mot est prononcé.
- **Bouton 🔊 Écouter** : selon l'exercice, il redit le mot à trouver (Lecture, Écriture, Mots à compléter) ou la consigne (Compléments, Doubles et moitiés), et relit l'énoncé dans Problèmes. Il n'y en a pas dans Additions, Soustractions, Phrases, Intrus et Suites.
- **Retours** : une bonne réponse est signalée par un son seul, sans message. « Essaie encore » est dit et écrit en cas d'erreur. Un petit son accompagne aussi chaque bouton.
- **Voix** : l'application choisit la meilleure voix française de l'appareil. La qualité dépend de l'appareil : pour une voix plus naturelle, installer une voix « améliorée » ou « premium » dans les réglages du système, puis la choisir dans la configuration.
- **Smartphone** : le zoom est bloqué, et quand un exercice tient dans l'écran, le défilement est verrouillé pour que l'enfant ne fasse pas défiler la page sans le vouloir.
- **Mode clair ou sombre** : un bouton du menu change les couleurs. Le mode clair, pastel et coloré, est le mode par défaut.

## Joueurs et sauvegarde

- Chaque enfant a son profil, créé avec un simple prénom. Les étoiles et les niveaux sont gardés sur l'appareil, dans le navigateur.
- Pour passer d'un appareil à un autre, un **code de sauvegarde** (commençant par `CP1-`) se copie depuis la configuration et se colle sur le nouvel appareil.
- Sans compte, aucune donnée n'est envoyée sur un serveur : le prénom, les étoiles et les niveaux restent sur l'appareil.
- **Retrouver ses données avec un e-mail** (optionnel) : dans la configuration, ou sur l'écran « Qui joue ? », l'adulte saisit son e-mail et reçoit un e-mail de connexion : le plus sûr est de recopier le code à 6 chiffres de l'e-mail dans l'app (cela marche même si l'app est ajoutée à l'écran d'accueil de l'iPhone, qui a son propre stockage). Toucher le lien fonctionne seulement s'il s'ouvre dans le même navigateur. Une fois connecté, les joueurs, étoiles et niveaux se synchronisent automatiquement entre tous les appareils connectés au même e-mail. Seuls le prénom des joueurs, les étoiles, les niveaux et les réglages sont enregistrés, chaque compte ne pouvant lire que ses propres données. La session est partagée entre les apps hébergées sur le même site.

## Configuration (espace parents)

Le bouton « Parents » du menu ouvre la configuration, protégée par un petit calcul (par exemple 7 × 4).

- **Temps de jeu** : 5, 10, 15, 20, 30, 45 ou 60 minutes, ou sans limite. Par défaut, une session dure **15 minutes**. À la fin, l'enfant termine son exercice en cours, puis l'écran se verrouille. Une nouvelle session peut être lancée à la main, et une démarre automatiquement chaque jour.
- **Voix et consignes** : activer ou couper les consignes orales, choisir la voix parmi les voix françaises de l'appareil et la tester.
- **Modules proposés** : désactiver Problèmes, Doubles et moitiés ou Compléments.
- **Sauvegarde** : le code `CP1-` pour passer d'un appareil à un autre.
- Ce contrôle n'est pas une protection absolue : vider les données du navigateur ou changer de navigateur remet le compteur à zéro.

## Activer la synchronisation (Supabase)

La synchronisation est facultative. Sans réglage, l'application fonctionne comme avant, avec le code de sauvegarde.

1. Dans un projet [Supabase](https://supabase.com), ouvrir **SQL Editor** et exécuter le fichier [`supabase.sql`](supabase.sql) : il crée la table `app_saves` (une ligne par compte et par application) et ses règles d'accès. Il est conseillé d'utiliser un projet Supabase réservé aux apps publiques, séparé de celui des apps privées.
2. **Authentication > URL Configuration** : renseigner l'adresse de l'application comme **Site URL** et dans **Redirect URLs** (par exemple `https://app.synapsium.com/cahier-du-cp/`). Le lien de l'e-mail y ramène l'utilisateur, déjà connecté. Avec un SMTP personnalisé, les modèles « Magic Link » et « Confirm signup » sont modifiables : y ajouter le code avec `{{ .Token }}`.
3. Copier l'**URL du projet** et la **clé publique** (anon ou publishable) depuis **Project Settings > API**, puis les renseigner dans la constante `SB` en haut de la partie « compte et synchronisation » du fichier `index.html`. Cette clé est conçue pour être publique : la sécurité repose sur les règles d'accès de la table.
4. Le service d'e-mails par défaut de Supabase est limité à quelques messages par heure : pour un usage régulier, brancher un SMTP personnalisé (**Authentication > SMTP Settings**).

## Utiliser l'application

1. Ouvrir `index.html` dans un navigateur, ou publier le dépôt avec GitHub Pages (Settings > Pages, branche `main`, dossier `/ (root)`).
2. Avec GitHub Pages, l'application est alors disponible à l’adresse `https://app.synapsium.com/cahier-du-cp/` (domaine personnalisé de GitHub Pages).

## Notes techniques

- Un seul fichier HTML avec son CSS et son JavaScript, sans dépendance ni outil de build.
- Seules les polices Andika et Playwrite FR Trad (écriture cursive) viennent de Google Fonts. Sans connexion, le navigateur utilise une police de secours.
- La voix utilise la synthèse vocale du navigateur (`speechSynthesis`), en choisissant de préférence une voix française féminine. Les sons sont générés avec l'API Web Audio.
- Pour que l'application joue des sons et parle sur iPhone, le bouton de sourdine doit être désactivé et le volume média monté.
- Les données sont dans le `localStorage` du navigateur : elles disparaissent si on vide les données du site ou en navigation privée.

## Idées pour la suite

- Dictée de mots, copie de phrases, singulier et pluriel, accents.
- Lecture de l'heure, rangement de nombres, labyrinthe.

## Sources

- Attendus de fin d'année de CP en mathématiques : [ministère de l'Éducation nationale](https://education.gouv.fr/media/28958/download)
- Résumé des attendus de français au CP : [résumé par niveaux du programme de français du cycle 2](https://maitresselunicole.fr/wp-content/uploads/2025/03/resume-par-niveaux-programme-de-francais-cycle-2-2024-3.pdf) (document d'une enseignante, à comparer avec le texte officiel)
