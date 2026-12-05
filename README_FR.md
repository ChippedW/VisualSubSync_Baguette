# VisualSubSync_Baguette

**VisualSubSync_Baguette** est un éditeur de sous-titres gratuit pour Windows, pour traduire et caler vos sous-titres, avec l'aide d'une IA si vous le souhaitez.

In English: [README.md](README.md).

Chaque réplique de la version originale (VO) s'affiche à côté du sous-titre que vous traduisez, et l'IA peut vous proposer une traduction, une version plus courte ou une relecture qui suit les règles de votre preset. C'est vous qui choisissez : rien ne change tant que vous n'appliquez pas une proposition. Pour caler, le son de la vidéo est dessiné comme une courbe (la « forme d'onde ») : on voit où chaque réplique commence et finit, on la sélectionne à la souris, et la vidéo est lue en même temps. Ensuite le programme vérifie chaque sous-titre par rapport aux normes de sous-titrage (vitesse de lecture, longueur des lignes, blancs, changements de plan) et corrige tout seul ce qu'il peut. Il est fait pour les traducteurs et sous-titreurs qui calent eux-mêmes leurs sous-titres, d'un film seul à une série entière.

## Ce qu'il sait faire

- **Traduction** : la version originale (VO) est affichée à côté de chaque sous-titre, et « Translate » crée un nouveau fichier qui reprend les temps de la VO, prêt à traduire. Une **mémoire de traduction** garde votre terminologie, vos acronymes, noms, lieux et traductions passées, par série. Les indications pour sourds et malentendants de la VO s'enlèvent d'un coup.
- **Aide de l'IA**, dans le panneau IA, à côté des sous-titres ou dans sa propre fenêtre, avec votre propre abonnement **Claude** ou **ChatGPT**, une **IA locale** qui tourne sur votre PC (Ollama, LM Studio…) ou une clé API : un onglet **Translate / check** pour traduire, raccourcir, relire, vérifier les noms et termes, le tu / vous et les jeux de mots, sur un sous-titre (plusieurs propositions au choix), une sélection ou tout l'épisode. L'IA suit les règles de votre preset et peut d'abord lire tout l'épisode pour connaître l'histoire, les personnages et qui tutoie ou vouvoie qui ; la VO avec son SDH lui dit qui parle. Les réponses sont des propositions : rien ne change tant qu'on n'en applique pas une, et une proposition ne change que le texte, jamais le timing (début, fin) ni le nombre de sous-titres. L'historique donne les tokens de chaque demande.
- **Calage sur le son** : le son de la vidéo est dessiné comme une courbe (la forme d'onde). On crée un sous-titre en sélectionnant la réplique, on déplace son début et sa fin à la souris ou au clavier, on écoute la sélection, et les changements de plan s'affichent comme des lignes sur la courbe. La vidéo est lue en même temps, dans sa propre fenêtre ou verrouillée à côté de la liste des sous-titres.
- **Changements de plan** : détectés sur toute la vidéo (avec ffmpeg, ou à l'image près en ignorant les flashs et les changements de lumière), et **Find scene change in selection** cherche celui qui manque dans un sous-titre. Les débuts et les fins s'y aimantent, et les vérifications savent quels sous-titres chevauchent un changement de plan.
- **Reconnaissance vocale** (CrispASR) : quand il n'y a pas de VO, le texte et les temps sont tirés directement de l'audio.
- **Vérifications et corrections** : plus de vingt vérifications (vitesse de lecture, caractères par seconde, longueur des lignes, durée minimale et maximale, chevauchements et blanc minimum, changements de plan, typographie et style français, tu / vous…), la plupart avec sa correction. Fix all corrige tout un fichier d'un coup, et la liste d'erreurs dit pour chaque erreur si Fix all la corrige (**AUTO**) ou vous la laisse (**MANUAL**).
- **Presets** pour les normes avec lesquelles vous travaillez : les presets SW (UK / US, anglais / français), un preset ITASA (italien) et un preset grec sont intégrés, et vous pouvez créer les vôtres dans le gestionnaire de presets.
- **Outils de texte** : correcteur orthographique (aussi pendant la frappe), rechercher et remplacer, typographie pour chaque langue, styles, karaoké, couper et fusionner.
- **Formats** : ouvre les fichiers SRT, SSA / ASS et WebVTT. « Save As » enregistre en SRT, SSA, ASS, WebVTT, Netflix Timed Text (DFXP), YouTube (SBV), CUE, CSV ou texte brut. L'audio s'exporte en WAV.
- **Extensible** : les vérifications et les outils sont des plugins JavaScript qu'on peut modifier ou compléter.

## Télécharger et installer

La dernière version est sur la page **Releases** de ce dépôt :

- **Installeur** (`VisualSubSync_Baguette-<version>-Setup.exe`) : installe pour vous seul (sans droits administrateur) ou pour tous les utilisateurs. Vos réglages et presets sont gardés dans `%LOCALAPPDATA%\VisualSubSync_Baguette`.
- **Portable** (`VisualSubSync_Baguette-<version>-Portable.zip`) : à décompresser n'importe où (une clé USB…), puis lancer `VisualSubSync_Baguette.exe`. Les réglages sont alors gardés à côté du programme.
- **Mettre à jour** : lancez l'installeur de la nouvelle version, il s'installe par-dessus l'ancienne et garde vos réglages. En portable, copiez le contenu du nouveau zip par-dessus votre dossier : vos réglages sont gardés.

Windows 10 / 11. La lecture vidéo utilise les filtres LAV fournis avec le programme. Il s'installe et tourne à côté de VSS 2, VSS Enhanced ou VSS Spirit sans rien partager avec eux.

## Tout ce qu'il y a dans la version 0.9.0 bêta

Tout ce que cette première version apporte et corrige. Pour les versions suivantes, voir le **[journal des changements](CHANGELOG_FR.md)**.

Première version publique.

> **Bêta.** Tout ce qui est listé ici est fait et a été testé, mais n'a pas encore servi sur beaucoup de vrais projets. Si quelque chose ne va pas, activez le journal de débogage (Préférences → General), reproduisez le problème et joignez le fichier `debug.log` avec votre rapport de bug.

VisualSubSync_Baguette, c'est **VisualSubSync 2.0.0.0** (fansubbers.gr) avec les vérifications, les presets et les outils de l'**édition Spirit de VisualSubSync**, plus ses propres fonctions. Les changements sont décrits par rapport à VSS 2, qui sert de base ; ce qui vient de Spirit, ou modifie le comportement de Spirit, est signalé. La dernière partie résume ce qui change pour vous selon l'édition que vous utilisiez : VSS 2, Spirit ou Enhanced.

Testé avant la publication :
- une campagne automatique de vérifications et de corrections : environ 890 passages et 143 000 contrôles sur des fichiers de sous-titres en français, anglais, italien et grec, avec et sans vidéo, avec chaque preset fourni, cinq « Fix all » de suite à chaque fois ;
- un test qui clique au hasard dans le programme : 2 500 actions ;
- un épisode de test sous-titré en français, italien et grec :
  - avec et sans preset, en changeant de preset, avec un preset perso ;
  - l'orthographe, les 10 types de « Save As » ;
  - l'IA avec Claude et ChatGPT, avec et sans la fiche de contexte.

### Nouveautés

#### Venues de Spirit

- **Les 12 vérifications de Spirit**, avec leurs réglages : chevauchements et blanc minimum, changement de plan, filter inside, vitesse, séries de sous-titres rapides, sticky blank, etc. Les 4 vérifications de VSS 2 qui faisaient doublon sont masquées : celles de Spirit font le même travail, et plus (lignes déséquilibrées, sous-titres qui n'ont pas besoin de deux lignes, balises mal placées, une seule zone de sécurité autour des changements de plan pour toutes les vérifications…).
- **Les presets SW2 / SW3 / SW4** (UK / US × anglais / français).
- **Les colonnes de Spirit** : Rating, Pixels et Blank.
- **Le double-clic de Spirit** sur le début ou la fin d'un sous-titre dans la forme d'onde, et sa gestion des changements de plan quand on coupe un sous-titre.
- **Les actions Resync de Spirit** : recaler sur une autre version de la vidéo, avancer ou reculer d'une image.

#### Grec et italien dans le même programme

- Enhanced est réglé d'origine pour l'italien (normes ITASA), VSS 2 pour le grec (fansubbers.gr) : chacun ne servait qu'à une langue. Ici, les deux réglages sont fournis sous forme de presets, à côté des presets SW :
  - **`ITASA_IT`** : les réglages avec lesquels Enhanced démarre ;
  - **`VSS2_EL`** : les réglages avec lesquels VSS 2 démarre (vérification grecque cochée, Line à 42 caractères par ligne, Typography éteinte, dictionnaire grec).

  Ces presets ne touchent ni à vos raccourcis ni à vos réglages de souris.
- Les règles grecques, italiennes et françaises ne tournent que dans leur langue (voir Améliorations).

#### Nouveau dans ce fork

- **scenecut : la détection des changements de plan à l'image près**, intégrée au programme (à choisir dans Préférences → WAV display). La méthode ffmpeg (venue d'Enhanced, et reprise par VSS 2) reste celle par défaut : plus rapide, mais moins précise.
  - Les flashs, les explosions et les changements de lumière sont ignorés, et il n'y a rien d'autre à installer.
  - Sur une vidéo de test de 43 minutes, scenecut a trouvé les mêmes 858 coupes qu'une implémentation OpenCV de référence, avec beaucoup moins de fausses détections que la méthode ffmpeg.
  - Le seuil de la méthode ffmpeg est maintenant réglable.
  - Le score minimum de **Find scene change in selection** est réglable.
- **4 nouvelles vérifications** :
  - style français : bégaiements, hum/euh, interjections seules, tics de langage, registre écrit… ;
  - cohérence tu / vous ;
  - calage par rapport à la VO ;
  - fusion sûre : repère deux sous-titres du même personnage qu'on peut fusionner sans risque.
- **La correction Style peut supprimer les interjections seules** (« Hm. », « Euh… »), depuis la liste d'erreurs ou avec Fix errors sur les sous-titres sélectionnés. VSS les liste et demande confirmation avant, et un seul Annuler les remet toutes.
- **Gestionnaire de presets** : créer, dupliquer, modifier, importer, exporter et supprimer des presets.
  - Les presets fournis sont protégés, et chaque preset déclare sa langue.
  - L'éditeur explique chaque réglage en clair, avec un exemple quand la description d'origine était floue.
  - Les réglages ajoutés par cette version sont rangés sous **Show advanced settings** : par défaut, l'éditeur n'affiche que les réglages qu'un preset avait déjà.
- **Cible d'allongement** de la correction Speed : vous choisissez la vitesse de lecture visée, ou un palier minimum, et ce choix est enregistré dans le preset. Spirit ne proposait que 4 valeurs.
- **Premier lancement : vos habitudes.** Spirit, VSS 2 et Enhanced ne règlent pas de la même façon 4 choses : la cible d'allongement, la molette sur la forme d'onde, l'affichage des changements de plan et la vérification Speed.
  - VSS vous demande de quelle édition vous avez l'habitude, et un bouton règle les 4 d'un coup. Dans le doute, celui de Spirit est recommandé.
  - Ce sont vos réglages à vous : un preset peut les remplacer, mais seulement tant qu'il est actif.
  - Pour les changer plus tard, utilisez le bouton « Spirit / VSS 2 / Enhanced... » des Préférences.
- **Zoom comme dans une appli moderne** : Alt + molette sur la liste ou les zones de texte change la taille du texte, Maj + molette sur la bande au-dessus de la liste change sa taille ; double-clic sur le trait entre deux titres de colonnes, ou clic droit sur les titres → *Size all columns to fit* : les colonnes à la taille de leur contenu, sans ascenseur.
- **Nettoyage du SDH de la VO** : retire les indications pour sourds et malentendants (descriptions de sons, noms de personnages, paroles de chansons, tirets) et garde une copie de l'original.
- **IA avec votre propre abonnement**, dans le panneau IA :
  - **désactivée par défaut** : rien ne se passe tant que vous n'avez pas coché *Enable AI* et l'IA à utiliser dans Préférences → AI (Claude, ChatGPT, clés API, serveur, chacune à part). VSS ne lance jamais le programme d'une IA non cochée, pas même pour vérifier le compte ;
  - le menu **AI** affiche le panneau, dans sa propre fenêtre ou ancré à droite de la fenêtre principale, et ouvre les réglages de l'IA. Le panneau a 3 onglets : *Translate / check*, *Context* (la fiche de contexte, avec l'endroit de son fichier) et *History* (les demandes à l'IA, avec leurs tokens, gardées avec le projet) ; en haut, l'état de la fiche de contexte et de la VO SDH (*Load...*, ou *From the video*) ; dans sa propre fenêtre, la fiche de contexte et l'History peuvent aussi s'afficher à côté des onglets ; la barre d'état dit où en est l'IA (« AI: off », « AI: Claude ready », « AI: checking 41-80 of 885... ») ;
  - utilisez votre abonnement **Claude** (via Claude Code) ou votre abonnement **ChatGPT** (via Codex), sans surcoût. On se connecte et on choisit le modèle et l'effort dans Préférences → AI ;
  - ou n'importe quel **serveur compatible OpenAI** (Ollama, LM Studio, OpenRouter…) ;
  - les clés API de VSS 2 (Claude, ChatGPT, Gemini) sont toujours là, et font maintenant tout ça aussi. Une clé API se paie à part, à l'usage, et n'est pas comprise dans les abonnements Claude ou ChatGPT ;
  - l'onglet **AI website** de VSS 2 (un chat généraliste qui ne voit pas le projet) est désactivé par défaut (Préférences → AI) ;
  - l'onglet Translate / check : 6 lignes à cocher (traduire la VO, raccourcir, relire, noms et termes, tu / vous, jeux de mots), sur un sous-titre (plusieurs propositions), la sélection ou tout l'épisode, avec une consigne facultative (« plus familier », « il la vouvoie »). Le tu / vous demande la VO SDH, et l'IA lit alors tout l'épisode. VSS demande avant une demande sans fiche de contexte, et avant une demande qui envoie tout l'épisode (elle utilise beaucoup de tokens). Ce n'est pas un chat : l'IA ne travaille que sur les sous-titres ;
  - **Get context** rédige une fiche de contexte sur ce que vous traduisez :
    - l'IA identifie le film ou la série d'après les noms de fichiers et les dialogues, ou d'après ce que vous lui indiquez ;
    - elle lit toute la VO, la VO d'origine avec les noms des personnages et la traduction déjà faite, et elle cherche sur le web ;
    - la fiche, en texte simple, couvre l'histoire, les personnages, qui tutoie ou vouvoie qui, et les noms et termes ;
    - elle est enregistrée avec le projet et sert pour chaque question ensuite ;
  - l'IA reçoit les règles du preset chargé (longueur et coupure des lignes, vitesse de lecture, tirets de dialogue, italique, typographie), et les noms des personnages de la VO d'origine autour du sous-titre ;
  - les réponses sont des propositions que vous appliquez vous-même, et rien n'est envoyé à l'IA sans que vous le demandiez ;
  - l'IA ne touche jamais à la synchro : appliquer une proposition change seulement le texte du sous-titre, pas son début ni sa fin, et n'ajoute, ne fusionne ni ne supprime aucun sous-titre.
- **Journal de débogage**, désactivé par défaut (Préférences → General) : il liste les actions, les fenêtres et les messages d'erreur, avec l'adresse dans le code de chaque erreur. Rien n'est envoyé nulle part.

### Améliorations

- **Un preset ne change plus vos propres réglages.** Les réglages choisis dans les Préférences sont la base. Un preset ne change que ce qu'il fixe, et seulement tant qu'il est actif. Sans preset (« Disable the preset (use the Preferences settings) », ou un projet sans preset), ce sont de nouveau vos propres réglages, pas ceux du dernier preset chargé.
- **La langue suit le preset.**
  - Elle vient du preset, sinon du projet, sinon des réglages du programme.
  - Les règles grecques, italiennes et françaises ne tournent que pour leur langue. Dans VSS 2, les italiennes le faisaient déjà, mais la grecque tournait sur toutes les langues.
  - La langue choisit aussi :
    - le dictionnaire d'orthographe ;
    - les sites de dictionnaire (WordReference, Glosbe) ;
    - la langue dans laquelle l'IA écrit ;
    - la page de code qui sert à lire un fichier de sous-titres qui n'est pas en Unicode (grec : 1253). Un projet ouvert avec un preset grec lit bien un vieux fichier grec en ANSI, même quand le projet lui-même n'a pas de langue.
- **Dictionnaires d'orthographe** :
  - le dictionnaire suit la langue : si un projet (nouveau ou non), ou le programme au démarrage, allait charger un dictionnaire d'une autre langue, c'est un dictionnaire de la bonne langue qui est chargé. Celui du preset s'il est dans cette langue, sinon fr-classique pour le français, en_US pour l'anglais, el_GR pour le grec et it_IT pour l'italien ;
  - si le projet a déjà un dictionnaire de la bonne langue, il le garde (fr_FR ou fr-moderne plutôt que fr-classique, par exemple) ;
  - choisir un preset charge son dictionnaire, comme dans Spirit ;
  - pour le français, **Grammalecte 7.7** (fr-classique) est le dictionnaire par défaut. fr-moderne 5.6 (celui de Spirit) et fr_FR (celui de VSS 2) sont toujours là ;
  - les dictionnaires de VSS 2 sont installés avec le programme : grec, italien, français, allemand et anglais (UK, US, Australie, Canada).
- **Les vérifications italiennes et celles de Spirit ne se contredisent plus.** Sur un projet italien :
  - Typography ne tourne pas tant qu'ITASA - Common errors est cochée ;
  - Line prend la longueur de ligne d'ITASA - Row splitter tant que celle-ci est cochée ;
  - l'éditeur de presets et les Préférences les montrent grisées, avec la raison, sous un titre « Italian ».
- **La vérification grecque et celles de Spirit non plus.** Sur un projet grec :
  - Typography ne tourne pas tant que la vérification grecque est cochée ;
  - Line suit la longueur de ligne grecque (42 par défaut), et corrige ce que la vérification grecque ne fait que signaler ;
  - un dialogue grec (`-Έλα.`, sans espace après le tiret) garde une ligne par personnage, et Dialog ajoute le tiret sans espace.
- **Vos presets VSS 2 / Enhanced** : à l'import, les 4 vérifications masquées de VSS 2 sont converties en leurs équivalents Spirit, avec les mêmes limites :
  - Too long line et Too many lines deviennent Line ;
  - Un-closed tags devient Tag ;
  - Flashing devient Scene change ;
  - la vitesse de lecture idéale de Speed et sa limite deviennent la cible d'allongement et la durée maximale du preset.

  L'import affiche ce qui change et pourquoi, et rien n'est abandonné sans que ce soit signalé. **Export → For VSS 2 / Enhanced** produit un fichier lisible par VSS 2 et Enhanced.
- **Plus de fichier de diagnostic à chaque action :** VSS 2 en écrivait toujours un dans `%TEMP%`. Il est remplacé par le journal de débogage, à activer si besoin.
- **Un script qui plante ne casse plus les autres.** Quand un script passait à VSS une valeur impossible, le moteur JavaScript plantait (un bug de VSS 2) : chaque vérification et chaque JS Tool lancé ensuite provoquait des violations d'accès, jusqu'au redémarrage de VSS. Désormais, l'erreur n'arrête que ce script et elle est notée dans le journal.

#### Vérifications et outils de Spirit

- **Presets SW** : mêmes valeurs qu'avant, mais chacun indique maintenant sa langue. Filter inside signale les erreurs à partir de la même vitesse de lecture que la vérification Speed.
- **Correction Filter inside** : elle ne retarde plus un début de plus que le filtre de changement de plan du preset (500 ms dans les presets US, 480 ms dans les UK). Sinon elle avance le début, de 200 ms au plus. Depuis la 0.9.2, la correction n'est appliquée que si elle fait disparaître l'erreur (deux changements de plan rapprochés : laissé tel quel et marqué MANUAL).
  - Sur une vidéo de test, les 7 débuts qui arrivaient plus d'une demi-seconde après la réplique ont disparu.
  - Mettre `ParamLimitStartDelay` à 0 redonne la correction de Spirit.
- **Vérification Duration** : la version de VSS 2, avec le niveau de détection et la tolérance de Spirit ajoutés. Les presets SW utilisent le niveau de Spirit.
- **Fautes courantes en français** : cette vérification ne tourne plus que sur les projets français.
- **Commandes de changements de plan** : elles sont plus précises que les deux commandes de Spirit qu'elles remplacent (voir Retiré).
  - **Detect scene changes...** (menu Checks) analyse toute la vidéo, avec ffmpeg et le seuil de votre choix, ou avec le scenecut intégré.
  - **Find scene change in selection** (clic droit sur la forme d'onde) trouve un changement de plan qui manque dans un sous-titre.

### Corrections de bugs

#### Venus de VSS 2

- **Le Max start move de Speed revenait à chaque Fix all.** Avec `ITASA_IT` (200 ms, comme dans Enhanced), un sous-titre trop rapide à lire commençait 200 ms plus tôt à chaque Fix all : au bout de cinq, il démarrait 1 s avant la réplique. La limite compte maintenant au total, à partir du début d'origine. Avec une VO, le début ne peut pas non plus démarrer plus de 200 ms avant la réplique de la VO, même après avoir rouvert le projet.
- **La vérification grecque mettait une réplique de dialogue en minuscule après des points de suspension** (`Εεε...` puis `-Τα λέμε` donnait `-τα λέμε`). Un tiret de dialogue annonce un nouveau personnage, donc la ligne garde sa majuscule. Une ligne sans tiret suit toujours la règle.
- **Overlapping pouvait faire finir un sous-titre avant son début**, quand le suivant commençait moins d'un blanc minimum après lui. La correction n'est maintenant faite que si les deux sous-titres restent valides et dans l'ordre. Sinon le chevauchement reste, à corriger à la main.
- **Set subtitle start time** (au curseur) pouvait faire finir le sous-titre précédent avant son propre début, quand le curseur était placé avant celui-ci.
- **Flashing** pouvait mettre un début à -1 en fin de vidéo, ou un début après la fin. Sa correction suit maintenant les mêmes conditions que sa vérification.
- **ITASA - Common errors remplaçait par `^` tout caractère absent de l'italien** (`Vous ^tes`, `M^ller`).
  - Les guillemets courbes, « », les tirets longs et les espaces insécables sont maintenant remplacés par leur version simple.
  - Les autres caractères sont signalés, à corriger à la main, et ne sont plus remplacés.
- **Sous-titres dans le désordre après un script** : « Move current and next subtitles to audio cursor » avec le curseur avant le sous-titre d'avant laissait la liste dans le désordre. La liste est maintenant retriée, et Annuler remet les sous-titres comme avant.
- **Earlier sync et Later sync** (JS Tools) faisaient planter le moteur JavaScript sur un projet sans changements de plan. Dans ce cas, ils décalent maintenant d'une image à 23,976 i/s.
- **Une violation d'accès à la lecture** juste après avoir changé les propriétés du projet, tant que la vidéo n'était pas rouverte.
- **Détection des changements de plan** : un message d'erreur apparaissait quand ffmpeg affichait `time=N/A`, puis la fenêtre de progression ne se fermait plus.
- **Deux sous-titres avec exactement les mêmes temps de début et de fin** : une modification pouvait s'appliquer au mauvais des deux.
- **Clear karaoke** : « Range check error ».
- **Synch to cursor et les commandes « déplacer plus tôt »** pouvaient faire finir un sous-titre avant son début.
- **File → Close** : Add subtitle et Save marchaient encore après (« Unable to write to »).
- **Enregistrer juste après une frappe** (Ctrl+S juste après un mot) laissait le projet marqué comme modifié.
- **Un projet ouvert avec des « / » dans son chemin** enregistrait mal les chemins de ses fichiers. À l'ouverture suivante, la forme d'onde, la vidéo ou les sous-titres étaient introuvables.
- **Mémoire de traduction** : un terme enregistré sans catégorie dans Terminology n'était jamais enregistré (« Something went wrong while saving »).
- **Save As** :
  - le WebVTT était enregistré avec l'extension `.sbv` ;
  - Netflix (DFXP), YouTube (SBV) et WebVTT oubliaient les modifications pas encore enregistrées ;
  - un nom tapé sans extension remplaçait un fichier existant sans rien demander ;
  - un Save As vers un autre fichier marquait le projet comme enregistré, donc à la fermeture les modifications étaient perdues ;
  - CUE changeait en « ? » les caractères que l'ANSI n'a pas (♪…).
- **Outils externes** : SubtitleEdit, ffmpeg et mkvmerge pouvaient ne pas se lancer quand le dossier du programme a un espace dans son chemin.
- **Choisir un preset sans projet ouvert** : au projet suivant, VSS demandait s'il fallait enregistrer un fichier sans nom.
- **Translate** vers un nouveau fichier dont le nom ne finit pas par .srt, .ssa ou .ass : le fichier n'était pas écrit, mais le projet basculait quand même dessus.
- **Split subtitle** (en N fichiers) : sa fenêtre et ses messages étaient en grec.
- **Le plugin de typographie grecque** tournait sur toutes les langues et cassait la ponctuation française (`?` devenait `;`, `l'homme` devenait `l 'homme`).
- **Cassés par le passage à l'Unicode** : les images clés des MP4, la comparaison de sous-titres, les pages web et le serveur web.

#### Venus de Spirit

- **Corrections qui se défaisaient l'une l'autre** à chaque Fix all :
  - Duration, Speed et Sticky blank. Par exemple, un sous-titre de 5,06 s était coupé à 5 s, puis rallongé ;
  - Speed ne signale plus comme trop lent un sous-titre qui a déjà la durée minimale ;
  - Sticky blank ne rallonge plus un sous-titre au-delà de la durée maximale, ni jusqu'à le rendre trop lent ;
  - avec certains réglages, l'option « Go past a scene change » de Duration et les vérifications Scene change et Filter inside ;
  - aucune correction ne rallonge un sous-titre au-delà du maximum de la vérification Duration, quand il est plus strict que la durée maximale générale.
- **Changements de plan rapprochés (flashs, plans courts)** : Scene change et Filter inside ne faisaient franchir à un sous-titre qu'un seul changement de plan par Fix all, si bien que chaque Fix all le décalait d'un plan de plus (278,740, 278,875, 279,208 s…). Un seul Fix all va maintenant jusqu'au bout, et Speed (avec « Break scene changes ») est d'accord avec eux.
- **Scene change pouvait faire finir un sous-titre avant son début**, quand un changement de plan tombait près de son début et un autre près de sa fin (1,000–1,300 s devenait 1,180–1,120 s). Le sous-titre est maintenant laissé tel quel, à corriger à la main.
- **Presets SW** : un réglage de Line mal orthographié dans les presets de Spirit (et donc ignoré) est corrigé, avec la même valeur.
- **Correction Line** : un dialogue dont la 2e ligne commence par de l'italique (`<i>- You sure?</i>`) n'est plus mis sur une seule ligne.
- **Correction Typography** : un seul Fix applique maintenant toutes les règles (tirets, apostrophes, espaces…), pas seulement la première trouvée.

### Retiré

- **La recherche de mises à jour** : elle proposait les versions de VSS 2. Cette version ne cherche plus de mise à jour en ligne.
- **« Scan for scene changes » et « Generate scene change file » de Spirit** : remplacées par les commandes de changements de plan ci-dessus.

### Problèmes connus

- **Typography sur les projets italiens et grecs** : quand la vérification de la langue est décochée, Typography applique quand même ses règles françaises.
- **Longueurs de Line dans un preset** : si vous décochez la vérification italienne ou grecque, Line garde les longueurs qu'elle lui avait reprises. Changez-les à la main.
- **L'IA travaille sur un sous-titre à la fois** : avec plusieurs sous-titres sélectionnés, seul celui qui a le focus (le dernier cliqué) est traduit, raccourci, relu ou expliqué, et les autres restent tels quels. VSS 2 faisait pareil.
- **Antidote** : la vérification grammaticale avec Antidote de Spirit n'est pas encore portée.

### Selon d'où vous venez

#### Si vous venez de VSS 2

Tout ce qui précède est nouveau pour vous.

#### Si vous venez de Spirit

Vos vérifications, presets, colonnes et outils sont tous toujours là. Ce qui est nouveau pour vous :

- **La base de VSS 2** : Unicode partout, des thèmes et une interface moderne pour Windows 10 / 11, le panneau IA, la mémoire de traduction, la reconnaissance vocale CrispASR, Split subtitle, les outils de VO (« No VO », aligner la VO sur le curseur, décaler toute la VO) et les autres ajouts listés pour Enhanced ci-dessous.
- **Ce qu'Enhanced avait ajouté et que VSS 2 a gardé**, par exemple la détection des changements de plan avec ffmpeg sur toute la vidéo. Spirit, lui, prenait les images clés de la vidéo, ou lançait son outil à part generate_scenechange_file (AviSynth + MVTools2).
- **Le grec et l'italien** : leurs vérifications, leurs presets et leurs dictionnaires.
- **Tout ce qui est sous « Nouveau dans ce fork »** et les **Améliorations** ci-dessus.
- **Ce qui change dans vos vérifications** : « Vérifications et outils de Spirit » dans les Améliorations, « Venus de Spirit » dans les Corrections de bugs, et Retiré.

#### Si vous venez de VSS Enhanced

Vous avez tout ce qui précède, plus tout ce que VSS 2 a ajouté à Enhanced :

- Unicode partout, des thèmes, et une interface moderne pour Windows 10 / 11.
- **Le panneau IA** : une traduction suggérée de la VO, un sous-titre à la fois, avec une clé API Claude, ChatGPT ou Gemini.
- **La mémoire de traduction** : séries, terminologie, acronymes, nomenclature, toponymes, historique, import / export.
- **CrispASR** : reconnaissance vocale et traduction de l'audio.
- **Split subtitle** (en N fichiers) et « Split at cursor ».
- La fenêtre vidéo verrouillée à côté des colonnes.
- « No VO (sign/caption) », aligner la VO sur le curseur, et décaler toute la VO.
- **Find scene change in selection**.
- « Create new VSS project » au clic droit sur une vidéo dans l'Explorateur.
- Plus de sites de dictionnaire.
- Les colonnes RS, CPS, Duration, Line et Balance.

## D'où il vient

VisualSubSync_Baguette réunit les trois éditions de VisualSubSync sur lesquelles il s'appuie, et ajoute ses propres fonctions :

- **VisualSubSync 2.0.0.0** (fansubbers.gr) : le programme de base. Unicode, interface moderne, panneau IA, mémoire de traduction, CrispASR.
- **VisualSubSync Enhanced** (Red5goahead) : l'édition à partir de laquelle VSS 2 a été développé.
- **VisualSubSync édition Spirit** : ses vérifications, presets, colonnes et outils.

Vous utilisez déjà l'une d'elles ? La partie « Selon d'où vous venez » ci-dessus résume ce que vous y gagnez et ce qui change. La liste complète des différences, changement par changement, est dans **[CHANGES_FR.md](CHANGES_FR.md)**.

## Compiler depuis les sources

Delphi 13 (RAD Studio 13), avec `build.ps1`. Les composants utilisés sont dans `Readme_Sources.txt`.

## Licence et crédits

GPL v2 (voir `Copying.txt`). VisualSubSync par Christophe Paris ([projet d'origine](https://sourceforge.net/projects/visualsubsync/)), Enhanced par Red5goahead ([VisualSubSync-Enhanced](https://github.com/Red5goahead/VisualSubSync-Enhanced)), VSS 2 par fansubbers.gr, l'édition Spirit et ses plugins par Spirit, avec thyresias et Nathbot pour certains. Composants tiers et leurs licences : `ATTRIBUTIONS.txt`.
