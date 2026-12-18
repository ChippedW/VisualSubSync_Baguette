# Journal des changements

Toutes les versions de VisualSubSync_Baguette, de la plus récente à la plus ancienne. Dans chaque version, les changements sont classés par sujet (par exemple **IA** ou **Vérifications**) ou en **Nouveautés** et **Améliorations** (ce qui existait déjà et fonctionne mieux), puis viennent **Corrections de bugs**, **Retiré** et **Problèmes connus**. Le détail complet, réglage par réglage, se trouve dans [CHANGES_FR.md](CHANGES_FR.md).

English version: [CHANGELOG.md](CHANGELOG.md).

## [1.0.2 bêta]

### Nouveautés

- **Ne transcrire que certaines langues** : pour une vidéo où l'on parle plusieurs langues, *Transcribe the audio into a VO* peut ne garder que les langues voulues. Il suffit d'ouvrir *▸ Keep only some languages (optional)* et de cocher les langues à garder. Cocher aussi les autres langues parlées dans la vidéo donne moins d'erreurs. Les lignes retirées ne sont pas effacées : elles sont enregistrées dans un fichier à côté de la VO, qui finit par `.removed.srt`.
  - Là où la vidéo change de langue, la transcription peut se tromper de langue. VSS garde donc le sous-titre juste avant et juste après chaque changement, et les liste dans *Edit → Check the languages of the VO...* : on écoute chaque ligne, puis on clique sur **Keep** pour la garder ou sur **Take out** pour la retirer. *Take out* retire aussi le sous-titre du projet au même endroit.
  - On peut aussi choisir *2 subtitles on each side* : VSS garde alors 2 sous-titres de chaque côté du changement. Moins de lignes sont retirées à tort, mais il y en a deux fois plus à vérifier.
  - Si le projet a déjà des sous-titres faits sur une ancienne VO, VSS propose ensuite de supprimer ceux qui tombent sur une ligne retirée, et d'ajouter des sous-titres vides pour les nouvelles lignes de la VO. *Edit → Undo* annule.
  - Pour reconnaître la langue de chaque ligne, VSS utilise le modèle fastText LID-176 (65,9 Mo), téléchargé une seule fois depuis la fenêtre. Cela ajoute environ une seconde pour un film.
  - En test, avec les autres langues de la vidéo cochées : sur 13 vidéos en deux langues (6 h 20 en tout, 2 571 lignes), 10 lignes ont été retirées à tort et 179 étaient à vérifier avec 1 sous-titre de chaque côté. Avec 2, il n'y en avait plus que 3 retirées à tort, mais 352 à vérifier. Sur 8 vidéos en trois langues (1 h 15, 1 127 lignes) : 7 retirées à tort et 137 à vérifier avec 1, 4 et 270 avec 2. Sur un film d'1 h 50 en français et en italien, aucune ligne n'a été retirée à tort.
- **La VO en haut de la vidéo** : nouvelle option *View → Show the VO on the video (at the top)*. Quand elle est cochée, la VO s'affiche en haut de l'image et les sous-titres du projet en bas. Tant qu'aucun sous-titre n'a de texte, la VO s'affiche en bas, comme avant, que l'option soit cochée ou non.

### Améliorations

- **Les fenêtres de vérification ne bloquent plus VSS** : pendant qu'on vérifie les dialogues ou les langues, on peut se servir de la forme d'onde et de la liste des sous-titres.
- **Play part une seconde avant la ligne** et s'arrête une demi-seconde après : les mots courts s'entendent mieux. Il sélectionne aussi le sous-titre du projet à cet endroit, dans la liste et sur la forme d'onde, sans changer le zoom. Un clic sur une ligne de la fenêtre fait la même chose, sans lancer la lecture.
- **Des textes plus courts et plus clairs** dans la fenêtre de transcription et les fenêtres de vérification.

### Corrections de bugs

- Après une VO transcrite depuis *Project Properties* ou *New Project*, VSS ne proposait pas de vérifier les dialogues et les langues. Il le propose maintenant, après *OK*.
- Après une nouvelle transcription ou une ligne retirée, la forme d'onde montrait encore l'ancienne VO jusqu'au prochain zoom ou défilement.
- Les sous-titres ajoutés ou supprimés n'apparaissaient sur la vidéo qu'au Play suivant. Ils apparaissent maintenant tout de suite.
- Dans un projet qui n'a que des sous-titres vides, la vidéo ne montrait la VO que sur ces sous-titres. Elle montre maintenant toute la VO.

## [1.0.1 bêta]

Pour mettre à jour : lancer le nouvel installeur par-dessus la 1.0.0 (les réglages sont gardés), ou copier le contenu du nouveau zip portable par-dessus le dossier existant.

### Nouveautés

- **Transcrire une vidéo où l'on parle plusieurs langues** : la liste des langues commence maintenant par *Automatic (several languages)*. Chaque phrase est alors écrite dans la langue parlée. Avec une seule langue choisie, les passages dans une autre langue sortaient mélangés ou à moitié traduits. Sur un film en français avec une demi-heure en italien, environ un tiers des répliques italiennes sortaient mélangées avec le français choisi ; en automatique, presque toutes sortent justes, et le français ne change pas. La VO s'appelle `<vidéo>.mul.transcribed.srt` (« mul » est le code des fichiers à plusieurs langues). Pour une vidéo dans une seule langue, il faut choisir cette langue, comme le rappelle la fenêtre : en automatique, un passage difficile, comme des cris, peut sortir dans une autre langue. Pour la même raison, l'automatique n'est pas retenu : la transcription suivante repart sur la dernière langue choisie.
- **Edit → Make the subtitles from the VO...** : la question qui propose de créer les sous-titres à partir de la VO (*Empty lines*, *Text of the VO* ou *No*) peut maintenant se poser quand on veut. Avant, elle ne venait qu'à certains moments, comme après une transcription. La commande est grisée quand le projet n'a pas de VO, ou quand il a déjà des sous-titres, pour ne jamais en créer par-dessus.

### Corrections de bugs

- **Un nouveau fichier de sous-titres vide, choisi dans Project Properties**, ne faisait pas venir la question *Subtitles from the VO*, alors que le projet avait une VO. Elle vient maintenant.
- **Un fichier `<vidéo>.srt` déjà à côté de la vidéo** : à la création d'un projet, VSS met ce nom dans la case du fichier de sous-titres. Le projet prenait alors ce fichier, par exemple des sous-titres forcés, et enregistrait le travail dedans sans prévenir. Une ligne sous la case le signale maintenant, avec le conseil de taper un autre nom pour de nouveaux sous-titres.
- **Case du fichier de sous-titres vide** : le message disait seulement *The subtitle file name is missing or is invalid*. Il dit maintenant qu'un projet a besoin d'un fichier de sous-titres, et comment en créer un nouveau.

## [1.0.0 bêta]

Pour mettre à jour : lancer le nouvel installeur par-dessus la 0.9.6 (les réglages sont gardés), ou copier le contenu du nouveau zip portable par-dessus le dossier existant.

### Nouveautés

- **Find who speaks : reconnaître les voix pendant la transcription** (case à cocher, décochée par défaut). Quand deux personnes se répondent rapidement, VSS réunit leurs répliques dans un seul sous-titre à tirets (`- Here you go.` / `- Thanks.`).
  - **Quand les répliques sont réunies** : seulement si l'une des deux serait trop courte ou trop rapide seule. Les limites viennent du preset choisi dans la fenêtre : le preset chargé ou, à défaut, SW4 (US ou UK, selon la cadence de la vidéo). Sinon, chaque réplique garde son propre sous-titre.
  - **Durée** : environ 8 secondes pour un épisode de 45 minutes sur un processeur récent. Aucune carte graphique n'est nécessaire.
  - **À télécharger** : le paquet voix (33,2 Mo), une seule fois, dans *Engine and model...*. Il contient le modèle WeSpeaker ResNet34-LM (CC BY 4.0) et ONNX Runtime (MIT).
  - Si la reconnaissance des voix échoue, la VO est quand même créée, sans dialogues à tirets, et un message donne la raison.
- **Vérifier les dialogues à tirets** : *Edit → Check the dialogues of the VO...*. VSS peut se tromper et prendre une seule personne pour deux. Quand les deux voix ont une hauteur très différente (souvent un homme et une femme), le dialogue est considéré comme sûr. Les autres sont listés dans cette fenêtre, proposée aussi à la fin de la transcription. Un double-clic va au sous-titre et le joue. La fenêtre montre comment il est dans la VO : deux personnes (un sous-titre avec des tirets) ou une seule (deux sous-titres).
  - *Play* lit le passage dans la vidéo.
  - *Two people* garde les tirets.
  - *One person* sépare le dialogue en deux sous-titres dans la VO.
  - *Accept all as they are* accepte tous les dialogues restants sans les vérifier.
  - Les choix sont enregistrés à côté de la VO : la vérification peut être reprise plus tard. Le texte corrigé entre-temps dans la VO est conservé.
- **Créer les sous-titres à partir de la VO** : quand un projet reçoit une VO et n'a pas encore de sous-titres, VSS propose d'en créer un pour chaque sous-titre de la VO, avec les mêmes temps. Un seul Undo annule tout.
  - *Empty lines* crée des sous-titres vides, à traduire à la main ou avec l'IA.
  - *Text of the VO* y copie le texte de la VO.
  - La même option reste disponible plus tard dans *File → Translate...*, *Missing only*.

### Configuration nécessaire et durée de la transcription

Tout se fait sur le PC, avec ou sans carte graphique. La transcription utilise le modèle Cohere Transcribe 2.0. *Find who speaks* est facultatif et se lance ensuite.

