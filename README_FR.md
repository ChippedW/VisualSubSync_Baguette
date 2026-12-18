# VisualSubSync_Baguette

**VisualSubSync_Baguette** est un éditeur de sous-titres gratuit pour Windows, conçu pour traduire et caler des sous-titres, avec l'aide facultative d'une IA.

In English: [README.md](README.md).

Chaque réplique de la version originale (VO) s'affiche à côté du sous-titre en cours de traduction, et l'IA peut proposer une traduction, une version plus courte ou une relecture qui suit les règles du preset. La décision reste manuelle : rien ne change tant qu'une proposition n'est pas appliquée. Pour le calage, le son de la vidéo est affiché sous forme de courbe (la « forme d'onde ») : on voit où chaque réplique commence et se termine, on la sélectionne à la souris, et la vidéo est lue en même temps. Le programme vérifie ensuite chaque sous-titre au regard des normes de sous-titrage (vitesse de lecture, longueur des lignes, blancs, changements de plan) et corrige automatiquement ce qui peut l'être. Il s'adresse aux traducteurs et sous-titreurs qui calent eux-mêmes leurs sous-titres, d'un simple film à une série entière.

## Ce qu'il sait faire

- **Traduction** : la version originale (VO) est affichée à côté de chaque sous-titre, et « Translate » crée un nouveau fichier, prêt à traduire, qui reprend les temps de la VO. Une **mémoire de traduction** conserve, par série, la terminologie, les acronymes, les noms, les lieux et les traductions passées. Les indications pour sourds et malentendants de la VO se retirent en une seule fois.
- **Aide de l'IA**, dans le panneau IA (à côté des sous-titres ou dans sa propre fenêtre), avec un abonnement personnel **Claude** ou **ChatGPT**, une **IA locale** qui tourne sur le PC (Ollama, LM Studio…) ou une clé API : un onglet **Translate / check** pour traduire, raccourcir, relire, vérifier les noms et les termes, le tu / vous et les jeux de mots, sur un sous-titre (avec plusieurs propositions au choix), une sélection ou tout l'épisode. L'IA suit les règles du preset et peut d'abord lire tout l'épisode pour connaître l'histoire, les personnages et qui tutoie ou vouvoie qui ; la VO avec son SDH lui indique qui parle. Les réponses sont des propositions : rien ne change tant qu'aucune n'est appliquée, et une proposition ne modifie que le texte, jamais le timing (début, fin) ni le nombre de sous-titres. L'historique indique le nombre de tokens de chaque demande.
- **Calage sur le son** : le son de la vidéo est affiché sous forme de courbe (la forme d'onde). On crée un sous-titre en sélectionnant la réplique, on déplace son début et sa fin à la souris ou au clavier, on écoute la sélection, et les changements de plan apparaissent sous forme de lignes sur la courbe. La vidéo est lue en même temps, dans sa propre fenêtre ou verrouillée à côté de la liste des sous-titres.
- **Changements de plan** : détectés sur toute la vidéo (avec ffmpeg, ou à l'image près en ignorant les flashs et les changements de lumière), et **Find scene change in selection** retrouve celui qui manque dans un sous-titre. Les débuts et les fins s'y aimantent, et les vérifications repèrent les sous-titres qui chevauchent un changement de plan.
- **Une VO tirée de l'audio** : en l'absence de VO, un modèle de reconnaissance vocale lancé sur le PC (Cohere Transcribe 2.0, 14 langues, sur le processeur ou une carte graphique : NVIDIA, AMD ou Intel) l'écrit à partir de l'audio de la vidéo, texte et temps, à relire. Téléchargé depuis VSS à la première utilisation.
- **Vérifications et corrections** : plus de vingt vérifications (vitesse de lecture, caractères par seconde, longueur des lignes, durée minimale et maximale, chevauchements et blanc minimum, changements de plan, typographie et style français, tu / vous…), la plupart avec leur correction. Fix all corrige tout un fichier d'un coup, et la liste d'erreurs indique pour chaque erreur si Fix all la corrige (**AUTO**) ou la laisse à corriger à la main (**MANUAL**).
- **Presets** selon les normes à respecter : les presets SW (UK / US, anglais / français), un preset ITASA (italien) et un preset grec sont intégrés, et le gestionnaire de presets permet de créer ses propres presets.
- **Outils de texte** : correcteur orthographique (y compris pendant la frappe), recherche et remplacement, typographie propre à chaque langue, styles, karaoké, découpage et fusion.
- **Formats** : ouvre les fichiers SRT, SSA / ASS ; un fichier WebVTT, YouTube (SBV) ou Netflix Timed Text (DFXP / TTML) est converti en SRT. « Save As » enregistre en SRT, SSA, ASS, WebVTT, Netflix Timed Text (DFXP), YouTube (SBV), CUE, CSV ou texte brut. L'audio s'exporte en WAV.
- **Extensible** : les vérifications et les outils sont des plugins JavaScript qu'on peut modifier ou compléter.

## Télécharger et installer

La dernière version est sur la page **Releases** de ce dépôt :

- **Installeur** (`VisualSubSync_Baguette-<version>-Setup.exe`) : installe pour l'utilisateur courant seul (sans droits administrateur) ou pour tous les utilisateurs. Les réglages et les presets sont conservés dans `%LOCALAPPDATA%\VisualSubSync_Baguette`.
- **Portable** (`VisualSubSync_Baguette-<version>-Portable.zip`) : à décompresser n'importe où (sur une clé USB…), puis lancer `VisualSubSync_Baguette.exe`. Les réglages sont alors conservés à côté du programme.
- **Mettre à jour** : lancer l'installeur de la nouvelle version, qui s'installe par-dessus l'ancienne et conserve les réglages. En portable, copier le contenu du nouveau zip par-dessus le dossier existant : les réglages sont conservés.

Windows 10 / 11. La lecture vidéo utilise les filtres LAV fournis avec le programme. Le programme s'installe et fonctionne à côté de VSS 2, VSS Enhanced ou VSS Spirit sans rien partager avec eux.

## Tout ce qu'il y a dans la version 0.9.0 bêta

Tout ce que cette première version apporte et corrige. Pour les versions suivantes, voir le **[journal des changements](CHANGELOG_FR.md)**.

Première version publique.

> **Bêta.** Tout ce qui est listé ici est terminé et testé, mais n'a pas encore servi sur beaucoup de projets réels. En cas de problème : activer le journal de débogage (Préférences → General), reproduire le problème et joindre le fichier `debug.log` au rapport de bug.

VisualSubSync_Baguette, c'est **VisualSubSync 2.0.0.0** (fansubbers.gr) avec les vérifications, les presets et les outils de l'**édition Spirit de VisualSubSync**, plus ses propres fonctions. Les changements sont décrits par rapport à VSS 2, qui sert de base ; ce qui vient de Spirit, ou modifie son comportement, est signalé. La dernière partie résume ce qui change selon l'édition utilisée jusqu'ici : VSS 2, Spirit ou Enhanced.

Testé avant la publication :
- une campagne automatique de vérifications et de corrections : environ 890 passages et 143 000 contrôles sur des fichiers de sous-titres en français, en anglais, en italien et en grec, avec et sans vidéo, avec chaque preset fourni, cinq « Fix all » d'affilée à chaque fois ;
- un test qui clique au hasard dans le programme : 2 500 actions ;
- un épisode de test sous-titré en français, en italien et en grec :
  - avec et sans preset, en changeant de preset, avec un preset personnalisé ;
  - l'orthographe, les 10 types de « Save As » ;
  - l'IA avec Claude et ChatGPT, avec et sans la fiche de contexte.

### Nouveautés

#### Venues de Spirit

- **Les 12 vérifications de Spirit**, avec leurs réglages : chevauchements et blanc minimum, changement de plan, filter inside, vitesse, séries de sous-titres rapides, sticky blank, etc. Les 4 vérifications de VSS 2 qui faisaient doublon sont masquées : celles de Spirit font le même travail, et davantage (lignes déséquilibrées, sous-titres qui n'ont pas besoin de deux lignes, balises mal placées, une seule zone de sécurité autour des changements de plan pour toutes les vérifications…).
- **Les presets SW2 / SW3 / SW4** (UK / US × anglais / français).
- **Les colonnes de Spirit** : Rating, Pixels et Blank.
- **Le double-clic de Spirit** sur le début ou la fin d'un sous-titre dans la forme d'onde, et sa gestion des changements de plan quand on coupe un sous-titre.
- **Les actions Resync de Spirit** : recaler sur une autre version de la vidéo, avancer ou reculer d'une image.

#### Grec et italien dans le même programme

- Enhanced est réglé par défaut pour l'italien (normes ITASA), VSS 2 pour le grec (fansubbers.gr) : chacun ne servait qu'à une langue. Ici, les deux réglages sont fournis sous forme de presets, à côté des presets SW :
  - **`ITASA_IT`** : les réglages avec lesquels Enhanced démarre ;
  - **`VSS2_EL`** : les réglages avec lesquels VSS 2 démarre (vérification grecque cochée, Line à 42 caractères par ligne, Typography désactivée, dictionnaire grec).

  Ces presets ne touchent ni aux raccourcis ni aux réglages de la souris.
- Les règles grecques, italiennes et françaises ne s'appliquent qu'à leur langue (voir Améliorations).

#### Nouveau dans ce fork

- **Transcrire l'audio en VO** (0.9.6) : pour une vidéo sans VO, Cohere Transcribe 2.0 écrit la VO à partir de son audio, sur le PC, dans l'une de ses 14 langues ou en plusieurs à la fois (1.0.1), en ne gardant que certaines si on veut (1.0.2), et elle devient la VO du projet. Depuis le panneau IA, le menu Edit ou Project Properties.
  - **Find who speaks** (1.0.0, une case à cocher) : VSS distingue les voix et met deux répliques courtes de deux personnes dans un seul sous-titre à tirets ; *Edit → Check the dialogues of the VO...* liste ceux à vérifier.
  - **Des sous-titres à partir de la VO** (1.0.0) : un projet qui a une VO et pas de sous-titres peut les créer à partir d'elle en un clic, lignes vides à traduire ou texte de la VO.
  - **La VO sur la vidéo** (1.0.0) : tant que les sous-titres sont vides, la vidéo affiche la VO. Avec *View → Show the VO on the video (at the top)* (1.0.2), elle reste en haut de l'image une fois que les sous-titres ont du texte.
  - Le moteur (sur le processeur, ou sur une carte graphique avec 4 Go de mémoire : bien plus rapide) et le modèle (2,31 Go) se téléchargent depuis VSS, après qu'il a indiqué ce que le PC peut faire tourner ; on peut les changer ou les effacer au même endroit, et la désinstallation les supprime.
  - Environ 20 secondes pour un épisode de 45 minutes sur une carte NVIDIA récente haut de gamme, environ 6 minutes sur un processeur récent à 8 cœurs, environ 20 minutes sur 4 cœurs lents, plus le temps de lire l'audio dans la vidéo (quelques secondes sur un disque du PC, plus long sur un partage réseau). Il faut une carte graphique avec 4 Go de mémoire, ou un processeur avec AVX2 et 8 Go de mémoire (détails dans [CHANGELOG_FR.md](CHANGELOG_FR.md), 1.0.0). Moins de 3 mots faux sur 100 sur des épisodes en anglais : un brouillon à relire.
- **scenecut : la détection des changements de plan à l'image près**, intégrée au programme (à choisir dans Préférences → WAV display). La méthode ffmpeg (venue d'Enhanced et reprise par VSS 2) reste la méthode par défaut : plus rapide, mais moins précise.
  - Les flashs, les explosions et les changements de lumière sont ignorés, et il n'y a rien d'autre à installer.
  - Sur une vidéo de test de 43 minutes, scenecut a trouvé les mêmes 858 coupes qu'une implémentation OpenCV de référence, avec beaucoup moins de fausses détections que la méthode ffmpeg.
  - Le seuil de la méthode ffmpeg est maintenant réglable.
  - Le score minimum de **Find scene change in selection** est réglable.
- **4 nouvelles vérifications** :
  - style français : bégaiements, hum/euh, interjections seules, tics de langage, registre écrit… ;
  - cohérence tu / vous ;
  - calage par rapport à la VO ;
  - fusion sûre : repère deux sous-titres du même personnage qu'on peut fusionner sans risque.
- **La correction Style peut supprimer les interjections seules** (« Hm. », « Euh… »), depuis la liste d'erreurs ou avec Fix errors sur les sous-titres sélectionnés. VSS les liste et demande confirmation au préalable, et un seul Annuler les rétablit toutes.
- **Gestionnaire de presets** : créer, dupliquer, modifier, importer, exporter et supprimer des presets.
  - Les presets fournis sont protégés, et chaque preset déclare sa langue.
  - L'éditeur explique chaque réglage en termes simples, avec un exemple quand la description d'origine était floue.
  - Les réglages ajoutés par cette version sont rangés sous **Show advanced settings** : par défaut, l'éditeur n'affiche que les réglages qu'un preset avait déjà.
- **Cible d'allongement** de la correction Speed : au choix, une vitesse de lecture visée ou un palier minimum ; ce choix est enregistré dans le preset. Spirit ne proposait que 4 valeurs.
- **Premier lancement : retrouver ses habitudes.** Spirit, VSS 2 et Enhanced règlent différemment 4 points : la cible d'allongement, la molette sur la forme d'onde, l'affichage des changements de plan et la vérification Speed.
  - VSS demande quelle édition est habituellement utilisée, et un bouton règle les 4 d'un coup. Dans le doute, le bouton Spirit est recommandé.
  - Ce sont des réglages personnels : un preset peut les remplacer, mais seulement tant qu'il est actif.
  - Pour les changer plus tard : bouton « Spirit / VSS 2 / Enhanced... » des Préférences.
- **Zoom comme dans une application moderne** : Alt + molette sur la liste ou les zones de texte change la taille du texte, Maj + molette sur la bande au-dessus de la liste change sa taille ; double-clic sur le séparateur entre deux titres de colonnes, ou clic droit sur les titres → *Size all columns to fit* : les colonnes s'ajustent à leur contenu, sans barre de défilement.
- **Nettoyage du SDH de la VO** : retire les indications pour sourds et malentendants (descriptions de sons, noms de personnages, paroles de chansons, tirets) et conserve une copie de l'original.
- **IA avec un abonnement personnel**, dans le panneau IA :
  - **désactivée par défaut** : rien ne se passe tant que *Enable AI* et l'IA à utiliser ne sont pas cochés dans Préférences → AI (Claude, ChatGPT, clés API, serveur, chacune séparément). VSS ne lance jamais le programme d'une IA non cochée, pas même pour vérifier le compte ;
  - le menu **AI** affiche le panneau, dans sa propre fenêtre ou ancré à droite de la fenêtre principale, et ouvre les réglages de l'IA. Le panneau comporte 3 onglets : *Translate / check*, *Context* (la fiche de contexte, avec l'emplacement de son fichier) et *History* (les demandes à l'IA, avec leurs tokens, conservées avec le projet) ; en haut, l'état de la fiche de contexte et de la VO SDH (*Load...*, ou *From the video*) ; dans sa propre fenêtre, la fiche de contexte et l'History peuvent aussi s'afficher à côté des onglets ; la barre d'état indique où en est l'IA (« AI: off », « AI: Claude ready », « AI: checking 41-80 of 885... ») ;
  - fonctionne avec un abonnement **Claude** (via Claude Code) ou **ChatGPT** (via Codex), sans surcoût. La connexion et le choix du modèle et de l'effort se font dans Préférences → AI ;
  - ou avec n'importe quel **serveur compatible OpenAI** (Ollama, LM Studio, OpenRouter…) ;
  - les clés API de VSS 2 (Claude, ChatGPT, Gemini) sont toujours disponibles et donnent désormais accès à tout cela aussi. Une clé API se paie séparément, à l'usage, et n'est pas incluse dans les abonnements Claude ou ChatGPT ;
  - l'onglet **AI website** de VSS 2 (un chat généraliste qui ne voit pas le projet) est désactivé par défaut (Préférences → AI) ;
  - l'onglet Translate / check : 6 options à cocher (traduire la VO, raccourcir, relire, noms et termes, tu / vous, jeux de mots), sur un sous-titre (plusieurs propositions), la sélection ou tout l'épisode, avec une consigne facultative (« plus familier », « il la vouvoie »). La vérification tu / vous nécessite la VO SDH, et l'IA lit alors tout l'épisode. VSS demande confirmation avant toute demande sans fiche de contexte, et avant toute demande qui envoie tout l'épisode (elle consomme beaucoup de tokens). Ce n'est pas un chat : l'IA ne travaille que sur les sous-titres ;
  - **Get context** rédige une fiche de contexte sur l'œuvre traduite :
    - l'IA identifie le film ou la série d'après les noms de fichiers et les dialogues, ou d'après les indications fournies ;
    - elle lit toute la VO, la VO d'origine avec les noms des personnages et la traduction déjà faite, et fait des recherches sur le web ;
    - la fiche, en texte simple, couvre l'histoire, les personnages, qui tutoie ou vouvoie qui, et les noms et termes ;
    - elle est enregistrée avec le projet et sert ensuite pour chaque question ;
  - l'IA reçoit les règles du preset chargé (longueur et coupure des lignes, vitesse de lecture, tirets de dialogue, italique, typographie), et les noms des personnages de la VO d'origine autour du sous-titre ;
  - les réponses sont des propositions à appliquer manuellement, et rien n'est envoyé à l'IA sans demande explicite ;
  - l'IA ne touche jamais à la synchro : appliquer une proposition ne change que le texte du sous-titre, ni son début ni sa fin, et n'ajoute, ne fusionne ni ne supprime aucun sous-titre.
- **Journal de débogage**, désactivé par défaut (Préférences → General) : il liste les actions, les fenêtres et les messages d'erreur, avec l'adresse dans le code de chaque erreur. Rien n'est envoyé nulle part.

### Améliorations

- **Un preset ne modifie plus les réglages personnels.** Les réglages choisis dans les Préférences servent de base. Un preset ne change que ce qu'il fixe, et seulement tant qu'il est actif. Sans preset (« Disable the preset (use the Preferences settings) », ou un projet sans preset), ce sont de nouveau les réglages des Préférences qui s'appliquent, et non ceux du dernier preset chargé.
- **La langue suit le preset.**
  - Elle vient du preset, sinon du projet, sinon des réglages du programme.
  - Les règles grecques, italiennes et françaises ne s'appliquent qu'à leur langue. Dans VSS 2, c'était déjà le cas des règles italiennes, mais la règle grecque s'appliquait à toutes les langues.
  - La langue détermine aussi :
    - le dictionnaire d'orthographe ;
    - les sites de dictionnaire (WordReference, Glosbe) ;
    - la langue dans laquelle l'IA écrit ;
    - la page de code qui sert à lire un fichier de sous-titres qui n'est pas en Unicode (grec : 1253). Un projet ouvert avec un preset grec lit correctement un ancien fichier grec en ANSI, même si le projet lui-même n'a pas de langue.
- **Dictionnaires d'orthographe** :
  - le dictionnaire suit la langue : si un projet (nouveau ou non), ou le programme au démarrage, s'apprêtait à charger un dictionnaire d'une autre langue, c'est un dictionnaire de la bonne langue qui est chargé : celui du preset s'il est dans cette langue, sinon fr-classique pour le français, en_US pour l'anglais, el_GR pour le grec et it_IT pour l'italien ;
  - si le projet a déjà un dictionnaire de la bonne langue, il le garde (fr_FR ou fr-moderne plutôt que fr-classique, par exemple) ;
  - choisir un preset charge son dictionnaire, comme dans Spirit ;
  - pour le français, **Grammalecte 7.7** (fr-classique) est le dictionnaire par défaut. fr-moderne 5.6 (celui de Spirit) et fr_FR (celui de VSS 2) restent disponibles ;
  - les dictionnaires de VSS 2 sont installés avec le programme : grec, italien, français, allemand et anglais (UK, US, Australie, Canada).
- **Les vérifications italiennes et celles de Spirit ne se contredisent plus.** Sur un projet italien :
  - Typography ne tourne pas (elle ne tourne que sur les projets français et anglais) : ITASA - Common errors fait la typographie ;
  - Line reprend la longueur de ligne d'ITASA - Row splitter tant que celle-ci est cochée ;
  - l'éditeur de presets et les Préférences les montrent grisées, avec la raison, sous un titre « Italian ».
- **La vérification grecque et celles de Spirit non plus.** Sur un projet grec :
  - Typography ne tourne pas (elle ne tourne que sur les projets français et anglais) : la vérification grecque fait la typographie ;
  - Line suit la longueur de ligne grecque (42 par défaut), et corrige ce que la vérification grecque se contente de signaler ;
  - un dialogue grec (`-Έλα.`, sans espace après le tiret) garde une ligne par personnage, et Dialog ajoute le tiret sans espace.
- **Presets VSS 2 / Enhanced existants** : à l'import, les 4 vérifications masquées de VSS 2 sont converties en leurs équivalents Spirit, avec les mêmes limites :
  - Too long line et Too many lines deviennent Line ;
  - Un-closed tags devient Tag ;
  - Flashing devient Scene change ;
  - la vitesse de lecture idéale de Speed et sa limite deviennent la cible d'allongement et la durée maximale du preset.

  L'import affiche ce qui change et pourquoi, et rien n'est abandonné sans être signalé. **Export → For VSS 2 / Enhanced** produit un fichier lisible par VSS 2 et Enhanced.
- **Plus de fichier de diagnostic à chaque action :** VSS 2 en écrivait systématiquement un dans `%TEMP%`. Il est remplacé par le journal de débogage, à activer si besoin.
- **Un script qui plante ne casse plus les autres.** Quand un script passait à VSS une valeur impossible, le moteur JavaScript plantait (un bug de VSS 2) : chaque vérification et chaque JS Tool lancés ensuite provoquaient des violations d'accès, jusqu'au redémarrage de VSS. Désormais, l'erreur n'arrête que ce script et elle est notée dans le journal.

#### Vérifications et outils de Spirit

- **Presets SW** : mêmes valeurs qu'avant, mais chacun indique maintenant sa langue. Filter inside signale les erreurs à partir de la même vitesse de lecture que la vérification Speed.
- **Correction Filter inside** : elle ne retarde plus un début au-delà du filtre de changement de plan du preset (500 ms dans les presets US, 480 ms dans les UK). Sinon, elle avance le début, de 200 ms au plus. Depuis la 0.9.2, la correction n'est appliquée que si elle fait disparaître l'erreur (deux changements de plan rapprochés : laissé tel quel et marqué MANUAL).
  - Sur une vidéo de test, les 7 débuts qui arrivaient plus d'une demi-seconde après la réplique ont disparu.
  - Mettre `ParamLimitStartDelay` à 0 rétablit la correction de Spirit.
- **Vérification Duration** : la version de VSS 2, avec en plus le niveau de détection et la tolérance de Spirit. Les presets SW utilisent le niveau de Spirit.
- **Fautes courantes en français** : cette vérification ne tourne plus que sur les projets français.
- **Commandes de changements de plan** : elles sont plus précises que les deux commandes de Spirit qu'elles remplacent (voir Retiré).
  - **Detect scene changes...** (menu Checks) analyse toute la vidéo, avec ffmpeg et un seuil au choix, ou avec le scenecut intégré.
  - **Find scene change in selection** (clic droit sur la forme d'onde) trouve un changement de plan qui manque dans un sous-titre.

### Corrections de bugs

#### Venus de VSS 2

- **Le Max start move de Speed se cumulait à chaque Fix all.** Avec `ITASA_IT` (200 ms, comme dans Enhanced), un sous-titre trop rapide à lire commençait 200 ms plus tôt à chaque Fix all : au bout de cinq, il démarrait 1 s avant la réplique. La limite compte maintenant au total, à partir du début d'origine. Avec une VO, le sous-titre ne peut pas non plus commencer plus de 200 ms avant la réplique de la VO, même après réouverture du projet.
- **La vérification grecque mettait en minuscule une réplique de dialogue après des points de suspension** (`Εεε...` puis `-Τα λέμε` donnait `-τα λέμε`). Un tiret de dialogue annonce un nouveau personnage, donc la ligne garde sa majuscule. Une ligne sans tiret suit toujours la règle.
- **Overlapping pouvait faire finir un sous-titre avant son début**, quand le suivant commençait moins d'un blanc minimum après lui. La correction n'est maintenant faite que si les deux sous-titres restent valides et dans l'ordre. Sinon, le chevauchement reste, à corriger à la main.
- **Set subtitle start time** (au curseur) pouvait faire finir le sous-titre précédent avant son propre début, quand le curseur était placé avant celui-ci.
- **Flashing** pouvait mettre un début à -1 en fin de vidéo, ou un début après la fin. Sa correction suit maintenant les mêmes conditions que sa vérification.
- **ITASA - Common errors remplaçait par `^` tout caractère absent de l'italien** (`Vous ^tes`, `M^ller`).
  - Les guillemets courbes, « », les tirets longs et les espaces insécables sont maintenant remplacés par leur version simple.
  - Les autres caractères sont signalés, à corriger à la main, et ne sont plus remplacés.
- **Sous-titres dans le désordre après un script** : « Move current and next subtitles to audio cursor » avec le curseur placé avant le sous-titre précédent laissait la liste dans le désordre. La liste est maintenant retriée, et Annuler rétablit les sous-titres comme avant.
- **Earlier sync et Later sync** (JS Tools) faisaient planter le moteur JavaScript sur un projet sans changements de plan. Dans ce cas, ils décalent maintenant d'une image à 23,976 i/s.
- **Une violation d'accès à la lecture** juste après une modification des propriétés du projet, tant que la vidéo n'était pas rouverte.
- **Détection des changements de plan** : un message d'erreur apparaissait quand ffmpeg affichait `time=N/A`, puis la fenêtre de progression ne se fermait plus.
- **Deux sous-titres avec exactement les mêmes temps de début et de fin** : une modification pouvait s'appliquer au mauvais des deux.
- **Clear karaoke** : « Range check error ».
- **Synch to cursor et les commandes « déplacer plus tôt »** pouvaient faire finir un sous-titre avant son début.
- **File → Close** : Add subtitle et Save fonctionnaient encore après (« Unable to write to »).
- **Enregistrer juste après une frappe** (Ctrl+S juste après un mot) laissait le projet marqué comme modifié.
- **Un projet ouvert avec des « / » dans son chemin** enregistrait mal les chemins de ses fichiers. À l'ouverture suivante, la forme d'onde, la vidéo ou les sous-titres étaient introuvables.
- **Mémoire de traduction** : un terme enregistré sans catégorie dans Terminology n'était jamais enregistré (« Something went wrong while saving »).
- **Save As** :
  - le WebVTT était enregistré avec l'extension `.sbv` ;
  - Netflix (DFXP), YouTube (SBV) et WebVTT oubliaient les modifications pas encore enregistrées ;
  - un nom tapé sans extension écrasait un fichier existant sans confirmation ;
  - un Save As vers un autre fichier marquait le projet comme enregistré, si bien qu'à la fermeture les modifications étaient perdues ;
  - CUE remplaçait par « ? » les caractères absents de l'ANSI (♪…).
- **Outils externes** : SubtitleEdit, ffmpeg et mkvmerge pouvaient ne pas se lancer quand le chemin du dossier du programme contient un espace.
- **Choisir un preset sans projet ouvert** : au projet suivant, VSS demandait s'il fallait enregistrer un fichier sans nom.
- **Translate** vers un nouveau fichier dont le nom ne se termine pas par .srt, .ssa ou .ass : le fichier n'était pas écrit, mais le projet basculait quand même dessus.
- **Split subtitle** (en N fichiers) : sa fenêtre et ses messages étaient en grec.
- **Le plugin de typographie grecque** tournait sur toutes les langues et cassait la ponctuation française (`?` devenait `;`, `l'homme` devenait `l 'homme`).
- **Cassés par le passage à l'Unicode** : les images clés des MP4, la comparaison de sous-titres, les pages web et le serveur web.

#### Venus de Spirit

- **Corrections qui se défaisaient l'une l'autre** à chaque Fix all :
  - Duration, Speed et Sticky blank. Par exemple, un sous-titre de 5,06 s était coupé à 5 s, puis rallongé ;
  - Speed ne signale plus comme trop lent un sous-titre qui a déjà la durée minimale ;
  - Sticky blank ne rallonge plus un sous-titre au-delà de la durée maximale, ni au point de le rendre trop lent ;
  - avec certains réglages, l'option « Go past a scene change » de Duration et les vérifications Scene change et Filter inside ;
  - aucune correction ne rallonge un sous-titre au-delà du maximum de la vérification Duration, quand celui-ci est plus strict que la durée maximale générale.
- **Changements de plan rapprochés (flashs, plans courts)** : Scene change et Filter inside ne faisaient franchir à un sous-titre qu'un seul changement de plan par Fix all, si bien que chaque Fix all le décalait d'un plan de plus (278,740, 278,875, 279,208 s…). Un seul Fix all va maintenant jusqu'au bout, et Speed (avec « Break scene changes ») est cohérent avec eux.
- **Scene change pouvait faire finir un sous-titre avant son début**, quand un changement de plan tombait près de son début et un autre près de sa fin (1,000–1,300 s devenait 1,180–1,120 s). Le sous-titre est maintenant laissé tel quel, à corriger à la main.
- **Presets SW** : un réglage de Line mal orthographié dans les presets de Spirit (et donc ignoré) est corrigé, avec la même valeur.
- **Correction Line** : un dialogue dont la 2e ligne commence par de l'italique (`<i>- You sure?</i>`) n'est plus mis sur une seule ligne.
- **Correction Typography** : un seul Fix applique maintenant toutes les règles (tirets, apostrophes, espaces…), et non plus seulement la première trouvée.

### Retiré

- **La recherche de mises à jour** : elle proposait les versions de VSS 2. Cette version ne cherche plus de mise à jour en ligne.
- **« Scan for scene changes » et « Generate scene change file » de Spirit** : remplacées par les commandes de changements de plan ci-dessus.

### Problèmes connus

- ***Translate the VO* travaille sur un sous-titre à la fois** (volontairement, pour proposer plusieurs versions au choix). Les autres lignes de *Translate / check* traitent la sélection ou tout l'épisode.
- **Antidote** : la vérification grammaticale avec Antidote de Spirit n'est pas encore portée.

### Selon l'édition d'origine

#### Depuis VSS 2

Tout ce qui précède est nouveau.

#### Depuis Spirit

Les vérifications, presets, colonnes et outils de Spirit sont tous toujours présents. Ce qui est nouveau :

- **La base de VSS 2** : Unicode partout, des thèmes et une interface moderne pour Windows 10 / 11, le panneau IA, la mémoire de traduction, la traduction locale avec CrispASR, Split subtitle, les outils de VO (« No VO », aligner la VO sur le curseur, décaler toute la VO) et les autres ajouts listés pour Enhanced ci-dessous.
- **Ce qu'Enhanced avait ajouté et que VSS 2 a gardé**, par exemple la détection des changements de plan avec ffmpeg sur toute la vidéo. Spirit, lui, prenait les images clés de la vidéo, ou lançait son outil séparé generate_scenechange_file (AviSynth + MVTools2).
- **Le grec et l'italien** : leurs vérifications, leurs presets et leurs dictionnaires.
- **Tout ce qui est sous « Nouveau dans ce fork »** et les **Améliorations** ci-dessus.
- **Ce qui change dans les vérifications de Spirit** : « Vérifications et outils de Spirit » dans les Améliorations, « Venus de Spirit » dans les Corrections de bugs, et Retiré.

#### Depuis VSS Enhanced

Tout ce qui précède, plus tout ce que VSS 2 a ajouté à Enhanced :

- Unicode partout, des thèmes, et une interface moderne pour Windows 10 / 11.
- **Le panneau IA** : une traduction suggérée de la VO, un sous-titre à la fois, avec une clé API Claude, ChatGPT ou Gemini.
- **La mémoire de traduction** : séries, terminologie, acronymes, nomenclature, toponymes, historique, import / export.
- **CrispASR** : traduction locale d'un sous-titre (modèle MADLAD-400) et, depuis la 0.9.6, la transcription de l'audio en VO, avec le même moteur.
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

Pour passer de l'une d'elles à ce fork, la partie « Selon l'édition d'origine » ci-dessus résume les gains et les changements. La liste complète des différences, changement par changement, est dans **[CHANGES_FR.md](CHANGES_FR.md)**.

## Compiler depuis les sources

Delphi 13 (RAD Studio 13), avec `build.ps1`. Les composants utilisés sont dans `Readme_Sources.txt`.

## Licence et crédits

GPL v2 (voir `Copying.txt`). VisualSubSync par Christophe Paris ([projet d'origine](https://sourceforge.net/projects/visualsubsync/)), Enhanced par Red5goahead ([VisualSubSync-Enhanced](https://github.com/Red5goahead/VisualSubSync-Enhanced)), VSS 2 par fansubbers.gr, l'édition Spirit et ses plugins par Spirit, avec thyresias et Nathbot pour certains. La transcription utilise CrispASR (MIT) et le modèle Cohere Transcribe 2.0 (Apache-2.0), téléchargés à la première utilisation ; *Keep only some languages* utilise fastText LID-176 (Facebook, CC BY-SA 3.0), téléchargé de la même façon. Composants tiers et leurs licences : `ATTRIBUTIONS.txt`.
