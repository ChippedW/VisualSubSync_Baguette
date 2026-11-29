// Greek Typography Plug-in for VisualSubSync
// v1.3 (03/12/22)
// Modified for VisualSubSync 2.0.0.0 (fansubbers.gr), 2026: messages in
// English as well. Greek when the project's target language is Greek,
// English for any other language (see IsGreek / Msg / RuleMsg). Parameter
// descriptions in both languages. No check or fix was changed.
// by "Fansubber trias - www.fansubbers.gr"

// Greek Typography Plug-in for VisualSubSync
// v1.2 (24/11/22)
// by "Fansubber trias - www.fansubbers.gr"

// Edit Greek Typography Plug-in for VisualSubSync
// v1.1 (12/12/17)
// by "The Engineer"

var DebugMode = false;

VSSPlugin = {

  Name : 'Fansubbers.gr Greek typography',
  Description : 'Check text against greek and general typography rules.\nv1.3 (03/12/22) by "Fansubber trias - www.fansubbers.gr"',
  Color : 0xff8000,
  Message : 'Πρόβλημα:',
  ParamCheckLastCharComma : { Value : 1, Unit : '[0=Όχι/No 1=Ναι/Yes]', Description : 'Έλεγχος για κόμμα στο τέλος.\nCheck for a comma at the end.' },
  ParamCheckSpaceAfterDash : { Value : 0, Unit : '[0=Χωρίς κενό/No space 1=Με κενό/Space]', Description : 'Έλεγχος μετά την παύλα διαλόγου για κενό ή όχι. Ισχύει και για το "Merge dialog", για όλες τις γλώσσες.\nSpace after the dialogue dash or not ("-Text" / "- Text"). Also used by "Merge dialog", for all languages, even when this plug-in is disabled.' },
  ParamCheckBlancEnd : { Value : 1, Unit : '[0=Όχι/No 1=Ναι/Yes]', Description : 'Έλεγχος για σημείο στίξης στο τέλος.\nCheck for a punctuation mark at the end.' },
  ParamCheckStartWithCapital : { Value : 1, Unit : '[0=Όχι/No 1=Ναι/Yes]', Description : 'Έλεγχος κεφαλαίου στην αρχή σε σχέση με το αν ο προηγούμενος υπότιτλος τελειώνει σε αποσιωπητικά.\nCheck the capital letter at the start, depending on whether the previous subtitle ends with an ellipsis.' },
  ParamCheckLineLength : { Value : 1, Unit : '[0=Όχι/No 1=Ναι/Yes]', Description : 'Έλεγχος μήκους γραμμής (VSS: έως 42 χαρακτήρες/γραμμή, έως 2 γραμμές).\nCheck the line length (VSS: up to 42 characters per line, up to 2 lines).' },
  ParamCheckQuoteBalance : { Value : 1, Unit : '[0=Όχι/No 1=Ναι/Yes]', Description : 'Έλεγχος για μονό (ασύμφωνο) αριθμό εισαγωγικών.\nCheck for an odd (unbalanced) number of quotation marks.' },
  ParamMaxCharsPerLine : { Value : 42, Unit : 'Χαρακτήρες/Characters', Description : 'Μέγιστος αριθμός χαρακτήρων ανά γραμμή (VSS-κανόνας).\nMaximum number of characters per line (VSS rule).' },
  
  Rules : new Array(
  
	// [SETTINGS]
	// DISABLE CHECKS: You can disable any check by adding // at the start of the line. Caution: Always the last check must not have a comma at the end of the line!
	// CHANGE COLOR ERROR: Default: 0x300001, Red=0xFF0022, Pink=0xFF00BF, Blue=0x2600FF, Green=0x15FF00, Yellow=0xEAFF00, Orange=0xFF8000
  
	// General errors
	{ re : /[\t\v\f]+/mg, msg : "Περιέχει χαρακτήρα που δεν προτείνετε (π.χ. tab)! ΛΥΣΗ: Θα αντικατασταθεί με κενό", msgEn : "Contains a character that is not recommended (e.g. tab)! FIX: It will be replaced with a space", replaceby: " "},
	{ re : /^[ \u00A0\u2028\u2029]+/mg, msg : "Η πρόταση ξεκινάει με κενό! ΛΥΣΗ: Θα αφαιρεθεί το κενό", msgEn : "The sentence starts with a space! FIX: The space will be removed", replaceby: ""},

	//{ re :  /[,'-\(\)]$/g, msg : "Η πρόταση τελειώνει με κόμμα! ΛΥΣΗ: Χειροκίνητη διόρθωση"},

	{ re : /(…)/mg, msg : "Τα αποσιωπητικά δόθηκαν ως ένας χαρακτήρας! ΛΥΣΗ: Θα αντικατασταθεί με τρεις τελείες", msgEn : "The ellipsis is given as a single character! FIX: It will be replaced with three dots", replaceby: '...'},

	{ re : /[ \u00A0\u2028\u2029]+$/mg, msg : "Η πρόταση τελειώνει με κενό! ΛΥΣΗ: Θα αφαιρεθεί το κενό", msgEn : "The sentence ends with a space! FIX: The space will be removed", replaceby: ""},
	{ re : /[ \u00A0\u2028\u2029]{2,}/mg, msg : "Υπάρχουν πολλαπλά κενά! ΛΥΣΗ: Θα γίνουν μονά τα κενά", msgEn : "Multiple spaces! FIX: They will be replaced with single spaces", replaceby: " "},
	
	{ re : /^"\.\.\.(\S)/mg, msg : "Τα αποσιωπητικά προηγούνται των εισαγωγικών στην αρχή! ΛΥΣΗ: Θα γίνει η αλλαγή", msgEn : "At the start, the ellipsis must come before the quotation marks! FIX: They will be swapped", replaceby: '...\"$1'},
	{ re : /\.{3}"$/g, msg : "Τα εισαγωγικά προηγούνται των αποσιωπητικών στο τέλος! ΛΥΣΗ: Θα γίνει η αλλαγή", msgEn : "At the end, the quotation marks must come before the ellipsis! FIX: They will be swapped", replaceby: '"...'},
	{ re : /\."$/g, msg : "Τα εισαγωγικά προηγούνται της τελείας στο τέλος! ΛΥΣΗ: Θα γίνει η αλλαγή", msgEn : "At the end, the quotation marks must come before the full stop! FIX: They will be swapped", replaceby: '".'},
	
	//{ re : /\.{3}\b/mg, msg : "Δεν υπάρχει κενό μετά από αποσιωπητικά! ΛΥΣΗ: Θα προστεθεί κενό", replaceby: '... '},
	//{ re : /\…(\b)/mg, msg : "Δεν υπάρχει κενό μετά από αποσιωπητικά! ΛΥΣΗ: Θα προστεθεί κενό", replaceby: '... $1'},
	//{ re : /([ΕΡΤΥΘΙΟΠΑΣΔΦΓΗΞΚΛΖΧΨΩΒΝΜΈΎΊΌΆΉΏερτυθιοπασδφγηξκλζχψωβνμέύίόάήώς"'])\.{3}([ΕΡΤΥΘΙΟΠΑΣΔΦΓΗΞΚΛΖΧΨΩΒΝΜΈΎΊΌΆΉΏερτυθιοπασδφγηξκλζχψωβνμέύίόάήώς"'])/mg, msg : "Δεν υπάρχει κενό μετά από αποσιωπητικά! ΛΥΣΗ: Θα προστεθεί κενό", replaceby: '$1... $2'}, 
// for greek characters (for boundary "\b").
	//{ re : /([ΕΡΤΥΘΙΟΠΑΣΔΦΓΗΞΚΛΖΧΨΩΒΝΜΈΎΊΌΆΉΏερτυθιοπασδφγηξκλζχψωβνμέύίόάήώς"'])\…([ΕΡΤΥΘΙΟΠΑΣΔΦΓΗΞΚΛΖΧΨΩΒΝΜΈΎΊΌΆΉΏερτυθιοπασδφγηξκλζχψωβνμέύίόάήώς"'])/mg, msg : "Δεν υπάρχει κενό μετά από αποσιωπητικά! ΛΥΣΗ: Θα προστεθεί κενό", replaceby: '$1... $2'}, 
// for greek characters (for boundary "\b").
	{ re : /([^-])\s+([.,:!?])/mg, msg : "Υπάρχει κενό πριν από σημείο στίξης! ΛΥΣΗ: Θα αφαιρεθούν τα περιττά κενά", msgEn : "There is a space before a punctuation mark! FIX: The extra spaces will be removed", replaceby: "$1$2"},
	{ re : /([^- ])\s+([.,:!?])/mg, msg : "Υπάρχει κενό πριν από σημείο στίξης! ΛΥΣΗ: Θα αφαιρεθούν τα περιττά κενά", msgEn : "There is a space before a punctuation mark! FIX: The extra spaces will be removed", replaceby: "$1$2"},
	{ re : /([:!?])\b-[0123456789]/mg, msg : "Δεν υπάρχει κενό μετά από σημείο στίξης! ΛΥΣΗ: Θα προστεθεί κενό", msgEn : "No space after a punctuation mark! FIX: A space will be added", replaceby: "$1 "},
	{ re : /([ΕΡΤΥΘΙΟΠΑΣΔΦΓΗΞΚΛΖΧΨΩΒΝΜΈΎΊΌΆΉΏερτυθιοπασδφγηξκλζχψωβνμέύίόάήώς"'])([:!?])([0123456789ΕΡΤΥΘΙΟΠΑΣΔΦΓΗΞΚΛΖΧΨΩΒΝΜΈΎΊΌΆΉΏερτυθιοπασδφγηξκλζχψωβνμέύίόάήώς"'])/mg, msg : "Δεν υπάρχει κενό μετά από σημείο στίξης! ΛΥΣΗ: Θα προστεθεί κενό", msgEn : "No space after a punctuation mark! FIX: A space will be added", replaceby: "$1$2 $3"}, 
// for greek characters (for boundary "\b").
	
	//if (this.Param_Έλεγχος_Κενού_Σε_Διάλογο.Value ==1) {
	//{ re : /^- (\S)/mg, msg : "Υπάρχει κενό μετά από παύλα διαλόγου! ΛΥΣΗ: Θα αφαιρεθεί το κενό μετά //την παύλα.", replaceby: "-$1"}};
	//else{
	//{ re : /^-(\S)/mg, msg : "Δεν υπάρχει κενό πριν από παύλα διαλόγου! ΛΥΣΗ: Θα προστεθεί κενό μετά //την παύλα.", replaceby: "- $1"}};	

	{ re : /''/mg, msg : "Τα εισαγωγικά έχουν δοθεί λανθασμένα! ΛΥΣΗ: Θα αντικατασταθούν με τα σωστά", msgEn : "Wrong quotation marks! FIX: They will be replaced with the correct ones", replaceby: "\""},
	{ re : /([‘’])/mg, msg : "Τα εισαγωγικά έχουν δοθεί λανθασμένα! ΛΥΣΗ: Θα αντικατασταθούν με τα σωστά", msgEn : "Wrong quotation marks! FIX: They will be replaced with the correct ones", replaceby: "\""},
	{ re : /"(\w+)"(\w)/mg, msg : "Δεν υπάρχει κενό μετά από τα εισαγωγικά! ΛΥΣΗ: Θα προστεθεί κενό", msgEn : "No space after the quotation marks! FIX: A space will be added", replaceby: "\"$1\" $2"},
	{ re : /"([ΕΡΤΥΘΙΟΠΑΣΔΦΓΗΞΚΛΖΧΨΩΒΝΜΈΎΊΌΆΉΏερτυθιοπασδφγηξκλζχψωβνμέύίόάήώς]+)"([ΕΡΤΥΘΙΟΠΑΣΔΦΓΗΞΚΛΖΧΨΩΒΝΜΈΎΊΌΆΉΏερτυθιοπασδφγηξκλζχψωβνμέύίόάήώς])/mg, msg : "Δεν υπάρχει κενό μετά από τα εισαγωγικά! ΛΥΣΗ: Θα προστεθεί κενό", msgEn : "No space after the quotation marks! FIX: A space will be added", replaceby: "\"$1\" $2"}, // for greek characters (for alphanumeric "\w").
	{ re : /(\w)"(\w+)"/mg, msg : "Δεν υπάρχει κενό πριν από τα εισαγωγικά! ΛΥΣΗ: Θα προστεθεί κενό", msgEn : "No space before the quotation marks! FIX: A space will be added", replaceby: "$1 \"$2\""},
	{ re : /([ΕΡΤΥΘΙΟΠΑΣΔΦΓΗΞΚΛΖΧΨΩΒΝΜΈΎΊΌΆΉΏερτυθιοπασδφγηξκλζχψωβνμέύίόάήώς])"([ΕΡΤΥΘΙΟΠΑΣΔΦΓΗΞΚΛΖΧΨΩΒΝΜΈΎΊΌΆΉΏερτυθιοπασδφγηξκλζχψωβνμέύίόάήώς]+)"/mg, msg : "Δεν υπάρχει κενό πριν από τα εισαγωγικά! ΛΥΣΗ: Θα προστεθεί κενό", msgEn : "No space before the quotation marks! FIX: A space will be added", replaceby: "$1 \"$2\""}, // for greek characters (for alphanumeric "\w").
	{ re : /^\.\.([^.])/mg, msg : "Έχουν δοθεί δύο τελείες αντί για τρεις για αποσιωπητικά στην αρχή της πρότασης! ΛΥΣΗ: Θα αντικατασταθούν με τρεις τελείες", msgEn : "Two dots instead of three for an ellipsis at the start of the sentence! FIX: They will be replaced with three dots", replaceby: "...$1"},
	{ re : /([^.])\.\.$/mg, msg : "Έχουν δοθεί δύο τελείες αντί για τρεις για αποσιωπητικά στο τέλος της πρότασης! ΛΥΣΗ: Θα αντικατασταθούν με τρεις τελείες", msgEn : "Two dots instead of three for an ellipsis at the end of the sentence! FIX: They will be replaced with three dots", replaceby: "$1..."},
	{ re : /([^.])\.\.([^.])/mg, msg : "Έχουν δοθεί δύο τελείες αντί για τρεις για αποσιωπητικά ενδιάμεσα σε λέξεις! ΛΥΣΗ: Θα αντικατασταθούν με τρεις τελείες", msgEn : "Two dots instead of three for an ellipsis between words! FIX: They will be replaced with three dots", replaceby: "$1...$2"},
	{ re : /\.{4,}/mg, msg : "Έχουν δοθεί παραπάνω από τρεις τελείες για αποσιωπητικά! ΛΥΣΗ: Θα μειωθούν σε τρεις τελείες", msgEn : "More than three dots for an ellipsis! FIX: They will be reduced to three dots", replaceby: '...'},
	//{ re : /(…)/mg, msg : "Τα αποσιωπητικά έχουν δοθεί με τριπλή τελεία (ένας χαρακτήρας)! ΛΥΣΗ: Θα αντικατασταθούν με τρεις τελείες", replaceby: "..."},
	//{ re : /\.\.\./mg, msg : "Τα αποσιωπητικά έχουν δοθεί ως τρεις τελείες! ΛΥΣΗ: Θα αντικατασταθούν με την τριπλή τελεία (ένας χαρακτήρας)", replaceby: "…"},
	{ re : /^$/, msg : "Κενός υπότιτλος! ΛΥΣΗ: Χειροκίνητη διόρθωση", msgEn : "Empty subtitle! FIX: Manual correction"},
	{ re : /(\b[a-z]+)([A-Z])/mg, msg : "Κεφαλαίο γράμμα ενδιάμεσα σε λέξη! ΛΥΣΗ: Χειροκίνητη διόρθωση", msgEn : "Capital letter in the middle of a word! FIX: Manual correction"},
	{ re : /([,]){2,}/mg, msg : "Πολλαπλά συνεχόμενα σημεία στίξεως (κόμμα)! ΛΥΣΗ: Θα αφαιρεθούν τα περιττά", msgEn : "Repeated punctuation marks (comma)! FIX: The extra ones will be removed", replaceby: '$1'},
	{ re : /([:]){2,}/mg, msg : "Πολλαπλά συνεχόμενα σημεία στίξεως (άνω κάτω τελεία)! ΛΥΣΗ: Θα αφαιρεθούν τα περιττά", msgEn : "Repeated punctuation marks (colon)! FIX: The extra ones will be removed", replaceby: '$1'},
	{ re : /([!]){2,}/mg, msg : "Πολλαπλά συνεχόμενα σημεία στίξεως (θαυμαστικό)! ΛΥΣΗ: Θα αφαιρεθούν τα περιττά", msgEn : "Repeated punctuation marks (exclamation mark)! FIX: The extra ones will be removed", replaceby: '$1'},
	{ re : /(["]){2,}/mg, msg : "Πολλαπλά συνεχόμενα σημεία στίξεως (εισαγωγικά)! ΛΥΣΗ: Θα αφαιρεθούν τα περιττά", msgEn : "Repeated punctuation marks (quotation marks)! FIX: The extra ones will be removed", replaceby: '$1'},
	{ re : /([']){3,}/mg, msg : "Πολλαπλοί συνεχόμενοι απόστροφοι! ΛΥΣΗ: Θα αφαιρεθούν τα περιττά", msgEn : "Repeated apostrophes! FIX: The extra ones will be removed", replaceby: '$1'},
	{ re : /[,;?!@*\(]\.\.\./mg, msg : "Χαρακτήρας που δεν προτείνεται μαζί με αποσιωπητικά! ΛΥΣΗ: Θα αφαιρεθεί ο χαρακτήρας πριν τις τρεις τελείες", msgEn : "Character not recommended together with an ellipsis! FIX: The character before the three dots will be removed", replaceby: "..."},
	//{ re : /[,!@*\(-]\…/mg, msg : "Χαρακτήρας που δεν προτείνεται μαζί με αποσιωπητικά! ΛΥΣΗ: Θα αφαιρεθεί ο χαρακτήρας πριν τις τρεις τελείες", replaceby: "…"},

	//{ re : /([ =#0123456789<>abcdefghijklmnopqrstuvwxyzQWERTYUIOPASDFGHJKLZXCVBNMΕΡΤΥΘΙΟΠΑΣΔΦΓΗΞΚΛΖΧΨΩΒΝΜΈΎΊΌΆΉΏερτυθιοπασδφγηξκλζχψωβνμέύίόάήώς"'])([</infotb])([>'-\(\)])$/g, msg : "Λείπει στίξη στο τέλος της πρότασης! ΛΥΣΗ: Χειροκίνητη διόρθωση" },

	// Greek errors
	{ re : /(\s[ερτυθιοπασδφγηξκλζχψωβνμέύίόάήώς]+)([ΕΡΤΥΘΙΟΠΑΣΔΦΓΗΞΚΛΖΧΨΩΒΝΜΈΎΊΌΆΉΏ])/mg, msg : "Κεφαλαίο γράμμα ενδιάμεσα σε λέξη! ΛΥΣΗ: Χειροκίνητη διόρθωση", msgEn : "Capital letter in the middle of a word! FIX: Manual correction"},
	{ re : /[ΕΡΤΥΘΙΟΠΑΣΔΦΓΗΞΚΛΖΧΨΩΒΝΜΈΎΊΌΆΉΏ]{2,}[ερτυθιοπασδφγηξκλζχψωβνμέύίόάήώς]{2,}/mg, msg : "Υπάρχουν περιττά κεφαλαία γράμματα! ΛΥΣΗ: Χειροκίνητη διόρθωση", msgEn : "Unnecessary capital letters! FIX: Manual correction"},
	{ re : /[?]+/mg, msg : "Λατινικό ερωτηματικό! ΛΥΣΗ: Θα αντικατασταθεί με ελληνικό", msgEn : "Latin question mark! FIX: It will be replaced with the Greek one (;)", replaceby: ";"},
	{ re : /([όοΌΟ],)\s(τι)([\s])/mg, msg : "Στο 'ό, τι' υπάρχει κενό! ΛΥΣΗ: Θα αφαιρεθεί το κενό", msgEn : "Greek 'ό, τι' is written with a space! FIX: The space will be removed", replaceby: "$1$2$3"},
	{ re : /([\s])οτι([\s.,!])/mg, msg : "Δεν υπάρχει τόνος στο 'ότι'! ΛΥΣΗ: Θα προστεθεί τόνος", msgEn : "Greek 'ότι' has no accent! FIX: The accent will be added", replaceby: "$1ότι$2"},
	//{ re : /^-\s[qwertyuiopasdfghjklzxcvbnmερτυθιοπασδφγηξκλζχψωβνμέύίόάήώς]/g, msg : "Ο διάλογος ξεκινάει με πεζό γράμμα αντί για κεφαλαίο! ΛΥΣΗ: Χειροκίνητη διόρθωση"},
	//{ re : /^[qwertyuiopasdfghjklzxcvbnmερτυθιοπασδφγηξκλζχψωβνμέύίόάήώς]/g, msg : "Η πρόταση ξεκινάει με πεζό γράμμα αντί για κεφαλαίο! ΛΥΣΗ: Χειροκίνητη διόρθωση"},
	
	//{ re : /[qwertyuiopasdfghjklzxcvbnmςερτυθιοπασδφγηξκλζχψωβνμάέύίόάήώς"'-\(\)]$/g, msg : "Λείπει στίξη στο τέλος της πρότασης! ΛΥΣΗ: Χειροκίνητη διόρθωση" },
	
	{ re : /(\w)'(\w)/mg, msg : "Δεν υπάρχει κενό μετά ή πριν από απόστροφο! ΛΥΣΗ: Θα προστεθεί κενό πριν από την απόστροφο", msgEn : "No space before or after an apostrophe! FIX: A space will be added before the apostrophe", replaceby: "$1 '$2"},
	{ re : /([ΕΡΤΥΘΙΟΠΑΣΔΦΓΗΞΚΛΖΧΨΩΒΝΜΈΎΊΌΆΉΏερτυθιοπασδφγηξκλζχψωβνμέύίόάήώς])'([ΕΡΤΥΘΙΟΠΑΣΔΦΓΗΞΚΛΖΧΨΩΒΝΜΈΎΊΌΆΉΏερτυθιοπασδφγηξκλζχψωβνμέύίόάήώς])/mg, msg : "Δεν υπάρχει κενό μετά ή πριν από απόστροφο! ΛΥΣΗ: Θα προστεθεί κενό πριν από την απόστροφο", msgEn : "No space before or after an apostrophe! FIX: A space will be added before the apostrophe", replaceby: "$1 '$2"}, // for greek characters (for alphanumeric "\w").
	
	{ re : /([,])\b-[0123456789]/mg, msg : "Δεν υπάρχει κενό μετά από κόμμα! ΛΥΣΗ: Θα προστεθεί κενό", msgEn : "No space after a comma! FIX: A space will be added", replaceby: "$1 "},
	{ re : /((?![\s".][όο])([ΕΡΤΥΘΙΟΠΑΣΔΦΓΗΞΚΛΖΧΨΩΒΝΜΈΎΊΌΆΉΏερτυθιοπασδφγηξκλζχψωβνμέύίόάήώς"'])([,])(?!τι[\s".])(?!τιδήποτε[\s".])([0123456789ΕΡΤΥΘΙΟΠΑΣΔΦΓΗΞΚΛΖΧΨΩΒΝΜΈΎΊΌΆΉΏερτυθιοπασδφγηξκλζχψωβνμέύίόάήώς"']))/mg, msg : "Δεν υπάρχει κενό μετά από κόμμα! ΛΥΣΗ: Θα προστεθεί κενό", msgEn : "No space after a comma! FIX: A space will be added", replaceby: "$2$3 $4"}, // for greek characters (for boundary "\b").
	
	//{ re : /([.])\b-[0123456789]/mg, msg : "Δεν υπάρχει κενό μετά από τελεία! ΛΥΣΗ: Θα προστεθεί κενό", replaceby: "$1 "},
	{ re : /(?![\s.QWERTYUIOPASDFGHJKLZXCVBNM][QWERTYUIOPASDFGHJKLZXCVBNM])(\w)([.])(?![QWERTYUIOPASDFGHJKLZXCVBNM][\s.QWERTYUIOPASDFGHJKLZXCVBNM])(\w)-[0123456789]/mg, msg : "Δεν υπάρχει κενό μετά από τελεία! ΛΥΣΗ: Θα προστεθεί κενό", msgEn : "No space after a full stop! FIX: A space will be added", replaceby: "$1$2 $3"},
	{ re : /(?![\s.ΕΡΤΥΘΙΟΠΑΣΔΦΓΗΞΚΛΖΧΨΩΒΝΜ][ΕΡΤΥΘΙΟΠΑΣΔΦΓΗΞΚΛΖΧΨΩΒΝΜ])(["ΕΡΤΥΘΙΟΠΑΣΔΦΓΗΞΚΛΖΧΨΩΒΝΜΌΆΉΏερτυθιοπασδφγηξκλζχψωβνμέύίόάήώς])([.])(?![ΕΡΤΥΘΙΟΠΑΣΔΦΓΗΞΚΛΖΧΨΩΒΝΜ][\s.ΕΡΤΥΘΙΟΠΑΣΔΦΓΗΞΚΛΖΧΨΩΒΝΜ])([\"0123456789ΕΡΤΥΘΙΟΠΑΣΔΦΓΗΞΚΛΖΧΨΩΒΝΜΌΆΉΏερτυθιοπασδφγηξκλζχψωβνμέύίόάήώς])/mg, msg : "Δεν υπάρχει κενό μετά από τελεία! ΛΥΣΗ: Θα προστεθεί κενό", msgEn : "No space after a full stop! FIX: A space will be added", replaceby: "$1$2 $3"}
	
  ),
  
  //ParamCheckBlancEnd
  //{ re : /[qwertyuiopasdfghjklzxcvbnmςερτυθιοπασδφγηξκλζχψωβνμάέύίόάήώς"'-\(\)]$/g, msg : "Λείπει στίξη στο τέλος της πρότασης! ΛΥΣΗ: Χειροκίνητη διόρθωση" },
  msg1 : "Η πρόταση ξεκινάει με πεζό γράμμα αντί για κεφαλαίο! ΛΥΣΗ: Θα αντικατασταθεί με κεφαλαίο",
  msg1_en : "The sentence starts with a lowercase letter instead of a capital! FIX: It will be replaced with a capital",
  msg1_1 : "Η πρόταση ξεκινάει με κεφαλαίο γράμμα αντί για πεζό! ΛΥΣΗ: Θα αντικατασταθεί με πεζό",
  msg1_1_en : "The sentence starts with a capital letter instead of a lowercase one! FIX: It will be replaced with a lowercase letter",
  msg2 : "Η πρόταση τελειώνει με κόμμα! ΛΥΣΗ: Θα αντικατασταθεί με αποσιωπητικά ή τελεία, ανάλογα με τον επόμενο υπότιτλο",
  msg2_en : "The sentence ends with a comma! FIX: It will be replaced with an ellipsis or a full stop, depending on the next subtitle",
  msg2_1 : "Ο 1ος διάλογος τελειώνει με κόμμα! ΛΥΣΗ: Θα αντικατασταθεί με τελεία",
  msg2_1_en : "The 1st dialogue line ends with a comma! FIX: It will be replaced with a full stop",
  msg3 : "Δεν υπάρχει κενό μετά από παύλα διαλόγου! ΛΥΣΗ: Θα προστεθεί κενό μετά την παύλα.",
  msg3_en : "No space after the dialogue dash! FIX: A space will be added after the dash.",
  msg4 : "Υπάρχει κενό μετά από παύλα διαλόγου! ΛΥΣΗ: Θα αφαιρεθεί το κενό μετά την παύλα.",
  msg4_en : "There is a space after the dialogue dash! FIX: The space after the dash will be removed.",
  msg5 : "Ο διάλογος ξεκινάει με πεζό γράμμα αντί για κεφαλαίο! ΛΥΣΗ: Θα αντικατασταθεί με κεφαλαίο",
  msg5_en : "The dialogue line starts with a lowercase letter instead of a capital! FIX: It will be replaced with a capital",
  msg5_1 : "Ο διάλογος ξεκινάει με κεφαλαίο γράμμα αντί για πεζό! ΛΥΣΗ: Θα αντικατασταθεί με πεζό",
  msg5_1_en : "The dialogue line starts with a capital letter instead of a lowercase one! FIX: It will be replaced with a lowercase letter",
  msg5_2 : "Ο 2ος διάλογος ξεκινάει με πεζό γράμμα αντί για κεφαλαίο! ΛΥΣΗ: Θα αντικατασταθεί με κεφαλαίο",
  msg5_2_en : "The 2nd dialogue line starts with a lowercase letter instead of a capital! FIX: It will be replaced with a capital",
  msg6 : "Λείπει στίξη στο τέλος της πρότασης! ΛΥΣΗ: Θα προστεθούν αποσιωπητικά ή τελεία, ανάλογα με τον επόμενο υπότιτλο",
  msg6_en : "Missing punctuation at the end of the sentence! FIX: An ellipsis or a full stop will be added, depending on the next subtitle",
  msg6_1 : "Λείπει στίξη στο τέλος του 1ου διαλόγου! ΛΥΣΗ: Θα προστεθεί τελεία",
  msg6_1_en : "Missing punctuation at the end of the 1st dialogue line! FIX: A full stop will be added",
  
  // [ΝΕΟ] Μηνύματα για τους πρόσθετους ελέγχους (μήκος γραμμής / εισαγωγικά)
  msg7 : "Η γραμμή ξεπερνάει το όριο χαρακτήρων! ΛΥΣΗ: Χειροκίνητη διόρθωση (συντομεύστε ή σπάστε τη φράση)",
  msg7_en : "The line exceeds the character limit! FIX: Manual correction (shorten or split the phrase)",
  msg8 : "Ο υπότιτλος έχει πάνω από 2 σειρές! ΛΥΣΗ: Χειροκίνητη διόρθωση",
  msg8_en : "The subtitle has more than 2 lines! FIX: Manual correction",
  msg9 : "Ασύμφωνος (μονός) αριθμός εισαγωγικών (\")! ΛΥΣΗ: Χειροκίνητη διόρθωση",
  msg9_en : "Unbalanced (odd) number of quotation marks (\")! FIX: Manual correction",
  
  
  // Message language: English only when the project's target language is
  // clearly one of the other supported languages. Anything else (Greek,
  // empty, unreadable or unexpected value) keeps the Greek messages.
  IsGreek : function() {
    var lang = '';
    try {
      lang = String(VSSCore.GetTargetLanguage()).replace(/^\s+|\s+$/g, '').toUpperCase();
    } catch (e) {
      return true;
    }
    var others = ['EN', 'DE', 'IT', 'ES', 'FR', 'PT', 'NL', 'TR', 'RO', 'PL', 'RU'];
    for (var i = 0; i < others.length; i++) {
      if (lang == others[i]) {
        return false;
      }
    }
    return true;
  },

  // msgN in the right language (msgN_en for non-Greek languages).
  Msg : function(name) {
    if (this.IsGreek() || this[name + '_en'] === undefined) {
      return this[name];
    }
    return this[name + '_en'];
  },

  // A rule's message in the right language (msgEn for non-Greek languages).
  RuleMsg : function(rule) {
    if (this.IsGreek() || rule.msgEn === undefined) {
      return rule.msg;
    }
    return rule.msgEn;
  },

  HasError : function(CurrentSub, PreviousSub, NextSub) {
	  
	var SubText = CurrentSub.Text;

		// [ΝΕΟ] Έλεγχος μήκους γραμμής (χωρίς να μετράει τα tags μορφοποίησης <i>, <font ...> κ.λπ.)
		// και έλεγχος αριθμού σειρών. Καθαρά ελέγχονται με βάση κείμενο, όχι χρόνους.
		if (this.ParamCheckLineLength.Value == 1) {
			var qc_lines = SubText.split(/\r?\n/);
			if (qc_lines.length > 2) {
				return this.Msg('msg8');
			}
			for (var qc_i = 0; qc_i < qc_lines.length; qc_i++) {
				var qc_clean = qc_lines[qc_i].replace(/<[^>]+>/g, '').replace(/\{[^}]*\}/g, '');
				if (qc_clean.length > this.ParamMaxCharsPerLine.Value) {
					return this.Msg('msg7');
				}
			}
		}

		// [ΝΕΟ] Έλεγχος ισορροπίας εισαγωγικών (πρέπει να ανοίγουν και να κλείνουν μέσα στον ίδιο υπότιτλο)
		if (this.ParamCheckQuoteBalance.Value == 1) {
			var qc_quotes = SubText.match(/"/g);
			if (qc_quotes != null && (qc_quotes.length % 2) !== 0) {
				return this.Msg('msg9');
			}
		}

		//\{\\*an*\d{1,2}\}
		//qwertyuiopasdfghjklzxcvbnmερτυθιοπασδφγηξκλζχψωβνμέύίόάήώς
		if(SubText.match(/^[a-zα-ωέύίόάήώ]/g) || SubText.match(/^<+[<>a-zA-Z"#= 0123456789]+>[a-zα-ωέύίόάήώ]/g)
			|| SubText.match(/^\{\\*an*\d{1,2}\}+[a-zα-ωέύίόάήώ]/g)
			|| SubText.match(/^\{\\*an*\d{1,2}\}<+[<>a-zA-Z"#= 0123456789]+>[a-zα-ωέύίόάήώ]/g)
			|| SubText.match(/^<+[<>a-zA-Z"#= 0123456789]+>\{\\*an*\d{1,2}\}+[a-zα-ωέύίόάήώ]/g)){
		   if(PreviousSub != null && (PreviousSub.Text.match(/[A-ZΑ-Ωa-zα-ωέύίόάήώςΆΈΊΌΎΏΉ0123456789"</>a-z][?:!;.]$/g)
				|| PreviousSub.Text.match(/[A-ZΑ-Ωa-zα-ωέύίόάήώςΆΈΊΌΎΏΉ0123456789"][?:!;.</>a-z]$/g))
				&& ! PreviousSub.Text.match(/\.{3}<+[</>a-z]+>$/g)
				&& ! PreviousSub.Text.match(/[A-ZΑ-Ωa-zα-ωέύίόάήώςΆΈΊΌΎΏΉ0123456789"]<+[</>a-z]+>$/g)){
				return (this.SubText)  ? '' : this.Msg('msg1');
			}
			else if (PreviousSub == null) {
				return (this.SubText)  ? '' : this.Msg('msg1');
			}
		}
		
		//QWERTYUIOPASDFGHJKLZXCVBNMΕΡΤΥΘΙΟΠΑΣΔΦΓΗΞΚΛΖΧΨΩΒΝΜΌΆΉΏ
		if (this.ParamCheckStartWithCapital.Value ==1){
			if(SubText.match(/^[A-ZΑ-ΩΆΈΊΌΎΏΉ]/g) || SubText.match(/^<+[<>a-zA-Z"#= 0123456789]+>[A-ZΑ-ΩΆΈΊΌΎΏΉ]/g)
				|| SubText.match(/^\{\\*an*\d{1,2}\}+[A-ZΑ-ΩΆΈΊΌΎΏΉ]/g)
				|| SubText.match(/^\{\\*an*\d{1,2}\}<+[<>a-zA-Z"#= 0123456789]+>[A-ZΑ-ΩΆΈΊΌΎΏΉ]/g)
				|| SubText.match(/^<+[<>a-zA-Z"#= 0123456789]+>\{\\*an*\d{1,2}\}+[A-ZΑ-ΩΆΈΊΌΎΏΉ]/g)){
				if(PreviousSub != null && (PreviousSub.Text.match(/\.{3}$/g)
					|| PreviousSub.Text.match(/\.{3}<+[<>/a-z]+>$/g))){
					return (this.SubText)  ? '' : this.Msg('msg1_1');
				}
			}
		}
		
		if(SubText.match(/^[A-ZΑ-ΩΆΈΊΌΎΏΉ]/g) || SubText.match(/^<+[<>a-zA-Z"#= 0123456789]+>[A-ZΑ-ΩΆΈΊΌΎΏΉ]/g)
				|| SubText.match(/^\{\\*an*\d{1,2}\}+[A-ZΑ-ΩΆΈΊΌΎΏΉ]/g)
				|| SubText.match(/^\{\\*an*\d{1,2}\}<+[<>a-zA-Z"#= 0123456789]+>[A-ZΑ-ΩΆΈΊΌΎΏΉ]/g)
				|| SubText.match(/^<+[<>a-zA-Z"#= 0123456789]+>\{\\*an*\d{1,2}\}+[A-ZΑ-ΩΆΈΊΌΎΏΉ]/g)){
				if(PreviousSub != null && (PreviousSub.Text.match(/,$/g)
					|| PreviousSub.Text.match(/,<+[/a-z]+>$/g)
					|| PreviousSub.Text.match(/[A-ZΑ-Ωa-zα-ωέύίόάήώςΆΈΊΌΎΏΉ0123456789"]$/g)
					|| PreviousSub.Text.match(/[A-ZΑ-Ωa-zα-ωέύίόάήώςΆΈΊΌΎΏΉ0123456789"]<+[</>a-z]+>$/g))
					&& ! (PreviousSub.Text.match(/[A-ZΑ-ΩΆΈΊΌΎΏΉ][A-ZΑ-ΩΆΈΊΌΎΏΉ]$/g)
							|| PreviousSub.Text.match(/[A-ZΑ-ΩΆΈΊΌΎΏΉΫΪ][A-ZΑ-ΩΆΈΊΌΎΏΉ]<+[</>a-z]+>$/g))
					&& ! (PreviousSub.Text.match(/^<i>[A-ZΑ-ΩΆΈΊΌΎΏΉ"]/g) && PreviousSub.Text.match(/\n[A-ZΑ-ΩΆΈΊΌΎΏΉ]/g)
					&& PreviousSub.Text.match(/[A-ZΑ-Ωa-zα-ωΆΈΊΌΎΏΉέύίόάήώς>0123456789"]$/m) && PreviousSub.Text.match(/[</i>]$/g))
					&& ! (PreviousSub.Text.match(/\.{3}$/g) || PreviousSub.Text.match(/\.{3}<+[<>/a-z]+>$/g))){
					return (this.SubText)  ? '' : this.Msg('msg1_1');
				}
		}
				
		if (this.ParamCheckBlancEnd.Value ==1) {
			if((SubText.match(/[A-ZΑ-Ωa-zα-ωέύίόάήώςΆΈΊΌΎΏΉ0123456789"]$/g)
				|| SubText.match(/[A-ZΑ-Ωa-zα-ωέύίόάήώςΆΈΊΌΎΏΉ0123456789"]<+[</>a-z]+>$/g))
				&& ! SubText.match(/[A-ZΑ-ΩΆΈΊΌΎΏΉ0123456789ΪΫ][A-ZΑ-ΩΆΈΊΌΎΏΉ0123456789ΪΫ]$/g)
				&& ! SubText.match(/[?,:!;.]<[<>/a-z]>$/g)
				&& ! SubText.match(/\.{3}"$/g) && ! SubText.match(/\."$/g)
				&& ! (SubText.match(/^<i>[A-ZΑ-ΩΆΈΊΌΎΏΉ"]/g) && SubText.match(/\n[A-ZΑ-ΩΆΈΊΌΎΏΉ]/g)
				&& SubText.match(/[A-ZΑ-Ωa-zα-ωΆΈΊΌΎΏΉέύίόάήώς>0123456789"]$/m) && SubText.match(/[</i>]$/g))){
						return (this.SubText)  ? '' : this.Msg('msg6');	
			}
		}
		
		if (this.ParamCheckLastCharComma.Value ==1) {
			if(SubText.match(/,$/g) || SubText.match(/,<+[<>/a-z]+>$/g)){
				return (this.SubText)  ? '' : this.Msg('msg2');	
			}
		}
		
		if (this.ParamCheckSpaceAfterDash.Value ==1) {
			if((SubText.match(/^- (\S)/g) || SubText.match(/^<+[<>a-zA-Z"#= 0123456789]+>- (\S)/g)
				|| SubText.match(/^-<+[<>a-zA-Z"#= 0123456789]+> (\S)/g)
				|| SubText.match(/^- <+[<>a-zA-Z"#= 0123456789]+>(\S)/g)
				|| SubText.match(/^\{\\*an*\d{1,2}\}- (\S)/g) || SubText.match(/^\{\\*an*\d{1,2}\}<+[<>a-zA-Z"#= 0123456789]+>- (\S)/g)
				|| SubText.match(/^<+[<>a-zA-Z"#= 0123456789]+>\{\\*an*\d{1,2}\}- (\S)/g)
				|| SubText.match(/^\{\\*an*\d{1,2}\}-<+[<>a-zA-Z"#= 0123456789]+> (\S)/g)
				|| SubText.match(/^\{\\*an*\d{1,2}\}- <+[<>a-zA-Z"#= 0123456789]+>(\S)/g))
				&& (SubText.match(/\n- (\S)/g) || SubText.match(/\n<+[<>a-zA-Z"#= 0123456789]+>- (\S)/g)
				|| SubText.match(/\n-<+[<>a-zA-Z"#= 0123456789]+> (\S)/g) || SubText.match(/\n- <+[<>a-zA-Z"#= 0123456789]+>(\S)/g))
				&& (SubText.match(/,$/m) || SubText.match(/,<+[<>/a-z]+>$/m))){
				return (this.SubText)  ? '' : this.Msg('msg2_1');	
			}
		}
		else{
			if((SubText.match(/^-(\S)/g) || SubText.match(/^<+[<>a-zA-Z"#= 0123456789]+>-(\S)/g)
				|| SubText.match(/^-<+[<>a-zA-Z"#= 0123456789]+>(\S)/g)
				|| SubText.match(/^\{\\*an*\d{1,2}\}-(\S)/g) || SubText.match(/^\{\\*an*\d{1,2}\}<+[<>a-zA-Z"#= 0123456789]+>-(\S)/g)
				|| SubText.match(/^<+[<>a-zA-Z"#= 0123456789]+>\{\\*an*\d{1,2}\}-(\S)/g)
				|| SubText.match(/^\{\\*an*\d{1,2}\}-<+[<>a-zA-Z"#= 0123456789]+>(\S)/g))
				&& (SubText.match(/\n-(\S)/g) || SubText.match(/\n<+[<>a-zA-Z"#= 0123456789]+>-(\S)/g))
				&& (SubText.match(/,$/m) || SubText.match(/,<+[<>/a-z]+>$/m))){
				return (this.SubText)  ? '' : this.Msg('msg2_1');	
			}
		}
		//<+[<>a-zA-Z"#= 0123456789]+>
		//<+[</>a-z]+>
		
		if(SubText.match(/^-/mg) || SubText.match(/^<+[<>a-zA-Z"#= 0123456789]+>-/mg)
			|| SubText.match(/^\{\\*an*\d{1,2}\}-/mg) || SubText.match(/^\{\\*an*\d{1,2}\}<+[<>a-zA-Z"#= 0123456789]+>-/mg)
			|| SubText.match(/^<+[<>a-zA-Z"#= 0123456789]+>\{\\*an*\d{1,2}\}-/mg)){
			if (this.ParamCheckSpaceAfterDash.Value ==1) {
				if(SubText.match(/^-(\S)/mg) || SubText.match(/^-<+[<>a-zA-Z"#= 0123456789]+>(\S)/mg)
					|| SubText.match(/^<+[<>a-zA-Z"#= 0123456789]+>-(\S)/mg)
					|| SubText.match(/^\{\\*an*\d{1,2}\}-(\S)/mg) || SubText.match(/^\{\\*an*\d{1,2}\}-<+[<>a-zA-Z"#= 0123456789]+>(\S)/mg)
					|| SubText.match(/^\{\\*an*\d{1,2}\}<+[<>a-zA-Z"#= 0123456789]+>-(\S)/mg)
					|| SubText.match(/^<+[<>a-zA-Z"#= 0123456789]+>\{\\*an*\d{1,2}\}-(\S)/mg)){
					return (this.SubText)  ? '' : this.Msg('msg3');
				}
			}
			else{
				if(SubText.match(/^- (\S)/mg) || SubText.match(/^- <+[<>a-zA-Z"#= 0123456789]+>(\S)/mg)
					|| SubText.match(/^<+[<>a-zA-Z"#= 0123456789]+>- (\S)/mg)
					|| SubText.match(/^-<+[<>a-zA-Z"#= 0123456789]+> (\S)/mg)
					|| SubText.match(/^\{\\*an*\d{1,2}\}- (\S)/mg) || SubText.match(/^\{\\*an*\d{1,2}\}- <+[<>a-zA-Z"#= 0123456789]+>(\S)/mg)
					|| SubText.match(/^\{\\*an*\d{1,2}\}<+[<>a-zA-Z"#= 0123456789]+>- (\S)/mg)
					|| SubText.match(/^<+[<>a-zA-Z"#= 0123456789]+>\{\\*an*\d{1,2}\}- (\S)/mg)
					|| SubText.match(/^\{\\*an*\d{1,2}\}-<+[<>a-zA-Z"#= 0123456789]+> (\S)/mg)){
					return (this.SubText)  ? '' : this.Msg('msg4');
				}
			}	
		}
				
		if (this.ParamCheckSpaceAfterDash.Value ==1) {
			if((SubText.match(/^- /g) || SubText.match(/^<+[<>a-zA-Z"#= 0123456789]+>- /g)
				|| SubText.match(/^-<+[<>a-zA-Z"#= 0123456789]+> /g)
				|| SubText.match(/^- <+[<>a-zA-Z"#= 0123456789]+>/g)
				|| SubText.match(/^\{\\*an*\d{1,2}\}- /g) || SubText.match(/^\{\\*an*\d{1,2}\}<+[<>a-zA-Z"#= 0123456789]+>- /g)
				|| SubText.match(/^<+[<>a-zA-Z"#= 0123456789]+>\{\\*an*\d{1,2}\}- /g)
				|| SubText.match(/^\{\\*an*\d{1,2}\}-<+[<>a-zA-Z"#= 0123456789]+> /g)
				|| SubText.match(/^\{\\*an*\d{1,2}\}- <+[<>a-zA-Z"#= 0123456789]+>/g))
				&& (SubText.match(/\n- /g) || SubText.match(/\n<+[<>a-zA-Z"#= 0123456789]+>- /g)
				|| SubText.match(/\n-<+[<>a-zA-Z"#= 0123456789]+> /g))
				&& (SubText.match(/[A-ZΑ-Ωa-zα-ωΆΈΊΌΎΏΉέύίόάήώς0123456789"]$/m)
				|| SubText.match(/[A-ZΑ-Ωa-zα-ωΆΈΊΌΎΏΉέύίόάήώς0123456789"]<+[<>/a-z]+>$/m))){
							return (this.SubText)  ? '' : this.Msg('msg6_1');	
			}
		}	
		else{
			if((SubText.match(/^-/g) || SubText.match(/^<+[<>a-zA-Z"#= 0123456789]+>-/g)
				|| SubText.match(/^-<+[<>a-zA-Z"#= 0123456789]+>/g)
				|| SubText.match(/^\{\\*an*\d{1,2}\}-/g) || SubText.match(/^\{\\*an*\d{1,2}\}<+[<>a-zA-Z"#= 0123456789]+>-/g)
				|| SubText.match(/^<+[<>a-zA-Z"#= 0123456789]+>\{\\*an*\d{1,2}\}-/g)
				|| SubText.match(/^\{\\*an*\d{1,2}\}-<+[<>a-zA-Z"#= 0123456789]+>/g))
				&& (SubText.match(/\n-/g) || SubText.match(/\n<+[<>a-zA-Z"#= 0123456789]+>-/g))
				&& (SubText.match(/[A-ZΑ-Ωa-zα-ωΆΈΊΌΎΏΉέύίόάήώς0123456789"]$/m)
				|| SubText.match(/[A-ZΑ-Ωa-zα-ωΆΈΊΌΎΏΉέύίόάήώς0123456789"]<+[<>/a-z]+>$/m))){
							return (this.SubText)  ? '' : this.Msg('msg6_1');	
			}
		}	
				
				
		if (this.ParamCheckSpaceAfterDash.Value ==1) {
			if(SubText.match(/\n- [a-zα-ωέύίόάήώ]/g)
				|| SubText.match(/\n- <+[<>a-zA-Z"#= 0123456789]+>[a-zα-ωέύίόάήώς]/g)
				|| SubText.match(/\n<+[<>a-zA-Z"#= 0123456789]+>- [a-zα-ωέύίόάήώς]/g)
				|| SubText.match(/\n-<+[<>a-zA-Z"#= 0123456789]+> [a-zα-ωέύίόάήώς]/g)){
				return (this.SubText)  ? '' : this.Msg('msg5_2');
				}
			}
		else{   
			if(SubText.match(/\n-[a-zα-ωέύίόάήώ]/g)
					|| SubText.match(/\n-<+[<>a-zA-Z"#= 0123456789]+>[a-zα-ωέύίόάήώς]/g)
					|| SubText.match(/\n<+[<>a-zA-Z"#= 0123456789]+>-[a-zα-ωέύίόάήώς]/g)){
				return (this.SubText)  ? '' : this.Msg('msg5_2');
			}
		}
		
		if (this.ParamCheckSpaceAfterDash.Value ==1) {
			if(SubText.match(/^- [a-zα-ωέύίόάήώς]/mg)
					|| SubText.match(/^- <+[<>a-zA-Z"#= 0123456789]+>[a-zα-ωέύίόάήώς]/mg)
					|| SubText.match(/^<+[<>a-zA-Z"#= 0123456789]+>- [a-zα-ωέύίόάήώς]/mg)
					|| SubText.match(/^-<+[<>a-zA-Z"#= 0123456789]+> [a-zα-ωέύίόάήώς]/mg)
					|| SubText.match(/^\{\\*an*\d{1,2}\}- [a-zα-ωέύίόάήώς]/mg)
					|| SubText.match(/^\{\\*an*\d{1,2}\}- <+[<>a-zA-Z"#= 0123456789]+>[a-zα-ωέύίόάήώς]/mg)
					|| SubText.match(/^\{\\*an*\d{1,2}\}<+[<>a-zA-Z"#= 0123456789]+>- [a-zα-ωέύίόάήώς]/mg)
					|| SubText.match(/^<+[<>a-zA-Z"#= 0123456789]+>\{\\*an*\d{1,2}\}- [a-zα-ωέύίόάήώς]/mg)
					|| SubText.match(/^\{\\*an*\d{1,2}\}-<+[<>a-zA-Z"#= 0123456789]+> [a-zα-ωέύίόάήώς]/mg)){
				if(PreviousSub != null && (PreviousSub.Text.match(/[A-ZΑ-Ωa-zα-ωέύίόάήώςΆΈΊΌΎΏΉ0123456789"</>a-z][?:!;.]$/g)
				|| PreviousSub.Text.match(/[A-ZΑ-Ωa-zα-ωέύίόάήώςΆΈΊΌΎΏΉ0123456789"][?:!;.</>a-z]$/g))
				&& ! PreviousSub.Text.match(/\.{3}<+[</>a-z]+>$/g)
				&& ! PreviousSub.Text.match(/[A-ZΑ-Ωa-zα-ωέύίόάήώςΆΈΊΌΎΏΉ0123456789"]<+[</>a-z]+>$/g)){
					return (this.SubText)  ? '' : this.Msg('msg5');
				}
				else if (PreviousSub == null) {
					return (this.SubText)  ? '' : this.Msg('msg5');
				}
			}
		}
		else{   
			if(SubText.match(/^-[a-zα-ωέύίόάήώς]/mg)
					|| SubText.match(/^-<+[<>a-zA-Z"#= 0123456789]+>[a-zα-ωέύίόάήώς]/mg)
					|| SubText.match(/^<+[<>a-zA-Z"#= 0123456789]+>-[a-zα-ωέύίόάήώς]/mg)
					|| SubText.match(/^\{\\*an*\d{1,2}\}-[a-zα-ωέύίόάήώς]/mg)
					|| SubText.match(/^\{\\*an*\d{1,2}\}-<+[<>a-zA-Z"#= 0123456789]+>[a-zα-ωέύίόάήώς]/mg)
					|| SubText.match(/^\{\\*an*\d{1,2}\}<+[<>a-zA-Z"#= 0123456789]+>-[a-zα-ωέύίόάήώς]/mg)
					|| SubText.match(/^<+[<>a-zA-Z"#= 0123456789]+>\{\\*an*\d{1,2}\}-[a-zα-ωέύίόάήώς]/mg)){
				if(PreviousSub != null && (PreviousSub.Text.match(/[A-ZΑ-Ωa-zα-ωέύίόάήώςΆΈΊΌΎΏΉ0123456789"</>a-z][?:!;.]$/g)
				|| PreviousSub.Text.match(/[A-ZΑ-Ωa-zα-ωέύίόάήώςΆΈΊΌΎΏΉ0123456789"][?:!;.</>a-z]$/g))
				&& ! PreviousSub.Text.match(/\.{3}<+[</>a-z]+>$/g)
				&& ! PreviousSub.Text.match(/[A-ZΑ-Ωa-zα-ωέύίόάήώςΆΈΊΌΎΏΉ0123456789"]<+[</>a-z]+>$/g)){
					return (this.SubText)  ? '' : this.Msg('msg5');
				}
				else if (PreviousSub == null) {
					return (this.SubText)  ? '' : this.Msg('msg5');
				}
			}
		}
		
			if (this.ParamCheckSpaceAfterDash.Value ==1) {
				if(SubText.match(/^- [A-ZΑ-ΩΆΈΊΌΎΏΉ]/g) || SubText.match(/^<+[<>a-zA-Z"#= 0123456789]+>- [A-ZΑ-ΩΆΈΊΌΎΏΉ]/g)
					|| SubText.match(/^-<+[<>a-zA-Z"#= 0123456789]+> [A-ZΑ-ΩΆΈΊΌΎΏΉ]/g)
					|| SubText.match(/^- <+[<>a-zA-Z"#= 0123456789]+>[A-ZΑ-ΩΆΈΊΌΎΏΉ]/g)
					|| SubText.match(/^\{\\*an*\d{1,2}\}- [A-ZΑ-ΩΆΈΊΌΎΏΉ]/g)
					|| SubText.match(/^\{\\*an*\d{1,2}\}<+[<>a-zA-Z"#= 0123456789]+>- [A-ZΑ-ΩΆΈΊΌΎΏΉ]/g)
					|| SubText.match(/^<+[<>a-zA-Z"#= 0123456789]+>\{\\*an*\d{1,2}\}- [A-ZΑ-ΩΆΈΊΌΎΏΉ]/g)
					|| SubText.match(/^\{\\*an*\d{1,2}\}-<+[<>a-zA-Z"#= 0123456789]+> [A-ZΑ-ΩΆΈΊΌΎΏΉ]/g)
					|| SubText.match(/^\{\\*an*\d{1,2}\}- <+[<>a-zA-Z"#= 0123456789]+>[A-ZΑ-ΩΆΈΊΌΎΏΉ]/g)){
					if(PreviousSub != null && (PreviousSub.Text.match(/,$/g)
						|| PreviousSub.Text.match(/,<+[/a-z]+>$/g)
						|| PreviousSub.Text.match(/[A-ZΑ-Ωa-zα-ωέύίόάήώςΆΈΊΌΎΏΉ0123456789"]$/g)
						|| PreviousSub.Text.match(/[A-ZΑ-Ωa-zα-ωέύίόάήώςΆΈΊΌΎΏΉ0123456789"]<+[</>a-z]+>$/g))
						&& ! (PreviousSub.Text.match(/[A-ZΑ-ΩΆΈΊΌΎΏΉ][A-ZΑ-ΩΆΈΊΌΎΏΉ]$/g)
							|| PreviousSub.Text.match(/[A-ZΑ-ΩΆΈΊΌΎΏΉΫΪ][A-ZΑ-ΩΆΈΊΌΎΏΉ]<+[</>a-z]+>$/g))
						&& ! (PreviousSub.Text.match(/^<i>[A-ZΑ-ΩΆΈΊΌΎΏΉ]/g) && PreviousSub.Text.match(/\n[A-ZΑ-ΩΆΈΊΌΎΏΉ]/g)
						&& PreviousSub.Text.match(/[A-ZΑ-Ωa-zα-ωΆΈΊΌΎΏΉέύίόάήώς<>/0123456789"]$/m) && PreviousSub.Text.match(/[</i>]$/g))
						&& ! (PreviousSub.Text.match(/\.{3}$/g) || PreviousSub.Text.match(/\.{3}<+[<>/a-z]+>$/g))){
							return (this.SubText)  ? '' : this.Msg('msg5_1');
					}
				}
			}
			else{   
				if(SubText.match(/^-[A-ZΑ-ΩΆΈΊΌΎΏΉ]/g) || SubText.match(/^<+[<>a-zA-Z"#= 0123456789]+>-[A-ZΑ-ΩΆΈΊΌΎΏΉ]/g)
					|| SubText.match(/^-<+[<>a-zA-Z"#= 0123456789]+>[A-ZΑ-ΩΆΈΊΌΎΏΉ]/g)
					|| SubText.match(/^\{\\*an*\d{1,2}\}-[A-ZΑ-ΩΆΈΊΌΎΏΉ]/g)
					|| SubText.match(/^\{\\*an*\d{1,2}\}<+[<>a-zA-Z"#= 0123456789]+>-[A-ZΑ-ΩΆΈΊΌΎΏΉ]/g)
					|| SubText.match(/^<+[<>a-zA-Z"#= 0123456789]+>\{\\*an*\d{1,2}\}-[A-ZΑ-ΩΆΈΊΌΎΏΉ]/g)
					|| SubText.match(/^\{\\*an*\d{1,2}\}-<+[<>a-zA-Z"#= 0123456789]+>[A-ZΑ-ΩΆΈΊΌΎΏΉ]/g)){
					if(PreviousSub != null && (PreviousSub.Text.match(/,$/g)
						|| PreviousSub.Text.match(/,<+[/a-z]+>$/g)
						|| PreviousSub.Text.match(/[A-ZΑ-Ωa-zα-ωέύίόάήώςΆΈΊΌΎΏΉ0123456789"]$/g)
						|| PreviousSub.Text.match(/[A-ZΑ-Ωa-zα-ωέύίόάήώςΆΈΊΌΎΏΉ0123456789"]<+[</>a-z]+>$/g))
						&& ! (PreviousSub.Text.match(/[A-ZΑ-ΩΆΈΊΌΎΏΉ][A-ZΑ-ΩΆΈΊΌΎΏΉ]$/g)
							|| PreviousSub.Text.match(/[A-ZΑ-ΩΆΈΊΌΎΏΉΫΪ][A-ZΑ-ΩΆΈΊΌΎΏΉ]<+[</>a-z]+>$/g))
						&& ! (PreviousSub.Text.match(/^<i>[A-ZΑ-ΩΆΈΊΌΎΏΉ]/g) && PreviousSub.Text.match(/\n[A-ZΑ-ΩΆΈΊΌΎΏΉ]/g)
						&& PreviousSub.Text.match(/[A-ZΑ-Ωa-zα-ωΆΈΊΌΎΏΉέύίόάήώς<>/0123456789"]$/m) && PreviousSub.Text.match(/[</i>]$/g))
						&& ! (PreviousSub.Text.match(/\.{3}$/g) || PreviousSub.Text.match(/\.{3}<+[<>/a-z]+>$/g))){
							return (this.SubText)  ? '' : this.Msg('msg5_1');
					}
				}
			}
		
		//<+[<>a-zA-Z"#= 0123456789]+>
		//<+[</>a-z]+>
		// Fork: a dialogue line (dash) is a new speaker, so a new sentence: it keeps
		// its capital even after an ellipsis ("Εεε..." then "-Τα λέμε" gave "-τα λέμε").
		if (false && this.ParamCheckStartWithCapital.Value ==1) {
			if (this.ParamCheckSpaceAfterDash.Value ==1) {
				if(SubText.match(/^- [A-ZΑ-ΩΆΈΊΌΎΏΉ]/g) || SubText.match(/^<+[<>a-zA-Z"#= 0123456789]+>- [A-ZΑ-ΩΆΈΊΌΎΏΉ]/g)
					|| SubText.match(/^-<+[<>a-zA-Z"#= 0123456789]+> [A-ZΑ-ΩΆΈΊΌΎΏΉ]/g)
					|| SubText.match(/^- <+[<>a-zA-Z"#= 0123456789]+>[A-ZΑ-ΩΆΈΊΌΎΏΉ]/g)
					|| SubText.match(/^\{\\*an*\d{1,2}\}- [A-ZΑ-ΩΆΈΊΌΎΏΉ]/g)
					|| SubText.match(/^\{\\*an*\d{1,2}\}<+[<>a-zA-Z"#= 0123456789]+>- [A-ZΑ-ΩΆΈΊΌΎΏΉ]/g)
					|| SubText.match(/^<+[<>a-zA-Z"#= 0123456789]+>\{\\*an*\d{1,2}\}- [A-ZΑ-ΩΆΈΊΌΎΏΉ]/g)
					|| SubText.match(/^\{\\*an*\d{1,2}\}-<+[<>a-zA-Z"#= 0123456789]+> [A-ZΑ-ΩΆΈΊΌΎΏΉ]/g)
					|| SubText.match(/^\{\\*an*\d{1,2}\}- <+[<>a-zA-Z"#= 0123456789]+>[A-ZΑ-ΩΆΈΊΌΎΏΉ]/g)){
					if(PreviousSub != null && (PreviousSub.Text.match(/\.{3}$/g)
					|| PreviousSub.Text.match(/\.{3}<+[<>/a-z]+>$/g))){
						return (this.SubText)  ? '' : this.Msg('msg5_1');
					}
				}
			}
			else{   
				if(SubText.match(/^-[A-ZΑ-ΩΆΈΊΌΎΏΉ]/g) || SubText.match(/^<+[<>a-zA-Z"#= 0123456789]+>-[A-ZΑ-ΩΆΈΊΌΎΏΉ]/g)
					|| SubText.match(/^-<+[<>a-zA-Z"#= 0123456789]+>[A-ZΑ-ΩΆΈΊΌΎΏΉ]/g)
					|| SubText.match(/^\{\\*an*\d{1,2}\}-[A-ZΑ-ΩΆΈΊΌΎΏΉ]/g)
					|| SubText.match(/^\{\\*an*\d{1,2}\}<+[<>a-zA-Z"#= 0123456789]+>-[A-ZΑ-ΩΆΈΊΌΎΏΉ]/g)
					|| SubText.match(/^<+[<>a-zA-Z"#= 0123456789]+>\{\\*an*\d{1,2}\}-[A-ZΑ-ΩΆΈΊΌΎΏΉ]/g)
					|| SubText.match(/^\{\\*an*\d{1,2}\}-<+[<>a-zA-Z"#= 0123456789]+>[A-ZΑ-ΩΆΈΊΌΎΏΉ]/g)){
					if(PreviousSub != null && (PreviousSub.Text.match(/\.{3}$/g)
					|| PreviousSub.Text.match(/\.{3}<+[<>/a-z]+>$/g))){
						return (this.SubText)  ? '' : this.Msg('msg5_1');
					}
				}
			}
		}
							
	for (var i = 0; i < this.Rules.length; i++) {
		
      if (this.Rules[i].re.test(SubText)) {
		  
        // Reset
        this.Rules[i].re.lastIndex = 0;
				
        // Debug
        if (DebugMode && this.Rules[i].replaceby !== undefined) {
			
          ScriptLog(SubText.replace(this.Rules[i].re, this.Rules[i].replaceby));
          ScriptLog('');
        }
	        return (this.Rules[i].exception) ? '' : this.RuleMsg(this.Rules[i]);
      }
    }
    
    return '';
  },
  
  
  FixError : function(CurrentSub, PreviousSub, NextSub) {
	
	var SubText = CurrentSub.Text;
	

for (var i = 0; i < this.Rules.length; i++) {
		
      if ((this.Rules[i].replaceby !== undefined) && (this.Rules[i].re.test(SubText))) {
		  
        if (this.Rules[i].exception !== true) {
			
          CurrentSub.Text = SubText.replace(this.Rules[i].re, this.Rules[i].replaceby);
        }
		
        // Reset
        this.Rules[i].re.lastIndex = 0;
		
        return;
      }
    }

		if(SubText.match(/^[a-zα-ωέύίόάήώ]/g)){
			if(PreviousSub != null && (PreviousSub.Text.match(/[A-ZΑ-Ωa-zα-ωέύίόάήώςΆΈΊΌΎΏΉ0123456789"</>a-z][?:!;.]$/g)
				|| PreviousSub.Text.match(/[A-ZΑ-Ωa-zα-ωέύίόάήώςΆΈΊΌΎΏΉ0123456789"][?:!;.</>a-z]$/g))
				&& ! PreviousSub.Text.match(/\.{3}<+[</>a-z]+>$/g)
				&& ! PreviousSub.Text.match(/[A-ZΑ-Ωa-zα-ωέύίόάήώςΆΈΊΌΎΏΉ0123456789"]<+[</>a-z]+>$/g)){
				//msg1;
				SubText = SubText.replace((/^[α-ω]/g),function(x){return x.toUpperCase()})
										.replace((/^[a-z]/g),function(x){return x.toUpperCase()})
										.replace((/^[ά]/g),'Ά').replace((/^[έ]/g),'Έ').replace((/^[ό]/g),'Ό')
										.replace((/^[ί]/g),'Ί').replace((/^[ύ]/g),'Ύ').replace((/^[ή]/g),'Ή').replace((/^[ώ]/g),'Ώ');
			}
			else if (PreviousSub == null) {
				SubText = SubText.replace((/^[α-ω]/g),function(x){return x.toUpperCase()})
										.replace((/^[a-z]/g),function(x){return x.toUpperCase()})
										.replace((/^[ά]/g),'Ά').replace((/^[έ]/g),'Έ').replace((/^[ό]/g),'Ό')
										.replace((/^[ί]/g),'Ί').replace((/^[ύ]/g),'Ύ').replace((/^[ή]/g),'Ή').replace((/^[ώ]/g),'Ώ');
			}
		}
		else if(SubText.match(/^\{\\*an*\d{1,2}\}+[a-zα-ωέύίόάήώ]/g)
				|| SubText.match(/^<+[<>a-zA-Z"#= 0123456789]+>\{\\*an*\d{1,2}\}+[a-zα-ωέύίόάήώ]/g)){
			if(PreviousSub != null && (PreviousSub.Text.match(/[A-ZΑ-Ωa-zα-ωέύίόάήώςΆΈΊΌΎΏΉ0123456789"</>a-z][?:!;.]$/g)
				|| PreviousSub.Text.match(/[A-ZΑ-Ωa-zα-ωέύίόάήώςΆΈΊΌΎΏΉ0123456789"][?:!;.</>a-z]$/g))
				&& ! PreviousSub.Text.match(/\.{3}<+[</>a-z]+>$/g)
				&& ! PreviousSub.Text.match(/[A-ZΑ-Ωa-zα-ωέύίόάήώςΆΈΊΌΎΏΉ0123456789"]<+[</>a-z]+>$/g)){
				//msg1;
				SubText = SubText.replace((/\}+[α-ω]/g),function(x){return x.toUpperCase()})
										.replace((/\}+[a-z]/g),function(x){return x.toUpperCase()})
										.replace((/\}+[ά]/g),'}Ά').replace((/\}+[έ]/g),'}Έ').replace((/\}+[ό]/g),'}Ό')
										.replace((/\}+[ί]/g),'}Ί').replace((/\}+[ύ]/g),'}Ύ').replace((/\}+[ή]/g),'}Ή').replace((/\}+[ώ]/g),'}Ώ');
			}
			else if (PreviousSub == null) {
				SubText = SubText.replace((/\}+[α-ω]/g),function(x){return x.toUpperCase()})
										.replace((/\}+[a-z]/g),function(x){return x.toUpperCase()})
										.replace((/\}+[ά]/g),'}Ά').replace((/\}+[έ]/g),'}Έ').replace((/\}+[ό]/g),'}Ό')
										.replace((/\}+[ί]/g),'}Ί').replace((/\}+[ύ]/g),'}Ύ').replace((/\}+[ή]/g),'}Ή').replace((/\}+[ώ]/g),'}Ώ');
			}
		}
		else if(SubText.match(/^<+[<>a-zA-Z"#= 0123456789]+>[a-zα-ωέύίόάήώ]/g)
				|| SubText.match(/^\{\\*an*\d{1,2}\}<+[<>a-zA-Z"#= 0123456789]+>[a-zα-ωέύίόάήώ]/g)){
			if(PreviousSub != null && (PreviousSub.Text.match(/[A-ZΑ-Ωa-zα-ωέύίόάήώςΆΈΊΌΎΏΉ0123456789"</>a-z][?:!;.]$/g)
				|| PreviousSub.Text.match(/[A-ZΑ-Ωa-zα-ωέύίόάήώςΆΈΊΌΎΏΉ0123456789"][?:!;.</>a-z]$/g))
				&& ! PreviousSub.Text.match(/\.{3}<+[</>a-z]+>$/g)
				&& ! PreviousSub.Text.match(/[A-ZΑ-Ωa-zα-ωέύίόάήώςΆΈΊΌΎΏΉ0123456789"]<+[</>a-z]+>$/g)){
					//msg1;
					SubText = SubText.replace((/>[α-ω]/g),function(x){return x.toUpperCase()})
											.replace((/>[a-z]/g),function(x){return x.toUpperCase()})
											.replace((/>[ά]/g),'>Ά').replace((/>[έ]/g),'>Έ').replace((/>[ό]/g),'>Ό')
											.replace((/>[ί]/g),'>Ί').replace((/>[ύ]/g),'>Ύ').replace((/>[ή]/g),'>Ή').replace((/>[ώ]/g),'>Ώ');
											
			}
			else if (PreviousSub == null) {
					SubText = SubText.replace((/>[α-ω]/g),function(x){return x.toUpperCase()})
											.replace((/>[a-z]/g),function(x){return x.toUpperCase()})
											.replace((/>[ά]/g),'>Ά').replace((/>[έ]/g),'>Έ').replace((/>[ό]/g),'>Ό')
											.replace((/>[ί]/g),'>Ί').replace((/>[ύ]/g),'>Ύ').replace((/>[ή]/g),'>Ή').replace((/>[ώ]/g),'>Ώ');
											
			}
		}
		
	
		if(SubText.match(/^[A-ZΑ-ΩΆΈΊΌΎΏΉ]/g)){
			if(PreviousSub != null && (PreviousSub.Text.match(/,$/g)
					|| PreviousSub.Text.match(/,<+[/a-z]+>$/g)
					|| PreviousSub.Text.match(/[A-ZΑ-Ωa-zα-ωέύίόάήώςΆΈΊΌΎΏΉ0123456789"]$/g)
					|| PreviousSub.Text.match(/[A-ZΑ-Ωa-zα-ωέύίόάήώςΆΈΊΌΎΏΉ0123456789"]<+[</>a-z]+>$/g))
					&& ! (PreviousSub.Text.match(/[A-ZΑ-ΩΆΈΊΌΎΏΉ][A-ZΑ-ΩΆΈΊΌΎΏΉ]$/g)
							|| PreviousSub.Text.match(/[A-ZΑ-ΩΆΈΊΌΎΏΉΫΪ][A-ZΑ-ΩΆΈΊΌΎΏΉ]<+[</>a-z]+>$/g))
					&& ! (PreviousSub.Text.match(/^<i>[A-ZΑ-ΩΆΈΊΌΎΏΉ]/g) && PreviousSub.Text.match(/\n[A-ZΑ-ΩΆΈΊΌΎΏΉ]/g)
					&& PreviousSub.Text.match(/[A-ZΑ-Ωa-zα-ωΆΈΊΌΎΏΉέύίόάήώς<>/0123456789"]$/m) && PreviousSub.Text.match(/[</i>]$/g))
					&& ! (PreviousSub.Text.match(/\.{3}$/g) || PreviousSub.Text.match(/\.{3}<+[<>/a-z]+>$/g))){
						//msg1_1;
						SubText = SubText.replace((/^[Α-Ω]/g),function(x){return x.toLowerCase()})
										.replace((/^[A-Z]/g),function(x){return x.toLowerCase()})
										.replace((/^[Έ]/g),'έ').replace((/^[Ή]/g),'ή').replace((/^[Ί]/g),'ί')
										.replace((/^[Ό]/g),'ό').replace((/^[Ύ]/g),'ύ').replace((/^[Ώ]/g),'ώ')
										.replace((/^[Ά]/g),'ά');
			}
		}
		else if(SubText.match(/^\{\\*an*\d{1,2}\}+[A-ZΑ-ΩΆΈΊΌΎΏΉ]/g)
				|| SubText.match(/^<+[<>a-zA-Z"#= 0123456789]+>\{\\*an*\d{1,2}\}+[A-ZΑ-ΩΆΈΊΌΎΏΉ]/g)){
			if(PreviousSub != null && (PreviousSub.Text.match(/,$/g)
					|| PreviousSub.Text.match(/,<+[/a-z]+>$/g)
					|| PreviousSub.Text.match(/[A-ZΑ-Ωa-zα-ωέύίόάήώςΆΈΊΌΎΏΉ0123456789"]$/g)
					|| PreviousSub.Text.match(/[A-ZΑ-Ωa-zα-ωέύίόάήώςΆΈΊΌΎΏΉ0123456789"]<+[</>a-z]+>$/g))
					&& ! (PreviousSub.Text.match(/[A-ZΑ-ΩΆΈΊΌΎΏΉ][A-ZΑ-ΩΆΈΊΌΎΏΉ]$/g)
							|| PreviousSub.Text.match(/[A-ZΑ-ΩΆΈΊΌΎΏΉΫΪ][A-ZΑ-ΩΆΈΊΌΎΏΉ]<+[</>a-z]+>$/g))
					&& ! (PreviousSub.Text.match(/^<i>[A-ZΑ-ΩΆΈΊΌΎΏΉ]/g) && PreviousSub.Text.match(/\n[A-ZΑ-ΩΆΈΊΌΎΏΉ]/g)
					&& PreviousSub.Text.match(/[A-ZΑ-Ωa-zα-ωΆΈΊΌΎΏΉέύίόάήώς<>/0123456789"]$/m) && PreviousSub.Text.match(/[</i>]$/g))
					&& ! (PreviousSub.Text.match(/\.{3}$/g) || PreviousSub.Text.match(/\.{3}<+[<>/a-z]+>$/g))){
						//msg1_1;
						SubText = SubText.replace((/}+[Α-Ω]/g),function(x){return x.toLowerCase()})
										.replace((/}+[A-Z]/g),function(x){return x.toLowerCase()})
										.replace((/}+[Έ]/g),'}έ').replace((/}+[Ή]/g),'}ή').replace((/}+[Ί]/g),'}ί')
										.replace((/}+[Ό]/g),'}ό').replace((/}+[Ύ]/g),'}ύ').replace((/}+[Ώ]/g),'}ώ')
										.replace((/}+[Ά]/g),'}ά');
			}
		}
		else if(SubText.match(/^<+[<>a-zA-Z"#= 0123456789]+>[A-ZΑ-ΩΆΈΊΌΎΏΉ]/g)
				|| SubText.match(/^\{\\*an*\d{1,2}\}<+[<>a-zA-Z"#= 0123456789]+>[A-ZΑ-ΩΆΈΊΌΎΏΉ]/g)){
			if(PreviousSub != null && (PreviousSub.Text.match(/,$/g)
					|| PreviousSub.Text.match(/,<+[/a-z]+>$/g)
					|| PreviousSub.Text.match(/[A-ZΑ-Ωa-zα-ωέύίόάήώςΆΈΊΌΎΏΉ0123456789"]$/g)
					|| PreviousSub.Text.match(/[A-ZΑ-Ωa-zα-ωέύίόάήώςΆΈΊΌΎΏΉ0123456789"]<+[</>a-z]+>$/g))
					&& ! (PreviousSub.Text.match(/[A-ZΑ-ΩΆΈΊΌΎΏΉ][A-ZΑ-ΩΆΈΊΌΎΏΉ]$/g)
							|| PreviousSub.Text.match(/[A-ZΑ-ΩΆΈΊΌΎΏΉΫΪ][A-ZΑ-ΩΆΈΊΌΎΏΉ]<+[</>a-z]+>$/g))
					&& ! (PreviousSub.Text.match(/^<i>[A-ZΑ-ΩΆΈΊΌΎΏΉ]/g) && PreviousSub.Text.match(/\n[A-ZΑ-ΩΆΈΊΌΎΏΉ]/g)
					&& PreviousSub.Text.match(/[A-ZΑ-Ωa-zα-ωΆΈΊΌΎΏΉέύίόάήώς<>/0123456789"]$/m) && PreviousSub.Text.match(/[</i>]$/g))
					&& ! (PreviousSub.Text.match(/\.{3}$/g) || PreviousSub.Text.match(/\.{3}<+[<>/a-z]+>$/g))){
						SubText = SubText.replace((/>[Α-Ω]/g),function(x){return x.toLowerCase()})
										.replace((/>[A-Z]/g),function(x){return x.toLowerCase()})
										.replace((/>[Έ]/g),'>έ').replace((/>[Ή]/g),'>ή').replace((/>[Ί]/g),'>ί')
										.replace((/>[Ό]/g),'>ό').replace((/>[Ύ]/g),'>ύ').replace((/>[Ώ]/g),'>ώ')
										.replace((/>[Ά]/g),'>ά');
			}
		}
		
		if (this.ParamCheckStartWithCapital.Value ==1){
			if(SubText.match(/^[A-ZΑ-ΩΆΈΊΌΎΏΉ]/g)){
				if(PreviousSub != null && (PreviousSub.Text.match(/\.{3}$/g)
					|| PreviousSub.Text.match(/\.{3}<+[<>/a-z]+>$/g))){
					//msg1_1;
					SubText = SubText.replace((/^[Α-Ω]/g),function(x){return x.toLowerCase()})
										.replace((/^[A-Z]/g),function(x){return x.toLowerCase()})
										.replace((/^[Έ]/g),'έ').replace((/^[Ή]/g),'ή').replace((/^[Ί]/g),'ί')
										.replace((/^[Ό]/g),'ό').replace((/^[Ύ]/g),'ύ').replace((/^[Ώ]/g),'ώ')
										.replace((/^[Ά]/g),'ά');
				}
			}
			else if(SubText.match(/^\{\\*an*\d{1,2}\}+[A-ZΑ-ΩΆΈΊΌΎΏΉ]/g)
				|| SubText.match(/^<+[<>a-zA-Z"#= 0123456789]+>\{\\*an*\d{1,2}\}+[A-ZΑ-ΩΆΈΊΌΎΏΉ]/g)){
				if(PreviousSub != null && (PreviousSub.Text.match(/\.{3}$/g)
					|| PreviousSub.Text.match(/\.{3}<+[<>/a-z]+>$/g))){
						//msg1_1;
						SubText = SubText.replace((/}+[Α-Ω]/g),function(x){return x.toLowerCase()})
										.replace((/}+[A-Z]/g),function(x){return x.toLowerCase()})
										.replace((/}+[Έ]/g),'}έ').replace((/}+[Ή]/g),'}ή').replace((/}+[Ί]/g),'}ί')
										.replace((/}+[Ό]/g),'}ό').replace((/}+[Ύ]/g),'}ύ').replace((/}+[Ώ]/g),'}ώ')
										.replace((/}+[Ά]/g),'}ά');
				}
			}
			else if(SubText.match(/^<+[<>a-zA-Z"#= 0123456789]+>[A-ZΑ-ΩΆΈΊΌΎΏΉ]/g)
				|| SubText.match(/^\{\\*an*\d{1,2}\}<+[<>a-zA-Z"#= 0123456789]+>[A-ZΑ-ΩΆΈΊΌΎΏΉ]/g)){
				if(PreviousSub != null && (PreviousSub.Text.match(/\.{3}$/g)
					|| PreviousSub.Text.match(/\.{3}<+[<>/a-z]+>$/g))){
					//msg1_1;
					SubText = SubText.replace((/>[Α-Ω]/g),function(x){return x.toLowerCase()})
										.replace((/>[A-Z]/g),function(x){return x.toLowerCase()})
										.replace((/>[Έ]/g),'>έ').replace((/>[Ή]/g),'>ή').replace((/>[Ί]/g),'>ί')
										.replace((/>[Ό]/g),'>ό').replace((/>[Ύ]/g),'>ύ').replace((/>[Ώ]/g),'>ώ')
										.replace((/>[Ά]/g),'>ά');
				}
			}
		}
				
		
		if(SubText.match(/^-/mg) || SubText.match(/^<+[<>a-zA-Z"#= 0123456789]+>-/mg)
			|| SubText.match(/^\{\\*an*\d{1,2}\}-/mg) || SubText.match(/^\{\\*an*\d{1,2}\}<+[<>a-zA-Z"#= 0123456789]+>-/mg)
			|| SubText.match(/^<+[<>a-zA-Z"#= 0123456789]+>\{\\*an*\d{1,2}\}-/mg)){
			if (this.ParamCheckSpaceAfterDash.Value ==1) {
									
				if(SubText.match(/^-(\S)/mg) || SubText.match(/^-<+[<>a-zA-Z"#= 0123456789]+>(\S)/mg)){
					//this.Msg('msg3');
					SubText = SubText.replace((/^-/mg),"- ");
				}
				if (SubText.match(/^<+[<>a-zA-Z"#= 0123456789]+>-(\S)/mg) || SubText.match(/^\{\\*an*\d{1,2}\}<+[<>a-zA-Z"#= 0123456789]+>-(\S)/mg)){
					SubText = SubText.replace((/>-/mg),">- ");
				}
				if(SubText.match(/^\{\\*an*\d{1,2}\}-(\S)/mg) || SubText.match(/^\{\\*an*\d{1,2}\}-<+[<>a-zA-Z"#= 0123456789]+>(\S)/mg)
					|| SubText.match(/^<+[<>a-zA-Z"#= 0123456789]+>\{\\*an*\d{1,2}\}-(\S)/mg)){
					//this.Msg('msg3');
					SubText = SubText.replace((/}-/mg),"}- ");
				}
			}
			else{
				if(SubText.match(/^- (\S)/mg) || SubText.match(/^- <+[<>a-zA-Z"#= 0123456789]+>(\S)/mg)){
					//this.Msg('msg4');
					SubText = SubText.replace((/^- /mg),"-");
				}
				if (SubText.match(/^<+[<>a-zA-Z"#= 0123456789]+>- (\S)/mg)
					|| SubText.match(/^\{\\*an*\d{1,2}\}<+[<>a-zA-Z"#= 0123456789]+>- (\S)/mg)){
					SubText = SubText.replace((/>- /mg),">-");
					
				}
				if (SubText.match(/^-<+[<>a-zA-Z"#= 0123456789]+> (\S)/mg)
					|| SubText.match(/^\{\\*an*\d{1,2}\}-<+[<>a-zA-Z"#= 0123456789]+> (\S)/mg)){
					SubText = SubText.replace((/> /mg),">");
				}
				if (SubText.match(/^\{\\*an*\d{1,2}\}- (\S)/mg)
					|| SubText.match(/^\{\\*an*\d{1,2}\}- <+[<>a-zA-Z"#= 0123456789]+>(\S)/mg)
					|| SubText.match(/^<+[<>a-zA-Z"#= 0123456789]+>\{\\*an*\d{1,2}\}- (\S)/mg)){
					SubText = SubText.replace((/}- /mg),"}-");
				}
			}	
		}
				
				
		if (this.ParamCheckLastCharComma.Value ==1) {
			if(SubText.match(/,$/g)){
						//msg2;	
				if(NextSub != null && (NextSub.Text.match(/^[a-zα-ωέύίόάήώς]/g)
					|| NextSub.Text.match(/^<+[<>a-zA-Z"#= 0123456789]+>[a-zα-ωέύίόάήώς]/g)
					|| NextSub.Text.match(/^-<+[<>a-zA-Z"#= 0123456789]+>[a-zα-ωέύίόάήώς]/g)
					|| NextSub.Text.match(/^<+[<>a-zA-Z"#= 0123456789]+>-[a-zα-ωέύίόάήώς]/g)
					|| NextSub.Text.match(/^-[a-zα-ωέύίόάήώς]/g)
					|| NextSub.Text.match(/^- [a-zα-ωέύίόάήώς]/g)
					|| NextSub.Text.match(/^<+[<>a-zA-Z"#= 0123456789]+>- [a-zα-ωέύίόάήώς]/g)
					|| NextSub.Text.match(/^-<+[<>a-zA-Z"#= 0123456789]+> [a-zα-ωέύίόάήώς]/g)
					|| NextSub.Text.match(/^- <+[<>a-zA-Z"#= 0123456789]+>[a-zα-ωέύίόάήώς]/g)
					|| NextSub.Text.match(/^\{\\*an*\d{1,2}\}[a-zα-ωέύίόάήώς]/g)
					|| NextSub.Text.match(/^\{\\*an*\d{1,2}\}<+[<>a-zA-Z"#= 0123456789]+>[a-zα-ωέύίόάήώς]/g)
					|| NextSub.Text.match(/^<+[<>a-zA-Z"#= 0123456789]+>\{\\*an*\d{1,2}\}[a-zα-ωέύίόάήώς]/g)
					|| NextSub.Text.match(/^\{\\*an*\d{1,2}\}-<+[<>a-zA-Z"#= 0123456789]+>[a-zα-ωέύίόάήώς]/g)
					|| NextSub.Text.match(/^\{\\*an*\d{1,2}\}<+[<>a-zA-Z"#= 0123456789]+>-[a-zα-ωέύίόάήώς]/g)
					|| NextSub.Text.match(/^<+[<>a-zA-Z"#= 0123456789]+>\{\\*an*\d{1,2}\}-[a-zα-ωέύίόάήώς]/g)
					|| NextSub.Text.match(/^\{\\*an*\d{1,2}\}-[a-zα-ωέύίόάήώς]/g)
					|| NextSub.Text.match(/^\{\\*an*\d{1,2}\}- [a-zα-ωέύίόάήώς]/g)
					|| NextSub.Text.match(/^\{\\*an*\d{1,2}\}<+[<>a-zA-Z"#= 0123456789]+>- [a-zα-ωέύίόάήώς]/g)
					|| NextSub.Text.match(/^<+[<>a-zA-Z"#= 0123456789]+>\{\\*an*\d{1,2}\}- [a-zα-ωέύίόάήώς]/g)
					|| NextSub.Text.match(/^\{\\*an*\d{1,2}\}-<+[<>a-zA-Z"#= 0123456789]+> [a-zα-ωέύίόάήώς]/g)
					|| NextSub.Text.match(/^\{\\*an*\d{1,2}\}- <+[<>a-zA-Z"#= 0123456789]+>[a-zα-ωέύίόάήώς]/g))){
						
					SubText = SubText.replace((/[,]$/g),"...");
				}
				else{
					SubText = SubText.replace((/[,]$/g),".");
				}
			}
			else if (SubText.match(/,<+[<>/a-z]+>$/g)){
				if(NextSub != null && (NextSub.Text.match(/^[a-zα-ωέύίόάήώς]/g)
					|| NextSub.Text.match(/^<+[<>a-zA-Z"#= 0123456789]+>[a-zα-ωέύίόάήώς]/g)
					|| NextSub.Text.match(/^-<+[<>a-zA-Z"#= 0123456789]+>[a-zα-ωέύίόάήώς]/g)
					|| NextSub.Text.match(/^<+[<>a-zA-Z"#= 0123456789]+>-[a-zα-ωέύίόάήώς]/g)
					|| NextSub.Text.match(/^-[a-zα-ωέύίόάήώς]/g)
					|| NextSub.Text.match(/^- [a-zα-ωέύίόάήώς]/g)
					|| NextSub.Text.match(/^<+[<>a-zA-Z"#= 0123456789]+>- [a-zα-ωέύίόάήώς]/g)
					|| NextSub.Text.match(/^-<+[<>a-zA-Z"#= 0123456789]+> [a-zα-ωέύίόάήώς]/g)
					|| NextSub.Text.match(/^- <+[<>a-zA-Z"#= 0123456789]+>[a-zα-ωέύίόάήώς]/g)
					|| NextSub.Text.match(/^\{\\*an*\d{1,2}\}[a-zα-ωέύίόάήώς]/g)
					|| NextSub.Text.match(/^\{\\*an*\d{1,2}\}<+[<>a-zA-Z"#= 0123456789]+>[a-zα-ωέύίόάήώς]/g)
					|| NextSub.Text.match(/^<+[<>a-zA-Z"#= 0123456789]+>\{\\*an*\d{1,2}\}[a-zα-ωέύίόάήώς]/g)
					|| NextSub.Text.match(/^\{\\*an*\d{1,2}\}-<+[<>a-zA-Z"#= 0123456789]+>[a-zα-ωέύίόάήώς]/g)
					|| NextSub.Text.match(/^\{\\*an*\d{1,2}\}<+[<>a-zA-Z"#= 0123456789]+>-[a-zα-ωέύίόάήώς]/g)
					|| NextSub.Text.match(/^<+[<>a-zA-Z"#= 0123456789]+>\{\\*an*\d{1,2}\}-[a-zα-ωέύίόάήώς]/g)
					|| NextSub.Text.match(/^\{\\*an*\d{1,2}\}-[a-zα-ωέύίόάήώς]/g)
					|| NextSub.Text.match(/^\{\\*an*\d{1,2}\}- [a-zα-ωέύίόάήώς]/g)
					|| NextSub.Text.match(/^\{\\*an*\d{1,2}\}<+[<>a-zA-Z"#= 0123456789]+>- [a-zα-ωέύίόάήώς]/g)
					|| NextSub.Text.match(/^<+[<>a-zA-Z"#= 0123456789]+>\{\\*an*\d{1,2}\}- [a-zα-ωέύίόάήώς]/g)
					|| NextSub.Text.match(/^\{\\*an*\d{1,2}\}-<+[<>a-zA-Z"#= 0123456789]+> [a-zα-ωέύίόάήώς]/g)
					|| NextSub.Text.match(/^\{\\*an*\d{1,2}\}- <+[<>a-zA-Z"#= 0123456789]+>[a-zα-ωέύίόάήώς]/g))){
										
						SubText = SubText.replace((/[,]</g),"...<");
				}
				else{
					SubText = SubText.replace((/[,]</g),".<");
				}
			}
		}
			
		
		if (this.ParamCheckSpaceAfterDash.Value ==1) {
			if((SubText.match(/^- (\S)/g) || SubText.match(/^<+[<>a-zA-Z"#= 0123456789]+>- (\S)/g)
				|| SubText.match(/^-<+[<>a-zA-Z"#= 0123456789]+> (\S)/g)
				|| SubText.match(/^- <+[<>a-zA-Z"#= 0123456789]+>(\S)/g)
				|| SubText.match(/^\{\\*an*\d{1,2}\}- (\S)/g) || SubText.match(/^\{\\*an*\d{1,2}\}<+[<>a-zA-Z"#= 0123456789]+>- (\S)/g)
				|| SubText.match(/^<+[<>a-zA-Z"#= 0123456789]+>\{\\*an*\d{1,2}\}- (\S)/g)
				|| SubText.match(/^\{\\*an*\d{1,2}\}-<+[<>a-zA-Z"#= 0123456789]+> (\S)/g)
				|| SubText.match(/^\{\\*an*\d{1,2}\}- <+[<>a-zA-Z"#= 0123456789]+>(\S)/g))
				&& (SubText.match(/\n- (\S)/g) || SubText.match(/\n<+[<>a-zA-Z"#= 0123456789]+>- (\S)/g)
				|| SubText.match(/\n-<+[<>a-zA-Z"#= 0123456789]+> (\S)/g) || SubText.match(/\n- <+[<>a-zA-Z"#= 0123456789]+>(\S)/g))
				&& (SubText.match(/,$/m) || SubText.match(/,<+[<>/a-z]+>$/m))){
				//msg2_1;
				SubText = SubText.replace(/,$/m,".");				
			}
		}
		else{
			if((SubText.match(/^-(\S)/g) || SubText.match(/^<+[<>a-zA-Z"#= 0123456789]+>-(\S)/g)
				|| SubText.match(/^-<+[<>a-zA-Z"#= 0123456789]+>(\S)/g)
				|| SubText.match(/^\{\\*an*\d{1,2}\}-(\S)/g) || SubText.match(/^\{\\*an*\d{1,2}\}<+[<>a-zA-Z"#= 0123456789]+>-(\S)/g)
				|| SubText.match(/^<+[<>a-zA-Z"#= 0123456789]+>\{\\*an*\d{1,2}\}-(\S)/g)
				|| SubText.match(/^\{\\*an*\d{1,2}\}-<+[<>a-zA-Z"#= 0123456789]+>(\S)/g))
				&& (SubText.match(/\n-(\S)/g) || SubText.match(/\n<+[<>a-zA-Z"#= 0123456789]+>-(\S)/g))
				&& (SubText.match(/,$/m) || SubText.match(/,<+[<>/a-z]+>$/m))){
				//msg2_1;
				SubText = SubText.replace(/,$/m,".");	
			}
		}
		
		
		if (this.ParamCheckSpaceAfterDash.Value ==1) {
			if(SubText.match(/^- [a-zα-ωέύίόάήώς]/m)){
				if(PreviousSub != null && (PreviousSub.Text.match(/[A-ZΑ-Ωa-zα-ωέύίόάήώςΆΈΊΌΎΏΉ0123456789"</>a-z][?:!;.]$/g)
				|| PreviousSub.Text.match(/[A-ZΑ-Ωa-zα-ωέύίόάήώςΆΈΊΌΎΏΉ0123456789"][?:!;.</>a-z]$/g))
				&& ! PreviousSub.Text.match(/\.{3}<+[</>a-z]+>$/g)
				&& ! PreviousSub.Text.match(/[A-ZΑ-Ωa-zα-ωέύίόάήώςΆΈΊΌΎΏΉ0123456789"]<+[</>a-z]+>$/g)){
					//msg5;
					SubText = SubText.replace((/^- [α-ω]/m),function(x){return x.toUpperCase()})
									.replace((/^- [a-z]/m),function(x){return x.toUpperCase()})
									.replace((/^- [ά]/m),'- Ά').replace((/^- [έ]/m),'- Έ').replace((/^- [ό]/m),'- Ό')
									.replace((/^- [ί]/m),'- Ί').replace((/^- [ύ]/m),'- Ύ').replace((/^- [ή]/m),'- Ή').replace((/^- [ώ]/m),'- Ώ');
				}
				else if (PreviousSub == null) {
					//msg5;
					SubText = SubText.replace((/^- [α-ω]/m),function(x){return x.toUpperCase()})
									.replace((/^- [a-z]/m),function(x){return x.toUpperCase()})
									.replace((/^- [ά]/m),'- Ά').replace((/^- [έ]/m),'- Έ').replace((/^- [ό]/m),'- Ό')
									.replace((/^- [ί]/m),'- Ί').replace((/^- [ύ]/m),'- Ύ').replace((/^- [ή]/m),'- Ή').replace((/^- [ώ]/m),'- Ώ');
				}
			}
			if(SubText.match(/^\{\\*an*\d{1,2}\}- [a-zα-ωέύίόάήώς]/m)
				|| SubText.match(/^<+[<>a-zA-Z"#= 0123456789]+>\{\\*an*\d{1,2}\}- [a-zα-ωέύίόάήώς]/m)){
				if(PreviousSub != null && (PreviousSub.Text.match(/[A-ZΑ-Ωa-zα-ωέύίόάήώςΆΈΊΌΎΏΉ0123456789"</>a-z][?:!;.]$/g)
				|| PreviousSub.Text.match(/[A-ZΑ-Ωa-zα-ωέύίόάήώςΆΈΊΌΎΏΉ0123456789"][?:!;.</>a-z]$/g))
				&& ! PreviousSub.Text.match(/\.{3}<+[</>a-z]+>$/g)
				&& ! PreviousSub.Text.match(/[A-ZΑ-Ωa-zα-ωέύίόάήώςΆΈΊΌΎΏΉ0123456789"]<+[</>a-z]+>$/g)){
					//msg5;
					SubText = SubText.replace((/}- [α-ω]/m),function(x){return x.toUpperCase()})
									.replace((/}- [a-z]/m),function(x){return x.toUpperCase()})
									.replace((/}- [ά]/m),'}- Ά').replace((/}- [έ]/m),'}- Έ').replace((/}- [ό]/m),'}- Ό')
									.replace((/}- [ί]/m),'}- Ί').replace((/}- [ύ]/m),'}- Ύ').replace((/}- [ή]/m),'}- Ή').replace((/}- [ώ]/m),'}- Ώ');
				}
				else if (PreviousSub == null) {
					//msg5;
					SubText = SubText.replace((/}- [α-ω]/m),function(x){return x.toUpperCase()})
									.replace((/}- [a-z]/m),function(x){return x.toUpperCase()})
									.replace((/}- [ά]/m),'}- Ά').replace((/}- [έ]/m),'}- Έ').replace((/}- [ό]/m),'}- Ό')
									.replace((/}- [ί]/m),'}- Ί').replace((/}- [ύ]/m),'}- Ύ').replace((/}- [ή]/m),'}- Ή').replace((/}- [ώ]/m),'}- Ώ');
				}
			}
			else if (SubText.match(/^- <+[<>a-zA-Z"#= 0123456789]+>[a-zα-ωέύίόάήώς]/m)
				|| SubText.match(/^\{\\*an*\d{1,2}\}- <+[<>a-zA-Z"#= 0123456789]+>[a-zα-ωέύίόάήώς]/m)){
				if(PreviousSub != null && (PreviousSub.Text.match(/[A-ZΑ-Ωa-zα-ωέύίόάήώςΆΈΊΌΎΏΉ0123456789"</>a-z][?:!;.]$/g)
				|| PreviousSub.Text.match(/[A-ZΑ-Ωa-zα-ωέύίόάήώςΆΈΊΌΎΏΉ0123456789"][?:!;.</>a-z]$/g))
				&& ! PreviousSub.Text.match(/\.{3}<+[</>a-z]+>$/g)
				&& ! PreviousSub.Text.match(/[A-ZΑ-Ωa-zα-ωέύίόάήώςΆΈΊΌΎΏΉ0123456789"]<+[</>a-z]+>$/g)){
					//msg5;
					SubText = SubText.replace((/>[α-ω]/m),function(x){return x.toUpperCase()})
									.replace((/>[a-z]/m),function(x){return x.toUpperCase()})
									.replace((/>[ά]/m),'>Ά').replace((/>[έ]/m),'>Έ').replace((/>[ό]/m),'>Ό')
									.replace((/>[ί]/m),'>Ί').replace((/>[ύ]/m),'>Ύ').replace((/>[ή]/m),'>Ή').replace((/>[ώ]/m),'>Ώ');
				}
				else if (PreviousSub == null) {
					//msg5;
					SubText = SubText.replace((/>[α-ω]/m),function(x){return x.toUpperCase()})
									.replace((/>[a-z]/m),function(x){return x.toUpperCase()})
									.replace((/>[ά]/m),'>Ά').replace((/>[έ]/m),'>Έ').replace((/>[ό]/m),'>Ό')
									.replace((/>[ί]/m),'>Ί').replace((/>[ύ]/m),'>Ύ').replace((/>[ή]/m),'>Ή').replace((/>[ώ]/m),'>Ώ');
				}
			}
			else if (SubText.match(/^<+[<>a-zA-Z"#= 0123456789]+>- [a-zα-ωέύίόάήώς]/m)
				|| SubText.match(/^\{\\*an*\d{1,2}\}<+[<>a-zA-Z"#= 0123456789]+>- [a-zα-ωέύίόάήώς]/m)){
				if(PreviousSub != null && (PreviousSub.Text.match(/[A-ZΑ-Ωa-zα-ωέύίόάήώςΆΈΊΌΎΏΉ0123456789"</>a-z][?:!;.]$/g)
				|| PreviousSub.Text.match(/[A-ZΑ-Ωa-zα-ωέύίόάήώςΆΈΊΌΎΏΉ0123456789"][?:!;.</>a-z]$/g))
				&& ! PreviousSub.Text.match(/\.{3}<+[</>a-z]+>$/g)
				&& ! PreviousSub.Text.match(/[A-ZΑ-Ωa-zα-ωέύίόάήώςΆΈΊΌΎΏΉ0123456789"]<+[</>a-z]+>$/g)){
					//msg5;
					SubText = SubText.replace((/>- [α-ω]/m),function(x){return x.toUpperCase()})
									.replace((/>- [a-z]/m),function(x){return x.toUpperCase()})
									.replace((/>- [ά]/m),'>- Ά').replace((/>- [έ]/m),'>- Έ').replace((/>- [ό]/m),'>- Ό')
									.replace((/>- [ί]/m),'>- Ί').replace((/>- [ύ]/m),'>- Ύ').replace((/>- [ή]/m),'>- Ή').replace((/>- [ώ]/m),'>- Ώ');
				}
				else if (PreviousSub == null) {
					//msg5;
					SubText = SubText.replace((/>- [α-ω]/m),function(x){return x.toUpperCase()})
									.replace((/>- [a-z]/m),function(x){return x.toUpperCase()})
									.replace((/>- [ά]/m),'>- Ά').replace((/>- [έ]/m),'>- Έ').replace((/>- [ό]/m),'>- Ό')
									.replace((/>- [ί]/m),'>- Ί').replace((/>- [ύ]/m),'>- Ύ').replace((/>- [ή]/m),'>- Ή').replace((/>- [ώ]/m),'>- Ώ');
				}
			}
			else if (SubText.match(/^-<+[<>a-zA-Z"#= 0123456789]+> [a-zα-ωέύίόάήώς]/m)
				|| SubText.match(/^\{\\*an*\d{1,2}\}-<+[<>a-zA-Z"#= 0123456789]+> [a-zα-ωέύίόάήώς]/m)){
				if(PreviousSub != null && (PreviousSub.Text.match(/[A-ZΑ-Ωa-zα-ωέύίόάήώςΆΈΊΌΎΏΉ0123456789"</>a-z][?:!;.]$/g)
				|| PreviousSub.Text.match(/[A-ZΑ-Ωa-zα-ωέύίόάήώςΆΈΊΌΎΏΉ0123456789"][?:!;.</>a-z]$/g))
				&& ! PreviousSub.Text.match(/\.{3}<+[</>a-z]+>$/g)
				&& ! PreviousSub.Text.match(/[A-ZΑ-Ωa-zα-ωέύίόάήώςΆΈΊΌΎΏΉ0123456789"]<+[</>a-z]+>$/g)){
					//msg5;
					SubText = SubText.replace((/> [α-ω]/m),function(x){return x.toUpperCase()})
									.replace((/> [a-z]/m),function(x){return x.toUpperCase()})
									.replace((/> [ά]/m),'> Ά').replace((/> [έ]/m),'> Έ').replace((/> [ό]/m),'> Ό')
									.replace((/> [ί]/m),'> Ί').replace((/> [ύ]/m),'> Ύ').replace((/> [ή]/m),'> Ή').replace((/> [ώ]/m),'> Ώ');
				}
				else if (PreviousSub == null) {
					//msg5;
					SubText = SubText.replace((/> [α-ω]/m),function(x){return x.toUpperCase()})
									.replace((/> [a-z]/m),function(x){return x.toUpperCase()})
									.replace((/> [ά]/m),'> Ά').replace((/> [έ]/m),'> Έ').replace((/> [ό]/m),'> Ό')
									.replace((/> [ί]/m),'> Ί').replace((/> [ύ]/m),'> Ύ').replace((/> [ή]/m),'> Ή').replace((/> [ώ]/m),'> Ώ');
				}
			}
		}
		else{   
			if(SubText.match(/^-[a-zα-ωέύίόάήώ]/m)){
				if(PreviousSub != null && (PreviousSub.Text.match(/[A-ZΑ-Ωa-zα-ωέύίόάήώςΆΈΊΌΎΏΉ0123456789"</>a-z][?:!;.]$/g)
				|| PreviousSub.Text.match(/[A-ZΑ-Ωa-zα-ωέύίόάήώςΆΈΊΌΎΏΉ0123456789"][?:!;.</>a-z]$/g))
				&& ! PreviousSub.Text.match(/\.{3}<+[</>a-z]+>$/g)
				&& ! PreviousSub.Text.match(/[A-ZΑ-Ωa-zα-ωέύίόάήώςΆΈΊΌΎΏΉ0123456789"]<+[</>a-z]+>$/g)){
					//msg5;
					SubText = SubText.replace((/^-[α-ω]/m),function(x){return x.toUpperCase()})
									.replace((/^-[a-z]/m),function(x){return x.toUpperCase()})
									.replace((/^-[ά]/m),'-Ά').replace((/^-[έ]/m),'-Έ').replace((/^-[ό]/m),'-Ό')
									.replace((/^-[ί]/m),'-Ί').replace((/^-[ύ]/m),'-Ύ').replace((/^-[ή]/m),'-Ή').replace((/^-[ώ]/m),'-Ώ');
				}
				else if (PreviousSub == null) {
					//msg5;
					SubText = SubText.replace((/^-[α-ω]/m),function(x){return x.toUpperCase()})
									.replace((/^-[a-z]/m),function(x){return x.toUpperCase()})
									.replace((/^-[ά]/m),'-Ά').replace((/^-[έ]/m),'-Έ').replace((/^-[ό]/m),'-Ό')
									.replace((/^-[ί]/m),'-Ί').replace((/^-[ύ]/m),'-Ύ').replace((/^-[ή]/m),'-Ή').replace((/^-[ώ]/m),'-Ώ');
				}
			}
			else if (SubText.match(/^-<+[<>a-zA-Z"#= 0123456789]+>[a-zα-ωέύίόάήώς]/m)
				|| SubText.match(/^\{\\*an*\d{1,2}\}-<+[<>a-zA-Z"#= 0123456789]+>[a-zα-ωέύίόάήώς]/m)){
				if(PreviousSub != null && (PreviousSub.Text.match(/[A-ZΑ-Ωa-zα-ωέύίόάήώςΆΈΊΌΎΏΉ0123456789"</>a-z][?:!;.]$/g)
				|| PreviousSub.Text.match(/[A-ZΑ-Ωa-zα-ωέύίόάήώςΆΈΊΌΎΏΉ0123456789"][?:!;.</>a-z]$/g))
				&& ! PreviousSub.Text.match(/\.{3}<+[</>a-z]+>$/g)
				&& ! PreviousSub.Text.match(/[A-ZΑ-Ωa-zα-ωέύίόάήώςΆΈΊΌΎΏΉ0123456789"]<+[</>a-z]+>$/g)){
					//msg5;
					SubText = SubText.replace((/>[α-ω]/m),function(x){return x.toUpperCase()})
									.replace((/>[a-z]/m),function(x){return x.toUpperCase()})
									.replace((/>[ά]/m),'>Ά').replace((/>[έ]/m),'>Έ').replace((/>[ό]/m),'>Ό')
									.replace((/>[ί]/m),'>Ί').replace((/>[ύ]/m),'>Ύ').replace((/>[ή]/m),'>Ή').replace((/>[ώ]/m),'>Ώ');
				}
				else if (PreviousSub == null) {
					//msg5;
					SubText = SubText.replace((/>[α-ω]/m),function(x){return x.toUpperCase()})
									.replace((/>[a-z]/m),function(x){return x.toUpperCase()})
									.replace((/>[ά]/m),'>Ά').replace((/>[έ]/m),'>Έ').replace((/>[ό]/m),'>Ό')
									.replace((/>[ί]/m),'>Ί').replace((/>[ύ]/m),'>Ύ').replace((/>[ή]/m),'>Ή').replace((/>[ώ]/m),'>Ώ');
				}
			}
			else if (SubText.match(/^<+[<>a-zA-Z"#= 0123456789]+>-[a-zα-ωέύίόάήώς]/m)
				|| SubText.match(/^\{\\*an*\d{1,2}\}<+[<>a-zA-Z"#= 0123456789]+>-[a-zα-ωέύίόάήώς]/m)){
				if(PreviousSub != null && (PreviousSub.Text.match(/[A-ZΑ-Ωa-zα-ωέύίόάήώςΆΈΊΌΎΏΉ0123456789"</>a-z][?:!;.]$/g)
				|| PreviousSub.Text.match(/[A-ZΑ-Ωa-zα-ωέύίόάήώςΆΈΊΌΎΏΉ0123456789"][?:!;.</>a-z]$/g))
				&& ! PreviousSub.Text.match(/\.{3}<+[</>a-z]+>$/g)
				&& ! PreviousSub.Text.match(/[A-ZΑ-Ωa-zα-ωέύίόάήώςΆΈΊΌΎΏΉ0123456789"]<+[</>a-z]+>$/g)){
					//msg5;
					SubText = SubText.replace((/>-[α-ω]/m),function(x){return x.toUpperCase()})
									.replace((/>-[a-z]/m),function(x){return x.toUpperCase()})
									.replace((/>-[ά]/m),'>-Ά').replace((/>-[έ]/m),'>-Έ').replace((/>-[ό]/m),'>-Ό')
									.replace((/>-[ί]/m),'>-Ί').replace((/>-[ύ]/m),'>-Ύ').replace((/>-[ή]/m),'>-Ή').replace((/>-[ώ]/m),'>-Ώ');
				}
				else if (PreviousSub == null) {
					//msg5;
					SubText = SubText.replace((/>-[α-ω]/m),function(x){return x.toUpperCase()})
									.replace((/>-[a-z]/m),function(x){return x.toUpperCase()})
									.replace((/>-[ά]/m),'>-Ά').replace((/>-[έ]/m),'>-Έ').replace((/>-[ό]/m),'>-Ό')
									.replace((/>-[ί]/m),'>-Ί').replace((/>-[ύ]/m),'>-Ύ').replace((/>-[ή]/m),'>-Ή').replace((/>-[ώ]/m),'>-Ώ');
				}
			}
			else if (SubText.match(/^\{\\*an*\d{1,2}\}-[a-zα-ωέύίόάήώς]/m)
				|| SubText.match(/^<+[<>a-zA-Z"#= 0123456789]+>\{\\*an*\d{1,2}\}-[a-zα-ωέύίόάήώς]/m)){
				if(PreviousSub != null && (PreviousSub.Text.match(/[A-ZΑ-Ωa-zα-ωέύίόάήώςΆΈΊΌΎΏΉ0123456789"</>a-z][?:!;.]$/g)
				|| PreviousSub.Text.match(/[A-ZΑ-Ωa-zα-ωέύίόάήώςΆΈΊΌΎΏΉ0123456789"][?:!;.</>a-z]$/g))
				&& ! PreviousSub.Text.match(/\.{3}<+[</>a-z]+>$/g)
				&& ! PreviousSub.Text.match(/[A-ZΑ-Ωa-zα-ωέύίόάήώςΆΈΊΌΎΏΉ0123456789"]<+[</>a-z]+>$/g)){
					//msg5;
					SubText = SubText.replace((/}-[α-ω]/m),function(x){return x.toUpperCase()})
									.replace((/}-[a-z]/m),function(x){return x.toUpperCase()})
									.replace((/}-[ά]/m),'}-Ά').replace((/}-[έ]/m),'}-Έ').replace((/}-[ό]/m),'}-Ό')
									.replace((/}-[ί]/m),'}-Ί').replace((/}-[ύ]/m),'}-Ύ').replace((/}-[ή]/m),'}-Ή').replace((/}-[ώ]/m),'}-Ώ');
				}
				else if (PreviousSub == null) {
					//msg5;
					SubText = SubText.replace((/}-[α-ω]/m),function(x){return x.toUpperCase()})
									.replace((/}-[a-z]/m),function(x){return x.toUpperCase()})
									.replace((/}-[ά]/m),'}-Ά').replace((/}-[έ]/m),'}-Έ').replace((/}-[ό]/m),'}-Ό')
									.replace((/}-[ί]/m),'}-Ί').replace((/}-[ύ]/m),'}-Ύ').replace((/}-[ή]/m),'}-Ή').replace((/}-[ώ]/m),'}-Ώ');
				}
			}
		}

		
			if (this.ParamCheckSpaceAfterDash.Value ==1) {
				if(SubText.match(/^- [A-ZΑ-ΩΆΈΊΌΎΏΉ]/)){
					if(PreviousSub != null && (PreviousSub.Text.match(/,$/g)
						|| PreviousSub.Text.match(/,<+[/a-z]+>$/g)
						|| PreviousSub.Text.match(/[A-ZΑ-Ωa-zα-ωέύίόάήώςΆΈΊΌΎΏΉ0123456789"]$/g)
						|| PreviousSub.Text.match(/[A-ZΑ-Ωa-zα-ωέύίόάήώςΆΈΊΌΎΏΉ0123456789"]<+[</>a-z]+>$/g))
						&& ! (PreviousSub.Text.match(/[A-ZΑ-ΩΆΈΊΌΎΏΉ][A-ZΑ-ΩΆΈΊΌΎΏΉ]$/g)
							|| PreviousSub.Text.match(/[A-ZΑ-ΩΆΈΊΌΎΏΉΫΪ][A-ZΑ-ΩΆΈΊΌΎΏΉ]<+[</>a-z]+>$/g))
						&& ! (PreviousSub.Text.match(/^<i>[A-ZΑ-ΩΆΈΊΌΎΏΉ]/g) && PreviousSub.Text.match(/\n[A-ZΑ-ΩΆΈΊΌΎΏΉ]/g)
						&& PreviousSub.Text.match(/[A-ZΑ-Ωa-zα-ωΆΈΊΌΎΏΉέύίόάήώς<>/0123456789"]$/m) && PreviousSub.Text.match(/[</i>]$/g))
						&& ! (PreviousSub.Text.match(/\.{3}$/g) || PreviousSub.Text.match(/\.{3}<+[<>/a-z]+>$/g))){
								//msg5_1;
						SubText = SubText.replace((/^- [Α-Ω]/mi),function(x){return x.toLowerCase()})
												.replace((/^- [A-Z]/mi),function(x){return x.toLowerCase()})
												.replace((/^- [Έ]/mi),'- έ').replace((/^- [Ή]/mi),'- ή').replace((/^- [Ί]/mi),'- ί')
												.replace((/^- [Ό]/mi),'- ό').replace((/^- [Ύ]/mi),'- ύ').replace((/^- [Ώ]/mi),'- ώ')
												.replace((/^- [Ά]/mi),'- ά');
					}
				}
				if(SubText.match(/^\{\\*an*\d{1,2}\}- [A-ZΑ-ΩΆΈΊΌΎΏΉ]/)
							|| SubText.match(/^<+[<>a-zA-Z"#= 0123456789]+>\{\\*an*\d{1,2}\}- [A-ZΑ-ΩΆΈΊΌΎΏΉ]/)){
					if(PreviousSub != null && (PreviousSub.Text.match(/,$/g)
						|| PreviousSub.Text.match(/,<+[/a-z]+>$/g)
						|| PreviousSub.Text.match(/[A-ZΑ-Ωa-zα-ωέύίόάήώςΆΈΊΌΎΏΉ0123456789"]$/g)
						|| PreviousSub.Text.match(/[A-ZΑ-Ωa-zα-ωέύίόάήώςΆΈΊΌΎΏΉ0123456789"]<+[</>a-z]+>$/g))
						&& ! (PreviousSub.Text.match(/[A-ZΑ-ΩΆΈΊΌΎΏΉ][A-ZΑ-ΩΆΈΊΌΎΏΉ]$/g)
							|| PreviousSub.Text.match(/[A-ZΑ-ΩΆΈΊΌΎΏΉΫΪ][A-ZΑ-ΩΆΈΊΌΎΏΉ]<+[</>a-z]+>$/g))
						&& ! (PreviousSub.Text.match(/^<i>[A-ZΑ-ΩΆΈΊΌΎΏΉ]/g) && PreviousSub.Text.match(/\n[A-ZΑ-ΩΆΈΊΌΎΏΉ]/g)
						&& PreviousSub.Text.match(/[A-ZΑ-Ωa-zα-ωΆΈΊΌΎΏΉέύίόάήώς<>/0123456789"]$/m) && PreviousSub.Text.match(/[</i>]$/g))
						&& ! (PreviousSub.Text.match(/\.{3}$/g) || PreviousSub.Text.match(/\.{3}<+[<>/a-z]+>$/g))){
								//msg5_1;
						SubText = SubText.replace((/}- [Α-Ω]/mi),function(x){return x.toLowerCase()})
												.replace((/}- [A-Z]/mi),function(x){return x.toLowerCase()})
												.replace((/}- [Έ]/mi),'}- έ').replace((/}- [Ή]/mi),'}- ή').replace((/}- [Ί]/mi),'}- ί')
												.replace((/}- [Ό]/mi),'}- ό').replace((/}- [Ύ]/mi),'}- ύ').replace((/}- [Ώ]/mi),'}- ώ')
												.replace((/}- [Ά]/mi),'}- ά');
					}
				}
				else if(SubText.match(/^- <+[a-zA-Z"#= 0123456789]+>[A-ZΑ-ΩΆΈΊΌΎΏΉ]/)
							|| SubText.match(/^\{\\*an*\d{1,2}\}- <+[<>a-zA-Z"#= 0123456789]+>[A-ZΑ-ΩΆΈΊΌΎΏΉ]/)){
						if(PreviousSub != null && (PreviousSub.Text.match(/,$/g)
						|| PreviousSub.Text.match(/,<+[/a-z]+>$/g)
						|| PreviousSub.Text.match(/[A-ZΑ-Ωa-zα-ωέύίόάήώςΆΈΊΌΎΏΉ0123456789"]$/g)
						|| PreviousSub.Text.match(/[A-ZΑ-Ωa-zα-ωέύίόάήώςΆΈΊΌΎΏΉ0123456789"]<+[</>a-z]+>$/g))
						&& ! (PreviousSub.Text.match(/[A-ZΑ-ΩΆΈΊΌΎΏΉ][A-ZΑ-ΩΆΈΊΌΎΏΉ]$/g)
							|| PreviousSub.Text.match(/[A-ZΑ-ΩΆΈΊΌΎΏΉΫΪ][A-ZΑ-ΩΆΈΊΌΎΏΉ]<+[</>a-z]+>$/g))
						&& ! (PreviousSub.Text.match(/^<i>[A-ZΑ-ΩΆΈΊΌΎΏΉ]/g) && PreviousSub.Text.match(/\n[A-ZΑ-ΩΆΈΊΌΎΏΉ]/g)
						&& PreviousSub.Text.match(/[A-ZΑ-Ωa-zα-ωΆΈΊΌΎΏΉέύίόάήώς<>/0123456789"]$/m) && PreviousSub.Text.match(/[</i>]$/g))
						&& ! (PreviousSub.Text.match(/\.{3}$/g) || PreviousSub.Text.match(/\.{3}<+[<>/a-z]+>$/g))){
						SubText = SubText.replace((/>[Α-Ω]/mi),function(x){return x.toLowerCase()})
												.replace((/>[A-Z]/mi),function(x){return x.toLowerCase()})
												.replace((/>[Έ]/mi),'>έ').replace((/>[Ή]/mi),'>ή').replace((/>[Ί]/mi),'>ί')
												.replace((/>[Ό]/mi),'>ό').replace((/>[Ύ]/mi),'>ύ').replace((/>[Ώ]/mi),'>ώ')
												.replace((/>[Ά]/mi),'>ά');
						}
				}
				else if(SubText.match(/^-<+[a-zA-Z"#= 0123456789]+> [A-ZΑ-ΩΆΈΊΌΎΏΉ]/)
							|| SubText.match(/^\{\\*an*\d{1,2}\}-<+[<>a-zA-Z"#= 0123456789]+> [A-ZΑ-ΩΆΈΊΌΎΏΉ]/)){
						if(PreviousSub != null && (PreviousSub.Text.match(/,$/g)
						|| PreviousSub.Text.match(/,<+[/a-z]+>$/g)
						|| PreviousSub.Text.match(/[A-ZΑ-Ωa-zα-ωέύίόάήώςΆΈΊΌΎΏΉ0123456789"]$/g)
						|| PreviousSub.Text.match(/[A-ZΑ-Ωa-zα-ωέύίόάήώςΆΈΊΌΎΏΉ0123456789"]<+[</>a-z]+>$/g))
						&& ! (PreviousSub.Text.match(/[A-ZΑ-ΩΆΈΊΌΎΏΉ][A-ZΑ-ΩΆΈΊΌΎΏΉ]$/g)
							|| PreviousSub.Text.match(/[A-ZΑ-ΩΆΈΊΌΎΏΉΫΪ][A-ZΑ-ΩΆΈΊΌΎΏΉ]<+[</>a-z]+>$/g))
						&& ! (PreviousSub.Text.match(/^<i>[A-ZΑ-ΩΆΈΊΌΎΏΉ]/g) && PreviousSub.Text.match(/\n[A-ZΑ-ΩΆΈΊΌΎΏΉ]/g)
						&& PreviousSub.Text.match(/[A-ZΑ-Ωa-zα-ωΆΈΊΌΎΏΉέύίόάήώς<>/0123456789"]$/m) && PreviousSub.Text.match(/[</i>]$/g))
						&& ! (PreviousSub.Text.match(/\.{3}$/g) || PreviousSub.Text.match(/\.{3}<+[<>/a-z]+>$/g))){
						SubText = SubText.replace((/> [Α-Ω]/mi),function(x){return x.toLowerCase()})
												.replace((/> [A-Z]/mi),function(x){return x.toLowerCase()})
												.replace((/> [Έ]/mi),'> έ').replace((/> [Ή]/mi),'> ή').replace((/> [Ί]/mi),'> ί')
												.replace((/> [Ό]/mi),'> ό').replace((/> [Ύ]/mi),'> ύ').replace((/> [Ώ]/mi),'> ώ')
												.replace((/> [Ά]/mi),'> ά');
						}
				}
				else if(SubText.match(/^<+[a-zA-Z"#= 0123456789]+>- [A-ZΑ-ΩΆΈΊΌΎΏΉ]/)
						|| SubText.match(/^\{\\*an*\d{1,2}\}<+[<>a-zA-Z"#= 0123456789]+>- [A-ZΑ-ΩΆΈΊΌΎΏΉ]/)){
						if(PreviousSub != null && (PreviousSub.Text.match(/,$/g)
						|| PreviousSub.Text.match(/,<+[/a-z]+>$/g)
						|| PreviousSub.Text.match(/[A-ZΑ-Ωa-zα-ωέύίόάήώςΆΈΊΌΎΏΉ0123456789"]$/g)
						|| PreviousSub.Text.match(/[A-ZΑ-Ωa-zα-ωέύίόάήώςΆΈΊΌΎΏΉ0123456789"]<+[</>a-z]+>$/g))
						&& ! (PreviousSub.Text.match(/[A-ZΑ-ΩΆΈΊΌΎΏΉ][A-ZΑ-ΩΆΈΊΌΎΏΉ]$/g)
							|| PreviousSub.Text.match(/[A-ZΑ-ΩΆΈΊΌΎΏΉΫΪ][A-ZΑ-ΩΆΈΊΌΎΏΉ]<+[</>a-z]+>$/g))
						&& ! (PreviousSub.Text.match(/^<i>[A-ZΑ-ΩΆΈΊΌΎΏΉ]/g) && PreviousSub.Text.match(/\n[A-ZΑ-ΩΆΈΊΌΎΏΉ]/g)
						&& PreviousSub.Text.match(/[A-ZΑ-Ωa-zα-ωΆΈΊΌΎΏΉέύίόάήώς<>/0123456789"]$/m) && PreviousSub.Text.match(/[</i>]$/g))
						&& ! (PreviousSub.Text.match(/\.{3}$/g) || PreviousSub.Text.match(/\.{3}<+[<>/a-z]+>$/g))){
						SubText = SubText.replace((/>- [Α-Ω]/mi),function(x){return x.toLowerCase()})
												.replace((/>- [A-Z]/mi),function(x){return x.toLowerCase()})
												.replace((/>- [Έ]/mi),'>- έ').replace((/>- [Ή]/mi),'>- ή').replace((/>- [Ί]/mi),'>- ί')
												.replace((/>- [Ό]/mi),'>- ό').replace((/>- [Ύ]/mi),'>- ύ').replace((/>- [Ώ]/mi),'>- ώ')
												.replace((/>- [Ά]/mi),'>- ά');
						}
				}
			}
			else{   
				if(SubText.match(/^-[A-ZΑ-ΩΆΈΊΌΎΏΉ]/)){
					if(PreviousSub != null && (PreviousSub.Text.match(/,$/g)
						|| PreviousSub.Text.match(/,<+[/a-z]+>$/g)
						|| PreviousSub.Text.match(/[A-ZΑ-Ωa-zα-ωέύίόάήώςΆΈΊΌΎΏΉ0123456789"]$/g)
						|| PreviousSub.Text.match(/[A-ZΑ-Ωa-zα-ωέύίόάήώςΆΈΊΌΎΏΉ0123456789"]<+[</>a-z]+>$/g))
						&& ! (PreviousSub.Text.match(/[A-ZΑ-ΩΆΈΊΌΎΏΉ][A-ZΑ-ΩΆΈΊΌΎΏΉ]$/g)
							|| PreviousSub.Text.match(/[A-ZΑ-ΩΆΈΊΌΎΏΉΫΪ][A-ZΑ-ΩΆΈΊΌΎΏΉ]<+[</>a-z]+>$/g))
						&& ! (PreviousSub.Text.match(/^<i>[A-ZΑ-ΩΆΈΊΌΎΏΉ]/g) && PreviousSub.Text.match(/\n[A-ZΑ-ΩΆΈΊΌΎΏΉ]/g)
						&& PreviousSub.Text.match(/[A-ZΑ-Ωa-zα-ωΆΈΊΌΎΏΉέύίόάήώς<>/0123456789"]$/m) && PreviousSub.Text.match(/[</i>]$/g))
						&& ! (PreviousSub.Text.match(/\.{3}$/g) || PreviousSub.Text.match(/\.{3}<+[<>/a-z]+>$/g))){
								//msg5_1;
						SubText = SubText.replace((/^-[Α-Ω]/mi),function(x){return x.toLowerCase()})
												.replace((/^-[A-Z]/mi),function(x){return x.toLowerCase()})
												.replace((/^-[Έ]/mi),'-έ').replace((/^-[Ή]/mi),'-ή').replace((/^-[Ί]/mi),'-ί')
												.replace((/^-[Ό]/mi),'-ό').replace((/^-[Ύ]/mi),'-ύ').replace((/^-[Ώ]/mi),'-ώ')
												.replace((/^-[Ά]/mi),'-ά');
					}
				}
				else if(SubText.match(/^-<+[a-zA-Z"#= 0123456789]+>[A-ZΑ-ΩΆΈΊΌΎΏΉ]/)
							|| SubText.match(/^\{\\*an*\d{1,2}\}-<+[<>a-zA-Z"#= 0123456789]+>[A-ZΑ-ΩΆΈΊΌΎΏΉ]/)){
						if(PreviousSub != null && (PreviousSub.Text.match(/,$/g)
						|| PreviousSub.Text.match(/,<+[/a-z]+>$/g)
						|| PreviousSub.Text.match(/[A-ZΑ-Ωa-zα-ωέύίόάήώςΆΈΊΌΎΏΉ0123456789"]$/g)
						|| PreviousSub.Text.match(/[A-ZΑ-Ωa-zα-ωέύίόάήώςΆΈΊΌΎΏΉ0123456789"]<+[</>a-z]+>$/g))
						&& ! (PreviousSub.Text.match(/[A-ZΑ-ΩΆΈΊΌΎΏΉ][A-ZΑ-ΩΆΈΊΌΎΏΉ]$/g)
							|| PreviousSub.Text.match(/[A-ZΑ-ΩΆΈΊΌΎΏΉΫΪ][A-ZΑ-ΩΆΈΊΌΎΏΉ]<+[</>a-z]+>$/g))
						&& ! (PreviousSub.Text.match(/^<i>[A-ZΑ-ΩΆΈΊΌΎΏΉ]/g) && PreviousSub.Text.match(/\n[A-ZΑ-ΩΆΈΊΌΎΏΉ]/g)
						&& PreviousSub.Text.match(/[A-ZΑ-Ωa-zα-ωΆΈΊΌΎΏΉέύίόάήώς<>/0123456789"]$/m) && PreviousSub.Text.match(/[</i>]$/g))
						&& ! (PreviousSub.Text.match(/\.{3}$/g) || PreviousSub.Text.match(/\.{3}<+[<>/a-z]+>$/g))){
						SubText = SubText.replace((/>[Α-Ω]/mi),function(x){return x.toLowerCase()})
												.replace((/>[A-Z]/mi),function(x){return x.toLowerCase()})
												.replace((/>[Έ]/mi),'>έ').replace((/>[Ή]/mi),'>ή').replace((/>[Ί]/mi),'>ί')
												.replace((/>[Ό]/mi),'>ό').replace((/>[Ύ]/mi),'>ύ').replace((/>[Ώ]/mi),'>ώ')
												.replace((/>[Ά]/mi),'>ά');
						}
				}
				else if(SubText.match(/^<+[a-zA-Z"#= 0123456789]+>-[A-ZΑ-ΩΆΈΊΌΎΏΉ]/)
							|| SubText.match(/^\{\\*an*\d{1,2}\}<+[<>a-zA-Z"#= 0123456789]+>-[A-ZΑ-ΩΆΈΊΌΎΏΉ]/)){
						if(PreviousSub != null && (PreviousSub.Text.match(/,$/g)
						|| PreviousSub.Text.match(/,<+[/a-z]+>$/g)
						|| PreviousSub.Text.match(/[A-ZΑ-Ωa-zα-ωέύίόάήώςΆΈΊΌΎΏΉ0123456789"]$/g)
						|| PreviousSub.Text.match(/[A-ZΑ-Ωa-zα-ωέύίόάήώςΆΈΊΌΎΏΉ0123456789"]<+[</>a-z]+>$/g))
						&& ! (PreviousSub.Text.match(/[A-ZΑ-ΩΆΈΊΌΎΏΉ][A-ZΑ-ΩΆΈΊΌΎΏΉ]$/g)
							|| PreviousSub.Text.match(/[A-ZΑ-ΩΆΈΊΌΎΏΉΫΪ][A-ZΑ-ΩΆΈΊΌΎΏΉ]<+[</>a-z]+>$/g))
						&& ! (PreviousSub.Text.match(/^<i>[A-ZΑ-ΩΆΈΊΌΎΏΉ]/g) && PreviousSub.Text.match(/\n[A-ZΑ-ΩΆΈΊΌΎΏΉ]/g)
						&& PreviousSub.Text.match(/[A-ZΑ-Ωa-zα-ωΆΈΊΌΎΏΉέύίόάήώς<>/0123456789"]$/m) && PreviousSub.Text.match(/[</i>]$/g))
						&& ! (PreviousSub.Text.match(/\.{3}$/g) || PreviousSub.Text.match(/\.{3}<+[<>/a-z]+>$/g))){
						SubText = SubText.replace((/>-[Α-Ω]/mi),function(x){return x.toLowerCase()})
												.replace((/>-[A-Z]/mi),function(x){return x.toLowerCase()})
												.replace((/>-[Έ]/mi),'>-έ').replace((/>-[Ή]/mi),'>-ή').replace((/>-[Ί]/mi),'>-ί')
												.replace((/>-[Ό]/mi),'>-ό').replace((/>-[Ύ]/mi),'>-ύ').replace((/>-[Ώ]/mi),'>-ώ')
												.replace((/>-[Ά]/mi),'>-ά');
						}
				}
				else if(SubText.match(/^\{\\*an*\d{1,2}\}-[A-ZΑ-ΩΆΈΊΌΎΏΉ]/)
							|| SubText.match(/^<+[<>a-zA-Z"#= 0123456789]+>\{\\*an*\d{1,2}\}-[A-ZΑ-ΩΆΈΊΌΎΏΉ]/)){
						if(PreviousSub != null && (PreviousSub.Text.match(/,$/g)
						|| PreviousSub.Text.match(/,<+[/a-z]+>$/g)
						|| PreviousSub.Text.match(/[A-ZΑ-Ωa-zα-ωέύίόάήώςΆΈΊΌΎΏΉ0123456789"]$/g)
						|| PreviousSub.Text.match(/[A-ZΑ-Ωa-zα-ωέύίόάήώςΆΈΊΌΎΏΉ0123456789"]<+[</>a-z]+>$/g))
						&& ! (PreviousSub.Text.match(/[A-ZΑ-ΩΆΈΊΌΎΏΉ][A-ZΑ-ΩΆΈΊΌΎΏΉ]$/g)
							|| PreviousSub.Text.match(/[A-ZΑ-ΩΆΈΊΌΎΏΉΫΪ][A-ZΑ-ΩΆΈΊΌΎΏΉ]<+[</>a-z]+>$/g))
						&& ! (PreviousSub.Text.match(/^<i>[A-ZΑ-ΩΆΈΊΌΎΏΉ]/g) && PreviousSub.Text.match(/\n[A-ZΑ-ΩΆΈΊΌΎΏΉ]/g)
						&& PreviousSub.Text.match(/[A-ZΑ-Ωa-zα-ωΆΈΊΌΎΏΉέύίόάήώς<>/0123456789"]$/m) && PreviousSub.Text.match(/[</i>]$/g))
						&& ! (PreviousSub.Text.match(/\.{3}$/g) || PreviousSub.Text.match(/\.{3}<+[<>/a-z]+>$/g))){
						SubText = SubText.replace((/}-[Α-Ω]/mi),function(x){return x.toLowerCase()})
												.replace((/}-[A-Z]/mi),function(x){return x.toLowerCase()})
												.replace((/}-[Έ]/mi),'}-έ').replace((/}-[Ή]/mi),'}-ή').replace((/}-[Ί]/mi),'}-ί')
												.replace((/}-[Ό]/mi),'}-ό').replace((/}-[Ύ]/mi),'}-ύ').replace((/}-[Ώ]/mi),'}-ώ')
												.replace((/\}-[Ά]/mi),'}-ά');
						}
				}
			}

				
		// Fork: a dialogue line (dash) is a new speaker, so a new sentence: it keeps
		// its capital even after an ellipsis ("Εεε..." then "-Τα λέμε" gave "-τα λέμε").
		if (false && this.ParamCheckStartWithCapital.Value ==1) {
			if (this.ParamCheckSpaceAfterDash.Value ==1) {
				if(SubText.match(/^- [A-ZΑ-ΩΆΈΊΌΎΏΉ]/)){
					if(PreviousSub != null && (PreviousSub.Text.match(/\.{3}$/g)
						|| PreviousSub.Text.match(/\.{3}<+[/a-z]+>$/g))){
								//msg5_1;
						SubText = SubText.replace((/^- [Α-Ω]/mi),function(x){return x.toLowerCase()})
												.replace((/^- [A-Z]/mi),function(x){return x.toLowerCase()})
												.replace((/^- [Έ]/mi),'- έ').replace((/^- [Ή]/mi),'- ή').replace((/^- [Ί]/mi),'- ί')
												.replace((/^- [Ό]/mi),'- ό').replace((/^- [Ύ]/mi),'- ύ').replace((/^- [Ώ]/mi),'- ώ')
												.replace((/^- [Ά]/mi),'- ά');
					}
				}
				if(SubText.match(/^\{\\*an*\d{1,2}\}- [A-ZΑ-ΩΆΈΊΌΎΏΉ]/)
							|| SubText.match(/^<+[<>a-zA-Z"#= 0123456789]+>\{\\*an*\d{1,2}\}- [A-ZΑ-ΩΆΈΊΌΎΏΉ]/)){
					if(PreviousSub != null && (PreviousSub.Text.match(/\.{3}$/g)
						|| PreviousSub.Text.match(/\.{3}<+[/a-z]+>$/g))){
								//msg5_1;
						SubText = SubText.replace((/}- [Α-Ω]/mi),function(x){return x.toLowerCase()})
												.replace((/}- [A-Z]/mi),function(x){return x.toLowerCase()})
												.replace((/}- [Έ]/mi),'}- έ').replace((/}- [Ή]/mi),'}- ή').replace((/}- [Ί]/mi),'}- ί')
												.replace((/}- [Ό]/mi),'}- ό').replace((/}- [Ύ]/mi),'}- ύ').replace((/}- [Ώ]/mi),'}- ώ')
												.replace((/}- [Ά]/mi),'}- ά');
					}
				}
				else if(SubText.match(/^- <+[a-zA-Z"#= 0123456789]+>[A-ZΑ-ΩΆΈΊΌΎΏΉ]/)
							|| SubText.match(/^\{\\*an*\d{1,2}\}- <+[<>a-zA-Z"#= 0123456789]+>[A-ZΑ-ΩΆΈΊΌΎΏΉ]/)){
					if(PreviousSub != null && (PreviousSub.Text.match(/\.{3}$/g)
						|| PreviousSub.Text.match(/\.{3}<+[/a-z]+>$/g))){
						SubText = SubText.replace((/>[Α-Ω]/mi),function(x){return x.toLowerCase()})
												.replace((/>[A-Z]/mi),function(x){return x.toLowerCase()})
												.replace((/>[Έ]/mi),'>έ').replace((/>+[Ή]/mi),'>ή').replace((/>+[Ί]/mi),'>ί')
												.replace((/>[Ό]/mi),'>ό').replace((/>+[Ύ]/mi),'>ύ').replace((/>+[Ώ]/mi),'>ώ')
												.replace((/>[Ά]/mi),'>ά');
						}
				}
				else if(SubText.match(/^-<+[a-zA-Z"#= 0123456789]+> [A-ZΑ-ΩΆΈΊΌΎΏΉ]/)
							|| SubText.match(/^\{\\*an*\d{1,2}\}-<+[<>a-zA-Z"#= 0123456789]+> [A-ZΑ-ΩΆΈΊΌΎΏΉ]/)){
					if(PreviousSub != null && (PreviousSub.Text.match(/\.{3}$/g)
						|| PreviousSub.Text.match(/\.{3}<+[/a-z]+>$/g))){
						SubText = SubText.replace((/> [Α-Ω]/mi),function(x){return x.toLowerCase()})
												.replace((/> [A-Z]/mi),function(x){return x.toLowerCase()})
												.replace((/> [Έ]/mi),'> έ').replace((/> [Ή]/mi),'> ή').replace((/> [Ί]/mi),'> ί')
												.replace((/> [Ό]/mi),'> ό').replace((/> [Ύ]/mi),'> ύ').replace((/> [Ώ]/mi),'> ώ')
												.replace((/> [Ά]/mi),'> ά');
					}
				}
				else if(SubText.match(/^<+[a-zA-Z"#= 0123456789]+>- [A-ZΑ-ΩΆΈΊΌΎΏΉ]/)
						|| SubText.match(/^\{\\*an*\d{1,2}\}<+[<>a-zA-Z"#= 0123456789]+>- [A-ZΑ-ΩΆΈΊΌΎΏΉ]/)){
					if(PreviousSub != null && (PreviousSub.Text.match(/\.{3}$/g)
						|| PreviousSub.Text.match(/\.{3}<+[/a-z]+>$/g))){
						SubText = SubText.replace((/>- [Α-Ω]/mi),function(x){return x.toLowerCase()})
												.replace((/>- [A-Z]/mi),function(x){return x.toLowerCase()})
												.replace((/>- [Έ]/mi),'>- έ').replace((/>- [Ή]/mi),'>- ή').replace((/>- [Ί]/mi),'>- ί')
												.replace((/>- [Ό]/mi),'>- ό').replace((/>- [Ύ]/mi),'>- ύ').replace((/>- [Ώ]/mi),'>- ώ')
												.replace((/>- [Ά]/mi),'>- ά');
					}
				}
			}
			else{   
				if(SubText.match(/^-[A-ZΑ-ΩΆΈΊΌΎΏΉ]/)){
					if(PreviousSub != null && (PreviousSub.Text.match(/\.{3}$/g)
						|| PreviousSub.Text.match(/\.{3}<+[/a-z]+>$/g))){
								//msg5_1;
						SubText = SubText.replace((/^-[Α-Ω]/mi),function(x){return x.toLowerCase()})
												.replace((/^-[A-Z]/mi),function(x){return x.toLowerCase()})
												.replace((/^-[Έ]/mi),'-έ').replace((/^-[Ή]/mi),'-ή').replace((/^-[Ί]/mi),'-ί')
												.replace((/^-[Ό]/mi),'-ό').replace((/^-[Ύ]/mi),'-ύ').replace((/^-[Ώ]/mi),'-ώ')
												.replace((/^-[Ά]/mi),'-ά');
					}
				}
				else if(SubText.match(/^-<+[a-zA-Z"#= 0123456789]+>[A-ZΑ-ΩΆΈΊΌΎΏΉ]/)
							|| SubText.match(/^\{\\*an*\d{1,2}\}-<+[<>a-zA-Z"#= 0123456789]+>[A-ZΑ-ΩΆΈΊΌΎΏΉ]/)){
					if(PreviousSub != null && (PreviousSub.Text.match(/\.{3}$/g)
						|| PreviousSub.Text.match(/\.{3}<+[/a-z]+>$/g))){
						SubText = SubText.replace((/>[Α-Ω]/mi),function(x){return x.toLowerCase()})
												.replace((/>[A-Z]/mi),function(x){return x.toLowerCase()})
												.replace((/>[Έ]/mi),'>έ').replace((/>[Ή]/mi),'>ή').replace((/>[Ί]/mi),'>ί')
												.replace((/>[Ό]/mi),'>ό').replace((/>[Ύ]/mi),'>ύ').replace((/>[Ώ]/mi),'>ώ')
												.replace((/>[Ά]/mi),'>ά');
					}
				}
				else if(SubText.match(/^<+[a-zA-Z"#= 0123456789]+>-[A-ZΑ-ΩΆΈΊΌΎΏΉ]/)
							|| SubText.match(/^\{\\*an*\d{1,2}\}<+[<>a-zA-Z"#= 0123456789]+>-[A-ZΑ-ΩΆΈΊΌΎΏΉ]/)){
					if(PreviousSub != null && (PreviousSub.Text.match(/\.{3}$/g)
						|| PreviousSub.Text.match(/\.{3}<+[/a-z]+>$/g))){
						SubText = SubText.replace((/>-[Α-Ω]/mi),function(x){return x.toLowerCase()})
												.replace((/>-[A-Z]/mi),function(x){return x.toLowerCase()})
												.replace((/>-[Έ]/mi),'>-έ').replace((/>-[Ή]/mi),'>-ή').replace((/>-[Ί]/mi),'>-ί')
												.replace((/>-[Ό]/mi),'>-ό').replace((/>-[Ύ]/mi),'>-ύ').replace((/>-[Ώ]/mi),'>-ώ')
												.replace((/>-[Ά]/mi),'>-ά');
					}
				}
				else if(SubText.match(/^\{\\*an*\d{1,2}\}-[A-ZΑ-ΩΆΈΊΌΎΏΉ]/)
							|| SubText.match(/^<+[<>a-zA-Z"#= 0123456789]+>\{\\*an*\d{1,2}\}-[A-ZΑ-ΩΆΈΊΌΎΏΉ]/)){
						if(PreviousSub != null && (PreviousSub.Text.match(/\.{3}$/g)
						|| PreviousSub.Text.match(/\.{3}<+[/a-z]+>$/g))){
						SubText = SubText.replace((/}-[Α-Ω]/mi),function(x){return x.toLowerCase()})
												.replace((/}-[A-Z]/mi),function(x){return x.toLowerCase()})
												.replace((/}-[Έ]/mi),'}-έ').replace((/}-[Ή]/mi),'}-ή').replace((/}-[Ί]/mi),'}-ί')
												.replace((/}-[Ό]/mi),'}-ό').replace((/}-[Ύ]/mi),'}-ύ').replace((/}-[Ώ]/mi),'}-ώ')
												.replace((/}-[Ά]/mi),'}-ά');
						}
				}
			}
		}


		if (this.ParamCheckSpaceAfterDash.Value ==1) {
			if(SubText.match(/\n- [A-ZΑ-Ωa-zα-ωΆΈΊΌΎΏΉέύίόάήώς]/g)){
				//msg5_2;
					SubText = SubText.replace((/\n- [α-ω]/g),function(x){return x.toUpperCase()})
										.replace((/\n- [a-z]/g),function(x){return x.toUpperCase()})
										.replace((/\n- [ά]/g),'- Ά').replace((/\n- [έ]/g),'- Έ').replace((/\n- [ό]/g),'- Ό')
										.replace((/\n- [ί]/g),'- Ί').replace((/\n- [ύ]/g),'- Ύ').replace((/\n- [ή]/g),'- Ή').replace((/\n- [ώ]/g),'- Ώ');
			}
			else if (SubText.match(/\n- <+[<>a-zA-Z"#= 0123456789]+>[A-ZΑ-Ωa-zα-ωΆΈΊΌΎΏΉέύίόάήώς]/g)){
				
					SubText = SubText.replace((/>[α-ω]/g),function(x){return x.toUpperCase()})
										.replace((/>[a-z]/g),function(x){return x.toUpperCase()})
										.replace((/>[ά]/g),'>Ά').replace((/>[έ]/g),'>Έ').replace((/>[ό]/g),'>Ό')
										.replace((/>[ί]/g),'>Ί').replace((/>[ύ]/g),'>Ύ').replace((/>[ή]/g),'>Ή').replace((/>[ώ]/g),'>Ώ');
			}
			else if (SubText.match(/\n<+[<>a-zA-Z"#= 0123456789]+>- [A-ZΑ-Ωa-zα-ωΆΈΊΌΎΏΉέύίόάήώς]/g)){
				
					SubText = SubText.replace((/>- [α-ω]/g),function(x){return x.toUpperCase()})
										.replace((/>- [a-z]/g),function(x){return x.toUpperCase()})
										.replace((/>- [ά]/g),'>- Ά').replace((/>- [έ]/g),'>- Έ').replace((/>- [ό]/g),'>- Ό')
										.replace((/>- [ί]/g),'>- Ί').replace((/>- [ύ]/g),'>- Ύ').replace((/>- [ή]/g),'>- Ή').replace((/>- [ώ]/g),'>- Ώ');
			}
			else if (SubText.match(/\n-<+[<>a-zA-Z"#= 0123456789]+> [A-ZΑ-Ωa-zα-ωΆΈΊΌΎΏΉέύίόάήώς]/g)){
				
					SubText = SubText.replace((/> [α-ω]/g),function(x){return x.toUpperCase()})
										.replace((/> [a-z]/g),function(x){return x.toUpperCase()})
										.replace((/> [ά]/g),'> Ά').replace((/> [έ]/g),'> Έ').replace((/> [ό]/g),'> Ό')
										.replace((/> [ί]/g),'> Ί').replace((/> [ύ]/g),'> Ύ').replace((/> [ή]/g),'> Ή').replace((/> [ώ]/g),'> Ώ');
			}
		}
		else{   
			if(SubText.match(/\n-[A-ZΑ-Ωa-zα-ωΆΈΊΌΎΏΉέύίόάήώς]/g)){
				//msg5_2;
					SubText = SubText.replace((/\n-[α-ω]/g),function(x){return x.toUpperCase()})
										.replace((/\n-[a-z]/g),function(x){return x.toUpperCase()})
										.replace((/\n-[ά]/g),'-Ά').replace((/\n-[έ]/g),'-Έ').replace((/\n-[ό]/g),'-Ό')
										.replace((/\n-[ί]/g),'-Ί').replace((/\n-[ύ]/g),'-Ύ').replace((/\n-[ή]/g),'-Ή').replace((/\n-[ώ]/g),'-Ώ');
			}
			else if (SubText.match(/\n-<+[<>a-zA-Z"#= 0123456789]+>[A-ZΑ-Ωa-zα-ωΆΈΊΌΎΏΉέύίόάήώς]/g)){
				
					SubText = SubText.replace((/>[α-ω]/g),function(x){return x.toUpperCase()})
										.replace((/>[a-z]/g),function(x){return x.toUpperCase()})
										.replace((/>[ά]/g),'>Ά').replace((/>[έ]/g),'>Έ').replace((/>[ό]/g),'>Ό')
										.replace((/>[ί]/g),'>Ί').replace((/>[ύ]/g),'>Ύ').replace((/>[ή]/g),'>Ή').replace((/>[ώ]/g),'>Ώ');
			}
			else if (SubText.match(/\n<+[<>a-zA-Z"#= 0123456789]+>-[A-ZΑ-Ωa-zα-ωΆΈΊΌΎΏΉέύίόάήώς]/g)){
				
					SubText = SubText.replace((/>-[α-ω]/g),function(x){return x.toUpperCase()})
										.replace((/>-[a-z]/g),function(x){return x.toUpperCase()})
										.replace((/>-[ά]/g),'>-Ά').replace((/>-[έ]/g),'>-Έ').replace((/>-[ό]/g),'>-Ό')
										.replace((/>-[ί]/g),'>-Ί').replace((/>-[ύ]/g),'>-Ύ').replace((/>-[ή]/g),'>-Ή').replace((/>-[ώ]/g),'>-Ώ');
			}
		}


		if (this.ParamCheckBlancEnd.Value ==1) {
			if((SubText.match(/[A-ZΑ-Ωa-zα-ωέύίόάήώςΆΈΊΌΎΏΉ0123456789"]$/g)
				|| SubText.match(/[A-ZΑ-Ωa-zα-ωέύίόάήώςΆΈΊΌΎΏΉ0123456789"]<+[</>a-z]+>$/g))
				&& ! SubText.match(/[A-ZΑ-ΩΆΈΊΌΎΏΉ0123456789ΪΫ][A-ZΑ-ΩΆΈΊΌΎΏΉ0123456789ΪΫ]$/g)
				&& ! SubText.match(/[?,:!;.]<[<>/a-z]>$/g)
				&& ! SubText.match(/\.{3}"$/g) && ! SubText.match(/\."$/g)
				&& ! (SubText.match(/^<i>[A-ZΑ-ΩΆΈΊΌΎΏΉ]/g) && SubText.match(/\n[A-ZΑ-ΩΆΈΊΌΎΏΉ]/g)
				&& SubText.match(/[A-ZΑ-Ωa-zα-ωΆΈΊΌΎΏΉέύίόάήώς<>/0123456789"]$/m) && SubText.match(/[</i>]$/g))){
							//msg6;	
				if(NextSub != null && (NextSub.Text.match(/^[a-zα-ωέύίόάήώς]/g)
					|| NextSub.Text.match(/^<+[<>a-zA-Z"#= 0123456789]+>[a-zα-ωέύίόάήώς]/g)
					|| NextSub.Text.match(/^-<+[<>a-zA-Z"#= 0123456789]+>[a-zα-ωέύίόάήώς]/g)
					|| NextSub.Text.match(/^<+[<>a-zA-Z"#= 0123456789]+>-[a-zα-ωέύίόάήώς]/g)
					|| NextSub.Text.match(/^-[a-zα-ωέύίόάήώς]/g)
					|| NextSub.Text.match(/^- [a-zα-ωέύίόάήώς]/g)
					|| NextSub.Text.match(/^<+[<>a-zA-Z"#= 0123456789]+>- [a-zα-ωέύίόάήώς]/g)
					|| NextSub.Text.match(/^-<+[<>a-zA-Z"#= 0123456789]+> [a-zα-ωέύίόάήώς]/g)
					|| NextSub.Text.match(/^- <+[<>a-zA-Z"#= 0123456789]+>[a-zα-ωέύίόάήώς]/g)
					|| NextSub.Text.match(/^\{\\*an*\d{1,2}\}[a-zα-ωέύίόάήώς]/g)
					|| NextSub.Text.match(/^\{\\*an*\d{1,2}\}<+[<>a-zA-Z"#= 0123456789]+>[a-zα-ωέύίόάήώς]/g)
					|| NextSub.Text.match(/^<+[<>a-zA-Z"#= 0123456789]+>\{\\*an*\d{1,2}\}[a-zα-ωέύίόάήώς]/g)
					|| NextSub.Text.match(/^\{\\*an*\d{1,2}\}-<+[<>a-zA-Z"#= 0123456789]+>[a-zα-ωέύίόάήώς]/g)
					|| NextSub.Text.match(/^\{\\*an*\d{1,2}\}<+[<>a-zA-Z"#= 0123456789]+>-[a-zα-ωέύίόάήώς]/g)
					|| NextSub.Text.match(/^<+[<>a-zA-Z"#= 0123456789]+>\{\\*an*\d{1,2}\}-[a-zα-ωέύίόάήώς]/g)
					|| NextSub.Text.match(/^\{\\*an*\d{1,2}\}-[a-zα-ωέύίόάήώς]/g)
					|| NextSub.Text.match(/^\{\\*an*\d{1,2}\}- [a-zα-ωέύίόάήώς]/g)
					|| NextSub.Text.match(/^\{\\*an*\d{1,2}\}<+[<>a-zA-Z"#= 0123456789]+>- [a-zα-ωέύίόάήώς]/g)
					|| NextSub.Text.match(/^<+[<>a-zA-Z"#= 0123456789]+>\{\\*an*\d{1,2}\}- [a-zα-ωέύίόάήώς]/g)
					|| NextSub.Text.match(/^\{\\*an*\d{1,2}\}-<+[<>a-zA-Z"#= 0123456789]+> [a-zα-ωέύίόάήώς]/g)
					|| NextSub.Text.match(/^\{\\*an*\d{1,2}\}- <+[<>a-zA-Z"#= 0123456789]+>[a-zα-ωέύίόάήώς]/g))){
						
					SubText = SubText+("...");
				}
				else{
					SubText = SubText+(".");
				}
			}
		}


		if (this.ParamCheckSpaceAfterDash.Value ==1) {
			if((SubText.match(/^- /g) || SubText.match(/^<+[<>a-zA-Z"#= 0123456789]+>- /g)
				|| SubText.match(/^-<+[<>a-zA-Z"#= 0123456789]+> /g)
				|| SubText.match(/^- <+[<>a-zA-Z"#= 0123456789]+>/g)
				|| SubText.match(/^\{\\*an*\d{1,2}\}- /g) || SubText.match(/^\{\\*an*\d{1,2}\}<+[<>a-zA-Z"#= 0123456789]+>- /g)
				|| SubText.match(/^<+[<>a-zA-Z"#= 0123456789]+>\{\\*an*\d{1,2}\}- /g)
				|| SubText.match(/^\{\\*an*\d{1,2}\}-<+[<>a-zA-Z"#= 0123456789]+> /g)
				|| SubText.match(/^\{\\*an*\d{1,2}\}- <+[<>a-zA-Z"#= 0123456789]+>/g))
				&& (SubText.match(/\n- /g) || SubText.match(/\n<+[<>a-zA-Z"#= 0123456789]+>- /g)
				|| SubText.match(/\n-<+[<>a-zA-Z"#= 0123456789]+> /g))
				&& (SubText.match(/[A-ZΑ-Ωa-zα-ωΆΈΊΌΎΏΉέύίόάήώς0123456789"]$/m)
				|| SubText.match(/[A-ZΑ-Ωa-zα-ωΆΈΊΌΎΏΉέύίόάήώς0123456789"]<+[<>/a-z]+>$/m))){
						//msg6_1;	
					SubText = SubText.replace(/$/m,".");
			}
		}	
		else{
			if((SubText.match(/^-/g) || SubText.match(/^<+[<>a-zA-Z"#= 0123456789]+>-/g)
				|| SubText.match(/^-<+[<>a-zA-Z"#= 0123456789]+>/g)
				|| SubText.match(/^\{\\*an*\d{1,2}\}-/g) || SubText.match(/^\{\\*an*\d{1,2}\}<+[<>a-zA-Z"#= 0123456789]+>-/g)
				|| SubText.match(/^<+[<>a-zA-Z"#= 0123456789]+>\{\\*an*\d{1,2}\}-/g)
				|| SubText.match(/^\{\\*an*\d{1,2}\}-<+[<>a-zA-Z"#= 0123456789]+>/g))
				&& (SubText.match(/\n-/g) || SubText.match(/\n<+[<>a-zA-Z"#= 0123456789]+>-/g))
				&& (SubText.match(/[A-ZΑ-Ωa-zα-ωΆΈΊΌΎΏΉέύίόάήώς0123456789"]$/m)
				|| SubText.match(/[A-ZΑ-Ωa-zα-ωΆΈΊΌΎΏΉέύίόάήώς0123456789"]<+[<>/a-z]+>$/m))){
						//msg6_1;	
					SubText = SubText.replace(/$/m,".");
			}
		}
			
	CurrentSub.Text = SubText;

  }
};

// Label in front of every message: Greek or English, following the same
// language choice as the messages (the plugin is reloaded on each check).
VSSPlugin.Message = VSSPlugin.IsGreek() ? 'Πρόβλημα:' : 'Problem:';