| | Transcription avec une carte graphique | Transcription avec le processeur | Find who speaks (avec le processeur) |
|---|---|---|---|
| Carte graphique | 4 Go de mémoire vidéo (3,4 Go utilisés) : NVIDIA GeForce GTX 10 ou plus récente, ou une autre marque compatible Vulkan | Aucune | Aucune |
| Processeur | N'importe lequel | Avec AVX2 (la plupart des PC depuis 2013-2015) | N'importe quel processeur 64 bits |
| Mémoire utilisée | 2,5 Go | 4,4 Go | 0,3 Go |
| Mémoire conseillée | 8 Go | 8 Go au minimum, 16 Go de préférence | Comme la transcription |
| À télécharger une fois | 2,31 Go (modèle) + 38 à 839 Mo (moteur) | 2,31 Go (modèle) + 10 Mo (moteur) | 33,2 Mo |

Durée pour un épisode de 45 minutes (pour un film de 2 h, environ 2,7 fois plus) :

| PC | Transcription | Find who speaks | Total |
|---|---|---|---|
| Carte NVIDIA récente haut de gamme (CUDA) | 20 s | 8 s | environ 30 s |
| La même carte avec Vulkan | 1 min | 8 s | environ 1 min 10 |
| Sans carte graphique, processeur récent, 8 cœurs | 6 min | 8 s | environ 6 min |
| Sans carte graphique, 4 cœurs rapides | 12 à 13 min | 15 s | environ 13 min |
| Sans carte graphique, 4 cœurs lents | 20 min | 1 min 10 | environ 21 min |
| Sans carte graphique, 2 cœurs lents | 40 min | 1 min 30 | environ 40 min |
| Processeur récent sans AVX2 (CPU - Legacy), 8 cœurs | 1 h 15 | 8 s | environ 1 h 15 |

