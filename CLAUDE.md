# SynApps — consignes pour Claude

Dépôt des mini apps publiques de l33ko, publiées sur **https://app.synapsium.com** (GitHub Pages, branche `main`, fichier `CNAME`). Tout ce qui arrive sur `main` est **immédiatement en production**.

## Avant toute nouvelle tâche : se mettre à jour

Une conversation peut durer plusieurs jours, et ces règles changent. **Au début de chaque nouvelle demande du propriétaire** (pas à chaque message d'une même tâche) :
1. `git fetch origin main`, puis repartir de `origin/main` à jour pour toute nouvelle branche ;
2. si `CLAUDE.md` (ou un fichier de `.claude/agents/`) a changé sur `origin/main` depuis la dernière lecture (`git diff HEAD origin/main -- CLAUDE.md .claude/`), **le relire en entier et appliquer la nouvelle version**, en le signalant au propriétaire en une ligne (« Règles mises à jour : … »).

## Règle n°0 : maquettes validées avant de coder une grosse fonctionnalité

**Grosse fonctionnalité** = nouvelle app, nouveau module ou nouvel écran, refonte d'un écran existant, nouveau parcours (connexion, partage, famille…). Les corrections de bugs, retouches de textes et petits ajustements passent directement par la règle n°1. En cas de doute, demander.

1. **Reformuler le besoin** en quelques lignes et poser les questions qui changent le design (pour qui, sur quel appareil, ce qui compte le plus). Ne pas écrire de code de l'app à ce stade.
2. **Proposer 2 pistes de maquettes vraiment différentes** (3 seulement si le propriétaire le demande) (disposition, parcours, manière d'interagir — pas seulement des couleurs), chacune montrée **sur iPhone et sur ordinateur**, avec des données fictives réalistes, en français, dans le style propre à l'app concernée (chaque app garde volontairement le sien). Les principaux enchaînements d'écrans peuvent être cliquables, sans logique réelle derrière.
   Chaque piste est dessinée par un agent **`maquettiste`** distinct, lancés **en parallèle**, chacun avec un angle différent (voir « Agents »). Chaque piste est un fichier `maquettes/<sujet>/piste-<lettre>.html`.
   Puis, **seulement pour une nouvelle app ou un nouveau parcours** (pas pour un écran ou un module ajouté à une app existante), et **avant de pousser**, faire parcourir les pistes par l'agent **`utilisateur-temoin`** (dans la peau du public de l'app ; il les ouvre en local), corriger ce qui bloque et garder ses remarques.
3. Les publier sur une **branche `maquettes-<sujet>`**, avec `maquettes/<sujet>/index.html` : une page qui présente toutes les pistes côte à côte (chacune dans un cadre iPhone et un cadre ordinateur, avec ses points forts et ses limites, et un lien pour l'ouvrir en grand). **Pas de pull request** : cette branche n'est jamais fusionnée.
4. Donner au propriétaire le lien de la version test : `https://maquettes-<sujet>.synapps-bhl.pages.dev/maquettes/<sujet>/`, avec le résumé de l'utilisateur-témoin pour chaque piste s'il est passé.
5. **Attendre son choix explicite** (« piste B », « A avec le menu de C », retouches…). Les retouches se font sur la même branche, la version test se met à jour.
6. Une fois la maquette validée, coder sur une **nouvelle branche** selon la règle n°1, en respectant la maquette choisie. Rappeler le lien de la maquette dans la pull request et signaler tout écart qui s'est imposé en cours de route.

## Règle n°1 : rien ne part en production sans validation

1. **Ne jamais pousser directement sur `main`**, ni fusionner une pull request de sa propre initiative.
2. Travailler sur une **branche dédiée** au nom parlant (ex. `jardin-panneau-mobile`), créée à partir de `origin/main` à jour.
3. Pousser la branche et **ouvrir une pull request sans la fusionner**. Avant de la présenter, faire passer la **relecture indépendante** (voir « Agents » ; allégée pour une toute petite retouche) et corriger ce qu'elle trouve.
4. Donner au propriétaire :
   - le **lien de la version test** (voir ci-dessous) vers l'app concernée ;
   - un résumé simple de ce qui change et de ce qu'il faut tester ;
   - les captures d'écran iPhone et ordinateur du `testeur-appareils` (si l'affichage a changé) ;
   - le verdict des agents en une ligne (et ce qui a été corrigé suite à leur relecture).
5. **Attendre une validation explicite** (« validé », « ok pour la prod »…) avant de fusionner (squash).
   Une demande de correction se fait sur la même branche : la version test se met à jour.
6. Après la fusion, rappeler que la mise en ligne prend quelques minutes et que le bandeau « Une nouvelle version est disponible » proposera la mise à jour.

## Versions test (Cloudflare Pages)

Le dépôt est relié à Cloudflare Pages, projet `synapps` (sous-domaine **`synapps-bhl.pages.dev`**). Chaque branche poussée obtient automatiquement une adresse de test :

```
https://<nom-de-branche>.synapps-bhl.pages.dev/<dossier-de-l-app>/
```

Exemple : `https://jardin-panneau-mobile.synapps-bhl.pages.dev/mon-jardin/`. La branche `main` y est aussi publiée (`https://synapps-bhl.pages.dev/`), simple copie de la production. Les caractères spéciaux du nom de branche deviennent des tirets ; l'adresse exacte figure aussi dans le statut « Cloudflare Pages » de la pull request.

La version test a sa propre adresse : ses données locales (plans, réglages…) sont séparées de celles de la production. Un badge orange « Version test » s'y affiche en bas à gauche.

## Deux projets Supabase : production et test

- **Synapps_public** = production : utilisé uniquement sur `app.synapsium.com` et sa copie `synapps-bhl.pages.dev` (et l'ancienne adresse `l33ko.github.io`).
- **Synapps_test** = test : utilisé partout ailleurs (versions test, maquettes, ordinateur local). Les tests n'écrivent donc jamais dans les vraies données. Redirect URL à y garder : `https://*.synapps-bhl.pages.dev/**`.
- Le choix se fait dans la constante `SB` de chaque app, selon `location.hostname`. Toute nouvelle app avec Supabase reprend la même expression ; toute nouvelle page reprend le script du badge « Version test » (placé juste avant `</body>`).
- **Changement de base de données** (tables, colonnes, règles RLS, fonctions) :
  1. le script SQL est d'abord exécuté par le propriétaire dans **Synapps_test**, et testé sur la version test ;
  2. il doit rester **compatible avec la version en ligne** : ajouter des tables ou des colonnes, ne rien supprimer ni renommer tant que la production s'en sert ;
  3. après validation, juste **avant la fusion**, le propriétaire l'exécute dans **Synapps_public**. Le rappeler explicitement au moment de demander la validation.
  Le fichier `supabase.sql` de chaque app reste le script complet à jour ; une modification ponctuelle est donnée en plus, à part, pour être exécutée sur une base existante.
- Une Edge Function modifiée se déploie de la même façon : d'abord dans Synapps_test, puis dans Synapps_public au moment de la mise en production.

Si la version test n'est pas disponible, publier la page modifiée en aperçu privé et le signaler, sans fusionner pour autant.

## Surveillance de la production

- **Remontée des erreurs** : chaque page commence, juste après `<meta charset="utf-8">`, par le script « SynApps — signalement des erreurs ». Il envoie les erreurs JavaScript des visiteurs, sans donnée personnelle (paramètres d'adresse et e-mails retirés ; table protégée contre l'abus : date imposée par le serveur, 200 erreurs par heure et 1000 par jour au plus), dans la table `erreurs` (Synapps_public en production, Synapps_test ailleurs ; script `supabase-erreurs.sql` à la racine). La table est en écriture seule depuis les apps. **Toute nouvelle page reprend ce script.**
- **Robot de surveillance** (GitHub Actions, `.github/workflows/surveillance.yml` et `outils/surveillance.mjs`). Il ouvre chaque page de production sur iPhone (moteur WebKit, celui de Safari), Android et ordinateur, lit les erreurs des visiteurs (secret GitHub `SUPABASE_SECRET_KEY`) et efface celles de plus de 90 jours. Il tourne :
  - **après chaque fusion dans `main`**, une fois GitHub Pages publié : il ne vérifie que les pages et ne publie un compte rendu que s'il trouve un problème ;
  - **chaque lundi à 7 h** (8 h en été), heure de Paris : pages et erreurs des visiteurs de la semaine, compte rendu systématique ;
  - à la main, depuis l'onglet Actions.
  Ses comptes rendus vont dans l'issue GitHub « Surveillance de la production ».
- **Toute nouvelle app** est ajoutée à la liste `PAGES` de `outils/surveillance.mjs`.
- Quand le propriétaire colle un compte rendu de la surveillance, traiter chaque point comme un bug (règle n°1 : branche, PR, validation) ; un point qui n'est pas corrigé tout de suite devient une issue `bug` (voir « Idées et bugs »).

## Contrôles automatiques des pull requests

À chaque pull request vers `main` (et à chaque commit poussé dessus), le robot **Contrôles** (`.github/workflows/controles.yml`) :
1. vérifie les règles du dépôt en lisant les fichiers (`outils/controles.mjs`, utilisable en local avec `node outils/controles.mjs`) :
   - scripts de signalement des erreurs, de nouvelle version et du badge test (avec `data-runtime`) ;
   - constante `SB` qui choisit Synapps_test hors production ;
   - chaque app présente dans la surveillance ;
   - aucune clé secrète ;
2. ouvre les pages de la branche, servies en local, sur iPhone (moteur de Safari), Android et ordinateur (`outils/surveillance.mjs` avec `CONTROLE_PR=1`).

Le résultat (✅ / ❌) s'affiche sur la pull request, avec un commentaire du robot mis à jour à chaque contrôle. **Ne pas présenter une PR en ❌ au propriétaire** : corriger d'abord sur la même branche. Ces contrôles ne remplacent pas les agents : ils passent à chaque fois, les agents réfléchissent.

## Idées et bugs : les issues GitHub

Les issues GitHub sont la **liste unique** des idées et des bugs de toutes les apps, partagée par toutes les sessions (une conversation par app ou non). Seule la session principale crée ou modifie des issues (pas les agents). Passer par l'API REST, car GraphQL n'est pas disponible depuis les sessions (`gh issue create` y échoue) :
  - créer : `gh api repos/l33ko/synapps/issues -f title='…' -f body='…' -f 'labels[]=synapse' -f 'labels[]=idée'` ;
  - lister celles d'une app : `gh api 'repos/l33ko/synapps/issues?state=open&labels=synapse&per_page=100'` ;
  - chercher un doublon : `gh api 'search/issues?q=repo:l33ko/synapps+is:issue+is:open+<mots>'`.

- **Préfixes du propriétaire** : un message qui commence par **« idée : »**, **« bug : »** ou **« amélioration : »** est à ranger dans la liste. Créer aussitôt l'issue du type correspondant (`idée`, `bug`, `amélioration`), avec l'étiquette de l'app (déduite du message ou de la conversation ; si elle n'est pas claire, demander laquelle), et répondre en une ligne avec le lien. Ne pas commencer le travail : il sera fait quand le propriétaire le demandera (« on s'attaque au #12 », « fais-le maintenant »).
- **Capture** : en dehors de ces préfixes, dès que le propriétaire évoque, dans n'importe quelle conversation, une idée, une envie ou un bug **qui n'est pas traité tout de suite**, créer l'issue **sans attendre sa confirmation** et le lui signaler en une ligne, avec le lien. Le titre est court ; la description reprend ses mots, avec le contexte utile. Avant de créer, vérifier qu'une issue semblable n'est pas déjà ouverte (sinon, y ajouter un commentaire). Une pensée en l'air se ferme d'un clic.
- **Étiquettes** : toujours celle de l'app (`accueil`, `cahier-du-cp`, `frais`, `mon-jardin`, `pixel-arts`, `recettes`, `synapse`, ou `commun` pour plusieurs apps, les outils ou les robots), plus le type (`idée`, `amélioration` ou `bug`), et `prioritaire` si le propriétaire le dit. Une issue créée par le formulaire GitHub n'a que son type : lui ajouter l'étiquette de l'app choisie dans le formulaire dès qu'on la lit.
- **« Qu'est-ce qu'il reste à faire sur X ? »** : lister les issues ouvertes avec l'étiquette de X (les `prioritaire` d'abord), en une ligne chacune.
- **Traiter une issue** : la pull request contient `Closes #<numéro>` dans sa description — **ce mot-clé reste en anglais** (GitHub ne reconnaît que `Closes`, `Fixes` ou `Resolves`), le reste de la description est en français. GitHub ferme alors l'issue à la fusion. Pour une grosse fonctionnalité (règle n°0), mettre aussi le lien des maquettes en commentaire de l'issue.
- **Traiter plusieurs issues d'un coup** (« on s'attaque à #12, #15 et #18 », « traite les issues ouvertes du cahier ») :
  - **même app et petites retouches** (textes, couleurs, petits bugs) → une seule branche et **une seule PR**, qui ferme toutes les issues (`Closes #12, closes #15`) ;
  - **sinon** (apps différentes, ou modification importante) → **une branche et une PR par issue** ;
  - **une grosse fonctionnalité** du lot passe d'abord par les maquettes (règle n°0) : faire avancer les autres jusqu'à la PR, et présenter ses maquettes à côté ;
  - deux issues qui touchent le même fichier dans des PR séparées sont traitées l'une après l'autre (la seconde part de la première) ;
  - les agents passent une fois le lot terminé, puis le propriétaire reçoit **un seul récapitulatif** : pour chaque issue, sa PR, le lien de la version test, les captures et le verdict des agents. Il valide tout ou partie (« validé tout », « validé #63 et #64, corrige #65 ») ;
  - le propriétaire peut imposer le regroupement (« fais-en une seule PR » / « une PR par issue »).
- L'issue « Surveillance de la production » (étiquette `surveillance`) est le journal du robot : ne pas la fermer.

## Agents

Des agents spécialisés sont définis dans `.claude/agents/`. Ce sont d'autres instances de Claude, lancées avec l'outil Agent, qui démarrent **sans connaître le travail en cours** : c'est ce qui rend leur regard utile. Leur donner dans la demande tout ce dont ils ont besoin (branche, but de la modification, apps concernées, parcours à tester).

| Agent | Rôle | Quand |
|---|---|---|
| `relecteur` | Relit la branche à froid : bugs, règles du dépôt, secrets. Rend un verdict, ne modifie rien. | Avant chaque demande de validation, sauf toute petite retouche (voir plus bas). |
| `testeur-appareils` | Ouvre les pages modifiées dans un iPhone, un Android et un ordinateur simulés, relève les erreurs, fait les captures. | Quand **l'affichage** change (écran, mise en page, style). Pour une modification de logique sans effet visible, le robot Contrôles suffit. |
| `gardien-supabase` | Vérifie qu'un script SQL ou une Edge Function est sûr pour la production et prépare le script ponctuel. | Dès qu'un `.sql` ou une Edge Function change. |
| `maquettiste` | Dessine **une** piste de maquette. | Règle n°0 : un par piste, en parallèle. |
| `utilisateur-temoin` | Parcourt les pistes ou un écran dans la peau du vrai public de l'app, relève ce qui bloque ou gêne. Ne juge pas le style : chaque app a volontairement le sien. | Règle n°0, pour une nouvelle app ou un nouveau parcours seulement ; sur demande du propriétaire sinon. |

- **Relecture indépendante** : lancer `relecteur` (et `testeur-appareils` si l'affichage a changé, `gardien-supabase` si la base change) **en même temps**, **une seule fois**, quand le travail est terminé et poussé — pas après chaque retouche. Corriger les points bloquants sur la même branche ; ne relancer un agent que si la correction est une vraie réécriture, sinon le robot Contrôles suffit.
- Les agents ne poussent, ne fusionnent et ne publient rien : la session principale reste seule responsable de la branche et de la pull request.
- **Toute petite retouche** (un texte, une couleur, une icône) : le `testeur-appareils` seul suffit, sans `relecteur`.
- **Économiser l'abonnement Claude** (les agents et les conversations consomment la même limite) :
  - les agents tournent sur le modèle **Sonnet** (`model: sonnet` dans leur fiche), suffisant pour relire et tester ;
  - leur donner une demande précise et complète (branche, but, fichiers et écrans concernés), pour qu'ils ne refassent pas l'exploration ;
  - **ne jamais lire en entier un gros fichier** (plus de 500 lignes, comme les `index.html` des apps) : chercher avec `grep -n` puis lire seulement les lignes utiles (`sed -n '120,180p'`) ; vaut pour la session principale comme pour les agents ;
  - limiter les captures d'écran regardées : celles des écrans modifiés, sur iPhone et ordinateur ;
  - **mettre au point une fonction d'IA** (appel à l'API Claude) sur un seul résultat et avec le modèle le moins cher, et ne passer au lot complet ou à un modèle plus puissant qu'une fois la consigne au point ;
  - grouper les retouches demandées par le propriétaire avant de relancer contrôles et agents.
- **Audit sur demande** : le propriétaire peut demander un passage d'agents sur plusieurs apps à la fois (un agent par app, en parallèle), par exemple pour l'accessibilité ou l'affichage sur iPhone.

## Organisation du dépôt

- Une app = un dossier avec un seul `index.html` autonome (HTML, CSS, JS dans le fichier, sans outil de build). Page d'accueil : `index.html` à la racine.
- Apps : `cahier-du-cp`, `mon-jardin`, `pixel-arts`, `recettes`, `rh` (« MySynapse », espace des salariés de Synapsium, absente de la page d'accueil ; étiquette d'issue `frais` ; à ne pas confondre avec `synapse`), `synapse`. Le dossier `frais` n'est plus qu'une redirection vers `rh`.
- Interface et textes **en français**, pensés pour iPhone autant que pour ordinateur, sans oublier Android (les visiteurs ne sont pas tous sur iPhone).
- Chaque page se termine par le script « SynApps — nouvelle version disponible ? » (bandeau de mise à jour contre le cache) : le conserver dans toute nouvelle page. Il compare les scripts et styles de la page affichée avec ceux de la page en ligne : **tout script placé après lui** (comme celui du badge « Version test ») doit porter l'attribut `data-runtime`, sinon le bandeau s'affiche à tort à chaque ouverture.
- Synchronisation des apps publiques : projets Supabase **Synapps_public** / **Synapps_test** (voir plus haut ; URL et clé publique *publishable* dans la constante `SB` de chaque app), session commune `synapps-auth`, connexion par lien reçu par e-mail (envoi via Brevo). Les scripts `supabase.sql` de chaque app sont à exécuter par le propriétaire dans le SQL Editor. Ne jamais mettre de clé secrète (`service_role`, `sb_secret_…`) dans le dépôt.
- **`rh` (MySynapse) est à part** : elle contient des données de salariés, dont des bulletins de paie. Session propre (`synapps-frais-auth`), accès réservé aux adresses de la table `frais_membres`, justificatifs et documents dans deux stockages privés (`frais-justificatifs`, `frais-documents`). Les bulletins et le suivi ne s'ouvrent qu'avec la session de leur destinataire : ne jamais créer pour eux d'adresse partageable (`createSignedUrl`). Ne jamais écrire dans le dépôt, une issue ou une pull request un nom, un e-mail, une adresse ou un justificatif réel ; tester avec de faux salariés. Montants, statuts et versements sont décidés par les fonctions SQL, jamais par la page : garder `du()` (page) et `frais_indemnite` (SQL) identiques.
- Messages de commit et descriptions de pull request en français.
