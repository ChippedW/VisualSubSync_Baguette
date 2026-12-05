# Journal des changements

Chaque version de VisualSubSync_Baguette, de la plus récente à la plus ancienne. Pour chaque version, les changements sont classés par sujet (comme **IA** ou **Vérifications**) ou en **Nouveautés** et **Améliorations** (ce qui existait déjà et fonctionne mieux), puis **Corrections de bugs**, **Retiré** et **Problèmes connus**. Le détail complet, réglage par réglage, avec la façon dont chaque changement a été testé, se trouve dans [CHANGES_FR.md](CHANGES_FR.md).

English version: [CHANGELOG.md](CHANGELOG.md).

## [0.9.5 bêta]

Pour mettre à jour : lancez le nouvel installeur par-dessus la 0.9.4 (vos réglages sont gardés), ou copiez le contenu du nouveau zip portable par-dessus votre dossier.

### IA

- **Une ligne VO dans le panneau IA**, au-dessus de la ligne VO SDH : « ✔ VO: <fichier> » ou « ⚠ No VO ».
- **Faire la VO depuis la VO SDH avec un bouton.** Dans le panneau IA, *Make the VO* sur la ligne VO, affiché tant que le projet n'a pas de VO, et utilisable seulement quand ça peut marcher (une VO SDH en SRT dont le fichier est là, aucune demande IA en cours ; sinon grisé, la bulle dit pourquoi). Dans File → Project Properties, la case VO SDH a *From the video* (trouve la VO SDH dans la vidéo) et *Make the VO* (met la VO faite à partir d'elle dans le champ de la VO ; enregistrée avec OK). Avant, VSS ne le proposait que juste après un changement de VO SDH : un projet ouvert avec sa VO SDH ne proposait rien.
- Sans VO, *Translate the VO* et *Wordplay* disent où la faire.
- **Shorten : la liste est juste sous la ligne *Shorten*** (*Until:*, plus large, son texte n'est plus coupé), et *Only the preset's Speed errors* devient *No more Speed errors* : il raccourcit jusqu'à ce que le check Speed de votre preset ne signale plus rien.
- **L'IA peut recevoir la mémoire de traduction de la série** : une nouvelle case, *AI gets the TM of:*, avec la liste des séries à côté. Les noms, termes et lieux de la TM pour cette série, seulement ceux de l'épisode, partent avec le glossaire. La liste est la même que celle en haut à droite (choisir dans l'une choisit dans l'autre), et la série est maintenant gardée avec le projet et choisie à nouveau à son ouverture. Ils l'emportent sur la fiche de contexte ; une entrée qui semble fausse est quand même suivie, et l'IA dit pourquoi dans la colonne *Problem* (*Translate the VO* aussi). Une alerte le dit quand on coche la case. Décochée par défaut ; gardée à la fermeture de VSS.
- **Translate / check dit combien de propositions** : un sous-titre sélectionné, plusieurs au choix (autant que Préférences → AI le demande) ; plusieurs sous-titres, une par problème. C'est vrai pour toutes les lignes, pas seulement *Translate the VO*.
- **La ligne VO SDH montre le nom du fichier**, sans « (adds tokens) » (dit dans son infobulle).
- **L'History est gardée avec le projet** (un fichier à côté de lui) et revient à son ouverture : les propositions d'une vérification pas encore appliquées peuvent être réaffichées et appliquées après la fermeture de VSS, sans redemander à l'IA, donc sans tokens. Les 20 dernières demandes de chaque projet sont gardées, et une colonne *Project* dit sur quel projet chacune a été faite (*Show these proposals again* est grisé pour un autre projet).
- **Les textes appliqués de l'IA suivent la typographie du preset** : un preset français met ses espaces fines insécables (avant ? ! ; », après «...) sur chaque proposition appliquée, dans la même annulation, quand *Typography* est active. Avant, les espaces simples de l'IA arrivaient avec des erreurs Typography.
- **Une proposition qui corrige plus que son check le dit**, en premier dans la colonne *Problem* (« Also fixes the meaning: ... ») : une formulation plus courte qui rend aussi le sens de la VO, par exemple.
- **VSS recoupe les lignes de chaque proposition de l'IA** quand on l'applique, avec le fix de la vérif *Line* du preset (caractères, et pixels avec SW4 : l'IA ne peut pas les mesurer), dans la même annulation. Un texte trop long même sur deux lignes est signalé avant, en premier dans la colonne *Problem* (« Line: too long second line: 48 characters. »).
- **tu / vous vérifie la sélection ou tout l'épisode, au choix.** Elle fait toujours lire tout l'épisode à l'IA, mais ne force plus *Check the whole episode*, qui faisait passer toutes les lignes cochées avec elle sur tout l'épisode.
- **Translate / check : des noms plus clairs.** *Check the selection* / *Check the whole episode* (ce qui est vérifié), et *AI reads the whole episode each time (better, many tokens)* (ce que l'IA lit à chaque requête), avant *Whole episode as context*.
- **Le quota de Claude avec une décimale** (« week: 4.5 % »), pour comparer avec l'appli Claude (avant : arrondi, 4,5 affichait 4).
- **Les clés API sont dans Préférences → AI**, chacune avec son modèle (elles étaient dans l'onglet Dictionary, comme dans VSS 2). *AI alternatives to suggest* aussi, en *Proposals for one subtitle*. Les clés déjà tapées restent.

### Vérifications

- **Le menu Checks n'utilise plus Subtitle Edit.** Il avait trois outils de Subtitle Edit (depuis Enhanced) ; chacun est remplacé par quelque chose de VSS qui suit la langue et le preset :
  - *Fix common errors* est retiré. Subtitle Edit avait ses propres règles, pas celles de la langue : en français il enlevait l'espace avant ? ! :, `...et` devenait `Et` ; il joignait et coupait les lignes et changeait les temps quel que soit le preset. Tout ce qu'il corrigeait est dans les vérifs de Check errors, qui montrent chaque erreur avant Fix all : Common errors (nouvelle, ci-dessous), Case, Typography, la vérif grecque, ITASA - Common errors, Tag. Sur 19 fichiers de sous-titres (français, anglais, italien, grec) avec 1 002 erreurs ajoutées exprès, ces vérifs en corrigent 997 (Subtitle Edit : 937), sans changer un temps (Subtitle Edit : 2 423).
  - *Remove text for hearing impaired* et *All fix options above* sont retirés : *Clean the SDH of the VO* le fait mieux. Les deux essayés sur 13 fichiers SDH officiels (10 672 sous-titres) :
    - Subtitle Edit laissait 1 564 sous-titres sans aucun texte (leurs temps toujours là) et 71 descriptions de musique (`♪ tense music ♪`, `♪♪♪`), enlevait du texte dit (`rule 27(3)` devenait `rule 27`), mettait un tiret au milieu d'une phrase coupée sur deux lignes, laissait `-  -` là où un nom de personnage était enlevé, et changeait le style des tirets du fichier (`-Yes.` devenait `- Yes.`).
    - *Clean the SDH of the VO* : rien de tout ça. Les sous-titres restés sans texte sont supprimés, le style des tirets du fichier est gardé, les sous-titres placés en haut de l'écran y restent, les chansons gardées ou enlevées, au choix.
    - Il travaille sur la VO et fait un nouveau fichier VO, l'original gardé (Subtitle Edit changeait les sous-titres de la liste).
- **Nouvelle vérif : Common errors**, écrite pour ce fork pour faire ce que Subtitle Edit corrigeait et qu'aucune vérif de VSS ne faisait, toutes les langues, cochée dans tous les presets livrés (un preset à vous la laisse comme elle est) : sous-titres sans texte (supprimés, VSS demande d'abord), `>>` en début de ligne, notes de musique tapées `#` (pas en italien, où `#` marque une chanson), un crochet fermant sans crochet ouvrant, `?.` / `!.`, pas d'espace après ? ou ! devant une lettre accentuée, accents tapés en deux caractères (`e` + accent → `è`). Les autres espaces sont pour Typography, la vérif grecque et ITASA.
- **Dialog ne devine plus sur un tiret présent sur une seule des deux lignes** (`- Tu viens ?` / `Oui.` : une personne avec un tiret de trop, ou deux personnes avec un tiret manquant ?). C'est signalé MANUAL et laissé tel quel, aussi par Fix all. Un dialogue sur une ligne est toujours corrigé.
- **Case ne met plus de majuscule après une abréviation** (`10 a.m. tomorrow`, `etc. et`, `p. ex. des`) : a.m., p.m., e.g., i.e., etc., vs., cf., approx., ecc., env., p. ex. sont connus ; avant, seuls Mr, Mrs, Ms et Dr l'étaient.
- **Typography : l'erreur de saut de ligne en trop dit « Saut de ligne superflu »** (elle disait « Sauf »).

### Divers

- **Clean the SDH of the VO est dans le menu Edit**, sous *Spell check* (il était dans Checks : ce n'est pas une vérification).
- **Re-check after a fix est dans le menu Checks** (sous *Preferences...*, elle était dans File), et dit son état : *Re-check after a fix: ON* / *OFF*.
- **Alt + molette : la taille des textes**, sur la liste des sous-titres ou sur les zones de texte du bas (moins de lignes, plus grosses), gardée à la fermeture de VSS.
- **Maj + molette sur la bande au-dessus de la liste** (boutons, temps, décalages) : sa taille, de 80 à 200 %. Maj + molette ailleurs et Ctrl + molette font ce qu'ils faisaient.
- **Les colonnes à la taille de leur contenu** : double-clic sur le trait à droite du titre d'une colonne (ou sur le titre), ou clic droit sur les titres → *Size column to fit* / *Size all columns to fit*. Jamais d'ascenseur horizontal : les colonnes courtes gardent leur contenu, les textes (Text, VO, Override) se partagent le reste.
- **La molette fait défiler les pages qui ont un ascenseur** (Préférences → AI, le panneau IA dans une fenêtre courte), et ne change jamais un réglage sous la souris pendant qu'on descend.

### Corrections de bugs

#### Dans la 0.9.4

- **Après avoir fait ou donné la VO, *Translate the VO* et *Wordplay* restaient grisées** (« needs the VO »). Elles marchent tout de suite maintenant.
- **Panneau IA : un double-clic sur une proposition (ou *Go to*) ne sélectionnait pas son sous-titre sur la forme d'onde** : Play partait de l'ancien endroit. C'est fait maintenant, comme dans la liste des erreurs.
- **Panneau IA : *Subtitles per request* revenait à 40 à chaque démarrage.** Il est gardé maintenant.
- **Panneau IA : une colonne de *History* ou de *Translate / check* réduite à rien disparaissait** pour de bon. Elle s'arrête maintenant à une petite largeur.
- **Préférences → Dictionary : « Link to additional dictionaries » ne servait à rien** (le menu qui pouvait s'en servir est grisé, et il ouvrait une adresse fixe), et il était sur « Include Merriam-Webster ». Il est caché maintenant.
- **La consigne IA « une seule ligne quand ça tient » n'avait pas l'exception de la vérif *Line*** : deux lignes sont bonnes quand la 1re finit une phrase, ou pour un dialogue. L'IA mettait « Non, John ? / Je dois y aller. » sur une ligne.
- **Une correction qui supprime un sous-titre semblait bloquer VSS** : sa question « supprimer ? » était cachée derrière la liste d'erreurs. Elle passe maintenant au-dessus, le reste de VSS attend la réponse, et elle dit pourquoi : le texte de chaque sous-titre, ou `(no text)`, et la vérif qui le demande.
- **Clean the SDH of the VO / Make the VO, chansons gardées : les descriptions de musique restaient** (`♪ tense music ♪`, un titre de chanson entre parenthèses ; `♪ (MUSIC PLAYING) ♪` devenait `♪ ♪`). Elles sont enlevées maintenant, les paroles sont gardées. Un sous-titre en haut (`{\an8}`) ne passe plus en bas quand sa balise était sur une ligne enlevée, et les tirets `-texte` gardent leur style.

#### Venus de VSS 2

- **View → Vertical scaling : le curseur ne changeait rien à l'écran.** La forme d'onde change maintenant tout de suite.
- **Maj + molette sur la forme d'onde (zoom vertical) descendait à 0 %** (une ligne plate) **et restait bloqué au-dessus de 400 %.** Maintenant de 50 à 800 %, comme la fenêtre *Vertical scaling* : 5 % par cran jusqu'à 200 %, puis 25 %.
- **La fenêtre *Vertical scaling* ne suivait pas la molette, et l'ouvrir marquait le projet comme modifié.** Elle suit maintenant, sans rien modifier ; un zoom à la molette est enregistré avec le projet.
- **Les touches de calage (Set subtitle start / stop time) ne s'annulaient pas** : Ctrl+Z annulait le changement d'avant à la place. Chacune est une étape d'Annuler maintenant.
- **Un sous-titre créé pendant la lecture (Start / Stop current subtitle, Stop and start) ne s'annulait pas.** Un Annuler l'enlève maintenant.
- **Shift wave form forward / backward (Wave form correction) ne changeait rien à l'écran.** La forme d'onde décalée se voit tout de suite maintenant.
- **File → New project, puis Annuler, fermait le projet ouvert.** Il reste ouvert maintenant.
- **Next error ne faisait rien juste après *Check errors*** (pas encore d'erreur choisie dans la liste). Il va à la première erreur maintenant.
- **Choisir un preset marquait les sous-titres modifiés** (une \* dans le titre, « enregistrer ? » à la fermeture) alors qu'ils n'avaient pas changé. Le fichier du projet garde le preset tout de suite, sans rien demander.
- **Playback Rate : rien ne disait quelle vitesse était en cours.** Elle est cochée dans le menu maintenant (elle revient à 100 % à l'ouverture d'un projet).
- **L'action de l'outil de désynchro n'avait pas de nom** (une ligne vide dans Préférences → Hotkeys).
- **Liste des sous-titres, clic droit → Other styles → Capitalize every word demandait deux Annuler** : le premier n'enlevait que les majuscules et laissait le texte en minuscules. Un Annuler rend le texte maintenant.
- **Après File → Reload, VSS pouvait planter encore et encore** (violation d'accès) dès que la liste des erreurs se redessinait, après une fusion par exemple : la liste était encore sur les anciens sous-titres. Elle est vidée maintenant quand les sous-titres sont rechargés, les repères de l'outil de désynchro aussi.
- **L'action ITASA *Add sharp* n'avait pas de raccourci** : VSS 2 avait changé le `Ctrl+à` d'Enhanced (clavier italien) en `Ctrl+ΰ` en convertissant le fichier. `Ctrl+à` revient pour une nouvelle installation (un raccourci déjà enregistré est gardé : Préférences → Hotkeys).

#### Venus d'Enhanced

- **Move forward / backward to closest silent zone ne faisaient rien** tant que les zones de silence n'avaient pas été cherchées. Elles sont cherchées d'abord maintenant.

### Problèmes connus

- **Typography sur les projets italiens et grecs** : quand la vérification de la langue est décochée, Typography applique quand même ses règles françaises.
- **Longueurs de Line dans un preset** : si vous décochez la vérification italienne ou grecque, Line garde les longueurs qu'elle lui avait reprises. Changez-les à la main.
- ***Translate the VO* travaille sur un sous-titre à la fois** (exprès : plusieurs propositions au choix). Les autres lignes de *Translate / check* travaillent sur la sélection ou tout l'épisode (dans la 0.9.0, l'IA travaillait sur un sous-titre à la fois).
- **Antidote** : la vérification grammaticale avec Antidote de Spirit n'est pas encore portée.

## [0.9.4 bêta] - 2026-12-01

Pour mettre à jour : lancez le nouvel installeur par-dessus la 0.9.3 (vos réglages sont gardés), ou copiez le contenu du nouveau zip portable par-dessus votre dossier. Dans la 0.9.3, ? → Check for updates propose cette version.

### IA

- **Translate / check : la vitesse nommée comme dans VSS.** La colonne *Check* donne le nom de la colonne *Rating* : **TOO FAST** (RS 35 et plus), **FAST, ACCEPTABLE** (31 à 35), **A BIT FAST**, **GOOD** ; **SHORTER** pour un sous-titre raccourci parce que vous l'avez demandé. Le problème est écrit par VSS, court et toujours pareil : « RS 33, Speed error from RS 31: max 30 characters ». L'IA enlève seulement ce qu'il faut, au plus près du maximum (avant, elle coupait trop : RS 16 à 19, parfois 13, pour une cible de 20).
- **Translate / check : il est écrit que l'IA ne touche jamais à la synchro.** Une proposition change seulement le texte, jamais le début ni la fin d'un sous-titre, ni le nombre de sous-titres. C'était déjà le cas ; c'est maintenant dit en haut de l'onglet et dans les bulles de *Ask* et *Apply the ticked*.
- **Shorten : choisir quels sous-titres lus trop vite raccourcir** (liste *Shorten:* sous *Subtitles per request*), avec les noms de VSS :
  - *Only the preset's Speed errors* (par défaut) : ce que le check Speed de votre preset signale (SW4 : dès Fast, acceptable ; SW2, SW3 : TOO FAST! ; italien, grec : TOO FAST! ou plus de 30 caractères par seconde) ;
  - *No more TOO FAST!*, *No more Fast, acceptable*, *No more A bit fast*, *No more Good* : tout ce qui est dans cette tranche ou au-dessus, ramené juste sous elle.
  - Un sous-titre demandé seul suit le choix lui aussi.
- **Shorten garde le sens.** L'IA condense comme un sous-titreur (enlève les répétitions, le remplissage, les détails déjà dits ou clairs dans la scène) mais ne perd jamais le sens et ne rend pas le sous-titre moins clair ; sinon elle propose la version la plus courte qui le garde, ou rien, et VSS le dit (« shortest that keeps the meaning: RS 28 »).
- **Shorten ne vise plus une vitesse encore en erreur.** Il visait la cible de rallongement des Préférences, qui pouvait être au-dessus des erreurs du preset (« Fast, acceptable », 34,95, avec SW4) ; il vise maintenant la limite du choix de sa liste.
- **Proofread sans VO** : la ligne dit qu'elle ne vérifie que l'orthographe et la grammaire, au lieu de parler de la VO.
- **Translate / check : la liste dans un ordre plus lisible**, le sous-titre actuel, la proposition, puis le problème. Les colonnes se déplacent en glissant leur titre, et leur ordre est gardé.
- **Liste des IA dans l'ordre** : les abonnements d'abord (Claude, ChatGPT), puis les clés API, puis le serveur.
- **Translate / check : *Stop now***, à côté de *Stop after this request* : arrête tout de suite la demande en cours (Claude Code et Codex sont arrêtés, avec tout ce qu'ils ont lancé). Sa réponse est perdue, les propositions déjà reçues restent, et on peut relancer aussitôt. Avec une clé API ou un serveur, VSS n'attend plus et jette sa réponse quand elle arrive.
- **Project Properties : un champ VO SDH**, sous la VO. Il montre la VO SDH que l'IA utilise et permet de la changer. Les anciens projets restent identiques tant que vous ne touchez pas au champ. Vidé, l'IA n'utilise plus de VO SDH, pas même le `x.srt` qu'elle trouve à côté d'une VO `x.nosdh.srt`, y compris quand le projet est rouvert.
- **Clean the SDH of the VO marche sans VO**, à partir de la VO SDH : il fait la VO (`<VO SDH>.nosdh.srt`) et garde la VO SDH telle quelle pour l'IA. Après avoir chargé ou extrait une VO SDH sans VO dans le projet, VSS propose de faire la VO.
- **VO SDH from the video** : la fenêtre du compte rendu est plus large et se redimensionne.

### Corrections de bugs

#### Dans la 0.9.2

- **Translate / check : la liste sautait à chaque nouvelle réponse de l'IA** pendant un passage (la ligne sélectionnée perdue, retour en haut). Elle reste maintenant où vous étiez.
- **Clean the SDH of the VO disait « Load a VO first »** alors qu'une VO SDH était chargée dans le panneau IA.
- **Petite fenêtre IA** : la liste des propositions était écrasée et le conseil « Each request sends the norms... » coupé ; l'onglet défile maintenant. Dans History, la 2e ligne de la note n'est plus cachée par les boutons.
- **L'IA choisie dans les Préférences** n'apparaissait dans le panneau que si les Préférences avaient été ouvertes depuis AI → AI settings.

#### Venus de VSS 2

- **Project Properties écrivait la langue dans un ancien projet** qui n'en avait pas, au premier OK même sans rien changer : le projet ne suivait plus la langue des Préférences. Il n'est plus modifié tant que vous ne changez pas la langue.
- **La zone du sous-titre sélectionné sur la forme d'onde ne le suivait pas** après *Set subtitle start / stop time*, ou après une correction qui en déplaçait un bout : Play, Loop, Zoom selection et Find scene change in selection utilisaient les anciens temps, et la zone pouvait même finir avant son début. Elle reprend maintenant toujours les temps du sous-titre.
- **Un fichier de sous-titres grec en ANSI** (pas en Unicode) s'affichait en charabia (`Ðïý ðÞãå;`) dans un projet sans langue grecque ni preset grec. VSS reconnaît maintenant le grec dans le fichier lui-même, le lit en grec et le réenregistre en grec ANSI. Les autres fichiers ANSI sont lus comme avant.

## [0.9.3 bêta] - 2026-12-01

Pour mettre à jour : lancez le nouvel installeur par-dessus la 0.9.2 (vos réglages sont gardés), ou copiez le contenu du nouveau zip portable par-dessus votre dossier. Dans la 0.9.2, ? → Check for updates propose cette version.

### Améliorations

- **Menu Presets : « No active preset » devient « Disable the preset (use the Preferences settings) »**, pour dire ce que ça fait : plus aucun preset n'est actif, et ce sont de nouveau les réglages des Préférences.

### Corrections de bugs

#### Dans la 0.9.2

- **Panneau IA : la ligne VO SDH était cachée.** Dans sa fenêtre, *Context beside* et *History beside* s'affichaient dessus ; ancré à droite, elle était coupée. Les deux cases sont maintenant sur leur propre ligne, sous la ligne VO SDH.

## [0.9.2 bêta] - 2026-12-01

Pour mettre à jour : lancez le nouvel installeur par-dessus la 0.9.1 (vos réglages sont gardés), ou copiez le contenu du nouveau zip portable par-dessus votre dossier.

### IA

- **L'IA est désactivée par défaut, et chaque IA s'active à part.**
  - Préférences → AI → *Use of AI* : *Enable AI*, puis une case par IA (Claude, ChatGPT, clés API, serveur).
  - Tant qu'une IA n'est pas cochée, VSS ne la lance jamais et ne lui envoie rien.
  - **Après la mise à jour, l'IA est désactivée** : vos réglages sont gardés, un clic la réactive.
  - En bas à droite, la barre d'état dit où en est l'IA (« AI: off », « AI: Claude ready », « AI: checking 41-80 of 885... ») ; un clic ouvre le panneau IA.

- **Un seul panneau IA, avec 3 onglets : Translate / check, Context et History.**
  - Dans sa propre fenêtre par défaut, ou ancré à droite de la fenêtre principale (*Anchor right* / *Float*).
  - En haut : la fiche de contexte (verte si prête, orange sinon) et la VO SDH.
  - Dans sa fenêtre, Context et History peuvent s'afficher à côté au lieu d'être des onglets (*Context beside*, *History beside*).

- **Translate / check : tout ce qu'on demande à l'IA sur les sous-titres, au même endroit.**
  - 6 lignes à cocher : *Translate the VO*, *Shorten*, *Proofread* (sens, orthographe, grammaire), *Names and terms*, *tu / vous* et *Wordplay*.
  - **Sur un sous-titre** : plusieurs propositions au choix. *Shorten* le raccourcit même s'il est dans les normes, puisque vous le demandez.
  - **Sur plusieurs sous-titres ou tout l'épisode** : une liste de propositions. Vous cochez celles à garder, puis *Apply the ticked* (une seule annulation pour tout).
  - Une consigne facultative part avec la demande (« plus familier », « il la vouvoie »).
  - Aussi par le clic droit sur la liste : *Ask the AI about the selected subtitles*.
  - Remplace les 4 tâches de l'ancien panneau ; *Explain the problems* disparaît.

- **tu / vous : sur tout l'épisode, avec la VO SDH.**
  - La VO SDH (avec les noms des personnages) dit à l'IA qui parle à qui ; sans elle, VSS explique quoi faire.
  - La VO SDH se règle en haut du panneau : *Load...* (VSS vérifie que c'est bien le SDH de cet épisode, sans l'IA), *From the video* (VSS la cherche dans les pistes de la vidéo), ou *Clean the SDH of the VO*, qui garde l'original comme VO SDH.

- **Ce que ça vous coûte : tokens et quota.**
  - Chaque demande donne ses tokens, et l'History donne le total depuis le lancement de VSS.
  - Avec Claude Code ou Codex : le quota de votre compte au début et à la fin.
  - Avec une clé API de Claude : une estimation du prix.
  - Avant une demande qui envoie tout l'épisode, VSS prévient qu'elle utilise beaucoup de tokens.
  - Conseil : demandez pour plusieurs sous-titres à la fois plutôt qu'une demande par sous-titre (chaque demande renvoie les normes, la fiche et le glossaire).

- **La fiche de contexte, plus facile à trouver.**
  - Sans fiche, VSS propose de la faire avant la première demande (une fois par projet).
  - L'onglet Context donne le chemin du fichier (à côté du fichier projet, pas forcément de la vidéo) et *Show in its folder*.

- **History : chaque demande à l'IA depuis le lancement de VSS**, avec l'heure, le résultat, le modèle, les tokens et le quota. On peut réafficher les propositions d'une demande précédente pour les appliquer.

### Vérifications

- **AUTO / MANUAL sur chaque erreur** : vous savez avant de cliquer si *Fix all* la corrige (AUTO) ou vous la laisse (MANUAL).
- **Revérifier après une correction** (menu File, ou clic droit sur la liste d'erreurs) : après *Fix all*, la liste ne montre que ce qui reste. Décoché par défaut.
- **Nouvelle présentation de la liste d'erreurs**, aux couleurs de chaque thème.
- **Filter inside avec deux changements de plan rapprochés** : le sous-titre n'est plus abîmé (avant, il perdait son début). Il est laissé tel quel et marqué MANUAL.
- **Timing VO et Sticky blank ne se contredisent plus.**

### Divers

- **Recherche de mises à jour** (? → Check for updates, et au démarrage) : propose la page de téléchargement d'une nouvelle version. Rien n'est téléchargé tout seul.
- **Version du dictionnaire** affichée dans File → Current settings et dans Edit → Spell check.

### Corrections de bugs

#### Venus de VSS 2

- **Snap Assist de Windows** ne proposait pas VSS.
- **Un mot ajouté au dictionnaire (Edit → Spell check → Add)** était perdu si VSS plantait avant d'être fermé.
- **Save configuration** affichait une erreur quand il n'y avait pas de dictionnaire perso.
- **Changer de thème** marquait le projet comme modifié, et écrasait les lignes de la liste d'erreurs.

#### Dans la 0.9.1

- **Presets → Browse...** avec un preset d'un autre dossier : son dictionnaire n'était pas chargé, et le preset était oublié au démarrage suivant.
- **Restore configuration** d'un zip sans dictionnaire perso : erreur affichée, mais réglages remplacés quand même au démarrage suivant.

### Problèmes connus

Les problèmes de la 0.9.0 ci-dessous sont toujours là.

## [0.9.1 bêta] - 2026-11-29

Les corrections trouvées en testant la 0.9.0, et quelques ajouts. Pour mettre à jour, lancez le nouvel installeur par-dessus la 0.9.0 (vos réglages sont gardés), ou copiez le contenu du nouveau zip portable par-dessus votre dossier.

### Nouveautés

- **Fenêtre des réglages en cours** (File → Current settings...) : chaque réglage utilisé, sa valeur et d'où il vient : le preset actif, le projet, l'appli (Préférences) ou une règle fixée dans le programme (une vérification qui ne tourne que pour une langue, par exemple). Selon la version (VSS 2, Enhanced, Spirit), ces réglages venaient des Préférences, du projet ou du preset, ou étaient fixés dans le programme, sans moyen de savoir lequel s'appliquait. Cette fenêtre montre ce qui s'applique, et d'où ça vient. **Copy as text** copie la liste dans le presse-papiers.
- **Panneau IA : le modèle exact qui a répondu** est écrit sous la réponse (« Answered by: claude-opus-5-5 (Claude Code) »), avec Claude Code, Codex, les clés API et les serveurs. Un alias comme `opus` ne dit pas de quelle version il s'agit.

### Améliorations

- **Un ancien fichier `.scenechange` est vérifié.** Un fichier de changements de plan laissé à côté de la vidéo par un ancien VSS (VSS 2, Enhanced, Spirit ou la 0.9.0) est souvent fait à partir des images-clés de la vidéo : avec une image-clé toutes les 2 secondes, il met une marque toutes les 2 secondes, et les vérifications trouvent alors des erreurs qui n'existent pas (1 266 au lieu de 650 sur l'épisode de test). Quand (presque) toutes ses marques sont régulièrement espacées, VSS demande une fois par vidéo s'il faut le refaire, et avec quelle méthode : **scenecut** (précise), **ffmpeg** (rapide) ou **No**. La méthode choisie dans les Préférences est le bouton par défaut, et le « No » est retenu dans le projet. La question des images-clés et *Extract precise scene changes...* proposent le même choix de méthode.
- **Modèles de Claude Code** (Préférences → AI) : listés « opus (latest) », « sonnet (latest) »… : le modèle le plus récent de cette famille. On peut taper un ID complet, comme `claude-opus-5-5`, pour garder une version précise.
- **Fenêtre À propos** : nommée VisualSubSync_Baguette, avec un lien vers ce dépôt, et « Based on VisualSubSync 2 ». Tous les contributeurs sont gardés et ceux qui manquaient sont ajoutés : Antonis (VSS 2), l'édition Spirit et les auteurs des plugins de vérification. Le bouton de don (il était pour les mainteneurs de VSS 2) est retiré, et plus aucune ligne n'est coupée à droite.
- **Journal des changements** : il dit maintenant pourquoi les 4 vérifications de VSS 2 sont masquées, et que les presets SW ne fixent pas de cible d'allongement, comme chez Spirit : c'est celle des Préférences qui sert (RS 20 si vous avez choisi « Spirit » au premier lancement, RS 23 si vous avez choisi « VSS 2 / Enhanced »).

### Corrections de bugs

#### Venus de VSS 2

- **Un fichier SSA (v4.00) ne s'ouvrait pas** (« Range check error ») quand une couleur de style était écrite en nombre négatif, comme dans beaucoup de vieux fichiers SSA (un `BackColour` de `-2147483640`). La couleur est maintenant lue sur ses 32 bits ; réenregistrée, elle est réécrite à l'identique.
- **Les lignes `Comment:` d'un fichier `.ass` / `.ssa` disparaissaient à l'enregistrement** (notes, lignes mises en commentaire dans Aegisub). Elles sont maintenant gardées, réécrites en haut de `[Events]`, et converties quand on enregistre dans l'autre format.

#### Venus de Spirit

- **Typographie : un guillemet fermant suivi d'une virgule devenait ouvrant** (`apprécié",` donnait `apprécié« ,`). Un guillemet n'est maintenant ouvrant qu'en début de texte ou après une espace, et devant un mot ; fermant qu'après un mot, et devant une ponctuation, une espace ou la fin. Un guillemet qu'on ne peut pas trancher (`a"b`) est signalé, pas modifié.

#### Dans la 0.9.0

- **Le dictionnaire ne suivait pas un changement de langue** dans Project Properties ou dans les Préférences : il fallait rouvrir le projet. Il change maintenant tout de suite.
- **Translate with CrispASR perdait la 2e réplique d'un dialogue** (`- We have to go now.` / `- Wait for me!` donnait `- On doit y aller.`), en français, italien et grec, et en grec il perdait aussi l'italique. Chaque réplique est maintenant traduite à part, et le tiret, les balises et `{\an8}` sont remis autour de la traduction.

### Problèmes connus

Inchangés depuis la 0.9.0 : voir la liste de la 0.9.0 plus bas.

## [0.9.0 bêta] - 2026-11-29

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
- **Nettoyage du SDH de la VO** : retire les indications pour sourds et malentendants (descriptions de sons, noms de personnages, paroles de chansons, tirets) et garde une copie de l'original.
- **IA avec votre propre abonnement**, dans un panneau à côté de la liste des sous-titres :
  - le menu **AI** affiche le panneau (à droite de la liste, redimensionnable) et ouvre les réglages de l'IA ;
  - utilisez votre abonnement **Claude** (via Claude Code) ou votre abonnement **ChatGPT** (via Codex), sans surcoût. On se connecte et on choisit le modèle et l'effort dans Préférences → AI ;
  - ou n'importe quel **serveur compatible OpenAI** (Ollama, LM Studio, OpenRouter…) ;
  - les clés API de VSS 2 (Claude, ChatGPT, Gemini) sont toujours là, et font maintenant tout ça aussi. Une clé API se paie à part, à l'usage, et n'est pas comprise dans les abonnements Claude ou ChatGPT ;
  - l'onglet **AI website** de VSS 2 (un chat généraliste qui ne voit pas le projet) est désactivé par défaut (Préférences → AI) ;
  - 4 tâches sur le sous-titre sélectionné : traduire, raccourcir, relire, expliquer les problèmes. On peut ajouter une consigne sur ce sous-titre (« plus court », « il la vouvoie »). Ce n'est pas un chat : l'IA ne travaille que sur les sous-titres ;
  - **Get context** rédige une fiche de contexte sur ce que vous traduisez :
    - l'IA identifie le film ou la série d'après les noms de fichiers et les dialogues, ou d'après ce que vous lui indiquez ;
    - elle lit toute la VO, la VO d'origine avec les noms des personnages et la traduction déjà faite, et elle cherche sur le web ;
    - la fiche, en texte simple, couvre l'histoire, les personnages, qui tutoie ou vouvoie qui, et les noms et termes ;
    - elle est enregistrée avec le projet et sert pour chaque question ensuite ;
  - l'IA reçoit les règles du preset chargé (longueur et coupure des lignes, vitesse de lecture, tirets de dialogue, italique, typographie), et les noms des personnages de la VO d'origine autour du sous-titre ;
  - les réponses sont des propositions que vous appliquez vous-même, et rien n'est envoyé à l'IA sans que vous le demandiez.
- **Journal de débogage**, désactivé par défaut (Préférences → General) : il liste les actions, les fenêtres et les messages d'erreur, avec l'adresse dans le code de chaque erreur. Rien n'est envoyé nulle part.

### Améliorations

- **Un preset ne change plus vos propres réglages.** Les réglages choisis dans les Préférences sont la base. Un preset ne change que ce qu'il fixe, et seulement tant qu'il est actif. Sans preset (« No active preset », ou un projet sans preset), ce sont de nouveau vos propres réglages, pas ceux du dernier preset chargé.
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
- **Correction Filter inside** : elle ne retarde plus un début de plus que le filtre de changement de plan du preset (500 ms dans les presets US, 480 ms dans les UK). Sinon elle avance le début, de 200 ms au plus.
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