- **Lecture de la vidéo, à ajouter à ces durées** : environ 7 secondes pour un film d'1 h 51 sur un disque du PC, 36 secondes pour un épisode de 4,1 Go sur un partage réseau.
- **Durées avec 2 et 4 cœurs** : elles ont été estimées sur un processeur récent bridé. Un vrai petit PC peut être plus lent.
- **Vieux processeur sans AVX2** : la transcription peut prendre plusieurs heures (environ 4 heures par épisode avec 4 cœurs lents, d'après le calcul).
- **Non testé** : les cartes AMD et Intel, et les cartes NVIDIA plus petites. Si la carte graphique échoue, VSS utilise le processeur et le signale.
- VSS indique la version du moteur qui convient au PC avant de télécharger quoi que ce soit (*Engine and model...*).

### Améliorations

- **Transcription, Mr., Mrs., Dr., St., etc.** : ces abréviations ne sont plus prises pour des fins de phrase. Le sous-titre n'est plus coupé juste après, et elles ne créent plus de faux dialogues (`- Sorry, Mr.` / `- Smith.`).
- **Transcription, coupure des lignes** : VSS évite de finir une ligne ou un sous-titre sur un petit mot comme *the*, *a*, *to*, *of*, *and* ou *my*.
- **Transcription, vidéo sur le réseau** : la fenêtre affiche la progression de la lecture.
- **Vidéos sur un partage réseau (MKV, WebM)** : la lecture est beaucoup plus rapide, pour un résultat identique. Mesuré sur un épisode de 4,1 Go :
  - lecture de l'audio : 36 secondes au lieu d'1 min 47 ;
  - changements de plan avec ffmpeg : 56 secondes au lieu d'1 min 46 ;
  - changements de plan avec scenecut : pas de gain, car c'est l'analyse des images qui prend du temps.
- **Pleine vitesse en arrière-plan** : Windows pouvait ralentir la transcription, les voix et ffmpeg quand VSS n'était pas au premier plan. Ce n'est plus le cas (*Find who speaks* : 7 secondes au lieu d'1 min 42).
- **VO affichée sur la vidéo** : tant que le projet n'a pas de sous-titres, la VO est affichée sur la vidéo. Avant, elle disparaissait dès qu'on se déplaçait dans la vidéo. Ensuite, la VO reste affichée à la place des sous-titres encore vides. Pour ne pas la voir, il suffit de masquer la VO.
- **Fenêtre du projet, changements de plan** : *Extract precise scene change* demande maintenant quelle méthode utiliser (scenecut ou ffmpeg), comme dans les menus. L'état du fichier est affiché à côté :
  - *Ready* : les changements de plan sont prêts ;
  - *Not done yet* : ils n'ont pas encore été détectés ;
  - *To do* : le fichier ne contient que les images clés de la vidéo ;
  - *To check* : le fichier ne correspond pas à la durée de la vidéo.

### Corrections de bugs

**Enregistrement et projet**

- **Fichier ouvert dans un autre programme** : VSS refusait d'enregistrer un fichier ouvert ailleurs, même en simple lecture (« being used by another process »), par exemple sur un partage réseau. Il peut maintenant l'enregistrer si l'autre programme le permet. Sinon, il réessaie pendant 2 secondes, puis affiche un message. Il n'écrit jamais dans un fichier qu'un autre programme est en train de modifier.
- **Changements de plan avec ffmpeg sur un partage réseau** : VSS effaçait le fichier des changements de plan avant de l'écrire à nouveau. Si un autre programme ou le partage le gardait encore ouvert, le fichier restait bloqué et ne pouvait plus être lu, sans aucun message. Il est maintenant réécrit sans être effacé, et un message s'affiche en cas d'échec.
- **Fichier des changements de plan illisible** : si le `.scenechange` d'un projet ne pouvait pas être lu, par exemple parce que l'appareil qui partage le dossier le gardait encore ouvert, VSS affichait « Application Error » et le projet ne finissait pas de s'ouvrir. Le projet s'ouvre maintenant sans les changements de plan, un message dit pourquoi, et VSS ne touche pas au fichier. Il suffit de rouvrir le projet quand le fichier est de nouveau lisible. Un changement de plan ajouté ou supprimé à la main qui ne peut pas être enregistré affiche aussi un message au lieu de « Application Error ».
- **Projet abîmé sur un partage réseau** : si le partage avait un problème pendant l'enregistrement, le projet pouvait perdre le nom de sa vidéo et de ses sous-titres. À l'ouverture suivante, VSS affichait « Can't open WAV file ». Le fichier du projet est maintenant enregistré en une seule fois.
- **Projet créé sans VO** : la colonne et la zone de la VO restaient cachées après la transcription.
- **Forme d'onde d'une vidéo sur un partage réseau** : sa création bloquait VSS pendant plusieurs minutes. Elle prend maintenant quelques secondes.
- **VSS bloqué avec une grosse vidéo sur le réseau** : avant une extraction, VSS pouvait lire plus d'1 Go de la vidéo pour connaître sa durée et ses pistes, parfois plusieurs fois de suite, sans rien afficher. Pour un MKV ou un MP4, il ne lit plus que le début et l'index du fichier. Mesuré sur un épisode de 9,6 Go : 0,24 seconde au lieu de 23. Si la vidéo tarde quand même à répondre avant l'extraction des changements de plan, une petite fenêtre le dit et permet d'annuler.
- **Calculate the MD5 checksum** : VSS ne répondait plus pendant tout le calcul. Une fenêtre montre maintenant l'avancement et permet d'annuler.
- **Remux annulé** : VSS affichait « Operation complete » et gardait la vidéo incomplète. Elle est maintenant supprimée, et VSS affiche « Operation aborted ».
- **Fenêtre du projet, forme d'onde** : après un changement de piste audio, VSS gardait l'ancienne forme d'onde.
- **Nouveau projet, extraction faite avant la création** : après les changements de plan ou une piste de sous-titres extraits dans la fenêtre du projet, *Create new project* ouvrait l'ancienne fenêtre « Extract WAV » au lieu de créer la forme d'onde tout seul.
- **Fenêtre du projet, messages** : VSS annonçait qu'un fichier était en cours de création alors qu'il était déjà terminé.
- **Fenêtre du projet, VO extraite d'une piste ASS** : le format du fichier de sous-titres du projet passait à « ASS » par erreur.
- **Changement de thème** : la vérification des erreurs pouvait ne plus fonctionner jusqu'au redémarrage de VSS (« Invalid window handle »).

**Transcription**

- **Répétitions en boucle** : le moteur pouvait écrire la même phrase des dizaines de fois et perdre les répliques dites pendant ce temps. VSS repère maintenant ces passages et les transcrit à nouveau. Le message de fin indique combien de passages sont concernés.
- **Japonais et chinois** : le texte avait une espace entre chaque caractère et aucune ponctuation. Les deux problèmes sont corrigés.
- **Chinois** : la transcription pouvait s'arrêter avec l'erreur « No mapping for the Unicode character exists in the target multi-byte code page ».
- **Français** : les signes `?`, `!`, `:`, `;` et `%` disparaissaient quand ils étaient précédés d'une espace.
- **Arabe** : les points d'interrogation et les virgules arabes n'étaient pas reconnus.
- **Coréen** : les lignes étaient trop longues.
- **Moteur installé sans VSS** : la question posée avant de le remplacer était mal rédigée.
- **Extrait coupé sans réencodage** : *Find who speaks* pouvait proposer le preset UK au lieu du preset US, car la cadence de la vidéo était mal lue (plus de 200 images par seconde au lieu de 23,976).

### Tests de la transcription

La transcription et *Find who speaks* ont été testés sur 29 vidéos (23 h 29) dans les 14 langues. Les 29 transcriptions sont allées au bout, et aucune ne contient plus de répétition en boucle.

| Langue | Vidéos | Durée | Sous-titres écrits | Mots retrouvés | Passages relus | Dialogues à tirets (dont voix très différentes) |
|---|---|---|---|---|---|---|
| Anglais | 11 | 6 h 58 | 6 272 | 94 % | 0 | 337 (106) |
| Français | 2 | 2 h 22 | 2 883 | 83 % (1) | 6 | 205 (36) |
| Grec | 3 | 2 h 52 | 2 699 | 87 % (1) | 1 | 148 (59) |
| Chinois | 1 | 1 h 46 | 2 093 | non mesuré | 7 | 47 (6) |
| Italien | 2 | 1 h 30 | 1 865 | non mesuré | 0 | 3 (1) |
| Espagnol | 1 | 1 h 08 | 1 630 | non mesuré | 0 | 43 (24) |
| Vietnamien | 2 | 1 h 10 | 1 466 | non mesuré | 0 | 0 (0) |
| Portugais | 1 | 1 h 01 | 1 340 | non mesuré | 0 | 25 (6) |
| Polonais | 1 | 1 h 07 | 1 228 | non mesuré | 0 | 1 (0) |
| Japonais | 1 | 1 h 14 | 1 100 | non mesuré | 1 | 19 (5) |
| Néerlandais | 1 | 33 min | 824 | 94 % | 0 | 4 (1) |
| Allemand | 1 | 39 min | 762 | non mesuré | 0 | 0 (0) |
| Coréen | 1 | 43 min | 741 | non mesuré | 0 | 19 (6) |
| Arabe | 1 | 26 min | 406 | non mesuré | 0 | 0 (0) |
| **Total** | **29** | **23 h 29** | **25 309** | | **15** | **851 (250)** |

- **Mots retrouvés** : ces vidéos avaient déjà des sous-titres dans la langue parlée. Pour 10 des 11 vidéos en anglais, c'étaient des sous-titres pour sourds et malentendants, comparés sans les bruits ni les noms des personnages. Le pourcentage est la part de leurs mots que la transcription a écrits aussi. Un mot écrit autrement (*gonna* au lieu de *going to*) compte comme manquant, et un sous-titre raccourcit souvent ce qui est dit : ce n'est donc pas un taux d'erreur. « Non mesuré » : il n'y avait pas de sous-titres pour comparer, donc la qualité n'est pas connue pour ces langues. (1) : mesuré sur un seul film.
- **Passages relus** : passages où le moteur répétait la même chose en boucle, transcrits une deuxième fois.
- **Dialogues à tirets** : entre parenthèses, ceux que VSS considère comme sûrs. Dans deux films, ils ont été comparés un par un aux sous-titres et à l'image, sans écouter le son :
  - **film grec** : 16 dialogues justes sur 16 (1 autre impossible à juger) ;
  - **film français**, avec beaucoup de cris et de gens qui parlent en même temps : environ 8 dialogues justes sur 10 (140 sur 178, et 23 autres impossibles à juger). L'erreur est toujours la même : une seule personne prise pour deux. Parmi les 36 dialogues considérés comme sûrs, 1 seul est clairement faux.
- **Points faibles** : les cris, les noms propres, les chansons et les répliques très courtes. En grec, il manque souvent le point d'interrogation.
- **Une transcription reste un brouillon à relire** : des mots et des dialogues à tirets peuvent être faux.

## [0.9.6 bêta]

Pour mettre à jour : lancer le nouvel installeur par-dessus la 0.9.5 (les réglages sont gardés), ou copier le contenu du nouveau zip portable par-dessus le dossier existant.

### Nouveautés

- **Transcrire l'audio en VO**, pour une vidéo sans VO : un modèle de reconnaissance vocale, lancé sur le PC, écrit la VO à partir de l'audio de la vidéo, et elle devient la VO du projet (`<vidéo>.<langue>.transcribed.srt`, à côté de la vidéo). Le modèle est **Cohere Transcribe 2.0** (2B, licence Apache-2.0), lancé par CrispASR 0.8.57. Il connaît 14 langues, choisies dans une liste avant de commencer : allemand, anglais, arabe, chinois, coréen, espagnol, français, grec, italien, japonais, néerlandais, polonais, portugais, vietnamien. Sur une dizaine d'épisodes en anglais, moins de 3 mots sur 100 étaient faux : c'est un brouillon à relire.
  - Où : *Transcribe* sur la ligne VO du panneau IA (tant que le projet n'a pas de VO), *Edit → Transcribe the audio into a VO...*, et *Transcribe* dans le cadre VO de File → Project Properties.
  - **Téléchargé depuis VSS, rien à installer à la main** : *Engine and model...* indique ce que le PC a (processeur, AVX2, mémoire, place libre, cartes graphiques, pilote NVIDIA) et laquelle des 5 versions du moteur peut y tourner, puis télécharge la version choisie et le modèle (2,31 Go), chacun vérifié (taille et SHA-256) avant d'être utilisé. Les 5 versions : **CUDA 12** (une carte NVIDIA, GeForce GTX 10 ou plus récente, 839 Mo), **CUDA 13** (une carte NVIDIA, GeForce RTX 20 ou plus récente, et un pilote récent, 615 Mo), **Vulkan** (une carte graphique de n'importe quelle marque, AMD et Intel aussi, avec 4 Go de mémoire à elle, 38 Mo), **CPU** (un processeur avec AVX2, 9,9 Mo) et **CPU - Legacy** (un processeur plus ancien, sans AVX2, 9,3 Mo). La meilleure pour le PC est choisie et marquée *recommended* ; une version qui ne peut pas y tourner est grisée, avec la raison (pas de carte, carte trop ancienne ou avec trop peu de mémoire, pilote trop ancien, pas d'AVX2). *Transcribe* reste grisé tant que le moteur et le modèle ne sont pas là. La vérification ne fait que lire (Windows, et nvidia-smi pour NVIDIA) : rien n'est installé dans Windows. La version peut être changée plus tard, et le moteur et le modèle peuvent être effacés dans la même fenêtre.
  - **On voit où ça en est** : une barre, les minutes d'audio faites et le temps restant (*31 min of 45 min of audio transcribed (69 %) - about 2 min left*). Pour cela, VSS coupe l'audio en morceaux d'environ 2 minutes, chacun au moment le plus calme tout près (jamais dans un mot), et le moteur les fait l'un après l'autre en une seule fois.
  - Pour un épisode de 45 minutes, du clic à la VO : CUDA 12 ou 13 environ 20 secondes sur une carte NVIDIA récente haut de gamme (3,4 Go de mémoire vidéo) ; Vulkan sur la même carte environ 1 minute ; CPU environ 6 minutes et 4,4 Go de mémoire sur un processeur récent ; CPU - Legacy (sans AVX2) environ 1 h 15.
  - **Un téléchargement qui échoue le dit** : *Download failed*, puis pourquoi en mots simples (pas de connexion internet, site introuvable ou injoignable, connexion coupée, fichier refusé par le site, fichier qui n'est pas celui attendu, pas assez de place) et quoi faire. Rien n'est laissé à moitié installé : ce qui était là avant reste tel quel.
  - Le modèle n'est chargé que pendant la transcription : il tourne dans un programme à part, qui se ferme quand la VO est écrite, quand on clique sur *Cancel* ou quand VSS se ferme. Si le GPU échoue, VSS refait la transcription sur le processeur et le signale.
  - **Un seul CrispASR pour la transcription et la traduction** : *Translate with CrispASR...* (MADLAD, clic droit dans le texte) utilise le même moteur, dans le même dossier (`CrispASR`, là où il était déjà) : une version téléchargée dans une fenêtre sert aux deux, et le modèle MADLAD déjà téléchargé reste.

### Améliorations

- **Subtitle Edit n'est plus nécessaire : VSS lit et écrit lui-même le WebVTT, le format YouTube (SBV) et le Netflix Timed Text (DFXP).** Le « Save As » dans ces trois formats, un `.vtt`, `.sbv`, `.dfxp` ou `.ttml` choisi dans New project, et un `.vtt` ouvert depuis l'Explorateur n'utilisent plus Subtitle Edit, qui n'est plus installé (ni le .NET Framework 4 qu'il demandait).
  - Les fichiers sont meilleurs que ceux de Subtitle Edit. Sur 9 fichiers de sous-titres (4 297 sous-titres), ses fichiers WebVTT avaient 552 endroits pas valides (`&`, `<` et `-->` pas échappés, `<font>` laissé) ; ceux de VSS n'en ont aucun. Son DFXP écrivait le souligné comme du texte et échouait sur un fichier ; ceux de VSS sont tous valides.
  - Les fichiers d'autres programmes sont mieux lus : en WebVTT, les couleurs, les noms des personnages, les temps de karaoké et `&amp;` ne restent plus dans le texte, et un sous-titre en haut de l'écran reste en haut ; en DFXP / TTML, les styles, les positions et les temps en images ou en ticks sont gardés, et deux mots ne sont plus collés.
  - Ce qu'un format ne peut pas garder est laissé de côté : le SBV n'a pas de position, le DFXP seulement haut ou bas, et une couleur que le WebVTT ne nomme pas (orange...) est enlevée, le texte gardé.

- **Translate with CrispASR : CrispASR 0.8.57** (au lieu de 0.8.50), avec les mêmes traductions (15 lignes sur 15 identiques, sur les 5 versions). Sa fenêtre *Download...* indique quelles versions peuvent tourner sur le PC, en recommande une et grise les autres, avec la raison. Le modèle MADLAD est maintenant vérifié (SHA-256) une fois téléchargé, et changer de version efface d'abord les fichiers de l'ancienne (un fichier de l'ancienne version pouvait être chargé par la nouvelle). Un moteur 0.8.50 installé par la 0.9.5 traduit toujours ; la transcription demande de le mettre à jour (*Update*).

### Autres

- *Cancel* pendant un téléchargement (transcription, et *Translate with CrispASR...*) arrête maintenant tout de suite quand la connexion n'envoie plus rien : avant, il pouvait attendre une minute.
- **La désinstallation supprime ce que VSS a téléchargé** : les moteurs et modèles de CrispASR, pour la transcription et la traduction (le dossier `CrispASR` des données utilisateur, et celui à côté du programme). Les réglages, presets, dictionnaires et la mémoire de traduction sont gardés, comme avant.

### Corrections de bugs

- **New project, un WebVTT ou un DFXP choisi comme fichier de sous-titres** : quand un fichier portant le nom déjà dans la case existait, le projet gardait les anciens sous-titres sans rien dire ; avec la case vide, rien n'était choisi. Le SRT est maintenant créé à côté du fichier choisi, un SRT existant n'est remplacé que si on le confirme, et il est choisi. Avec *All files* affiché, un `.vtt` était pris pour un SRT : il est maintenant converti lui aussi.

## [0.9.5 bêta]

Pour mettre à jour : lancer le nouvel installeur par-dessus la 0.9.4 (les réglages sont gardés), ou copier le contenu du nouveau zip portable par-dessus le dossier existant.

### IA

- **Une ligne VO dans le panneau IA**, au-dessus de la ligne VO SDH : « ✔ VO: <fichier> » ou « ⚠ No VO ».
- **Un bouton pour faire la VO à partir de la VO SDH.** C'est VSS lui-même qui la fait, comme *Edit → Clean the SDH of the VO* : l'IA ne fait rien. Dans le panneau IA, *Make the VO* apparaît sur la ligne VO tant que le projet n'a pas de VO, et n'est actif que si l'opération est possible (une VO SDH en SRT dont le fichier existe, aucune demande IA en cours ; sinon il est grisé et la bulle d'aide dit pourquoi). Dans File → Project Properties, le champ VO SDH a deux boutons : *From the video* (cherche la VO SDH dans la vidéo) et *Make the VO* (fait la VO à partir d'elle et la met dans le champ VO ; enregistrée avec OK). Avant, VSS ne le proposait que juste après un changement de VO SDH : un projet ouvert avec sa VO SDH ne proposait rien.
- Sans VO, *Translate the VO* et *Wordplay* indiquent où la faire.
- **Shorten : la liste est juste sous la ligne *Shorten*** (*Until:*, plus large, son texte n'est plus coupé), et *Only the preset's Speed errors* devient *No more Speed errors* : il raccourcit jusqu'à ce que le check Speed du preset ne signale plus rien.
- **L'IA peut recevoir la mémoire de traduction de la série** : une nouvelle case, *AI gets the TM of:*, avec la liste des séries à côté. Les noms, termes et lieux de la TM pour cette série (seulement ceux qui apparaissent dans l'épisode) partent avec le glossaire. Cette liste est la même que celle en haut à droite (un choix dans l'une se reporte dans l'autre), et la série est maintenant enregistrée avec le projet et resélectionnée à son ouverture. Ces entrées de la TM l'emportent sur la fiche de contexte ; une entrée qui semble fausse est quand même suivie, et l'IA explique pourquoi dans la colonne *Problem* (*Translate the VO* aussi). Une alerte le signale quand on coche la case. Décochée par défaut ; son état est gardé à la fermeture de VSS.
- **Translate / check indique le nombre de propositions** : pour un seul sous-titre sélectionné, plusieurs au choix (autant que le demande Préférences → AI) ; pour plusieurs sous-titres, une par problème. C'est valable pour toutes les lignes, pas seulement *Translate the VO*.
- **La ligne VO SDH affiche le nom du fichier**, sans « (adds tokens) » (l'info est dans son infobulle).
- **L'History est enregistrée avec le projet** (dans un fichier à côté de lui) et revient à son ouverture : les propositions non appliquées d'une vérification peuvent être réaffichées et appliquées même après la fermeture de VSS, sans redemander à l'IA, donc sans consommer de tokens. Les 20 dernières demandes de chaque projet sont gardées, et une colonne *Project* indique le projet de chaque demande (*Show these proposals again* est grisé pour un autre projet).
- **Les textes de l'IA appliqués suivent la typographie du preset** : quand *Typography* est active, un preset français ajoute ses espaces fines insécables (avant ? ! ; », après «...) à chaque proposition appliquée, dans la même annulation. Avant, les espaces simples de l'IA produisaient des erreurs Typography.
- **Une proposition qui corrige plus que son check le signale**, en tête de la colonne *Problem* (« Also fixes the meaning: ... ») : par exemple, une formulation plus courte qui rend aussi le sens de la VO.
- **VSS recoupe les lignes de chaque proposition de l'IA** au moment de l'appliquer, avec la correction de la vérif *Line* du preset (en caractères, et en pixels avec SW4, que l'IA ne peut pas mesurer), dans la même annulation. Un texte trop long même sur deux lignes est signalé avant, en tête de la colonne *Problem* (« Line: too long second line: 48 characters. »).
- **tu / vous vérifie la sélection ou tout l'épisode, au choix.** Elle fait toujours lire tout l'épisode à l'IA, mais n'impose plus *Check the whole episode*, qui étendait à tout l'épisode toutes les autres lignes cochées avec elle.
- **Translate / check : des noms plus clairs.** *Check the selection* / *Check the whole episode* (ce qui est vérifié), et *AI reads the whole episode each time (better, many tokens)* (ce que l'IA lit à chaque requête), anciennement *Whole episode as context*.
- **Le quota de Claude avec une décimale** (« week: 4.5 % »), pour comparer avec l'appli Claude (avant, la valeur était arrondie : 4,5 affichait 4).
- **Les clés API passent dans Préférences → AI**, chacune avec son modèle (elles étaient dans l'onglet Dictionary, comme dans VSS 2). *AI alternatives to suggest* aussi, renommé *Proposals for one subtitle*. Les clés déjà saisies sont conservées.

### Vérifications

- **Le menu Checks n'utilise plus Subtitle Edit.** Il contenait trois outils de Subtitle Edit (depuis Enhanced) ; chacun est remplacé par une fonction de VSS qui suit la langue et le preset :
  - *Fix common errors* est retiré. Subtitle Edit appliquait ses propres règles, pas celles de la langue : en français, il enlevait l'espace avant ? ! : et `...et` devenait `Et` ; il joignait et coupait les lignes et changeait les temps quel que soit le preset. Tout ce qu'il corrigeait est couvert par les vérifs de Check errors, qui montrent chaque erreur avant Fix all : Common errors (nouvelle, écrite pour ce fork, ci-dessous), Case, Typography et Tag (de Spirit), la vérif grecque et ITASA - Common errors (de VSS 2). Sur 19 fichiers de sous-titres (français, anglais, italien, grec) contenant 1 002 erreurs ajoutées exprès, ces vérifs en corrigent 997 (Subtitle Edit : 937), sans changer un seul temps (Subtitle Edit en change 2 423).
  - *Remove text for hearing impaired* et *All fix options above* sont retirés : *Clean the SDH of the VO* (écrit pour ce fork) le fait mieux. Comparaison des deux sur 13 fichiers SDH officiels (10 672 sous-titres) :
    - Subtitle Edit laissait 1 564 sous-titres vides (avec leurs temps) et 71 descriptions de musique (`♪ tense music ♪`, `♪♪♪`), enlevait du texte prononcé (`rule 27(3)` devenait `rule 27`), mettait un tiret au milieu d'une phrase coupée sur deux lignes, laissait `-  -` à la place d'un nom de personnage enlevé, et changeait le style des tirets du fichier (`-Yes.` devenait `- Yes.`).
    - *Clean the SDH of the VO* : rien de tout cela. Les sous-titres restés vides sont supprimés, le style des tirets du fichier est conservé, les sous-titres placés en haut de l'écran y restent, et les chansons sont gardées ou enlevées, au choix.
    - Il travaille sur la VO et crée un nouveau fichier VO en gardant l'original (Subtitle Edit modifiait directement les sous-titres de la liste).
- **Nouvelle vérif : Common errors**, écrite pour ce fork afin de traiter, dans toutes les langues, ce que Subtitle Edit corrigeait et qu'aucune vérif de VSS ne faisait. Elle est cochée dans tous les presets livrés (dans un preset perso, elle reste telle quelle). Elle repère : les sous-titres sans texte (supprimés après confirmation), `>>` en début de ligne, les notes de musique tapées `#` (sauf en italien, où `#` marque une chanson), un crochet fermant sans crochet ouvrant, `?.` / `!.`, l'espace manquante après ? ou ! devant une lettre accentuée, les accents tapés en deux caractères (`e` + accent → `è`). Les autres espaces relèvent de Typography, de la vérif grecque et d'ITASA.
- **Dialog ne devine plus quand un tiret n'est que sur une des deux lignes** (`- Tu viens ?` / `Oui.` : une seule personne avec un tiret en trop, ou deux personnes avec un tiret manquant ?). Le cas est signalé MANUAL et laissé tel quel, y compris par Fix all. Un dialogue sur une seule ligne est toujours corrigé.
- **Case ne met plus de majuscule après une abréviation** (`10 a.m. tomorrow`, `etc. et`, `p. ex. des`) : a.m., p.m., e.g., i.e., etc., vs., cf., approx., ecc., env., p. ex. sont reconnus ; avant, seuls Mr, Mrs, Ms et Dr l'étaient.
- **Typography : l'erreur de saut de ligne en trop affiche « Saut de ligne superflu »** (au lieu de « Sauf »).
- **Typography ne tourne plus que sur les projets français et anglais.** Ses règles sont françaises et anglaises, et son « auto » prenait l'italien pour du français : sur un projet italien ou grec dont la vérification de la langue était décochée, elle appliquait ses règles françaises. ITASA et la vérification grecque font la typographie de l'italien et du grec. Typography est grisée dans les Préférences et dans l'éditeur de presets pour une autre langue, avec la raison, et *File → Current settings* l'indique.

### Divers

- **Clean the SDH of the VO passe dans le menu Edit**, sous *Spell check* (il était dans Checks : ce n'est pas une vérification).
- **Re-check after a fix passe dans le menu Checks** (sous *Preferences...* ; l'option était dans File) et affiche son état : *Re-check after a fix: ON* / *OFF*.
- **Zoom des textes : Alt + molette** dans la liste des sous-titres ou dans les zones de texte du bas (moins de lignes, mais plus grosses), gardé à la fermeture de VSS.
- **Zoom de la bande sous la forme d'onde (boutons, temps, décalages) : Maj + molette sur elle**, de 80 à 200 %. Ailleurs, Maj + molette et Ctrl + molette gardent leur rôle habituel.
- **Ajuster les colonnes à leur contenu** : double-clic sur le séparateur à droite du titre d'une colonne (ou sur le titre), ou clic droit sur les titres → *Size column to fit* / *Size all columns to fit*. Jamais de barre de défilement horizontale : les colonnes courtes affichent tout leur contenu, les colonnes de texte (Text, VO, Override) se partagent le reste.
- **La molette fait défiler les pages qui ont une barre de défilement** (Préférences → AI, le panneau IA dans une fenêtre peu haute), et ne modifie jamais le réglage sous la souris pendant le défilement.

### Corrections de bugs

#### Dans la 0.9.4

- **Après la création ou le choix de la VO, *Translate the VO* et *Wordplay* restaient grisées** (« needs the VO »). Elles fonctionnent maintenant tout de suite.
- **Panneau IA : un double-clic sur une proposition (ou *Go to*) ne sélectionnait pas son sous-titre sur la forme d'onde** : Play repartait de l'ancienne position. Il est maintenant sélectionné, comme depuis la liste des erreurs.
- **Panneau IA : *Subtitles per request* revenait à 40 à chaque démarrage.** La valeur est maintenant gardée.
- **Panneau IA : une colonne de *History* ou de *Translate / check* réduite à zéro disparaissait** définitivement. Elle garde maintenant une largeur minimale.
- **Préférences → Dictionary : « Link to additional dictionaries » ne servait à rien** (le menu qui pourrait s'en servir est grisé, et le lien ouvrait une adresse fixe), et il chevauchait « Include Merriam-Webster ». Il est maintenant masqué.
- **La consigne IA « une seule ligne quand ça tient » ignorait l'exception de la vérif *Line*** : deux lignes sont correctes quand la 1re termine une phrase, ou pour un dialogue. L'IA mettait « Non, John ? / Je dois y aller. » sur une seule ligne.
- **Une correction qui supprime un sous-titre semblait bloquer VSS** : la question « supprimer ? » était cachée derrière la liste d'erreurs. Elle s'affiche maintenant au premier plan, le reste de VSS attend la réponse, et elle donne la raison : le texte de chaque sous-titre, ou `(no text)`, et la vérif qui demande la suppression.
- **Clean the SDH of the VO / Make the VO, chansons gardées : les descriptions de musique restaient** (`♪ tense music ♪`, un titre de chanson entre parenthèses ; `♪ (MUSIC PLAYING) ♪` devenait `♪ ♪`). Elles sont maintenant enlevées, et les paroles gardées. Un sous-titre placé en haut (`{\an8}`) ne passe plus en bas quand sa balise était sur une ligne enlevée, et les tirets `-texte` gardent leur style.

#### Venus de VSS 2

- **View → Vertical scaling : le curseur ne changeait rien à l'écran.** La forme d'onde se met maintenant à jour tout de suite.
- **Maj + molette sur la forme d'onde (zoom vertical) descendait à 0 %** (une ligne plate) **et restait bloqué au-dessus de 400 %.** Il va maintenant de 50 à 800 %, comme dans la fenêtre *Vertical scaling* : 5 % par cran jusqu'à 200 %, puis 25 %.
- **La fenêtre *Vertical scaling* ne suivait pas la molette, et l'ouvrir marquait le projet comme modifié.** Elle suit maintenant la molette sans rien modifier ; un zoom à la molette est enregistré avec le projet.
- **Les touches de calage (Set subtitle start / stop time) ne s'annulaient pas** : Ctrl+Z annulait à la place la modification précédente. Chacune compte maintenant comme une étape d'Annuler.
- **Un sous-titre créé pendant la lecture (Start / Stop current subtitle, Stop and start) ne s'annulait pas.** Un Annuler l'enlève maintenant.
- **Shift wave form forward / backward (Wave form correction) ne changeait rien à l'écran.** Le décalage de la forme d'onde est maintenant visible tout de suite.
- **File → New project, puis Annuler, fermait le projet ouvert.** Il reste maintenant ouvert.
- **Next error ne faisait rien juste après *Check errors*** (aucune erreur encore sélectionnée dans la liste). Il va maintenant à la première erreur.
- **Choisir un preset marquait les sous-titres comme modifiés** (un \* dans le titre, « enregistrer ? » à la fermeture) alors qu'ils n'avaient pas changé. Le preset est maintenant enregistré tout de suite dans le fichier du projet, sans rien demander.
- **Playback Rate : rien n'indiquait la vitesse en cours.** Elle est maintenant cochée dans le menu (elle revient à 100 % à l'ouverture d'un projet).
- **L'action de l'outil de désynchro n'avait pas de nom** (une ligne vide dans Préférences → Hotkeys).
- **Liste des sous-titres, clic droit → Other styles → Capitalize every word demandait deux Annuler** : le premier ne faisait que retirer les majuscules et laissait le texte en minuscules. Un seul Annuler rétablit maintenant le texte d'origine.
- **Après File → Reload, VSS pouvait planter à répétition** (violation d'accès) dès que la liste des erreurs se redessinait, par exemple après une fusion : la liste pointait encore vers les anciens sous-titres. Elle est maintenant vidée au rechargement des sous-titres, tout comme les repères de l'outil de désynchro.
- **L'action ITASA *Add sharp* n'avait pas de raccourci** : en convertissant le fichier, VSS 2 avait transformé le `Ctrl+à` d'Enhanced (clavier italien) en `Ctrl+ΰ`. `Ctrl+à` revient sur une nouvelle installation (un raccourci déjà enregistré est conservé : Préférences → Hotkeys).

#### Venus d'Enhanced

- **Move forward / backward to closest silent zone ne faisaient rien** tant que les zones de silence n'avaient pas été cherchées. Ces commandes cherchent maintenant les zones d'abord.

### Problèmes connus

- ***Translate the VO* travaille sur un sous-titre à la fois** (volontairement, pour proposer plusieurs versions au choix). Les autres lignes de *Translate / check* traitent la sélection ou tout l'épisode (dans la 0.9.0, l'IA ne traitait qu'un sous-titre à la fois).
- **Antidote** : la vérification grammaticale avec Antidote de Spirit n'est pas encore portée.

## [0.9.4 bêta] - 2026-12-01

Pour mettre à jour : lancer le nouvel installeur par-dessus la 0.9.3 (les réglages sont gardés), ou copier le contenu du nouveau zip portable par-dessus le dossier existant. Dans la 0.9.3, ? → Check for updates propose cette version.

### IA

- **Translate / check : la vitesse nommée comme dans VSS.** La colonne *Check* reprend les noms de la colonne *Rating* : **TOO FAST** (RS 35 et plus), **FAST, ACCEPTABLE** (31 à 35), **A BIT FAST**, **GOOD** ; **SHORTER** pour un sous-titre raccourci sur demande. VSS rédige lui-même le problème, toujours sous la même forme courte : « RS 33, Speed error from RS 31: max 30 characters ». L'IA n'enlève que le nécessaire, pour rester au plus près du maximum (avant, elle coupait trop : RS 16 à 19, parfois 13, pour une cible de 20).
- **Translate / check : il est indiqué que l'IA ne touche jamais à la synchro.** Une proposition ne change que le texte, jamais le début ni la fin d'un sous-titre, ni le nombre de sous-titres. C'était déjà le cas ; c'est maintenant écrit en haut de l'onglet et dans les bulles d'aide de *Ask* et *Apply the ticked*.
- **Shorten : au choix, quels sous-titres trop rapides raccourcir** (liste *Shorten:* sous *Subtitles per request*), avec les noms de VSS :
  - *Only the preset's Speed errors* (par défaut) : ce que signale le check Speed du preset (SW4 : dès Fast, acceptable ; SW2, SW3 : TOO FAST! ; italien, grec : TOO FAST! ou plus de 30 caractères par seconde) ;
  - *No more TOO FAST!*, *No more Fast, acceptable*, *No more A bit fast*, *No more Good* : tout ce qui est dans cette tranche ou au-dessus est ramené juste en dessous.
  - Un sous-titre demandé seul suit aussi ce choix.
- **Shorten garde le sens.** L'IA condense comme un sous-titreur (elle enlève les répétitions, le remplissage, les détails déjà dits ou évidents dans la scène), mais ne perd jamais le sens et ne rend pas le sous-titre moins clair ; si ce n'est pas possible, elle propose la version la plus courte qui garde le sens, ou rien, et VSS le signale (« shortest that keeps the meaning: RS 28 »).
- **Shorten ne vise plus une vitesse encore en erreur.** Il visait la cible d'allongement des Préférences, qui pouvait dépasser le seuil d'erreur du preset (« Fast, acceptable », 34,95, avec SW4) ; il vise maintenant la limite choisie dans sa liste.
- **Proofread sans VO** : la ligne indique qu'elle ne vérifie que l'orthographe et la grammaire, au lieu de mentionner la VO.
- **Translate / check : les colonnes de la liste dans un ordre plus lisible** : le sous-titre actuel, la proposition, puis le problème. Les colonnes se déplacent en faisant glisser leur titre, et leur ordre est gardé.
- **Liste des IA réordonnée** : les abonnements d'abord (Claude, ChatGPT), puis les clés API, puis le serveur.
- **Translate / check : *Stop now***, à côté de *Stop after this request* : arrête tout de suite la demande en cours (Claude Code et Codex sont arrêtés, avec tout ce qu'ils ont lancé). Sa réponse est perdue, les propositions déjà reçues restent, et une nouvelle demande peut partir aussitôt. Avec une clé API ou un serveur, VSS n'attend plus et ignore la réponse quand elle arrive.
- **Project Properties : un champ VO SDH**, sous la VO. Il affiche la VO SDH utilisée par l'IA et permet de la changer. Les anciens projets restent identiques tant que ce champ n'est pas modifié. Champ vidé : l'IA n'utilise plus de VO SDH, pas même le `x.srt` qu'elle trouverait à côté d'une VO `x.nosdh.srt`, y compris après réouverture du projet.
- **Clean the SDH of the VO fonctionne sans VO**, à partir de la VO SDH : il crée la VO (`<VO SDH>.nosdh.srt`) et garde la VO SDH telle quelle pour l'IA. Quand une VO SDH est chargée ou extraite dans un projet sans VO, VSS propose de faire la VO.
- **VO SDH from the video** : la fenêtre du compte rendu est plus large et redimensionnable.

### Corrections de bugs

#### Dans la 0.9.2

- **Translate / check : la liste sautait à chaque nouvelle réponse de l'IA** pendant un passage (perte de la ligne sélectionnée, retour en haut). Elle reste maintenant en place.
- **Clean the SDH of the VO disait « Load a VO first »** alors qu'une VO SDH était chargée dans le panneau IA.
- **Petite fenêtre IA** : la liste des propositions était écrasée et le conseil « Each request sends the norms... » coupé ; l'onglet défile maintenant. Dans History, la 2e ligne de la note n'est plus cachée par les boutons.
- **L'IA choisie dans les Préférences** n'apparaissait dans le panneau que si les Préférences avaient été ouvertes depuis AI → AI settings.

#### Venus de VSS 2

- **Project Properties écrivait la langue dans un ancien projet** qui n'en avait pas, au premier OK même sans rien changer : le projet ne suivait plus la langue des Préférences. Il n'est plus modifié tant que la langue n'est pas changée.
- **La zone du sous-titre sélectionné sur la forme d'onde ne le suivait pas** après *Set subtitle start / stop time*, ou après une correction qui déplaçait son début ou sa fin : Play, Loop, Zoom selection et Find scene change in selection utilisaient les anciens temps, et la zone pouvait même finir avant son début. Elle reprend maintenant toujours les temps du sous-titre.
- **Un fichier de sous-titres grec en ANSI** (pas en Unicode) s'affichait en charabia (`Ðïý ðÞãå;`) dans un projet sans langue grecque ni preset grec. VSS reconnaît maintenant le grec dans le fichier lui-même, le lit en grec et le réenregistre en grec ANSI. Les autres fichiers ANSI sont lus comme avant.

## [0.9.3 bêta] - 2026-12-01

Pour mettre à jour : lancer le nouvel installeur par-dessus la 0.9.2 (les réglages sont gardés), ou copier le contenu du nouveau zip portable par-dessus le dossier existant. Dans la 0.9.2, ? → Check for updates propose cette version.

### Améliorations

- **Menu Presets : « No active preset » devient « Disable the preset (use the Preferences settings) »**, pour décrire ce que fait l'option : plus aucun preset n'est actif, et les réglages des Préférences s'appliquent de nouveau.

### Corrections de bugs

#### Dans la 0.9.2

- **Panneau IA : la ligne VO SDH était cachée.** Quand le panneau était dans sa fenêtre, *Context beside* et *History beside* la recouvraient ; quand il était ancré à droite, elle était coupée. Les deux cases sont maintenant sur leur propre ligne, sous la ligne VO SDH.

## [0.9.2 bêta] - 2026-12-01

Pour mettre à jour : lancer le nouvel installeur par-dessus la 0.9.1 (les réglages sont gardés), ou copier le contenu du nouveau zip portable par-dessus le dossier existant.

### IA

- **L'IA est désactivée par défaut, et chaque IA s'active à part.**
  - Préférences → AI → *Use of AI* : *Enable AI*, puis une case par IA (Claude, ChatGPT, clés API, serveur).
  - Tant qu'une IA n'est pas cochée, VSS ne la lance jamais et ne lui envoie rien.
  - **Après la mise à jour, l'IA est désactivée** : les réglages sont gardés, et un clic la réactive.
  - En bas à droite, la barre d'état dit où en est l'IA (« AI: off », « AI: Claude ready », « AI: checking 41-80 of 885... ») ; un clic ouvre le panneau IA.

- **Un seul panneau IA, avec 3 onglets : Translate / check, Context et History.**
  - Dans sa propre fenêtre par défaut, ou ancré à droite de la fenêtre principale (*Anchor right* / *Float*).
  - En haut : la fiche de contexte (verte si prête, orange sinon) et la VO SDH.
  - Dans sa fenêtre, Context et History peuvent s'afficher à côté au lieu d'être des onglets (*Context beside*, *History beside*).

- **Translate / check : tout ce qu'on demande à l'IA sur les sous-titres, au même endroit.**
  - 6 lignes à cocher : *Translate the VO*, *Shorten*, *Proofread* (sens, orthographe, grammaire), *Names and terms*, *tu / vous* et *Wordplay*.
  - **Sur un sous-titre** : plusieurs propositions au choix. *Shorten* le raccourcit même s'il respecte les normes, puisque la demande est explicite.
  - **Sur plusieurs sous-titres ou tout l'épisode** : une liste de propositions. Cocher celles à garder, puis *Apply the ticked* (une seule annulation pour tout).
  - Une consigne facultative part avec la demande (« plus familier », « il la vouvoie »).
  - Aussi par le clic droit sur la liste : *Ask the AI about the selected subtitles*.
  - Remplace les 4 tâches de l'ancien panneau ; *Explain the problems* disparaît.

- **tu / vous : sur tout l'épisode, avec la VO SDH.**
  - La VO SDH (avec les noms des personnages) dit à l'IA qui parle à qui ; sans elle, VSS explique quoi faire.
  - La VO SDH se règle en haut du panneau : *Load...* (VSS vérifie, sans l'IA, que c'est bien le SDH de cet épisode), *From the video* (VSS la cherche dans les pistes de la vidéo), ou *Clean the SDH of the VO*, qui garde l'original comme VO SDH.

- **Ce que ça coûte : tokens et quota.**
  - Chaque demande affiche ses tokens, et l'History le total depuis le lancement de VSS.
  - Avec Claude Code ou Codex : le quota du compte au début et à la fin.
  - Avec une clé API de Claude : une estimation du prix.
  - Avant une demande qui envoie tout l'épisode, VSS prévient qu'elle utilise beaucoup de tokens.
  - Conseil : mieux vaut une demande pour plusieurs sous-titres à la fois qu'une demande par sous-titre (chaque demande renvoie les normes, la fiche et le glossaire).

- **La fiche de contexte, plus facile à trouver.**
  - Sans fiche, VSS propose de la faire avant la première demande (une fois par projet).
  - L'onglet Context donne le chemin du fichier (à côté du fichier projet, pas forcément de la vidéo) et un bouton *Show in its folder*.

- **History : chaque demande à l'IA depuis le lancement de VSS**, avec l'heure, le résultat, le modèle, les tokens et le quota. Les propositions d'une demande précédente peuvent être réaffichées pour être appliquées.

### Vérifications

- **AUTO / MANUAL sur chaque erreur** : indique, avant de cliquer, si *Fix all* la corrige (AUTO) ou la laisse à corriger à la main (MANUAL).
- **Revérifier après une correction** (menu File, ou clic droit sur la liste d'erreurs) : après *Fix all*, la liste ne montre que ce qui reste. Décoché par défaut.
- **Nouvelle présentation de la liste d'erreurs**, aux couleurs de chaque thème.
- **Filter inside avec deux changements de plan rapprochés** : le sous-titre n'est plus abîmé (avant, il perdait son début). Il est laissé tel quel et marqué MANUAL.
- **Timing VO et Sticky blank ne se contredisent plus.**

### Divers

- **Recherche de mises à jour** (? → Check for updates, et au démarrage) : propose la page de téléchargement d'une nouvelle version. Rien n'est téléchargé automatiquement.
- **Version du dictionnaire** affichée dans File → Current settings et dans Edit → Spell check.

### Corrections de bugs

#### Venus de VSS 2

- **Snap Assist de Windows** ne proposait pas VSS.
- **Un mot ajouté au dictionnaire (Edit → Spell check → Add)** était perdu si VSS plantait avant d'être fermé.
- **Save configuration** affichait une erreur quand il n'y avait pas de dictionnaire perso.
- **Changer de thème** marquait le projet comme modifié et écrasait les lignes de la liste d'erreurs.

#### Dans la 0.9.1

- **Presets → Browse...** avec un preset d'un autre dossier : son dictionnaire n'était pas chargé, et le preset était oublié au démarrage suivant.
- **Restore configuration** d'un zip sans dictionnaire perso : erreur affichée, mais réglages remplacés quand même au démarrage suivant.

### Problèmes connus

Les problèmes de la 0.9.0 (plus bas) sont toujours présents.

## [0.9.1 bêta] - 2026-11-29

Les corrections des problèmes trouvés en testant la 0.9.0, et quelques ajouts. Pour mettre à jour, lancer le nouvel installeur par-dessus la 0.9.0 (les réglages sont gardés), ou copier le contenu du nouveau zip portable par-dessus le dossier existant.

### Nouveautés

- **Fenêtre des réglages en cours** (File → Current settings...) : chaque réglage utilisé, sa valeur et sa provenance : le preset actif, le projet, l'appli (Préférences) ou une règle fixée dans le programme (une vérification qui ne tourne que pour une langue, par exemple). Selon la version (VSS 2, Enhanced, Spirit), ces réglages venaient des Préférences, du projet ou du preset, ou étaient fixés dans le programme, sans moyen de savoir lequel s'appliquait. Cette fenêtre montre ce qui s'applique et d'où ça vient. **Copy as text** copie la liste dans le presse-papiers.
- **Panneau IA : le modèle exact qui a répondu** est affiché sous la réponse (« Answered by: claude-opus-5-5 (Claude Code) »), avec Claude Code, Codex, les clés API et les serveurs. Un alias comme `opus` n'indique pas la version.

### Améliorations

- **Un ancien fichier `.scenechange` est vérifié.** Un fichier de changements de plan laissé à côté de la vidéo par un ancien VSS (VSS 2, Enhanced, Spirit ou la 0.9.0) est souvent tiré des images-clés de la vidéo : avec une image-clé toutes les 2 secondes, il met une marque toutes les 2 secondes, et les vérifications trouvent alors des erreurs qui n'existent pas. Quand (presque) toutes ses marques sont régulièrement espacées, VSS demande une fois par vidéo s'il faut le refaire, et avec quelle méthode : **scenecut** (précise), **ffmpeg** (rapide) ou **No**. La méthode choisie dans les Préférences est le bouton par défaut, et le « No » est mémorisé dans le projet. La question des images-clés et *Extract precise scene changes...* proposent le même choix de méthode.
- **Modèles de Claude Code** (Préférences → AI) : affichés sous la forme « opus (latest) », « sonnet (latest) »…, c'est-à-dire le modèle le plus récent de chaque famille. Un ID complet, comme `claude-opus-5-5`, peut être saisi pour garder une version précise.
- **Fenêtre À propos** : nommée VisualSubSync_Baguette, avec un lien vers ce dépôt, et « Based on VisualSubSync 2 ». Tous les contributeurs sont gardés et ceux qui manquaient sont ajoutés : Antonis (VSS 2), l'édition Spirit et les auteurs des plugins de vérification. Le bouton de don (destiné aux mainteneurs de VSS 2) est retiré, et plus aucune ligne n'est coupée à droite.
- **Journal des changements** : il explique maintenant pourquoi les 4 vérifications de VSS 2 sont masquées, et précise que les presets SW ne fixent pas de cible d'allongement, comme chez Spirit : c'est celle des Préférences qui s'applique (RS 20 si « Spirit » a été choisi au premier lancement, RS 23 si c'est « VSS 2 / Enhanced »).

### Corrections de bugs

#### Venus de VSS 2

- **Un fichier SSA (v4.00) ne s'ouvrait pas** (« Range check error ») quand une couleur de style était écrite en nombre négatif, comme dans beaucoup de vieux fichiers SSA (un `BackColour` de `-2147483640`). La couleur est maintenant lue sur ses 32 bits ; à l'enregistrement, elle est réécrite à l'identique.
- **Les lignes `Comment:` d'un fichier `.ass` / `.ssa` disparaissaient à l'enregistrement** (notes, lignes mises en commentaire dans Aegisub). Elles sont maintenant gardées, réécrites en haut de `[Events]`, et converties quand on enregistre dans l'autre format.

#### Venus de Spirit

- **Typographie : un guillemet fermant suivi d'une virgule devenait ouvrant** (`apprécié",` donnait `apprécié« ,`). Un guillemet n'est maintenant ouvrant qu'en début de texte ou après une espace, et devant un mot ; et fermant qu'après un mot, devant une ponctuation, une espace ou la fin du texte. Un guillemet ambigu (`a"b`) est signalé, pas modifié.

#### Dans la 0.9.0

- **Le dictionnaire ne suivait pas un changement de langue** dans Project Properties ou dans les Préférences : il fallait rouvrir le projet. Il change maintenant tout de suite.
- **Translate with CrispASR perdait la 2e réplique d'un dialogue** (`- We have to go now.` / `- Wait for me!` donnait `- On doit y aller.`), en français, italien et grec, et en grec il perdait aussi l'italique. Chaque réplique est maintenant traduite à part, et le tiret, les balises et `{\an8}` sont remis autour de la traduction.

### Problèmes connus

Inchangés depuis la 0.9.0 : voir la liste de la 0.9.0 plus bas.

## [0.9.0 bêta] - 2026-11-29

Première version publique.

> **Bêta.** Tout ce qui est listé ici est terminé et testé, mais n'a pas encore servi sur beaucoup de vrais projets. En cas de problème : activer le journal de débogage (Préférences → General), reproduire le problème et joindre le fichier `debug.log` au rapport de bug.

VisualSubSync_Baguette, c'est **VisualSubSync 2.0.0.0** (fansubbers.gr) avec les vérifications, les presets et les outils de l'**édition Spirit de VisualSubSync**, plus ses propres fonctions. Les changements sont décrits par rapport à VSS 2, qui sert de base ; ce qui vient de Spirit, ou modifie le comportement de Spirit, est signalé. La dernière partie résume ce qui change selon l'édition utilisée jusque-là : VSS 2, Spirit ou Enhanced.

Testé avant la publication :
- une campagne automatique de vérifications et de corrections : environ 890 passages et 143 000 contrôles sur des fichiers de sous-titres en français, anglais, italien et grec, avec et sans vidéo, avec chaque preset fourni, cinq « Fix all » de suite à chaque fois ;
- un test qui clique au hasard dans le programme : 2 500 actions ;
- un épisode de test sous-titré en français, italien et grec :
  - avec et sans preset, en changeant de preset, avec un preset perso ;
  - l'orthographe, les 10 formats de « Save As » ;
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

  Ces presets ne touchent ni aux raccourcis ni aux réglages de souris.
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
- **Cible d'allongement** de la correction Speed : au choix, la vitesse de lecture visée ou un palier minimum, enregistré dans le preset. Spirit ne proposait que 4 valeurs.
- **Premier lancement : retrouver ses habitudes.** Spirit, VSS 2 et Enhanced règlent différemment 4 choses : la cible d'allongement, la molette sur la forme d'onde, l'affichage des changements de plan et la vérification Speed.
  - VSS demande quelle édition était utilisée jusque-là, et un bouton règle les 4 d'un coup. Dans le doute, celui de Spirit est recommandé.
  - Ce sont des réglages personnels : un preset peut les remplacer, mais seulement tant qu'il est actif.
  - Pour les changer plus tard : bouton « Spirit / VSS 2 / Enhanced... » des Préférences.
- **Nettoyage du SDH de la VO** : retire les indications pour sourds et malentendants (descriptions de sons, noms de personnages, paroles de chansons, tirets) et garde une copie de l'original.
- **IA avec un abonnement personnel**, dans un panneau à côté de la liste des sous-titres :
  - le menu **AI** affiche le panneau (à droite de la liste, redimensionnable) et ouvre les réglages de l'IA ;
  - avec un abonnement **Claude** (via Claude Code) ou **ChatGPT** (via Codex), sans surcoût. Connexion, choix du modèle et de l'effort dans Préférences → AI ;
  - ou n'importe quel **serveur compatible OpenAI** (Ollama, LM Studio, OpenRouter…) ;
  - les clés API de VSS 2 (Claude, ChatGPT, Gemini) sont toujours là, et font maintenant tout ça aussi. Une clé API se paie à part, à l'usage, et n'est pas comprise dans les abonnements Claude ou ChatGPT ;
  - l'onglet **AI website** de VSS 2 (un chat généraliste qui ne voit pas le projet) est désactivé par défaut (Préférences → AI) ;
  - 4 tâches sur le sous-titre sélectionné : traduire, raccourcir, relire, expliquer les problèmes. Une consigne peut être ajoutée pour ce sous-titre (« plus court », « il la vouvoie »). Ce n'est pas un chat : l'IA ne travaille que sur les sous-titres ;
  - **Get context** rédige une fiche de contexte sur l'œuvre traduite :
    - l'IA identifie le film ou la série d'après les noms de fichiers et les dialogues, ou d'après les indications fournies ;
    - elle lit toute la VO, la VO d'origine avec les noms des personnages et la traduction déjà faite, et elle cherche sur le web ;
    - la fiche, en texte simple, couvre l'histoire, les personnages, qui tutoie ou vouvoie qui, et les noms et termes ;
    - elle est enregistrée avec le projet et sert ensuite pour chaque question ;
  - l'IA reçoit les règles du preset chargé (longueur et coupure des lignes, vitesse de lecture, tirets de dialogue, italique, typographie), et les noms des personnages de la VO d'origine autour du sous-titre ;
  - les réponses sont des propositions à appliquer soi-même, et rien n'est envoyé à l'IA sans demande explicite.
- **Journal de débogage**, désactivé par défaut (Préférences → General) : il liste les actions, les fenêtres et les messages d'erreur, avec l'adresse dans le code de chaque erreur. Rien n'est envoyé nulle part.

### Améliorations

- **Un preset ne change plus les réglages personnels.** Les réglages choisis dans les Préférences sont la base. Un preset ne change que ce qu'il fixe, et seulement tant qu'il est actif. Sans preset (« No active preset », ou un projet sans preset), ce sont de nouveau les réglages personnels qui s'appliquent, pas ceux du dernier preset chargé.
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
- **Presets VSS 2 / Enhanced** : à l'import, les 4 vérifications masquées de VSS 2 sont converties en leurs équivalents Spirit, avec les mêmes limites :
  - Too long line et Too many lines deviennent Line ;
  - Un-closed tags devient Tag ;
  - Flashing devient Scene change ;
  - la vitesse de lecture idéale de Speed et sa limite deviennent la cible d'allongement et la durée maximale du preset.

  L'import affiche ce qui change et pourquoi, et rien n'est abandonné sans être signalé. **Export → For VSS 2 / Enhanced** produit un fichier lisible par VSS 2 et Enhanced.
- **Plus de fichier de diagnostic à chaque action :** VSS 2 en écrivait toujours un dans `%TEMP%`. Il est remplacé par le journal de débogage, à activer si besoin.
- **Un script qui plante ne casse plus les autres.** Quand un script passait à VSS une valeur impossible, le moteur JavaScript plantait (un bug de VSS 2) : chaque vérification et chaque JS Tool lancé ensuite provoquait des violations d'accès, jusqu'au redémarrage de VSS. Désormais, l'erreur n'arrête que ce script et elle est notée dans le journal.

#### Vérifications et outils de Spirit

- **Presets SW** : mêmes valeurs qu'avant, mais chacun indique maintenant sa langue. Filter inside signale les erreurs à partir de la même vitesse de lecture que la vérification Speed.
- **Correction Filter inside** : elle ne retarde plus un début de plus que le filtre de changement de plan du preset (500 ms dans les presets US, 480 ms dans les UK). Sinon elle avance le début, de 200 ms au plus.
  - Sur une vidéo de test, les 7 débuts qui arrivaient plus d'une demi-seconde après la réplique ont disparu.
  - Mettre `ParamLimitStartDelay` à 0 redonne la correction de Spirit.
- **Vérification Duration** : la version de VSS 2, avec le niveau de détection et la tolérance de Spirit en plus. Les presets SW utilisent le niveau de Spirit.
- **Fautes courantes en français** : cette vérification ne tourne plus que sur les projets français.
- **Commandes de changements de plan** : elles sont plus précises que les deux commandes de Spirit qu'elles remplacent (voir Retiré).
  - **Detect scene changes...** (menu Checks) analyse toute la vidéo, avec ffmpeg et un seuil au choix, ou avec le scenecut intégré.
  - **Find scene change in selection** (clic droit sur la forme d'onde) trouve un changement de plan qui manque dans un sous-titre.

### Corrections de bugs

#### Venus de VSS 2

- **Le Max start move de Speed revenait à chaque Fix all.** Avec `ITASA_IT` (200 ms, comme dans Enhanced), un sous-titre trop rapide à lire commençait 200 ms plus tôt à chaque Fix all : au bout de cinq, il démarrait 1 s avant la réplique. La limite s'applique maintenant au total, à partir du début d'origine. Avec une VO, le sous-titre ne peut pas non plus démarrer plus de 200 ms avant la réplique de la VO, même après réouverture du projet.
- **La vérification grecque mettait une réplique de dialogue en minuscule après des points de suspension** (`Εεε...` puis `-Τα λέμε` donnait `-τα λέμε`). Un tiret de dialogue annonce un nouveau personnage, donc la ligne garde sa majuscule. Une ligne sans tiret suit toujours la règle.
- **Overlapping pouvait faire finir un sous-titre avant son début**, quand le suivant commençait moins d'un blanc minimum après lui. La correction n'est maintenant faite que si les deux sous-titres restent valides et dans l'ordre. Sinon le chevauchement reste, à corriger à la main.
- **Set subtitle start time** (au curseur) pouvait faire finir le sous-titre précédent avant son propre début, quand le curseur était placé avant celui-ci.
- **Flashing** pouvait mettre un début à -1 en fin de vidéo, ou un début après la fin. Sa correction suit maintenant les mêmes conditions que sa vérification.
- **ITASA - Common errors remplaçait par `^` tout caractère absent de l'italien** (`Vous ^tes`, `M^ller`).
  - Les guillemets courbes, « », les tirets longs et les espaces insécables sont maintenant remplacés par leur version simple.
  - Les autres caractères sont signalés, à corriger à la main, et ne sont plus remplacés.
- **Sous-titres dans le désordre après un script** : « Move current and next subtitles to audio cursor » avec le curseur avant le sous-titre précédent laissait la liste dans le désordre. La liste est maintenant retriée, et Annuler remet les sous-titres comme avant.
- **Earlier sync et Later sync** (JS Tools) faisaient planter le moteur JavaScript sur un projet sans changements de plan. Dans ce cas, ils décalent maintenant d'une image à 23,976 i/s.
- **Une violation d'accès à la lecture** juste après un changement des propriétés du projet, tant que la vidéo n'était pas rouverte.
- **Détection des changements de plan** : un message d'erreur apparaissait quand ffmpeg affichait `time=N/A`, puis la fenêtre de progression ne se fermait plus.
- **Deux sous-titres avec exactement les mêmes temps de début et de fin** : une modification pouvait s'appliquer au mauvais des deux.
- **Clear karaoke** : « Range check error ».
- **Synch to cursor et les commandes « déplacer plus tôt »** pouvaient faire finir un sous-titre avant son début.
- **File → Close** : Add subtitle et Save marchaient encore après (« Unable to write to »).
- **Enregistrer juste après une frappe** (Ctrl+S juste après un mot) laissait le projet marqué comme modifié.
- **Un projet ouvert avec des « / » dans son chemin** enregistrait mal les chemins de ses fichiers. À l'ouverture suivante, la forme d'onde, la vidéo ou les sous-titres étaient introuvables.
- **Mémoire de traduction** : un terme sans catégorie dans Terminology n'était jamais enregistré (« Something went wrong while saving »).
- **Save As** :
  - le WebVTT était enregistré avec l'extension `.sbv` ;
  - Netflix (DFXP), YouTube (SBV) et WebVTT oubliaient les modifications pas encore enregistrées ;
  - un nom tapé sans extension remplaçait un fichier existant sans rien demander ;
  - un Save As vers un autre fichier marquait le projet comme enregistré, si bien que les modifications étaient perdues à la fermeture ;
  - CUE remplaçait par « ? » les caractères absents de l'ANSI (♪…).
- **Outils externes** : SubtitleEdit, ffmpeg et mkvmerge pouvaient ne pas se lancer quand le chemin du dossier du programme contient une espace.
- **Choisir un preset sans projet ouvert** : au projet suivant, VSS demandait s'il fallait enregistrer un fichier sans nom.
- **Translate** vers un nouveau fichier dont le nom ne finit pas par .srt, .ssa ou .ass : le fichier n'était pas écrit, mais le projet basculait quand même dessus.
- **Split subtitle** (en N fichiers) : sa fenêtre et ses messages étaient en grec.
- **Le plugin de typographie grecque** tournait sur toutes les langues et cassait la ponctuation française (`?` devenait `;`, `l'homme` devenait `l 'homme`).
- **Cassés par le passage à l'Unicode** : les images clés des MP4, la comparaison de sous-titres, les pages web et le serveur web.

#### Venus de Spirit

- **Corrections qui se défaisaient l'une l'autre** à chaque Fix all :
  - Duration, Speed et Sticky blank. Par exemple, un sous-titre de 5,06 s était coupé à 5 s, puis rallongé ;
  - Speed ne signale plus comme trop lent un sous-titre qui a déjà la durée minimale ;
  - Sticky blank ne rallonge plus un sous-titre au-delà de la durée maximale, ni au point de le rendre trop lent ;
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
- **Longueurs de Line dans un preset** : quand la vérification italienne ou grecque est décochée, Line garde les longueurs qu'elle lui avait reprises. Il faut les changer à la main.
- **L'IA travaille sur un sous-titre à la fois** : avec plusieurs sous-titres sélectionnés, seul celui qui a le focus (le dernier cliqué) est traduit, raccourci, relu ou expliqué, et les autres restent tels quels. VSS 2 faisait pareil.
- **Antidote** : la vérification grammaticale avec Antidote de Spirit n'est pas encore portée.

### Selon l'édition d'origine

#### Depuis VSS 2

Tout ce qui précède est nouveau.

#### Depuis Spirit

Les vérifications, presets, colonnes et outils de Spirit sont tous toujours là. Ce qui est nouveau :

- **La base de VSS 2** : Unicode partout, des thèmes et une interface moderne pour Windows 10 / 11, le panneau IA, la mémoire de traduction, la reconnaissance vocale CrispASR, Split subtitle, les outils de VO (« No VO », aligner la VO sur le curseur, décaler toute la VO) et les autres ajouts listés pour Enhanced ci-dessous.
- **Ce qu'Enhanced avait ajouté et que VSS 2 a gardé**, par exemple la détection des changements de plan avec ffmpeg sur toute la vidéo. Spirit, lui, prenait les images clés de la vidéo, ou lançait son outil à part generate_scenechange_file (AviSynth + MVTools2).
- **Le grec et l'italien** : leurs vérifications, leurs presets et leurs dictionnaires.
- **Tout ce qui est sous « Nouveau dans ce fork »** et les **Améliorations** ci-dessus.
- **Ce qui change dans les vérifications de Spirit** : « Vérifications et outils de Spirit » dans les Améliorations, « Venus de Spirit » dans les Corrections de bugs, et Retiré.

#### Depuis VSS Enhanced

Tout ce qui précède, plus tout ce que VSS 2 a ajouté à Enhanced :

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
