/// Données CIQUAL 2025 (ANSES) embarquées en dur : 3 341 aliments, hors ligne.
/// Généré depuis ciqual-compact-1.csv (1 670 aliments) et ciqual-compact-2.csv
/// (1 671 aliments). Ne pas éditer à la main : régénérer depuis les CSV.
/// Les fichiers CSV restent dans le repo comme source de vérité ; l'app ne
/// dépend plus des ressources du bundle (non retrouvées à l'exécution).
enum CiqualData {
    static let csv1 = #"""
alim_nom_fr;energie_kcal_1169;proteines;lipides;glucides
Abat, cuit (aliment moyen);159;27.4;2.18;4.58
Abondance;393;27.1;traces;31.6
Abricot au sirop (sans précision sur léger ou classique), appertisé, égoutté (aliment moyen);67.9;0.59;15.5;0.5
Abricot au sirop léger, appertisé, non égoutté;62.5;0.81;14;0.043
Abricot au sirop léger, appertisé, égoutté;61.1;0.94;13.5;0.5
Abricot au sirop, appertisé, non égoutté;69.7;0.29;16.3;0.5
Abricot au sirop, appertisé, égoutté;69.6;0.5;16;0.5
Abricot, dénoyauté, cru;44.1;0.81;9.01;0.5
Abricot, dénoyauté, sec;239;2.88;59.1;0.5
Abricot, dénoyauté, sec, moelleux (réhydraté à 35-45%);200;2.31;51.1;0.4
Accra de poisson, préemballé;275;12.4;15.1;17.6
Agar (algue), frais, cru;28.4;0.54;6.25;0.03
Agneau, collier braisé ou bouilli;365;33.6;0;25.6
Agneau, collier cru;195;18;0;13.7
Agneau, côte découverte crue;205;16.3;1.38;15
Agneau, côte filet crue;232;17.6;0;18
Agneau, côte filet grillée/poêlée;157;26.3;0;5.78
Agneau, côte ou côtelette, crue (aliment moyen);262;16.6;0.35;21.5
Agneau, côte ou côtelette, cuite (aliment moyen);157;26.3;0;5.78
Agneau, côte ou côtelette, grillée/poêlée (aliment moyen);157;26.3;0;5.78
Agneau, côte première crue;276;16.9;0;23.1
Agneau, côte première grillée/poêlée;185;26.1;0;9.01
Agneau, côtelette crue;333;15.4;0;30.1
Agneau, côtelette grillée/poêlée;240;25.7;0;15.2
Agneau, gigot braisé;222;35.2;0;9.03
Agneau, gigot cru;128;20;0.48;5.13
Agneau, gigot grillé/poêlé;174;27.6;0;7.08
Agneau, gigot rôti/cuit au four;169;26.8;0;6.85
Agneau, selle crue;236;17.5;0;18.4
Agneau, selle, partie maigre grillée/poêlée;153;26.1;0;5.45
Agneau, selle, partie maigre rôtie/cuite au four;153;26.1;0;5.45
Agneau, viande, cuite (aliment moyen);193;28.5;0;8.78
Agneau, épaule crue;170;18.3;0.45;10.6
Agneau, épaule maigre crue;139;19.6;0;6.76
Agneau, épaule maigre rôtie/cuite au four;197;24.9;0;10.8
Agneau, épaule rôtie/cuite au four;252;30.5;0;14.5
Ail séché, poudre;346;16.6;63.7;0.73
Ail, cru;109;5.31;18.6;0.5
Ail, grillé/poêlé, sans matière grasse;130;6;22;0.4
Ail, rôti/cuit au four;125;5.56;23.8;0.5
Alcool fort (type rhum), cuisiné (alcool évaporé);0.0019;0;0.00049;0
Alcool pur;660;0;0;0
Aligot (purée de pomme de terre à la tomme fraîche), préemballé;195;8.06;9.5;13.3
Amande, avec peau, sans sel ajouté;615;18.8;9.51;51.3
Amande, grillée, salée;647;20;12.2;53.9
Amande, grillée, salée, goût fumé;629;18.6;9.01;54
Amande, émondée, sans sel ajouté;631;21.4;8.76;52.5
Amarante, crue;369;13.5;58.6;7.02
Amidon de maïs ou fécule de maïs;365;0.26;90.4;0.05
Amidon de riz;343;0.6;85;0
Ananas au jus d'ananas, appertisé, non égoutté;55;0.25;12.9;0.5
Ananas au jus d'ananas, appertisé, égoutté;56;0.25;12.9;0.5
Ananas au sirop léger, appertisé, non égoutté;66.5;0.25;15.6;0.078
Ananas au sirop léger, appertisé, égoutté;65.8;0.25;15.3;0.5
Ananas Victoria ou Queen Victoria, chair sans peau, crue, prélevé à La Réunion;69.8;0.94;15.1;0.3
Ananas, chair sans peau, cru;51.6;0.25;11.7;0.5
Anchois, cru;129;18.6;traces;6.07
Anchois, filets, marinés à l'huile, semi-conserve, égouttés;167;20.6;0.47;9.08
Anchois, filets, marinés à l'orientale (huile, piments…), semi-conserve, égouttés;165;19.6;0.48;9.19
Anchois, filets, marinés, semi-conserve, égouttés (aliment moyen);186;20.3;0.48;11.3
Anchois, filets, roulés aux câpres, salés, à l'huile, semi-conserve, égouttés;195;22.9;1.56;10.6
Anchois, filets, salés, à l'huile d'olive, semi-conserve, égouttés;197;25;1.36;9.9
Anchois, filets, salés, à l'huile de tournesol, semi-conserve, égouttés;211;24.5;0.54;12.3
Anchois, filets, salés, à l'huile, semi-conserve, égouttés;199;24.9;0;11
Andouille;211;18.4;0.3;15.1
Andouille de Guéméné;234;18;traces;18
Andouille de Vire;238;19;traces;18
Andouille, réchauffée à la poêle;270;22.5;0;20
Andouillette de Troyes, à cuire;256;19.7;1;19
Andouillette, grillée/poêlée;301;24.5;0.54;22.3
Andouillette, à cuire;225;18.8;0.5;16.3
Aneth, frais;48.2;3.93;3.9;1.1
Aneth, séché;315;20;42.2;4.36
Anguille, bouillie/cuite à l'eau;197;20.5;traces;12.7
Anguille, crue;240;16.1;2.06;18.6
Anguille, cuite (aliment moyen);213;22.1;traces;13.8
Anguille, rôtie/cuite au four;229;23.6;traces;15
Anone ou chérimole, chair sans peau, crue;80;1.57;15.4;0.68
Ao-nori (Ulva sp., ex Enteromorpha sp.), séchée ou déshydratée;225;13.6;19.5;2.5
Apéritif anisé sans alcool, à diluer;6;0;1;0
Apéritif à base de vin ou vermouth;137;0.054;11.3;0
Araignée de mer, bouillie/cuite à l'eau;108;18.3;0.16;3.8
Artichaut, appertisé, égoutté;39.8;1.5;6.5;0.2
Artichaut, coeur, appertisé, égoutté;24.2;1.8;2.31;0.5
Artichaut, cru;45.4;3.27;4.84;0.15
Artichaut, cuit;33.2;2.53;0.99;0.28
Artichaut, cuit à la vapeur sous pression;46.4;2.63;3.24;0.3
Artichaut, fond, appertisé, égoutté;23.4;1.2;3.02;0.5
Artichaut, fond, surgelé, cru;54.5;1.89;7.02;0.42
Ascophylle noueux ou goémon noir (Ascophyllum nodosum), séché ou déshydraté;206;7.4;16.3;2.7
Asiago;356;32.1;0;25.6
Asperge blanche, bouillie/cuite à l'eau;17.3;1.44;1.63;0.3
Asperge verte, bouillie/cuite à l'eau;25.3;2.69;1.73;0.3
Asperge, appertisée, égouttée;20.3;1.57;1.2;0.65
Asperge, blanche ou violette, pelée, crue;21;2.2;1.62;0.12
Asperge, bouillie/cuite à l'eau (aliment moyen);20.7;1.97;1.67;0.3
Asperge, verte, crue;24.7;2.46;2.03;0.27
Aubergine, chair et peau, rôtie/cuite au four;31.1;1.31;3.83;0.3
Aubergine, crue;22.9;0.98;2.7;0.18
Aubergine, cuite;27.1;0.83;4.17;0.23
Autruche, viande crue;159;20.2;0;8.7
Autruche, viande cuite;168;26.2;0;7.07
Avocat, chair sans peau, sans noyau, cru;203;1.56;traces;20.6
Avoine, crue;378;16.9;55.7;6.9
Baba au rhum, rayon frais;174;2.8;28.3;2.35
Baie de goji, séchée;300;12.1;49;2.9
Baklava ou baklawa (pâtisserie orientale aux amandes et sirop);459;10.4;49.2;24.5
Bambou, pousse, crue;29.1;2.6;2.57;0.3
Bambou, pousses, appertisées, égouttées;19.3;1.63;1.9;0.31
Banane plantain, crue;132;1.3;29.6;0.37
Banane plantain, cuite;125;0.79;28.9;0.18
Banane, chair sans peau, crue;87.6;1.06;19.7;0.5
Banane, chair sans peau, sèche;365;3.89;78.4;1.81
Bar commun ou loup (Méditerranée), sauvage, cru;97.9;20.1;0;1.94
Bar commun ou loup (Méditerranée), élevage, cru;124;21.4;traces;4.25
Bar commun ou loup, cru;86.1;19.1;0.9;0.7
Bar commun ou loup, rôti/cuit au four;151;22.2;1.02;6.51
Bar rayé ou bar d'Amérique, cru;113;20.3;traces;3.58
Barre chocolat au lait avec nougat;532;5.8;60.5;29
Barre chocolatée aux fruits secs;494;7.23;57.6;26
Barre chocolatée biscuitée;492;5.56;61.4;24.1
Barre chocolatée non biscuitée enrobée;496;3.7;66.4;24.1
"Barre céréalière ""équilibre"" au chocolat, enrichie en vitamines et minéraux";407;5.99;70.3;10.9
"Barre céréalière ""équilibre"" aux fruits, enrichie en vitamines et minéraux";382;6.13;73.3;6.53
Barre céréalière au chocolat;451;6.55;73;14.9
Barre céréalière au chocolat et aux fruits;419;5.7;70.4;11.8
Barre céréalière aux amandes ou noisettes;444;8.69;60.6;18.2
Barre céréalière aux fruits;379;5.49;74.1;7.07
Barre céréalière diététique hypocalorique;391;5.9;71;11.2
Barre céréalière pour petit déjeuner au lait, au chocolat ou non, enrichie en vitamines et minéraux;382;7.06;79.5;3.2
Barre glacée chocolatée;354;4.79;37;20.5
Barre ou confiserie chocolatée au lait;551;8.75;50.9;34.2
Barre pâtissière, préemballée;378;5.38;54.7;14.9
Barre à la noix de coco, enrobée de chocolat;475;3.88;60.2;23.8
Base de pizza (pâte et sauce à la crème), crue;261;7.7;51.1;2.6
Base de pizza (pâte et sauce à la tomate), crue;232;6.9;44.6;2.7
Basilic, frais;35.2;3.15;3.4;0.64
Basilic, séché;244;23;10.1;4.07
Batavia, crue;14.9;1.25;1.78;0.5
Baudroie rousse ou Lotte, crue;70.2;16.7;traces;0.37
Beaufort;404;26.7;0.72;33
Beignet de crevette;260;6.5;35.5;10
Beignet de légumes;140;4;12.1;8
Beignet de viande, volaille ou poisson, fait maison, cuit;238;18.7;10;13.5
Beignet ou donut fourré aux fruits (fourrage type confiture), préemballé;391;5.1;49.5;19
Beignet ou donut fourré ou nappé goût chocolat ou chocolat noisette, préemballé;407;5.3;48;21
Beignet ou donut rond moelleux, sans fourrage, saupoudré de sucre;404;7.25;39.4;23.7
Bette ou blette, côte (sans feuille), crue;12.8;1;1.63;0.5
Bette ou blette, côte (sans feuille), cuite;11.2;0.7;1.23;0.5
Bette ou blette, côte et feuille, bouillie/cuite à l'eau;15.6;0.88;1.43;0.3
Betterave rouge, crue;40.2;1.61;6.34;0.17
Betterave rouge, cuite;41.5;1.44;7.13;0.4
Beurre de cacahuète ou pâte d'arachide;643;22.2;17.3;51.4
Beurre ou assimilé allégé (léger ou à teneur réduite en matière grasse), doux (aliment moyen);367;0.34;3.7;39.1
Beurre ou assimilé sans précision sur la teneur en matière grasse, doux (aliment moyen);731;0.63;0.88;80.5
Beurre sans précision sur la teneur en matière grasse (allégé ou non), demi-sel (aliment moyen);712;0.75;0.53;78.6
Beurre à 39-41% MG, léger, demi-sel;376;traces;4;40
Beurre à 39-41% MG, léger, doux;390;0.26;3.6;41.7
Beurre à 60-62% MG, à teneur réduite en matière grasse, demi-sel;555;0.92;0.5;61
Beurre à 60-62% MG, à teneur réduite en matière grasse, doux;550;0.56;0.7;60.6
Beurre à 80% MG minimum, doux;753;0.64;0.71;83
Beurre à 80% MG minimum, doux, tendre;755;0.7;0.5;83.4
Beurre à 80% MG, demi-sel;725;0.75;0.5;80
Beurre à 80% MG, salé;732;0.5;0.68;80.8
Bicarbonate de soude;0.4;0.1;0;0
Bigorneau, cuit;109;16.3;3.01;3.5
Biscotte au blé complet;389;11.3;66;5.9
Biscotte au germe de blé;386;10.1;69.9;5.4
Biscotte aux céréales;404;11.5;68.1;7.3
Biscotte briochée;440;8.61;72.1;11.3
Biscotte classique;394;10;73.2;5.43
Biscotte, sans sel ajouté;402;10.6;74.7;5.1
Biscuit (génoise), fourré aux fruits (ex : orange, cerise…), nappé de chocolat;395;3.88;66.6;11.7
Biscuit (génoise), nappé aux fruits, type barquette;341;4.44;74.4;2.1
Biscuit (génoise), nappé de chocolat, type barquette;489;7.38;59.5;23.9
Biscuit apéritif, crêpe dentelle fourrée, préemballée;555;9.3;48.8;35.6
Biscuit apéritif, mini-chou fourré, préemballé;651;9.75;28.2;54.7
"Biscuit au chocolat fourré (""sandwiché"") parfum vanille, rond, noir et blanc";480;5.06;69.2;19.6
Biscuit de Savoie;260;5.9;56.3;0.8
Biscuit meringué fourré (chocolat, noisette, noix de coco…), nappé ou sur base de chocolat;540;7.65;54.5;31.5
Biscuit moelleux fourré à l'orange et enrobé de sucre glace;359;4.1;80;2.1
Biscuit ou cracker apéritif (aliment moyen);480;10.2;61.2;20.9
Biscuit ou cracker apéritif, feuilleté (flûtes, torsades, palmiers…), au fromage;524;13.1;50.2;29.6
Biscuit ou cracker apéritif, feuilleté (flûtes, torsades, palmiers…), sans fromage;476;10.9;59.7;20.7
Biscuit ou cracker apéritif, gaufrette fourrée;585;10.4;39.6;42.4
Biscuit ou cracker apéritif, mini bretzel ou sticks;376;11.2;73.7;3.13
Biscuit ou cracker apéritif, soufflé, goût bacon;513;6.5;62.2;25.9
Biscuit ou cracker apéritif, soufflé, goût cacahuète;487;13.3;54.8;22.9
Biscuit ou cracker apéritif, soufflé, goût fromage;510;7.29;57.6;27.3
Biscuit ou cracker apéritif, soufflé, goût pomme de terre;475;4.59;60.6;23
Biscuit ou cracker apéritif, soufflé, nature;464;7.17;64;19.2
Biscuit ou cracker apéritif, soufflé, sans précision (aliment moyen);535;10.5;48.8;32.6
Biscuit ou cracker apéritif, tuile, à base de pomme de terre;521;4.63;59.1;28.8
Biscuit ou cracker apéritif, à base de blé, assortiment;501;8.88;58.2;25.3
Biscuit ou cracker apéritif, à base de blé, au fromage;519;14.8;47;29.4
Biscuit ou cracker apéritif, à base de blé, nature ou aromatisé;499;10.4;59.1;23.8
Biscuit ou cracker apéritif, à base de blé, nature, allégé en matière grasse;410;6.53;73.1;9.33
Biscuit ou cracker apéritif, à base de riz et cacahuètes enrobées, mélange japonais;409;10.8;72;8.27
Biscuit pour bébé;439;7.5;73.3;12.3
Biscuit sec (tartelette), nappé au chocolat, préemballé;504;6.58;59.7;25.6
Biscuit sec (tartelette), nappé aux fruits, préemballé;424;4.63;71.3;13
Biscuit sec au chocolat, enrichi en vitamines et minéraux;461;8.96;61.9;18.3
Biscuit sec au chocolat, non enrichi;507;7.75;59.5;25.6
Biscuit sec au chocolat, sans sucres ajoutés, avec édulcorants, enrichi en vitamines;448;6.78;64.6;21.8
Biscuit sec au soja, enrichi en vitamines et minéraux;444;10.9;60.3;16.1
Biscuit sec au sésame, enrichi en vitamines et minéraux;485;11.5;60;21
Biscuit sec au sésame, non enrichi;496;9.19;60;23.3
Biscuit sec aux céréales complètes;462;7.75;63;18.4
Biscuit sec aux fruits, hyposodé ou à teneur réduite en sel;448;8.88;64;16
Biscuit sec aux oeufs à la cuillère (cuiller) ou boudoir;366;7.75;74.5;3.4
Biscuit sec avec tablette de chocolat;485;5.56;68.8;20
Biscuit sec avec tablette de chocolat et fourrage au lait;512;6.75;62.3;25.6
Biscuit sec croquant aux amandes (ex. canistrelli);454;9.04;68.2;15.4
Biscuit sec feuilleté, type palmier ou autres, artisanal;499;5.93;47.8;30.4
Biscuit sec feuilleté, type palmier ou autres, nappé de chocolat;532;5.93;59.7;29.4
Biscuit sec feuilleté, type palmier ou autres, préemballé;528;6.06;56.8;30
Biscuit sec fin ou tuile, aux amandes;471;7.8;68;18.1
Biscuit sec fin ou tuile, saveur citron ou orange;419;6.37;69.7;9.73
Biscuit sec fourré aux fruits, allégé en matière grasse;391;4.69;75.3;7.2
Biscuit sec fourré à la pâte ou purée de fruits (ex : figue);421;4.93;71.6;12.3
Biscuit sec nature;438;7.13;74.9;11.5
Biscuit sec ou galette à l'avoine;491;5.64;63.9;22.9
Biscuit sec ou galette à l'avoine, nappée de chocolat;509;5.73;61.3;26
Biscuit sec petit beurre;450;7.78;73.4;13.3
Biscuit sec petit beurre au blé complet;439;9.25;66.6;13.4
Biscuit sec petit beurre au chocolat (tablette ou pépites);496;6.88;63.8;22.8
Biscuit sec pour petit déjeuner, allégé en sucres;444;7.78;66.2;15
Biscuit sec pour petit déjeuner, au chocolat, non enrichi;447;8.06;62.9;16.4
Biscuit sec pour petit déjeuner, sans chocolat, non enrichi;452;7.81;65.8;16.3
Biscuit sec pour petit déjeuner, tous parfums, enrichi en vitamines et minéraux;454;7.06;67.3;16.1
Biscuit sec sans chocolat, allégé en matière grasse;388;6;71;6
Biscuit sec sans gluten, au chocolat;504;5.04;64;24.7
Biscuit sec sans gluten, petit beurre;460;3.8;79.3;14
Biscuit sec à la noix de coco;493;6.32;65.4;22.1
Biscuit sec à teneur garantie en vitamines;457;9.63;72.3;14.2
Biscuit sec à teneur garantie en vitamines et minéraux;472;10.8;61.1;19.8
Biscuit sec, assortiment;515;6.44;61.4;26.4
Biscuit sec, avec matière grasse végétale;436;7.23;74;11.7
Biscuit sec, sablé, fourré aux fruits type lunette de Romans;449;6.06;69.2;16
Biscuit sec, sablé, galette ou palet, au beurre;481;6.81;66.8;20
Biscuit sec, sablé, galette ou palet, au beurre, au chocolat;499;6.33;63.5;23.7
Biscuit sec, sablé, galette ou palet, autre que pur beurre;495;5.71;64.5;23.1
Biscuit sec, sablé, galette ou palet, aux fruits;482;5.8;66.3;21
Biscuit sec, sablé, nappé de chocolat;495;6.56;63.5;22.9
Biscuit sec, sans précision;433;7.83;67.8;13.8
Biscuit sec, sans sucres ajoutés, avec édulcorant;429;6.23;72.1;15.7
Biscuit sec, type batonnet, stick, vrille ou torsade, nappé de chocolat;510;6.86;63.1;25.1
Biscuit sec, type langue de chat ou cigarette russe;475;5.27;72.7;17.8
"Bière ""coeur de marché"" (4-5° alcool)";39;0.39;3.12;0
"Bière ""de spécialités"" ou d'abbaye, régionales ou d'une brasserie (degré d'alcool variable)";47.1;0.51;3.2;0
"Bière ""spéciale"" (5-6° alcool)";56;0.48;4.55;0.05
Bière blanche;60.9;0.5;7.55;0.5
Bière brune;40.5;0.43;4.1;traces
Bière faiblement alcoolisée (3° alcool);35.3;0.31;4.62;0.05
Bière forte (>8° alcool);62.5;0.51;4.6;0
Bière sans alcool (<1,2° alcool) et sans sucres ajoutés, aromatisée ou non;29.4;0.2;6.08;0.053
Bière sans alcool, sucrée, aromatisée ou au jus de fruits;30.6;0.2;7.36;0.041
Blanquette de veau, préemballée;113;15.4;3.1;4
Bleu de Gex ou fromage bleu du Haut-Jura ou bleu de Septmoncel;364;22.5;traces;30.7
Blinis;270;5.94;34.6;11.5
Blé de Khorasan, cru;342;14.5;59.5;2.13
Blé dur (grains entiers), précuit, cuit, sans sel ajouté;153;5.36;28.2;1.1
Blé dur complet, cru;342;13.7;59.3;2.47
Blé dur complet, précuit, à cuire;359;13.7;67.7;1.83
Blé dur précuit, cuisiné, en sachet micro-ondable;188;4.86;29.6;4.84
Blé khorasan complet soufflé;378;6.68;80.5;1.96
Boeuf aux carottes, préemballé;95;13.2;2.91;3.15
Boeuf bourguignon, préemballé;84.3;10.3;4.17;2.61
Boeuf braisé;240;32.1;0;12.4
Boeuf, basse-côte crue;201;19;1.45;13.2
Boeuf, bavette d'aloyau crue;133;20.4;0;5.67
Boeuf, bavette d'aloyau grillée/poêlée;162;25;0;6.94
Boeuf, boule de macreuse crue;118;21.8;0;3.36
Boeuf, boule de macreuse grillée/poêlée;144;26.7;0;4.11
Boeuf, boule de macreuse rôtie/cuite au four;147;27.3;0;4.2
Boeuf, collier braisé;184;33;0;5.8
Boeuf, collier cru;198;20.1;0.78;12.7
Boeuf, côte crue;251;18.7;0;19.6
Boeuf, entrecôte crue;231;19.4;0;17.1
Boeuf, entrecôte, partie maigre grillée/poêlée;198;25.5;0;10.7
Boeuf, faux-filet cru;152;22.3;0.6;6.74
Boeuf, faux-filet grillé/poêlé;182;27.1;0;8.17
Boeuf, faux-filet rôti/cuit au four;194;28.8;0;8.71
Boeuf, filet cru;132;21.6;0.22;4.95
Boeuf, gîte à la noix cru;187;20.7;0;11.5
Boeuf, gîte à la noix cuit;102;21;0.2;1.9
Boeuf, hampe crue;154;19;0;8.63
Boeuf, hampe grillée/poêlée;174;21.6;0;9.76
Boeuf, jarret bouilli/cuit à l'eau;161;31;0;4.1
Boeuf, joue crue;136;22.3;0.4;5.02
Boeuf, joue, braisée ou bouillie/cuite à l'eau;236;39.2;0;8.82
Boeuf, onglet cru;138;19.9;0.62;6.18
Boeuf, onglet grillé/poêlé;171;23;0;8.8
Boeuf, paleron cru;144;21.2;0;6.54
Boeuf, paleron, braisé ou bouilli/cuit à l'eau;251;36.8;0.2;11.4
Boeuf, plat de côtes braisé ou bouilli/cuit à l'eau;269;37.3;0;13.3
Boeuf, plat de côtes cru;287;18.4;0;23.7
Boeuf, queue bouillie/cuite à l'eau;196;28;0;9.3
Boeuf, queue crue;203;21.5;0.23;12.9
Boeuf, rond de gîte cru;111;22.9;0.38;2.02
Boeuf, rosbif rôti/cuit au four;126;24.1;0.3;3.16
Boeuf, rumsteck cru;118;23.5;0.4;2.5
Boeuf, rumsteck grillé/poêlé;138;29;traces;2.1
Boeuf, steak haché 10% MG cru;170;20;0;10
Boeuf, steak haché 10% MG cuit;210;26.1;0;11.8
Boeuf, steak haché 15% MG cru;215;20.2;0.47;14.8
Boeuf, steak haché 15% MG cuit;239;23.6;0;16.1
Boeuf, steak haché 20% MG cru;249;17.2;0;20
Boeuf, steak haché 20% MG cuit;265;23;0;19.2
Boeuf, steak haché 5% MG cru;130;21.9;0.3;4.59
Boeuf, steak haché 5% MG cuit;155;25.5;0;5.85
Boeuf, steak haché, cuit (aliment moyen);229;23.8;0;14.9
Boeuf, steak ou bifteck cru;229;18.7;0.06;17.2
Boeuf, steak ou bifteck grillé/poêlé;128;27.6;0;1.95
Boeuf, tende de tranche crue;116;23.1;0.57;2.34
Boeuf, tende de tranche grillée/poêlée;141;28.7;0;2.92
Boeuf, tende de tranche rôtie/cuite au four;146;29.8;0;3.03
Boeuf, à bourguignon ou pot-au-feu, cru;164;24;0;7.5
Boeuf, à bourguignon ou pot-au-feu, cuit;172;34;0;4.05
Boeuf, épaule crue;130;21.4;0;4.97
Bogue, crue;92.1;17.9;0.53;2.03
Boisson au riz, nature, préemballée;52.2;0.23;10.8;1
Boisson au soja et jus de fruits concentrés, préemballée;56.2;2.3;9.5;1
Boisson au soja, aromatisée, sucrée, enrichie en calcium, préemballée;43.2;3.01;2.89;1.8
Boisson au soja, aromatisée, sucrée, non enrichie, préemballée;61.9;3.08;7.54;1.8
Boisson au soja, nature, enrichie en calcium, préemballée;44.2;3.42;2.18;2.05
Boisson au soja, nature, non enrichie, préemballée;42.4;3.19;1.87;2.1
Boisson au soja, préemballée (aliment moyen);46.1;3.21;2.93;2.04
Boisson au thé, aromatisée, sans précision sur la teneur en sucres et édulcorants (aliment moyen);21.1;0.017;5.26;0.0023
Boisson au thé, aromatisée, sans sucres ajoutés, avec édulcorants;0.53;0.000025;0.22;0.000015
Boisson au thé, aromatisée, sucrée;23.2;0.02;5.78;0.0027
Boisson au thé, aromatisée, sucrée, avec édulcorants;17.1;0.027;4.25;0.022
Boisson au thé, aromatisée, à teneur réduite en sucres;14.9;0.00001;3.75;0.000011
Boisson au(x) fruit(s) et au lait;47.7;0.68;10.7;0.041
Boisson aux fruits avec de la purée de fruits type smoothie (teneur en fruits >= 50%), sans sucres ajoutés, rayon frais;67.5;0.8;12.1;1.45
Boisson aux fruits avec de la purée de fruits type smoothie (teneur en fruits >=50%), enrichie en vitamine(s);51.3;0.52;11.5;0.45
Boisson aux fruits pour bébé dès 4/6mois;35.1;0.25;8.57;0.5
"Boisson concentrée à diluer, sans sucres ajoutés, avec édulcorants, type ""sirop 0%""";19.5;0.25;3.79;0.5
Boisson gazeuse aromatisée, sans fruit, sans précision sur la teneur en sucres et édulcorants (aliment moyen);27.6;0.0067;6.87;0.0071
Boisson gazeuse aromatisée, sans fruit, sans sucres ajoutés, avec édulcorants;0.23;0.000022;0.063;0.000022
Boisson gazeuse aromatisée, sans fruit, sucrée;34.5;0.0016;8.28;0.043
Boisson gazeuse aromatisée, sans fruit, sucrée, avec édulcorants;22.4;0.0072;5.58;0.000015
Boisson gazeuse aux fruits (teneur en fruits < 10%), sans sucres ajoutés, avec édulcorants;2.06;0.063;0.45;traces
Boisson gazeuse aux fruits (teneur en fruits < 10%), sans sucres ajoutés, sans édulcorants;16.7;0;4.17;0
Boisson gazeuse aux fruits (teneur en fruits < 10%), sucrée;33.6;0.011;8.36;0.015
Boisson gazeuse aux fruits (teneur en fruits < 10%), sucrée, avec édulcorants;27.2;0.0016;6.79;0.00049
Boisson gazeuse aux fruits (teneur en fruits < 10%), à teneur réduite en sucres;28.7;0.0067;7.15;0.1
Boisson gazeuse aux fruits (teneur en fruits >= 10% et < 50%), sans sucres ajoutés, avec édulcorants;3.69;0.027;0.91;0.02
Boisson gazeuse aux fruits (teneur en fruits >= 10% et < 50%), sucrée;46.4;0.028;11.3;0.0097
Boisson gazeuse aux fruits (teneur en fruits >= 10% et < 50%), sucrée, avec édulcorants;28.1;0.022;6.92;0.000013
Boisson gazeuse aux fruits (teneur en jus non spécifiée), sucrée (aliment moyen);44.6;0.025;10.9;0.01
Boisson gazeuse à la pomme (teneur en fruits >= 50%), sans sucres ajoutés;30;0;7.5;0
Boisson infantile céréales lactées (aliment moyen);86;2.22;12.6;2.78
Boisson infantile céréales lactées aux fruits pour le goûter dès 4/6 mois;67.6;1.75;7.7;3
Boisson infantile céréales lactées aux légumes pour dîner dès 4/6 mois;82.1;2.14;11.6;2.83
Boisson infantile céréales lactées pour le petit déjeuner;85.5;1.9;12.7;2.89
Boisson infantile céréales lactées pour le petit déjeuner dès 12 mois;86.3;2.23;12.6;2.78
Boisson infantile céréales lactées pour le petit déjeuner dès 4/6 mois;80.7;1.98;12.1;2.7
Boisson infantile céréales lactées pour le petit déjeuner dès 8/9 mois;81.2;2.36;11.6;2.8
Boisson infantile lactées aux fruits pour le goûter dès 4/6 mois (sans céréales);72.5;1.85;10.4;2.6
Boisson lactée aromatisée (sans précision sur l'arôme), sucrée, au lait partiellement écrémé, enrichie et/ou restaurée en vitamine(s) et/ou minéraux (aliment moyen);61;2.65;10.7;0.84
Boisson lactée aromatisée au café, sucrée, au lait partiellement écrémé, enrichie en vitamine(s) et/ou minéraux;50.6;2.96;8.9;0.38
Boisson lactée aromatisée au café, sucrée, au lait partiellement écrémé, non enrichie;70.3;3.12;8.84;2.33
Boisson lactée aromatisée au chocolat, sucrée, au lait partiellement écrémé, enrichie en vitamine(s) et/ou minéraux;66.5;3.02;10.8;1.15
Boisson lactée aromatisée au chocolat, sucrée, au lait partiellement écrémé, non enrichie;72.8;3.49;11;1.58
Boisson lactée aromatisée à la fraise, sucrée, au lait partiellement écrémé, enrichie en vitamine D;58.8;2.53;10.7;0.72
Boisson lactée aromatisée à la vanille, sucrée, au lait partiellement écrémé, enrichie en vitamine D;57.4;2.04;11;0.6
Boisson plate au(x) fruits et au(x) légume(s);42.9;0.31;10;0.12
Boisson plate aux fruits (teneur en fruits < 10%), sans sucres ajoutés, avec édulcorants;4.07;0.06;0.96;0
Boisson plate aux fruits (teneur en fruits < 10%), sucrée;25.6;0.13;6.39;0.11
Boisson plate aux fruits (teneur en fruits < 10%), sucrée, rayon frais, enrichie en vitamine(s);33.7;0;8.42;0
Boisson plate aux fruits (teneur en fruits >= 10% et < 50%), sans sucres ajoutés;13;0.052;3.18;0.0067
Boisson plate aux fruits (teneur en fruits >= 10% et < 50%), sucrée;41.1;0.13;9.92;0.14
Boisson plate aux fruits (teneur en fruits >= 10% et < 50%), sucrée, avec édulcorants;23.3;0.06;5.83;0.06
Boisson plate aux fruits (teneur en fruits >= 10% et < 50%), sucrée, enrichie en vitamine(s);38;0.00002;9.49;0.00002
Boisson plate aux fruits (teneur en fruits >= 10% et < 50%), à teneur réduite en sucres;18.8;0.22;4.71;0.22
Boisson plate aux fruits (teneur en fruits >= 50%), rayon ambiant;41.7;0.19;10;0.11
Boisson plate aux fruits (teneur en fruits >= 50%), rayon ambiant, enrichie en vitamine(s);45.1;0.22;10.9;0.000067
Boisson plate aux fruits (teneur en fruits non spécifiée), sans précision sur la teneur en sucres et édulcorants ni sur l'enrichissement (aliment moyen);39.3;0.18;9.38;0.13
Boisson plate aux fruits (teneur en fruits non spécifiée), sucrée;45.8;0.1;11.2;0.07
Boisson pour le sport, sucrée;21.7;0.000013;5.41;0.000013
Boisson pour le sport, sucrée, avec édulcorants;19.3;0.000025;4.82;0.000023
"Boisson préparée à partir de boisson concentrée à diluer type menthe, fraise, etc, sans sucres ajoutés, avec édulcorants, type ""sirop 0%"", diluée dans l'eau";6;0.25;1.5;0
Boisson préparée à partir de sirop ou de boisson concentrée à diluer type menthe, fraise, etc, diluée dans l'eau, sans précision sur la teneur en sucres et édulcorants (aliment moyen);29.2;0.071;7.21;0
Boisson préparée à partir de sirop à diluer type menthe, fraise, etc, sucré, dilué dans l'eau;31.2;0.055;7.7;0
Boisson rafraîchissante sans alcool (aliment moyen);27.9;0.06;6.86;0.023
Boisson végétale, préemballée (aliment moyen);43.6;2.68;2.38;2.33
Boisson à base de plantes pour bébé;23.2;0.25;5.8;0.5
Boisson à l'aloe vera, sucrée;32.9;0.094;8.11;0
Boisson à l'amande, nature, sans sucres ajoutés, non enrichie, préemballée;35.8;1.06;0.68;3.2
Boisson à l'amande, préemballée (aliment moyen);35.8;1.06;0.68;3.2
Boisson à l'amande, sucrée, enrichie en calcium, préemballée;43.9;0.69;3.96;2.8
Boisson à l'avoine, nature, sans sucres ajoutés, non enrichie, préemballée;41;0.25;7.78;1.1
Boisson à l'eau minérale ou de source, aromatisée, sans précision sur la teneur en sucres et édulcorants (aliment moyen);1.88;0.000097;0.47;0.000046
Boisson à l'eau minérale ou de source, aromatisée, sans sucres ajoutés, avec édulcorants;0.0017;0.0001;0.0001;0.0001
Boisson à l'eau minérale ou de source, aromatisée, sans sucres ajoutés, sans édulcorants;0.096;0.000026;0.026;0.000026
Boisson à l'eau minérale ou de source, aromatisée, sucrée;16.2;0.00046;4.05;traces
Boisson à la châtaigne, nature, préemballée;67.9;0.21;13.5;1.4
Boisson à la noix de coco, nature, préemballée;29.9;0.21;2.75;2.1
Boisson à la sève de bouleau;2.8;0.063;0.7;0.063
Boisson énergisante, sans précision sur la teneur en sucres et édulcorants (aliment moyen);35.2;0.097;8.77;0.0016
Boisson énergisante, sans sucres ajoutés, avec édulcorants, enrichie en vitamines;8.57;0.11;2.06;0.0091
Boisson énergisante, sucrée;40.9;0.095;10.2;traces
Boisson énergisante, sucrée, avec édulcorants;27.6;0.042;6.86;0.000046
Bonbon dragéifié;378;0.53;89.9;1.94
Bonbon dur et sucette;384;0.16;95.3;0.18
Bonbon dur et sucette, sans sucres;235;0.081;96;0.44
Bonbon dur type collier, sifflet, sucette, pastille, au dextrose;376;0.018;91.1;1.35
Bonbon dur, au caramel;416;1.33;86.6;7.09
Bonbon gélifié;339;4.88;76.9;0.53
Bonbon gélifié à la réglisse, type rouleau ou batonnet;347;3.62;75.6;1.55
Bonbon tendre;392;0.94;84.3;5.1
Bonbon tendre, au caramel;415;2.23;79.1;9.98
Bonbon tendre, au caramel enrobé de chocolat;446;3.29;69.6;16.8
Bonite ou bonite à dos rayé, crue;161;22.3;0;8.01
Bouchée apéritive de fromage au lait de vache non affiné, fourrée ou enrobée;274;11.3;2.92;24
Bouchée chocolat fourrage fruits à coques et/ou praliné;558;9.1;51.5;34.7
Bouchée à la reine, au poisson et fruits de mer, faite maison;208;6.72;13.7;13.8
Bouchée à la reine, garnie (aliment moyen);252;6.42;19.1;16.3
Bouchée à la reine, à la viande/volaille/quenelle;296;6.12;24.5;18.9
Bouchée/bonbon au chocolat fourrage gaufrettes ou biscuit;521;6.5;55.1;29.4
Bouchées ou émincé au soja et blé (ne convient pas aux véganes ou végétaliens), préemballé;185;17.6;8.19;7
Bouchées ou émincé végétal au soja et blé (convient aux véganes ou végétaliens), préemballé;157;19.5;6.76;3.7
Boudin antillais, à cuire;231;11.5;9.2;16.5
Boudin blanc truffé, à cuire;247;10.6;9.01;18.4
Boudin blanc, grillé/poêlé;220;9.89;6.6;17.1
Boudin blanc, à cuire;244;10;3.64;21
Boudin noir, grillé/poêlé;246;11.9;3.78;20.3
Boudin noir, à cuire;297;12.2;0.29;27.1
Boudin, grillé/poêlé (aliment moyen);238;11.3;4.59;19.4
Bouillon de boeuf, déshydraté;232;10.2;18;13.3
Bouillon de boeuf, déshydraté reconstitué;6.14;0.85;0.36;0.15
Bouillon de légumes, déshydraté;287;9.66;26;16
Bouillon de légumes, déshydraté reconstitué;4.78;0.34;0.51;0.16
Bouillon de viande et légumes type pot-au-feu, dégraissé, déshydraté;197;10.8;30.9;3.1
Bouillon de viande et légumes type pot-au-feu, non dégraissé, déshydraté;212;11.6;28.9;5.4
Bouillon de viande et légumes type pot-au-feu, prêt à consommer;5.76;0.53;0.24;0.3
Bouillon de volaille, déshydraté;193;13;17;8
Bouillon de volaille, déshydraté reconstitué;7.19;1.23;0.28;0.13
Boules de maïs soufflées au miel, enrichies en vitamines et minéraux;384;5.63;86.6;0.9
Boules de maïs soufflées au miel, non enrichies en vitamines et minéraux;389;5.84;87.3;1.41
Boulette d'Avesne;355;20.9;traces;30
Boulette végétale au soja et/ou blé, préemballée;211;17.6;7.98;10.6
Boulettes au boeuf et à l'agneau (type kefta), préemballées, crues;220;14.9;9.7;13.3
Boulettes au boeuf et à l'agneau (type kefta), préemballées, cuites;235;15.7;7.5;15.7
Boulettes au boeuf, cuites;217;18.5;5.65;13.3
Boulettes au boeuf, à la sauce tomate, préemballées;117;9;5.5;6.5
Boulettes au porc et au boeuf (à la suédoise), préemballées, crues;254;17.4;4.8;18.2
Boulettes au porc et au boeuf (à la suédoise), préemballées, cuites;258;14.4;7.7;18.6
Boulgour de blé, cru;347;11.7;65.8;1.42
Boulgour de blé, cuit, sans sel ajouté;131;4.31;24.1;1
Bresaola;172;32.8;0.49;4.3
Bretzel, pain frais;330;9.18;54.6;7.1
Brick à l'oeuf, fait maison, cuit;255;10.4;12.3;18.1
Brick à la pomme de terre, fait maison, cuit;215;3.25;19.6;13.4
Brie de Meaux;276;21.4;1.17;20.7
Brie de Melun;288;22;traces;22.2
Brie, sans précision;345;17.6;0.68;30.4
Brioche (ou briochettes) aux pépites de chocolat ou fourrée au chocolat, préemballée;352;8.17;51.1;12.1
Brioche fourrée aux fruits, préemballée;326;5.81;52.4;9
"Brioche fourrée crème pâtissière (type ""chinois""), préemballée";267;5.81;45.7;6
Brioche nature, artisanale;420;11.3;50.7;19.1
Brioche nature, préemballée;356;7.99;52.7;12.1
Brioche pur beurre (ex : gâche vendéenne) nature, préemballée;361;8.21;51.1;13.3
Brioche, sans précision (aliment moyen);363;8.41;52.1;13
Brochet, cru;87.7;18.8;1;0.94
Brochet, rôti/cuit au four;100;23.1;0;0.88
Brochette d'agneau;137;13.2;2.54;7.93
Brochette de boeuf, cuite;136;21.9;0.33;5.2
Brochette de crevettes;140;16.4;1.6;7.38
Brochette de poisson;127;18;0.86;5.71
Brochette de porc, crue;131;15.6;2.1;6.5
Brochette de volaille, cuite;134;23.1;1.39;4
Brochette mixte de viande;208;19.7;1.02;13.8
Brocoli, bouilli/cuit à l'eau (aliment moyen);21.8;2.19;1.03;0.5
Brocoli, bouilli/cuit à l'eau, croquant;22.2;2.5;1.23;0.4
Brocoli, bouilli/cuit à l'eau, fondant;21.8;2.19;1.03;0.5
Brocoli, cru;31.9;2.9;2.15;0.36
Brocoli, cuit (aliment moyen);30;3.17;1.79;0.6
Brocoli, cuit à la vapeur;38;4.13;2.53;0.7
Brocoli, purée;29;2.5;2.75;0.38
Brocoli, surgelé, cru;26.4;2.78;1.5;0.42
Brousse (fromage de brebis frais au lactosérum);142;9.38;4.81;9.36
Brownie au chocolat et aux fruits à coques, préemballé;466;6.58;45.9;27.7
Brownie au chocolat, préemballé;458;5.94;50.6;25.4
Brèdes chou de Chine ou bok choy ou pak choï, tiges et feuilles, cuites à la vapeur, prélevées à La Réunion (Brassica rapa subsp. Chinensis);16.4;1.69;1.7;0.3
Brème, cru;108;16.9;1.03;4
Bulot ou buccin, cru;131;23.8;7.61;0.57
Bulot ou buccin, cuit;97.7;20.7;2.69;0.47
Burger au poisson, de restauration rapide;263;12.2;26.7;11.5
Burger au poulet, de restauration rapide;249;12.7;23.8;11
Burger au poulet, préemballé;230;12.4;25.2;8.43
Burrata;259;10.8;0.93;23.4
Burritos au boeuf;170;8;14.3;8.5
Bâtonnet pané soja et blé (convient aux véganes ou végétaliens), préemballée;245;16.9;18.8;10
Bûche de Noël pâtissière;363;4.25;39.8;20.4
Bûche glacée;219;2.8;29.8;9.61
Cabillaud ou morue du Pacifique, cru;64.8;15.3;0;0.41
Cabillaud, cru;77.4;18.1;traces;0.57
Cabillaud, cuit à la vapeur;106;24.5;traces;0.95
Cabillaud, cuit, sans précision (aliment moyen);100;23.3;traces;0.76
Cabillaud, rôti/cuit au four;94.6;22.3;traces;0.6
Cacahuète caramélisée ou chouchou;544;12.9;51.4;29.7
Cacahuète enrobée d'un biscuit salé ou aromatisé, pour apéritif;518;15.8;45.4;29.7
Cacahuète enrobée de chocolat dragéifiée;499;9.5;55.9;25
Cacahuète, grillée à sec, salée;615;21.6;17.9;47.7
Cacahuète, grillée, aromatisée;598;22.8;14.6;46.6
Cacahuète, grillée, salée;635;22.9;14.2;50.8
Cacahuète, grillée, sans sel ajouté;644;23.5;14.4;51.9
Cacahuète, sans sel ajouté;623;22.8;14.8;49.1
Cacao, sans sucres ajoutés, poudre soluble;387;22.4;11.6;20.6
Café au lait ou cappuccino au chocolat, poudre soluble;384;11.2;63;9
Café au lait ou cappuccino, poudre soluble;416;12.2;70.1;8.8
Café au lait, café crème ou cappuccino, instantané ou non, sans sucres ajoutés, prêt à boire;21.5;1.39;2.31;0.76
Café décaféiné, instantané, sans sucres ajoutés, prêt à boire;2.1;0.12;0.4;0.002
Café décaféiné, non instantané, sans sucres ajoutés, prêt à boire;4.42;0.1;0.6;0.18
Café expresso, non instantané, sans sucres ajoutés, prêt à boire;6.54;0.25;1.16;0.2
Café, décaféiné, poudre soluble;352;11.6;76;0.2
Café, instantané, sans sucres ajoutés, prêt à boire;1.64;0.1;0.3;0.004
Café, moulu;341;13.9;20.3;13.9
Café, non instantané, sans sucres ajoutés, prêt à boire;5.78;0.25;1.35;0.018
Café, poudre soluble;291;18.5;41.9;1.1
Caille, viande crue;128;21.8;0;4.53
Caille, viande et peau crues;140;19.6;0;6.8
Caille, viande et peau cuites;206;26.8;0;10.9
Cake aux fruits (confits et/ou raisins secs), préemballé;360;4.19;55.2;12.6
Cake salé (garniture : fromage, légumes, viande, poisson, volaille, etc.), préemballé;321;11.6;25.6;18.4
Calisson d'Aix en Provence;440;7.97;59.8;18
Calmar ou calamar ou encornet, bouilli/cuit à l'eau;149;32.5;1.64;1.4
Calmar ou calamar ou encornet, cru;77;14.4;2.17;1.19
Calmar ou calamar ou encornet, frit ou poêlé avec matière grasse;173;17.9;8.45;7.48
Calmar ou calamar ou encornet, à la romaine (beignet), préemballé;229;8.69;26.7;9.5
Camembert au lait cru ou thermisé;267;20.7;traces;20.3
Camembert au lait pasteurisé;275;19.2;1.29;21.5
Camembert, sans précision sur le type de lait (pasteurisé ou cru);280;19.5;traces;22.5
Canard en sauce (poivre vert, chasseur, etc.), préemballé;145;9.55;10.2;7.3
Canard, cuisse avec peau, sans os, crue;104;18.7;0.3;3.1
Canard, magret cru;337;17.9;0.1;29.4
Canard, magret fumé;362;18;0.5;32
Canard, magret grillé/poêlé;188;26.7;0;9.05
Canard, viande crue;127;18.3;0;5.95
Canard, viande et peau crues;273;17.4;0;22.6
Canard, viande et peau rôties/cuites au four;331;19;0;28.4
Canard, viande rôtie/cuite au four;194;23.3;0;11.2
Cancoillotte (spécialité fromagère fondue);151;13.8;0.48;10.5
Canelé;298;5;61;3.2
Canneberge ou cranberry, séchée, sucrée;332;0.25;76.4;1
Cannelle, poudre;243;3.99;27.5;1.24
Cantal;378;25.3;traces;31
Cantal entre-deux;383;26.6;traces;30.5
Cantal jeune;363;24.7;traces;29.1
Capelan, cru;90;18.7;0;1.71
Carambole, chair et peau, crue;28.4;1.04;3.83;0.33
Caramel liquide ou nappage caramel;324;0;81;0
Carangue, cru;104;19.9;0;2.7
Cardamome, poudre;321;10.8;40.5;6.7
Cardine franche, crue;93.4;19.9;0;1.53
Cardon, cru;13.7;0.7;1.7;0.1
Cardon, cuit;22;0.76;3.63;0.11
Carotte, appertisée, égouttée;21.8;0.7;3.29;0.19
Carotte, bouillie/cuite à l'eau (aliment moyen);29.6;0.25;5.73;0.3
Carotte, bouillie/cuite à l'eau, croquante;33.1;0.75;6.33;0.3
Carotte, bouillie/cuite à l'eau, fondante;29.6;0.25;5.73;0.3
Carotte, crue;30.2;0.78;5.16;0.5
Carotte, cuite (aliment moyen);33;0.37;6.24;0.2
Carotte, cuite à la vapeur;40.3;0.63;7.33;0.3
Carotte, déshydratée;317;8.1;56;1.49
Carotte, purée;30.1;0.88;5.06;0.3
Carotte, purée cuisinée à la crème, préemballée;43.7;1.44;4.57;1.6
Carotte, surgelée, crue;33.6;0.78;4.95;0.46
Carpaccio de boeuf, avec marinade (huile, herbes, fromage), fait maison;271;15.2;0.55;23
Carpaccio de saumon avec marinade, fait maison;238;16.9;0.22;18.8
Carpe,  élevage, crue;114;17.7;0;4.76
Carpe, rôtie/cuite au four;151;21.6;traces;7.17
Carrelet ou plie ou plie commune, cru;88.6;20;traces;0.94
Carrelet ou plie ou plie commune, cuit à la vapeur;93;19;traces;1.89
Carrelet ou plie ou plie commune, pané, frit;271;14.3;15.2;16.8
Carré de l'Est;318;18.4;0.83;27
Carvi, graine;334;19.8;11.9;14.6
Cassis, cru;70.2;1.4;9.68;0.41
Cassoulet au canard ou oie, appertisé;161;10.5;10.1;7.86
Cassoulet au porc, appertisé;132;8.3;8.6;6.3
Cassoulet, appertisé;129;8.06;9.41;5.77
Caviar d'aubergine, préemballé;154;1.28;4.4;13.8
Caviar de tomates;218;2.19;6.8;19.2
Caviar, semi-conserve;254;25;traces;17.1
Cerf, viande crue;114;23;0;2.42
Cerf, viande rôtie/cuite au four;150;30.2;0;3.19
Cerfeuil, frais;48.3;3.31;6.25;0.55
Cerfeuil, séché;302;23.2;37.8;3.9
Ceriser, chair et peau, sans noyau, crue;53.7;0.81;13;0.3
Cervelas;278;11.9;1.56;24.8
Cervelas obernois;305;13;1;27.5
Cervelas à l'ail, pur porc;297;12.5;0.2;27.4
Cervelle, agneau, crue;121;10.4;0.49;8.58
Cervelle, agneau, cuite;142;12.6;0.19;10.2
Cervelle, porc, braisée;174;12.4;0.05;13.8
Cervelle, porc, crue;128;10.3;1.02;9.21
Cervelle, veau, crue;116;10.3;0.33;8.21
Cervelle, veau, cuite;135;11.5;0.6;9.63
Chabichou (fromage de chèvre);305;19.4;1.5;24.8
Chair à saucisse crue;323;14.7;0.6;29.1
Chair à saucisse, pur porc, crue;258;16.9;0;21.2
Champagne;76.1;0.3;1.4;0
Champignon de Paris ou champignon de couche, appertisé, égoutté;18.3;2;0.64;0.37
Champignon de Paris ou champignon de couche, bouilli/cuit à l'eau;28.7;2.17;3;0.47
Champignon de Paris ou champignon de couche, cru;21;2.11;1.83;0.36
Champignon de Paris ou champignon de couche, sauté/poêlé, sans matière grasse;38.4;4.44;4.53;0.6
Champignon de Paris ou champignon de couche, surgelé, cru;16.1;1.87;0.93;0.2
Champignon, chanterelle ou girolle, crue;24.7;1.49;1.77;0.53
Champignon, cèpe, cru;28.8;3.23;2;0.49
Champignon, lentin comestible ou shiitaké, cuit;60.9;1.56;12.3;0.22
Champignon, lentin comestible ou shiitaké, séché;316;9.58;63.9;0.99
Champignon, morille, crue;23.5;3.12;0.1;0.57
Champignon, pleurote, crue;26.8;3.31;1.5;0.41
Champignon, tout type, appertisé, égoutté;24.9;1.87;2.56;0.29
Champignon, tout type, cru;24.3;2.42;2.25;0.34
Champignons à la grecque, préemballés;76.3;2.07;3.53;5.47
Chanvre ou chènevis, graine décortiquée;617;30.8;5.38;48.8
Chaource;278;17.3;0.58;22.9
Chapelure;365;9.41;74.3;1.6
Chapon, viande et peau crues;195;19.9;0;12.8
Chapon, viande et peau rôties/cuites au four;221;29;0;11.7
Charcuterie (aliment moyen);241;18.6;1.94;17.5
Charlotte aux fruits;200;5.16;28.2;6.64
Chausson aux pommes;360;4.17;42.2;18.7
Chayote ou christophine ou chouchou, bouillie/cuite à l'eau;21.6;0.62;2.29;0.48
Chayote ou christophine ou chouchou, chair sans peau, sans noyau, cuite à la vapeur, prélevée à La Réunion (Sechium edule);20.9;0.63;3.5;0.3
Chayote ou christophine ou chouchou, crue;19.1;0.82;2.8;0.13
Cheddar;399;24.7;1.2;32.6
Cheeseburger, de restauration rapide;290;13.7;22.3;15.8
Cheeseburger, préemballé;265;13.6;22.7;13
Cheesecake, préemballé;337;5.44;34.1;19.7
Cheval, entrecôte crue;118;22.1;0;3.34
Cheval, entrecôte grillée/poêlée;169;28.2;0;6.24
Cheval, faux-filet cru;121;22.2;0;3.58
Cheval, faux-filet grillé/poêlé;163;26.6;0;6.27
Cheval, faux-filet rôti/cuit au four;173;28.3;0;6.68
Cheval, steak ou bifteck cru;129;21.4;0.4;4.6
Cheval, tende de tranche crue;106;22.7;0;1.68
Cheval, tende de tranche grillée/poêlée;135;27.9;0;2.58
Cheval, tende de tranche rôtie/cuite au four;144;29.7;0;2.75
Cheval, viande crue;132;20.2;0.5;5.5
Cheval, viande rôtie/cuite au four;138;28;0;2.85
Chevreau, viande crue;103;20.6;0;2.31
Chevreau, viande cuite;136;27.1;0;3.03
Chevreuil, viande crue;110;23;0;2
Chevreuil, viande rôtie/cuite au four;174;32.6;0;4.8
Chevrot (fromage de chèvre);263;17.2;1.42;21.1
Chewing-gum, sans précision sur la teneur en sucres (aliment moyen);263;0.23;79.9;0.4
Chewing-gum, sans sucres;206;0.22;76;0.25
Chewing-gum, sucré;360;0.25;86.4;0.65
Chia, graine, séchée;454;16.5;7.72;30.7
Chicorée et café, instantané, sans sucres ajoutés, prête à boire (reconstituée avec de l'eau);27.8;0.56;6.06;0.3
Chicorée et café, instantané, sans sucres ajoutés, prête à boire (reconstituée avec du lait demi-écrémé);53.7;3.74;5.9;1.62
Chicorée et café, poudre soluble;332;9.3;66.9;0.35
Chicorée rouge, crue;18.9;1.4;1.6;0.1
Chicorée verte, crue;16.1;1.9;0.5;0.5
Chicorée, instantanée, sans sucres ajoutés, prête à boire (reconstituée avec du lait demi-écrémé);93.5;traces;7.1;7.1
Chicorée, poudre soluble;323;3.3;57.2;2.5
Chili con carne, préemballé;118;7.13;13;3.35
Chinchard gras, cru;147;19.6;0;7.66
Chinchard maigre, cru;96.7;18.7;traces;2.42
Chinchard, cru;116;19;0;4.42
Chipolata crue;253;15.8;1;20.6
Chipolata cuite;283;18.8;0.8;22.4
Chips de maïs ou tortilla chips, aromatisé;499;6.53;59.1;25.4
Chips de maïs ou tortilla chips, nature;488;6.1;62.6;22.5
Chips de pommes de terre nature ou aromatisées;532;6;51;32.7
Chips de pommes de terre nature ou aromatisées, allégées en matière grasse (et assimilés );481;6.57;61.4;22.1
Chips de pommes de terre nature ou aromatisées, sans sel ajouté;503;6.2;47.6;30.8
Chips de pommes de terre nature ou aromatisées, à l'ancienne;551;5.62;46.7;36.9
Chips, beignet ou pétale à la crevette;508;3.1;63.7;26.6
Chocolat au lait aux céréales croustillantes, tablette;515;7.15;60.6;26.6
Chocolat au lait aux fruits secs (noisettes, amandes, raisins, praline), tablette;559;8.43;48.7;35.9
Chocolat au lait fourré au praliné, tablette;559;7.29;52.9;34.9
Chocolat au lait sans sucres ajoutés, avec édulcorants, tablette;487;5.75;54.2;34.6
Chocolat au lait, tablette;550;7.5;58.9;30.8
Chocolat blanc aux fruits secs (noisettes, amandes, raisins, praliné) , tablette;579;7.64;48;39.1
Chocolat blanc, tablette;563;6.16;57.1;34.2
Chocolat chaud, boisson instantanée, sucrée, enrichie en vitamines, prête à boire (reconstituée avec du lait demi-écrémé);71.4;4.08;9.91;1.71
Chocolat chaud, boisson instantanée, sucrée, prête à boire (reconstituée avec du lait demi-écrémé);65.9;3.78;9.5;1.42
Chocolat noir 40% de cacao et plus, à pâtisser, tablette;546;6.39;51.4;33.1
Chocolat noir 50 % de cacao environ, tablette;521;5.98;53;29.6
Chocolat noir 70 % de cacao environ, de dégustation, tablette;591;10.4;26.9;46.3
Chocolat noir aux fruits (orange, framboise, poire), tablette;539;6.8;45.3;34.4
Chocolat noir aux fruits secs (noisettes, amandes, raisins, praline), tablette;567;8.69;40.7;39
Chocolat noir fourrage confiseur à la menthe;445;2.9;70.2;16
Chocolat noir fourré praliné, tablette;559;6.38;52.4;34.8
Chocolat noir sans sucres ajoutés, avec édulcorants, en tablette;525;8.48;34.1;42.3
Chocolat, tablette (aliment moyen);552;7.57;50.4;34.2
Chop suey (porc ou poulet, légumes), préemballé;78.2;5;7.8;3
Chorizo;425;23.5;1.24;36.1
Chorizo supérieur, doux ou fort, type charcuterie en tranches;320;22.6;1.47;23.9
Chorizo supérieur, doux ou fort, type saucisse sèche;474;20.9;1.87;41.9
Chou blanc, bouilli/cuit à l'eau;20.8;1;3.23;0.3
Chou blanc, cru;35.2;1.38;4.63;0.6
Chou chinois pak choï ou pak choy (feuilles vertes ressemblant à des blettes), cru;14.6;1.5;1.2;0.2
Chou chinois pak choï ou pak choy (feuilles vertes ressemblant à des blettes), cuit;12.8;1.56;0.78;0.16
Chou chinois pé-tsaï, cru;16.4;1.25;2.1;0.2
Chou chinois pé-tsaï, sauté/poêlé;18.9;1.06;2.77;0.5
Chou de Bruxelles, appertisé, égoutté;37.8;2.5;4.1;0.53
Chou de Bruxelles, bouilli/cuit à l'eau;44.4;3.19;5.4;0.3
Chou de Bruxelles, cru;43.9;3.38;4.59;0.3
Chou de Bruxelles, surgelé, cru;45.2;3.78;4.69;0.41
Chou farci, préemballé;94.9;5.3;2;6.6
Chou frisé, cru;49.5;4.28;4.2;0.93
Chou frisé, cuit;29.7;1.9;3.63;0.4
Chou kale, cru;34.6;2.92;0.32;1.49
Chou romanesco ou brocoli à pomme, cru;29.7;2.95;2.2;0.3
Chou romanesco ou brocoli à pomme, cuit;34.5;3;2.03;0.8
Chou rouge, bouilli/cuit à l'eau;25.3;1.51;3.32;0.09
Chou rouge, cru;26.4;1.13;4.33;0.5
Chou rouge, cuit (aliment moyen);31.8;1.26;5.13;0.14
Chou rouge, cuit à l'étouffée;33.9;1.19;5.7;0.3
Chou vert, bouilli/cuit à l'eau;19;1.63;1.83;0.3
Chou vert, cru;24.4;1.43;2.74;0.14
Chou vert, cuit;24.1;1.03;3.04;0.45
Chou à la crème chantilly, Saint-honoré;337;4.63;22.9;25
Chou à la crème pâtissière;225;4.31;34.9;7.3
Chou à la crème, sans précision (chantilly ou pâtissière);325;4.5;25.1;22.9
Chou-fleur, bouilli/cuit à l'eau;20.9;1.6;1.6;0.46
Chou-fleur, cru;24.9;1.81;2.13;0.7
Chou-fleur, cuit à la vapeur;30.5;2.56;3.41;0.3
Chou-fleur, surgelé, cru;25.1;2.01;2.5;0.27
Chou-rave, bouilli/cuit à l'eau;28;1.8;4.4;0.11
Chou-rave, cru;25.1;1.7;2.44;0.1
Choucroute cuisinée aux lardons, sans garniture, égouttée, cuite;75.5;1.38;0.1;6.6
Choucroute garnie, préemballée;109;5.06;2.8;8.06
Chouquette;408;9.13;40.6;22.9
Châtaigne ou marron, appertisé;145;1.96;28.8;1.4
Châtaigne, bouillie/cuite à l'eau;123;2;23;1.38
Châtaigne, crue;189;2.02;36.8;1.76
Châtaigne, grillée;211;3.34;41.1;1.7
Ciboule ou ciboulette, fraîche;30.8;2.55;2.85;0.46
Cidre (aliment moyen);36.5;0.075;3.67;0.18
Cidre aromatisé aux fruits;38.4;0.25;7.07;0.6
Cidre bouché demi-sec;44.3;0.25;4.4;0.6
Cidre brut;35.9;0;2.62;0
Cidre doux;38.9;0.25;6.4;0.6
Cidre traditionnel;32.5;0;1.87;0
Citron givré ou orange givrée (sorbet);133;0.14;29.1;1.77
Citron vert ou lime, chair sans peau, sans pépins, cru;39.3;1.13;3.14;0.3
Citron, chair sans peau, sans pépins, cru;24.3;0.25;1.56;0.5
Citronnade, boisson plate au citron (teneur en fruits >= 10% et < 50%), sucrée;23.2;0.00003;5.77;0.005
Citrouille, chair sans peau, crue;29.7;1;5.79;0.1
Clafoutis aux fruits, rayon frais;198;5.21;29.4;6.39
Clam, praire ou palourde, bouilli/cuit à l'eau;99.2;16.2;5.33;1.48
Clam, praire ou palourde, cru;80.5;11.5;2.66;2.65
Clou de girofle;335;5.97;31.6;13
Clémentine ou mandarine, chair sans peau, sans pépins, crue;45.5;0.81;9.17;0.5
Cocktail ou boisson apéritive sans alcool à base de jus de fruits et de sirop;46;0.42;10.9;0
Cocktail ou boisson apéritive sans alcool à base de jus de fruits sans sirop;42.8;0.033;10.7;0.035
Cocktail type punch, 16% alcool, préemballé;159;0.6;17.8;0.6
Cocktail à base de rhum;121;0;7.74;2.19
Cocktail à base de whisky;166;traces;15.8;0.02
Coeur de palmier, appertisé, égoutté;41.5;2.51;5.5;0.56
Coeur, agneau, cru;118;16.5;0.21;5.68
Coeur, agneau, cuit;179;25;1.93;7.91
Coeur, boeuf, cru;103;18.5;0.6;2.95
Coeur, boeuf, cuit;133;23;0;4.5
Coeur, dinde, cru;135;16.7;0.4;7.44
Coeur, dinde, cuit;167;24.9;0;7.52
Coeur, porc, cru;114;17.3;1.32;4.36
Coeur, poulet, cru;149;15.6;0.71;9.33
Coeur, poulet, cuit;177;26.4;0.1;7.92
Coeur, veau, cru;105;17.2;0.08;3.98
Coing, cru;59;0.4;12.5;0.1
Cola, sans précision sur la teneur en sucres et édulcorants (aliment moyen);27.5;0.0056;6.88;0.0056
Cola, sans sucres ajoutés, avec édulcorants;1.04;0.000019;0.25;0.00002
Cola, sans sucres ajoutés, avec édulcorants, sans caféine;0.058;0.083;0.13;0.083
Cola, sucré;40.1;0.000026;10;0.000023
Cola, sucré, avec édulcorants;24.3;0.000025;6.07;0.000025
Cola, sucré, sans caféine;40.9;0.05;10.2;0.05
Compote d'abricot, préemballée;103;0.72;24.1;0.1
Compote de pomme, allégée en sucres, rayon ambiant;64.3;0.25;15.1;0.13
Compote de pomme, préemballée;107;0.25;25.8;0.23
Compote de pomme, sans précision sur la teneur en sucres ni sur le rayon (aliment moyen);93.5;0.25;22.4;0.2
Compote de pêche, préemballée;106;0.63;24.9;0.1
Compote de rhubarbe, préemballée;111;0.57;25.8;0.067
Compote ou assimilé, tout type de fruits, sans précision sur la teneur en sucres (allégée en sucres ou non, sans sucres ajoutés…) ni sur le rayon (aliment moyen);80.2;0.26;19.1;0.16
Compote, autres fruits, préemballée;101;0.25;23.9;0.072
Compote, tout type de fruits autres que pomme seule, allégée en sucres, préemballée, rayon ambiant;65.7;0.25;15.4;0.2
Compote, tout type de fruits, allégée en sucres, préemballée, rayon frais;63.8;0.17;14.7;0.073
Comté;413;27.8;traces;33.8
Concombre, chair et peau, cru;16.8;0.65;2.87;0.11
Concombre, chair sans peau, cru;11.1;0.56;2.23;0.5
Confiserie au chocolat dragéifiée;505;5.49;64.9;24.3
Confit de canard, appertisé;273;25.7;0.15;18.8
Confit de canard, viande (cuisse), sans peau, appertisé, réchauffé;195;32;traces;7.4
Confit de foie de porc;320;15.4;1.3;28.1
Confit de foie de volaille;361;13.7;6.22;31
Confiture d'abricot (extra ou classique);246;0.25;59.7;0.3
Confiture d'abricot, allégée en sucres;167;0.41;40.5;0.067
Confiture de cerise (extra ou classique);238;0.48;58.1;0.19
Confiture de figue (extra ou classique);243;0.63;59.1;0.17
Confiture de fraise (extra ou classique);248;0.25;60.5;0.5
Confiture de fraise, allégée en sucres;166;0.31;40.3;0.1
Confiture de framboise (extra ou classique);232;0.56;55.2;0.17
Confiture de framboise, allégée en sucres;167;0.68;39.2;0.14
Confiture de lait;340;6.84;61.7;7.35
Confiture de myrtille (extra ou classique);245;0.25;58.9;0.4
Confiture de mûre (extra ou classique);245;0.44;58.3;0.63
Confiture de prune, par ex. mirabelle, quetsche, reine-claude (extra ou classique);240;0.28;58.9;0.089
Confiture de pêche (extra ou classique);242;0.27;59.5;0.075
Confiture de rhubarbe (extra ou classique);239;0.26;58.6;0.057
Confiture ou marmelade ou gelée, tout type de fruits, non allégée en sucres (aliment moyen);244;0.33;59.3;0.28
Confiture ou marmelade, tout type de fruits, sans précision sur la teneur en sucres (aliment moyen);235;0.36;57.1;0.27
Confiture, autres fruits ou mélange de fruits (extra ou classique);244;0.36;59.8;0.15
Confiture, autres fruits ou mélange de fruits, allégée en sucres (extra ou classique);162;0.75;38;0.21
Congre ou congre commun, cru;127;18.3;3.15;4.6
Cookie au chocolat et aux fruits à coque (noisettes, amandes, noix de pécan…), préemballé;507;6.78;57;27.1
Cookie au chocolat, préemballé;493;6.44;61;23.8
Cookie aux cranberries et au chocolat blanc, préemballé;488;4.76;65.9;22.4
Cookie aux pépites de chocolat et à la noix de coco, préemballé;519;5.93;54.5;29.8
Coppa;284;25;1;20
Coq au vin;133;13;4;7
Coque, cuite;86.9;13.6;5.64;1.1
Coquille Saint-Jacques, noix et corail, crue;83;17;0.78;1.31
Coquille Saint-Jacques, noix et corail, cuite;110;20.2;3.22;1.77
Coquille Saint-Jacques, noix, crue;83.6;17.9;1.15;0.84
Corb, cru;87.2;20;0;0.8
Cordon bleu de volaille, préemballé;226;14;14.6;12.2
Coriandre, fraiche;22.3;2.13;0.87;0.52
Coriandre, graine;345;12.4;13;17.8
Corne de gazelle (pâtisserie orientale aux amandes en forme de croissant recouverte de sucre glace);474;8.55;60.2;22.1
Corned-beef, appertisé;191;23.2;0.1;10.9
Cornichon, aigre-doux;36;1.25;5;0.35
Cornichon, au vinaigre;16;1.06;0.78;0.6
Corégone lavaret ou lavaret, cru;115;20.5;0;3.72
Coulirou, cru;70.9;17.5;0;0.1
Coulis de fruits rouges (framboises, fraises, groseilles, cassis);124;0.63;27.7;0.5
Coulommiers;280;18.8;traces;23
Coupe glacée parfum pêche Melba ou poire Belle-Hélène;160;1.46;28.9;4.07
Coupe glacée type café ou chocolat liégeois;210;2.71;28.7;9.24
Courge butternut (doubeurre), chair sans peau, bouillie/cuite à l'eau;28.2;0.69;4.56;0.2
Courge butternut (doubeurre), chair sans peau, crue;30.5;1;5.4;0.1
Courge butternut (doubeurre), chair sans peau, cuite;28.9;1.06;5.24;0.5
Courge hokkaïdo, chair sans peau, crue;56.1;1.4;9.98;0.6
Courge melonnette, chair sans peau, crue;30.8;0.75;5.98;0.13
Courge musquée, chair sans peau, crue;23.5;0.55;4.6;0.1
Courge spaghetti, chair sans peau, crue;32.3;0.64;5.41;0.57
Courge spaghetti, chair sans peau, cuite;28;0.66;5.06;0.26
Courge, crue;14.4;0.95;1.6;0.13
Courge, graine, séchée;618;29.5;5.39;49.1
Courgette, chair et peau, crue;16.7;1.21;1.75;0.32
Courgette, chair et peau, cuite;15.5;0.93;1.4;0.36
Courgette, chair et peau, rôtie/cuite au four;20.3;1.5;3.13;0.3
Courgette, chair et peau, surgelée, crue;16.5;1.08;2;0.13
Courgette, purée;57.3;2.8;6.5;1.9
Couronne des rois (brioche) aux fruits confits, préemballée;353;7.2;52.8;12.3
Court-bouillon pour poissons, déshydraté;260;5;7;23
Couscous au mouton;149;8.31;12.2;7.2
Couscous au poisson;105;7.5;14.2;1.6
Couscous au poulet;130;7.5;15.6;3.85
Couscous de légumes, préemballé;108;4.32;16.4;2.25
Couscous royal (avec plusieurs viandes), préemballé;132;7.69;14;4.53
Couscous à la viande ou au poulet, allégé en matière grasse, préemballé,;90.7;5.9;11.5;1.9
Couscous à la viande, préemballé;128;7.59;12.5;4.73
Crabe ou tourteau, bouilli/cuit à l'eau;124;19.5;1.79;4.29
Crabe, cru;104;19.5;0.027;2.86
Crabe, miettes et ou pattes décortiquées, appertisé, égoutté;97.8;18.1;4.16;0.96
Cracker de table au blé complet;436;12.6;55.6;15.4
Cracker de table au fromage et aux graines;455;17.9;47.3;18.5
Cracker de table au froment;442;10.4;68.6;12.3
Cracker de table aux graines;445;14.3;49.9;17.7
Cresson alénois, cru;23.8;2.6;1.22;0.7
Cresson de fontaine, cru;15.5;2.3;1.11;0.1
Crevette blanche ou crevette tropicale (rose), élevage, cuite;97.5;22.1;0.14;0.93
Crevette bouquet, sauvage, cuite;103;22.8;0;1.27
Crevette grise, cuite;89.4;19.4;0.47;1.1
Crevette sauvage, cuite;97.3;22;0.04;1.01
Crevette tropicale (rose), cuite (Penaeus brasiliensis);117;26.6;0;1.18
Crevette tropicale (tigrée), élevage, cuite;101;22.6;0.75;0.83
Crevette, crue;99;19.7;3.21;0.84
Crevette, cuite;91.3;20.5;0.2;0.79
Crevette, surgelée, crue;105;23.4;0.74;0.9
Crevette, élevage, cuite (aliment moyen);100;22.5;0.64;0.85
Crevettes grises, décortiquées, cuites, réfrigérées, préemballées;91.7;20.7;0.083;1
Crevettes, décortiquées, cuites, réfrigérées, préemballées;92.5;18.3;2.6;1.02
Criste marine, fraîche, crue;39.4;2.57;3.43;0.66
Croissant au jambon fromage, fait maison;264;7.9;24.8;14.6
Croissant au jambon fromage, préemballé;258;8.92;22;14.5
Croissant aux amandes, artisanal;449;7.62;36.5;29.1
Croissant ordinaire, artisanal;412;6.33;47.6;21.1
Croissant ordinaire, préemballé;398;6.95;46.7;19.1
Croissant pur beurre, artisanal;420;6.61;45.7;22.6
Croissant pur beurre, préemballé;388;6.27;45.7;18.9
Croissant pur beurre, sans précision (aliment moyen);420;6.61;45.7;22.6
Croissant, sans précision (aliment moyen);417;6.56;46.2;22.1
Croque-madame, fait maison;261;13.7;16.1;15.5
Croque-monsieur, préemballé;253;10.6;26.1;11.4
Croquette de pomme de terre, surgelée, à cuire;164;2.52;22.4;6.59
Crosne, cuit;49;2.13;9.11;0.5
Crosne, surgelé, cru;51.8;7.38;5.51;0.03
Crottin de Chavignol (fromage de chèvre);318;20.7;1.28;25.8
Crottin de chèvre, au lait cru;384;23.2;traces;32.6
Crottin de chèvre, sans précision sur le type de lait - pasteurisé ou cru -;344;22.4;1;28
Croûton nature, préemballé;459;9.21;62.4;17.9
Croûton, au fromage, préemballé;535;8.24;52.3;32
Croûton, à l'ail, aux fines herbes ou aux oignons, préemballé;484;8.87;59;22.9
Croûton, à tartiner, préemballé;374;12.3;70;2.85
Crudité, sans assaisonnement (aliment moyen);27.7;0.91;3.06;1.15
Crumble aux pommes, préemballé;226;1.71;35.4;8.17
Crème 12 à 20% MG, légère, fluide, rayon frais;173;2.96;4.3;16
Crème 12 à 25% MG, légère, semi-épaisse, UHT;189;2.78;4.34;17.6
Crème 12 à 25% MG, légère, épaisse, rayon frais;162;2.65;4.55;14.4
Crème 30% MG, fluide, UHT;293;2.2;3.69;30
Crème 30% MG, semi-épaisse, UHT;294;2.49;1.94;30.7
Crème 30% MG, épaisse, rayon frais;285;2.32;1.38;29.9
Crème anglaise, préemballée;97.3;3.44;14.8;2.5
Crème aux oeufs (petit pot de crème chocolat, vanille, etc.), rayon frais;162;4.34;17.5;8.1
Crème brûlée, rayon frais;269;4.44;17.5;20.1
Crème caramel, rayon frais;155;4.75;21;5.74
Crème chantilly, sous pression, UHT;305;2.11;10.6;28.2
Crème d'Isigny, >= 35% MG;382;2.55;3;40
Crème de cassis;245;0;41;0
Crème de marron ou confiture de châtaigne, préemballée;278;0.95;65.9;0.66
Crème de pruneaux, préemballée;240;1.4;55;0.45
Crème dessert au café, rayon frais;118;2.86;17.3;4.09
Crème dessert au caramel, rayon frais;108;2.88;18.1;2.68
Crème dessert au chocolat et billes de céréales chocolatées, rayon frais;140;3.85;22.5;3.78
Crème dessert au chocolat, appertisée;138;3.25;21.8;3.42
Crème dessert au chocolat, rayon frais;121;3.46;17.9;3.55
Crème dessert à la vanille, appertisée;133;3.85;21.1;3.62
Crème dessert à la vanille, rayon frais;103;2.98;16.2;2.88
Crème dessert, allégée en matière grasse, rayon frais;78.2;3.66;12.6;1.1
Crème dessert, appertisée (aliment moyen);136;3.53;21.5;3.51
Crème dessert, rayon frais (aliment moyen);138;3.5;17.4;5.82
Crème dessert, rayon frais ou appertisée (aliment moyen);138;3.5;17.6;5.75
Crème ou spécialité à base de crème légère, sans précision sur la teneur en matière grasse (aliment moyen);248;2.45;2.86;25
Crème ou spécialité à base de crème légère, sans précision sur la teneur en matière grasse, fluide (aliment moyen);244;2.49;3.97;24.2
Crème ou spécialité à base de crème légère, sans précision sur la teneur en matière grasse, épaisse ou semi-épaisse (aliment moyen);165;2.67;4.53;14.7
Crème pâtissière instantanée, reconstituée;120;3.79;18;3.6
Crêpe dentelle nature;467;6.37;73.1;16.2
Crêpe dentelle, nappée de chocolat;498;5.75;67.4;22.1
Crêpe fourrée au chocolat et aux billes de céréales croustillantes, préemballée;448;6.81;58.3;20.3
Crêpe fourrée au chocolat ou à la pâte à tartiner chocolat et noisettes, faite maison;388;7.76;54.3;15.1
Crêpe fourrée au chocolat, préemballée;439;6.83;58.6;19.1
Crêpe fourrée au sucre, préemballée;406;6.62;58.7;15.8
Crêpe fourrée fraise, préemballée;351;4.96;64.3;7.91
Crêpe fourrée à la confiture, faite maison;296;6.51;54;5.74
Crêpe ou galette au poisson et / ou fruits de mer, préemballée;190;7;15;11
Crêpe ou galette aux noix de Saint-Jacques, préemballée;144;6.1;15.5;6.2
Crêpe ou galette béchamel et champignon, préemballée, cuite;172;5.5;18.5;7.7
Crêpe ou galette béchamel et champignon, préemballée, surgelée;144;4.5;20;5
Crêpe ou galette béchamel et fromage, préemballée;150;6.5;17;6
Crêpe ou galette béchamel et jambon, préemballée;199;7.5;24.3;8
Crêpe ou galette béchamel, jambon et fromage et champignon, préemballée;144;6.56;14.7;6.3
Crêpe ou galette béchamel, jambon et fromage, préemballée;179;9.83;16.3;7.9
Crêpe ou galette chèvre, lardon, préemballée;196;8.08;16.3;10.6
Crêpe ou galette complète (oeuf, jambon, fromage), préemballée;219;15.3;15.2;9.8
Crêpe, nature, préemballée, rayon frais;257;6.31;41.6;6.8
Crêpe, nature, préemballée, rayon température ambiante;389;7.65;59.9;12.8
Cumin, graine;427;17.8;33.7;22.3
Curcuma, poudre;291;9.68;44.4;3.25
Curry, poudre;301;14.5;2.63;14
Céleri branche, appertisé, égoutté;13.1;0.63;1.38;0.15
Céleri branche, cru;15.4;0.63;2.41;0.5
Céleri branche, cuit (aliment moyen);13.1;0.63;1.38;0.15
Céleri branche, cuit à l'étouffée;14.7;0.75;2.48;0.3
Céleri rave, bouilli/cuit à l'eau;26.2;0.94;4.32;0.3
Céleri-rave, cru;26.3;1.38;3.98;0.5
Céleri-rave, cuit;36.5;1.3;4.6;0.86
Céleri-rave, purée;26.2;1.37;2.83;0.18
Céréales instantanées, poudre à reconstituer, dès 4/6 mois;393;5.1;88.3;1.7
Céréales instantanées, poudre à reconstituer, dès 6 mois;391;10;81.1;2
Céréales pour petit déjeuner (aliment moyen);402;7.96;73.2;7.21
Céréales pour petit déjeuner au chocolat et caramel, extrudées, enrichies en vitamines et minéraux;410;8.06;74.7;7.2
Céréales pour petit déjeuner au chocolat et caramel, extrudées, non enrichies en vitamines et minéraux;394;9.13;76.2;4.43
Céréales pour petit déjeuner au miel ou caramel, soufflées ou extrudées, enrichies en vitamines et minéraux;388;7.44;75.4;4.6
Céréales pour petit déjeuner au miel ou caramel, soufflées ou extrudées, non enrichies en vitamines et minéraux;382;6.73;80.1;2.78
Céréales pour petit déjeuner chocolatées, non fourrées, enrichies en vitamines et minéraux;393;8.19;74.7;5.1
Céréales pour petit déjeuner chocolatées, non fourrées, non enrichies en vitamines et minéraux;387;8.63;77.7;3.2
Céréales pour petit déjeuner fourrées au chocolat ou chocolat-noisettes, enrichies en vitamines et minéraux;440;7.06;67;15
Céréales pour petit déjeuner fourrées au chocolat ou chocolat-noisettes, non enrichies en vitamines et minéraux;457;7;67.2;17.2
Céréales pour petit déjeuner fourrées au lait ou à la vanille, enrichies en vitamines et minéraux;429;10.4;63.9;13.4
Céréales pour petit déjeuner fourrées au lait ou à la vanille, non enrichies en vitamines et minéraux;440;7.94;67.5;14.5
Céréales pour petit déjeuner riches en fibres, au chocolat, enrichies en vitamines et minéraux;389;9.23;71.9;4.7
Céréales pour petit déjeuner riches en fibres, aux fruits ou fruits à coque, enrichies en vitamines et minéraux;395;8.63;64.5;9
Céréales pour petit déjeuner riches en fibres, aux fruits ou fruits à coque, non enrichies en vitamines et minéraux;374;8.53;71.1;3.93
Céréales pour petit déjeuner riches en fibres, nature, enrichies en vitamines et minéraux;361;11.9;67.7;2.13
Céréales pour petit déjeuner riches en fibres, nature, non enrichies en vitamines et minéraux;368;8.48;74.8;1.85
Céréales pour petit déjeuner très riches en fibres, nature, enrichies en vitamines et minéraux;327;13.4;43.3;3.8
Céréales pour petit déjeuner, enrichies en vitamines et minéraux (aliment moyen);408;7.71;72.8;8.2
Céréales pour petit déjeuner, non enrichies en vitamines et minéraux (aliment moyen);386;8.43;77.1;3.39
Cône ou cornet classique, pour glace;401;7.5;80.4;5
Datte, chair et peau, sans noyau, sèche;287;1.81;64.7;0.25
Denté ou denté commun, cru;102;17;0.65;3.5
Dessert (aliment moyen);255;4.41;32.9;11.3
Dessert au soja, aromatisé, sucré, enrichi en calcium et vitamine D, rayon frais;95.6;2.96;15.3;2.05
Dessert au soja, aromatisé, sucré, enrichi en calcium, rayon frais;95;3.25;15.3;1.9
Dessert au soja, aromatisé, sucré, non enrichi, rayon frais;93.1;2.74;16;1.7
Dessert au soja, aux amandes, sucré, enrichi en vitamines et minéraux, fermenté, rayon frais;56;3.65;2.85;2.8
Dessert au soja, aux fruits, sucré, enrichi en calcium et vitamine D, fermenté, rayon frais;85.1;2.76;13.8;1.68
Dessert au soja, aux fruits, sucré, enrichi en calcium, fermenté, rayon frais;86.2;2.74;12.9;2.3
Dessert au soja, aux fruits, sucré, non enrichi, fermenté, rayon frais;78;3.31;11;1.7
Dessert au soja, nature, sans sucres ajoutés, enrichi en calcium, fermenté, rayon frais;42;3.59;1.1;2.1
Dessert au soja, nature, sans sucres ajoutés, non enrichi, fermenté, rayon frais;44.7;3.76;2.05;1.9
Dessert au soja, rayon frais (aliment moyen);67.2;3.38;8.19;1.8
Dessert de fruits, tout type de fruits (en taux de sucres : compotes allégées en sucres < desserts de fruits < compotes), préemballé, rayon ambiant;89.3;0.33;20.6;0.21
Dessert de fruits, tout type de fruits (en taux de sucres : compotes allégées en sucres < desserts de fruits < compotes), préemballé, rayon frais;77.3;0.35;17.7;0.22
Dessert de fruits, tout type de fruits (en taux de sucres : compotes allégées en sucres < desserts de fruits < compotes), préemballé, sans précision sur le rayon (aliment moyen);84.4;0.34;19.4;0.22
Dessert glacé feuilleté, à partager;242;2.36;27.3;13.6
Dessert glacé type mystère ou vacherin;226;2.86;32.9;9
Dessert glacé type sundae;211;2.42;30.8;8.7
Dessert infantile lacté au riz ou à la semoule;90.8;3.45;11.7;3.3
Dessert infantile lacté type crème dessert;87;3.32;11.3;3.1
Dessert infantile lacté, sucré, nature ou aux fruits;97;3.19;12.5;3.5
Dessert végétal sans soja (amande, avoine, chanvre, coco, riz), aromatisé, sucré, non enrichi, rayon frais;148;1.66;15.8;8
Dessert végétal sans soja (amande, avoine, chanvre, coco, riz), nature, sans sucres ajoutés, non enrichi, rayon frais;150;1.2;6.7;13
Dessert végétal sans soja (coco, riz), aux fruits, sucré, enrichi en calcium, fermenté, rayon frais;75.1;0.21;16;1
Dessert végétal sans soja, rayon frais (aliment moyen);148;1.66;15.8;8
Diabolo (limonade et sirop), sucré;33.9;0.06;8.43;0.00004
Dinde, aile crue;192;20.2;0;12.3
Dinde, cuisse, viande crue;108;21.3;0;2.5
Dinde, cuisse, viande et peau crues;149;19.7;0;7.85
Dinde, escalope crue;108;23.7;0;1.48
Dinde, escalope grillée/poêlée;124;28.5;0;1.09
Dinde, escalope rôtie/cuite au four;139;30.1;0;2.08
Dinde, viande crue;108;22.6;0;1.93
Dinde, viande et peau crues;137;21.6;0;5.64
Dinde, viande rôtie/cuite au four;151;29.1;0;3.84
Diot cru;342;18;;30
Dorade grise ou daurade grise ou griset, rôtie/cuite au four;127;22.9;1.43;3.3
Dorade grise ou daurade grise, ou griset, crue;129;20.5;0;5.27
Dorade rose ou daurade rose ou pageot rose, crue;102;21;0;2
Dorade royale ou daurade ou vraie daurade, rôtie/cuite au four;148;23.6;traces;5.9
Dorade royale ou daurade ou vraie daurade, sauvage, crue;95.6;18.1;0.6;2.31
Dorade royale ou daurade ou vraie daurade, élevage, crue;129;20.9;traces;5.1
Double cheeseburger, de restauration rapide;290;15.5;19.4;16.7
Dragée amande;465;5.25;75.7;14.7
Dulse (Palmaria palmata), séchée ou déshydratée;221;16.9;20.8;1.35
Dés, allumettes, râpé ou haché de jambon;120;17.9;2.08;4.46
Dés, allumettes, râpé ou haché de jambon de volaille;132;18;1.58;5.88
Eau de coco;11.8;0.21;3.33;0.3
Eau de source gazeuse ou plate;0;0;0;0
Eau de vie de fruits;233;0;0.63;0
Eau de vie de vin type armagnac ou cognac;222;0;0.76;0
Eau du robinet;0;0;0;0
Eau minérale (aliment moyen);0.024;0;0.0061;0
Eau minérale Abatilles, embouteillée, plate, faiblement minéralisée (Arcachon, 33);0;0;0;0
Eau minérale Aix-les-Bains, embouteillée, plate, faiblement minéralisée (Aix-les-Bains, 73);0;0;0;0
Eau minérale Aizac, embouteillée, gazeuse, faiblement minéralisée (Aizac, 07);0;0;0;0
Eau minérale Amanda, embouteillée, plate, riche en sels minéraux (St-Amand, 59);0;0;0;0
Eau minérale Appollinaris, embouteillée, plate, riche en sels minéraux (Allemagne);traces;0;traces;0
Eau minérale Arcens, embouteillée, gazeuse, moyennement minéralisée (Arcens, 07);0;0;0;0
Eau minérale Ardesy, embouteillée, gazeuse, riche en sels minéraux (Ardes, 63);0;0;0;0
Eau minérale Avra, embouteillée, plate, faiblement minéralisée (Grèce);0;0;0;0
Eau minérale Badoit, embouteillée, gazeuse, moyennement minéralisée (St-Galmier, 42);0;0;0;0
Eau minérale Beckerich, embouteillée, plate, faiblement minéralisée (Luxembourg);0;0;0;0
Eau minérale Biovive, embouteillée, plate, faiblement minéralisée (Dax, 40);0.044;0;0.011;0
Eau minérale Celtic, embouteillée, gazeuse ou plate, très faiblement minéralisée (Niederbronn, 67);0.004;0;0.001;0
Eau minérale Chambon, embouteillée, plate, faiblement minéralisée (Chambon, 45);0.012;0;0.0029;0
Eau minérale Chantemerle, embouteillée, plate, faiblement minéralisée (Le Pestrin, 07);0;0;0;0
Eau minérale Chateauneuf, embouteillée, gazeuse, riche en sels minéraux (Chateauneuf, 63);0;0;0;0
Eau minérale Chateldon, embouteillée, gazeuse, riche en sels minéraux (Chateldon, 63);0;0;0;0
Eau minérale Chaudfontaine, embouteillée, plate, faiblement minéralisée (Belgique);0;0;0;0
Eau minérale Christinen Brunnen, embouteillée, plate, moyennement minéralisée (Allemagne);0;0;0;0
Eau minérale Cilaos, embouteillée, gazeuse, riche en sels minéraux (Cilaos, 974);0;0;0;0
Eau minérale Clos de l'Abbaye, embouteillée, plate, moyennement minéralisée (St-Amand, 59);0.064;0;0.016;0
Eau minérale Contrex, embouteillée, plate, riche en sels minéraux (Contrexéville, 88);0.031;0;0.0078;0
Eau minérale Courmayeur, embouteillée, plate, riche en sels minéraux (Italie);0;0;0;0
Eau minérale Dax, embouteillée, plate, moyennement minéralisée (Dax, 40);0.28;0;0.069;0
Eau minérale Didier, embouteillée, gazeuse, riche en sels minéraux (Martinique);0;0;0;0
Eau minérale Didier, embouteillée, plate, riche en sels minéraux (Martinique);0;0;0;0
Eau minérale Eden (La Goa), embouteillée, plate, faiblement minéralisée (Suisse);0;0;0;0
Eau minérale Evian, embouteillée, plate, faiblement minéralisée (Evian, 74);0;0;0;0
Eau minérale Hydroxydase, embouteillée, gazeuse, riche en sels minéraux (Le Breuil sur Couze, 63);1.04;0;0;0
Eau minérale Hépar, embouteillée, plate, riche en sels minéraux (Vittel, 88);0;0;0;0
Eau minérale La Cairolle, embouteillée, plate, riche en sels minéraux (Les Aires, 34);0.43;0;0.11;0
Eau minérale La Française, embouteillée, plate, riche en sels minéraux (Propiac, 26);0.49;0;0;0
Eau minérale Levissima, embouteillée, plate, faiblement minéralisée (Italie);0;0;0;0
Eau minérale Luchon, embouteillée, plate, faiblement minéralisée (Luchon, 31);0;0;0;0
Eau minérale Luso, embouteillée, plate, très faiblement minéralisée (Portugal);0;0;0;0
Eau minérale Mont-Blanc, embouteillée, plate, faiblement minéralisée (Italie);0;0;0;0
Eau minérale Mont-Roucous, embouteillée, plate, très faiblement minéralisée (Lacaune, 81);0;0;0;0
Eau minérale Montcalm, embouteillée, plate, très faiblement minéralisée (Auzat, 09);0.01;0;0.0025;0
Eau minérale Montclar, embouteillée, plate, faiblement minéralisée (Montclar, 04);0.036;0;0.009;0
Eau minérale Nessel, embouteillée, gazeuse, moyennement minéralisée (Soultzmatt, 68);0.33;0;0.082;0
Eau minérale Néro, embouteillée, plate, faiblement minéralisée (Grèce);0;0;0;0
Eau minérale Ogeu, embouteillée, gazeuse, faiblement minéralisée (Ogeu-les-Bains, 64);0.05;0;0.012;0
Eau minérale Ogeu, embouteillée, plate, faiblement minéralisée (Ogeu-les-Bains, 64);0.073;0;0.018;0
Eau minérale Orezza, embouteillée, gazeuse, moyennement minéralisée (Rapaggio, 20B);0;0;0;0
Eau minérale Orée du bois, embouteillée, plate, moyennement minéralisée (St-Amand, 59);0;0;0;0
Eau minérale Parot, embouteillée, gazeuse, moyennement minéralisée (St-Romain-le-Puy, 42);0;0;0;0
Eau minérale Penacova, embouteillée, plate, très faiblement minéralisée (Portugal);0;0;0;0
Eau minérale Perrier, embouteillée, gazeuse, faiblement minéralisée (Vergèse, 30);traces;0;traces;0
Eau minérale Plancoet, embouteillée, gazeuse ou plate, faiblement minéralisée (Plancoet, 22);0;0;0;0
Eau minérale Prince Noir, embouteillée, plate, riche en sels minéraux (St-Antonin-Noble-Val, 82);0;0;0;0
Eau minérale Propiac, embouteillée, plate, riche en sels minéraux (Propiac, 26);0.92;0;0;0
Eau minérale Puits St-Georges, embouteillée, gazeuse, moyennement minéralisée (St-Romain-le-Puy, 42);0;0;0;0
Eau minérale Quézac, embouteillée, gazeuse, moyennement minéralisée (Quézac, 48);0;0;0;0
Eau minérale Reine des basaltes, embouteillée, gazeuse, moyennement minéralisée (Asperjoc, 07);0;0;0;0
Eau minérale Rozana, embouteillée, gazeuse, riche en sels minéraux (Beauregard, 63);0;0;0;0
Eau minérale Sail-les-Bains, embouteillée, plate, faiblement minéralisée (Sail-les-Bains, 42);0;0;0;0
Eau minérale Salvetat, embouteillée, gazeuse, moyennement minéralisée (La Salvetat, 34);0.12;0;0.03;0
Eau minérale San Bernardo, embouteillée, gazeuse ou plate, très faiblement minéralisée (Italie);0;0;0;0
Eau minérale San Pellegrino, embouteillée, gazeuse, moyennement minéralisée (Italie);0;0;0;0
Eau minérale Spa-Reine, embouteillée, gazeuse ou plate, moyennement minéralisée (Belgique);0;0;0;0
Eau minérale St-Alban, embouteillée, gazeuse, moyennement minéralisée (St-Alban, 42);0;0;0;0
Eau minérale St-Amand, embouteillée, gazeuse ou plate, moyennement minéralisée (St-Amand, 59);0;0;0;0
Eau minérale St-Antonin, embouteillée, plate, riche en sels minéraux (St-Antonin-Noble-Val, 82);0.088;0;0.022;0
Eau minérale St-Diéry, embouteillée, gazeuse, riche en sels minéraux (St-Diéry, 63);0.02;0;0.005;0
Eau minérale St-Géron, embouteillée, gazeuse, moyennement minéralisée (St-Géron, 43);0.28;0;0.071;0
Eau minérale St-Michel-de-Mourcairol, embouteillée, gazeuse, moyennement minéralisée (Les Aires, 34);0.33;0;0.082;0
Eau minérale St-Yorre, embouteillée, gazeuse, riche en sels minéraux (Saint-Yorre, 03);0.038;0;0.0094;0
Eau minérale Ste-Marguerite, embouteillée, gazeuse, moyennement minéralisée (St-Maurice, 63);0;0;0;0
Eau minérale Thonon, embouteillée, plate, faiblement minéralisée (Thonon, 74);0.029;0;0.0072;0
Eau minérale Treignac, embouteillée, plate, très faiblement minéralisée (Treignac, 19);0.0051;0;0.0013;0
Eau minérale Vals, embouteillée, gazeuse, moyennement minéralisée (Vals-les-Bains, 07);0.08;0;0.02;0
Eau minérale Vals-Vivaraise, embouteillée, gazeuse, moyennement minéralisée (Vals, 07);0;0;0;0
Eau minérale Valvert, embouteillée, plate, faiblement minéralisée (Belgique);0;0;0;0
Eau minérale Vauban, embouteillée, plate, moyennement minéralisée (St-Amand-les-Eaux, 59);0.35;0;0.088;0
Eau minérale Velleminfroy, embouteillée, gazeuse ou plate, riche en sels minéraux (Chatenois, 70);0;0;0;0
Eau minérale Ventadour, embouteillée, gazeuse, faiblement minéralisée (Le Pestrin, 07);0.12;0;0.03;0
Eau minérale Vernet, embouteillée, gazeuse, faiblement minéralisée (Prades, 07);0;0;0;0
Eau minérale Vernière, embouteillée, gazeuse, moyennement minéralisée (Les Aires, 34);0;0;0;0
Eau minérale Vichy Célestins, embouteillée, gazeuse, riche en sels minéraux (Saint-Yorre, 03);0.05;0;0.013;0
Eau minérale Vittel, embouteillée, plate, moyennement minéralisée (Vittel, 88);0.082;0;0.02;0
Eau minérale Volvic active, embouteillée, gazeuse, faiblement minéralisée (Volvic, 63);0;0;0;0
Eau minérale Volvic, embouteillée, plate, faiblement minéralisée (Volvic, 63);0.0093;0;0.0023;0
Eau minérale Wattwiller, embouteillée, gazeuse ou plate, faiblement minéraliséee (Wattwiller, 68);0;0;0;0
Eau minérale, embouteillée, faiblement minéralisée (aliment moyen);0.0036;0;0.00091;0
Eau minérale, embouteilée, gazeuse (aliment moyen);0.018;0;0.0046;0
Eau minérale, embouteilée, plate (aliment moyen);0.025;0;0.0062;0
Ecorce d'orange confite;307;0.59;75.6;0.083
Ecrevisses, décortiquées, cuites, réfrigérées, préemballées;82.7;18.6;0.1;0.9
Edam;320;25.7;traces;24.4
Edulcorant à base de sucre et aspartame (petits morceaux);398;0.81;98.7;0
Emmental de Savoie ou emmenthal de Savoie;396;29.7;traces;30.8
Emmental ou emmenthal;373;27.9;traces;28.8
Emmental ou emmenthal, râpé;368;27.6;0.58;28.2
Empereur, filet, sans peau, cru;73.5;15;0;1.5
Endive au jambon, préemballée;109;7.44;4.71;6.3
Endive, crue;16.6;1.19;2.83;0.5
Endive, rôtie/cuite au four;22;1.13;4.38;0.3
Entremets type Opéra;392;5.19;37.6;24
Epice (aliment moyen);327;12.6;37.8;7.85
Epinard, haché ou purée ou en branches, surgelé, cru;28;3.32;1;0.54
Escalope panée, viennoise ou milanaise, dinde, cuite;211;14.1;13.5;10.9
Escalope panée, viennoise ou milanaise, poulet, cuite;339;7.25;21.7;24
Escalope panée, viennoise ou milanaise, veau, cuite;271;22.9;12.6;14.1
Escargot en sauce au beurre persillé, préemballé, cuit;275;12.9;1.75;23.7
Escargot, cru;77.9;16.1;1.29;0.92
Escargot, cuit;84.7;16.6;1.39;1.4
Espadon, cru;134;18.9;1;5.97
Espadon, rôti/cuit au four;266;28.7;traces;16.9
Estragon, séché;342;22.8;42.8;7.24
Esturgeon d’Europe occidentale, cru;127;17.7;0.87;5.84
Extrait de levure, à tartiner;187;42.4;3.5;0.4
Faisan, viande crue;126;23.2;0;3.73
Faisan, viande et peau crues;164;23.2;0;7.95
Faisan, viande rôtie/cuite au four;239;32.4;0;12.1
Faisselle au coulis de fruits;93;3.57;8.5;5
Faisselle, 0% MG;36.8;4.52;4.65;0.05
Faisselle, 6% MG environ;83.6;4.47;3.36;5.5
Fajita au poulet, préparé maison avec un kit;158;12.7;16;4.5
Falafel ou boulette de pois-chiche et/ou fève, préemballé;211;7.38;17.7;10.8
Falafel ou boulette de pois-chiche et/ou fève, vente à emporter;252;8.25;18.7;14.4
Far breton aux pruneaux;229;5.13;32;8
Farce porc et boeuf crue;309;11.8;4.4;26.5
Farine d'orge;337;10.5;64.4;1.6
Farine d'épeautre (grand épeautre);352;11.4;64;3
Farine de blé tendre ou froment avec levure incorporée;350;9.12;74;1
Farine de blé tendre ou froment T110;343;9.61;68.6;1.5
Farine de blé tendre ou froment T150;342;11.4;64.9;1.52
Farine de blé tendre ou froment T45 (pour pâtisserie);355;8.44;76.5;0.82
Farine de blé tendre ou froment T55 (pour pains);350;9.03;73.7;1
Farine de blé tendre ou froment T65;346;10;71.5;1
Farine de blé tendre ou froment T80;355;9.95;73.2;1.18
Farine de châtaigne;362;5.69;70.4;3.43
Farine de maïs;362;5.59;80.9;1.39
Farine de millet;350;10.2;63.2;4.1
Farine de pois chiche;359;22.4;47;6.69
Farine de pulpe de patate douce, prélevée à la Martinique;223;;50.1;
Farine de riz;357;7.62;73.9;2.5
Farine de sarrasin;348;11.5;68.4;2.19
Farine de seigle T130;344;7.24;70.9;1.12
Farine de seigle T170;315;15.9;44.8;2.22
Farine de seigle T85;345;9.82;68.7;1.33
Farine de soja complète;457;34.5;25.7;20.7
Fenouil, bouilli/cuit à l'eau;11.7;1.13;0.8;0.1
Fenouil, cru;18.2;1;2.63;0.5
Fenouil, cuit (aliment moyen);11.8;0.36;1.8;0.27
Fenouil, cuit à l'étouffée;11.8;0.25;1.94;0.3
Fenouil, graine;327;15.8;12.5;14.9
Fenugrec, graine;350;27.1;33.8;6.41
Feta, au lait de brebis 70% minimum et lait de chèvre 30% maximum;284;15.1;0.45;24.3
Feuille de brick ou khatfa, préemballée;283;7;59;1.5
Feuille de brick ou khatfa, préemballée, cuite à sec sans matière grasse;277;6.16;57.1;1.76
Feuille de vigne farcie au riz ou dolmas, égouttée, préemballée;150;2.5;18.6;6.5
Feuilleté ou friand au fromage, préemballé, cuit;302;8.25;28.1;17.1
Feuilleté ou friand au fromage, préemballé, à cuire;283;6.08;26.2;16.9
Feuilleté ou friand au poisson et/ou fruits de mer, préemballé, à cuire;260;6.55;27.9;13
Feuilleté ou friand aux escargots, préemballé;321;6.69;23.1;22.1
Feuilleté ou friand jambon fromage, fait maison;338;8.76;29.4;20.3
Feuilleté ou friand jambon fromage, préemballé;278;8.46;22.7;16.7
Feuilleté ou friand salé (aliment moyen);311;8.43;27.5;18.2
Feuilleté ou friand à la viande, préemballé;354;9.59;27.3;22.6
Ficelle picarde, préemballée;151;8.6;11.9;7.5
Figue de Barbarie, chair et peau, avec pépins, crue;51.5;0.12;9.79;0.11
Figue, crue;67.6;1.19;13.5;0.5
Figue, sèche;261;2.9;55;1.22
Filet de bacon;118;23.1;0.7;2.6
Fines tranches végétales, préemballées;242;29.7;4.13;11.1
Flammenkueche ou tarte flambée aux lardons, préemballée;300;8.81;31.8;14.8
Flan aux oeufs, rayon frais;113;4.23;17.7;2.74
Flan de légumes aux oeufs;210;5.38;4.13;18.6
Flan pâtissier aux oeufs ou à la parisienne;211;3.97;33.2;6.85
Fleur de sel, non iodée, non fluorée;0;0;0;0
Flocons d'avoine;369;10.6;57.7;7.82
Flocons d'avoine bouillis/cuits à l'eau;69.1;2.54;10.3;1.52
Flocons de pomme de terre, au lait ou à la crème, déshydratés;376;10.1;71;3.97
Flocons de pomme de terre, nature, déshydratés;346;8;73.5;0.41
Florentin (biscuit sec au chocolat et aux amandes);514;9.31;50.7;28.7
Flétan de l'Atlantique ou flétan, cru;96.5;21.2;0;1.31
Flétan du Groënland ou flétan noir ou flétan commun, cru;168;13.5;traces;12.7
Flétan du Groënland ou flétan noir ou flétan commun, cuit à la vapeur;179;17.3;1.28;11.6
Focaccia, garnie;233;8;29.5;8.75
Foie de morue, appertisé, égoutté;433;7.25;1;44.4
Foie de morue, cru;623;5;1;66.6
Foie gras, canard, bloc (aliment moyen);488;6.88;2.19;50.1
Foie gras, canard, bloc, 30% de morceaux;488;6.88;2.19;50.1
Foie gras, canard, bloc, 50% de morceaux;488;6.39;4.28;49.5
Foie gras, canard, bloc, sans morceaux;478;5.75;1.09;50
Foie gras, canard, cru;600;5.94;1.41;63.4
Foie gras, canard, entier, cuit;526;8.41;0.026;54.6
Foie, agneau, cru;137;21.8;0.16;5.45
Foie, agneau, cuit;162;23;4.37;5.8
Foie, canard, cru;131;18.7;3.52;4.64
Foie, dinde, cru;123;18.3;0;5.5
Foie, dinde, cuit;182;27;0;8.18
Foie, génisse, cru;136;21;3.33;4.3
Foie, génisse, cuit;165;26.3;2.2;5.71
Foie, lapin, cru;134;19;5.39;4
Foie, oie, cru;129;16.4;6.32;4.28
Foie, porc, cru;124;20.6;1.06;4.2
Foie, porc, cuit;159;26;3.76;4.4
Foie, poulet, cru;114;16.9;0.73;4.83
Foie, poulet, cuit;160;24.5;0.86;6.51
Foie, veau, cru;120;15.5;5.64;3.4
Foie, veau, cuit;140;19;9.23;3.02
Foie, volaille, cru;134;21.5;1.25;4.75
Foie, volaille, cuit;164;25.8;0;6.4
Fond de veau pour sauces et cuisson, déshydraté;343;8.5;59.5;7.4
Fond de veau, préemballé;40.9;3.15;2.4;2.05
Fond de volaille pour sauces et cuisson, déshydraté;336;10;63;4.5
Fondant au chocolat noir et crème anglaise, rayon frais;211;4.5;19;13
Fondue de poireau, préemballée;58.4;1.1;;5.2
Fontina;384;25.6;0.8;31.1
Forêt noire, pâtisserie type génoise au chocolat et crème multi-couches, avec ou sans cerises;317;3.66;39.1;14.8
Fougasse, garnie;320;9.53;42.1;11.8
Fourme d'Ambert;339;20.6;traces;28.4
Fourme de Montbrison;365;22.5;0;30.8
Fraise, crue;35.1;0.63;6.03;0.5
Fraisier ou framboisier;221;2.6;25;12
Framboise, crue;47.9;1.19;5.83;0.8
Frik (blé dur immature concassé), cru;323;9.62;55.8;2.25
Frik (blé dur immature concassé), cuit, sans sel ajouté;76;2.04;14;0.48
Frites de pommes de terre, surgelées, cuites en friteuse;258;3.28;32.7;11.9
Frites de pommes de terre, surgelées, préfrites, pour cuisson au four;142;2.38;21;4.73
Frites de pommes de terre, surgelées, préfrites, pour cuisson en friteuse;244;3.12;29.1;12.1
Frites de pommes de terre, surgelées, préfrites, pour cuisson micro-onde;223;3.26;27.2;10.2
Frites de pommes de terre, surgelées, rôties/cuites au four;213;3.75;32.6;6.6
Fromage (aliment moyen);324;21.1;0.71;26.3
Fromage blanc et crème fouettée, nature;133;6.72;3.8;9.94
Fromage blanc et crème fouettée, sur lit de fruits, sucré;145;4.59;16;7
Fromage blanc fondu en portion (carré ou bâtonnet), enrichi en vitamines;305;8.38;3.39;28.7
Fromage blanc fondu en portion (carré), non enrichi en vitamines;305;8.77;2.98;28.6
Fromage blanc ou spécialité laitière, aromatisé, 0% MG, avec édulcorants, sans sucres ajoutés;45.6;7.66;3.9;0.0001
Fromage blanc ou spécialité laitière, aromatisé, 0% MG, avec édulcorants, sucré;47.3;5.72;6;0.05
Fromage blanc ou spécialité laitière, aromatisé, 0% MG, avec édulcorants, sucré, enrichi en vitamine D;53.7;6.64;6.7;0.1
Fromage blanc ou spécialité laitière, aromatisé, 0% MG, sucré;76.9;7.01;12.3;0.05
Fromage blanc ou spécialité laitière, aromatisé, 2-3% MG, sucré;98.7;6.2;12.8;2.59
Fromage blanc ou spécialité laitière, aromatisé, 7-8% MG, sucré;131;5.29;12.8;6.57
Fromage blanc ou spécialité laitière, aux copeaux de chocolat, 7-8% MG, sucré;152;6.1;16.3;6.93
Fromage blanc ou spécialité laitière, aux fruits, 0% MG, avec édulcorants, sucré, enrichi en vitamine D;53.7;6.53;6.45;0.1
Fromage blanc ou spécialité laitière, aux fruits, 0% MG, sucré;80.3;7.42;12.8;0.37
Fromage blanc ou spécialité laitière, aux fruits, 2-3% MG, sucré;98.3;6.15;12;2.86
Fromage blanc ou spécialité laitière, aux fruits, 6-7% MG, sucré;139;5.57;14.4;6.55
Fromage blanc ou spécialité laitière, sur lit de fruits, 0% MG, avec édulcorants, sans sucres ajoutés, enrichi en vitamine D;53;6.91;5.63;0.17
Fromage blanc ou spécialité laitière, sur lit de fruits, 0% MG, avec édulcorants, sucré, enrichi en vitamine D;52.8;6.43;6;0.4
Fromage blanc ou spécialité laitière, sur lit de fruits, 0% MG, sucré;78.6;8.08;11.5;0.089
Fromage blanc ou spécialité laitière, sur lit de fruits, 7-8% MG, sucré;129;4.13;12.8;6.91
Fromage blanc, nature ou aux fruits (aliment moyen);80;7.02;6.34;2.83
Fromage blanc, nature, 0% MG;48.4;7.34;4.22;0.1
Fromage blanc, nature, 0% MG, enrichi en vitamine D;49.6;7.57;4.76;0.1
Fromage blanc, nature, 2-3% MG;75.7;7.28;3.86;3.23
Fromage blanc, nature, 2-3% MG, enrichi en vitamine D;75.5;6.3;4.87;3.12
Fromage blanc, nature, 2-3% MG, sucré;101;7.66;10.9;3.09
Fromage blanc, nature, 7-8% MG;116;5.55;5.87;7.63
Fromage blanc, nature, au lait de brebis, 5% MG environ;92.5;6.35;4.29;5.61
Fromage blanc, nature, au lait de chèvre, 7% MG environ;98.3;6.55;3.04;6.73
Fromage bleu au lait de vache, allegé en matière grasse;223;21.4;1;15
Fromage bleu au lait de vache, non allégé en matière grasse;361;16.8;0.68;32.5
Fromage bleu d'Auvergne;342;20.6;traces;29
Fromage bleu des Causses;350;20.4;traces;30
Fromage de brebis corse à pâte molle;426;20.4;0;38.4
Fromage de brebis à pâte molle et croûte fleurie;297;18;traces;25.2
Fromage de brebis à pâte pressée non cuite des Pyrénées, type tomme ou tome;393;22.3;0.72;33.6
Fromage de chèvre bûche;285;18.8;traces;23.3
Fromage de chèvre bûche, allégé en matière grasse;183;22.6;1;10
Fromage de chèvre demi-sec;353;21.6;traces;29.8
Fromage de chèvre frais, type palet, crottin ou bûchette;194;12;2.5;15.2
Fromage de chèvre lactique affiné, type palet, crottin ou bûchette;308;20.7;1.24;24.7
Fromage de chèvre sec;440;30.5;traces;35.6
Fromage de chèvre à pâte molle et croûte fleurie (type camembert, cabécou);288;19;traces;23.8
Fromage de chèvre à pâte molle non pressée non cuite et croûte naturelle;286;19.5;0.72;23
Fromage de chèvre à pâte pressée non cuite, type tomme ou tome ou gouda de chèvre;344;22.1;0.9;28.2
Fromage de chèvre à tartiner, nature;161;10.8;2.41;12.2
Fromage de lactosérum de brebis;190;10.1;4.3;14.8
Fromage de tête;184;13.8;3.15;12.9
Fromage fondu en portion (triangle), enrichi en vitamines;259;8;8.49;21.4
Fromage fondu en portion (triangle), non enrichi;238;11.2;8.52;17.6
Fromage fondu en tranchettes;246;14.1;5.34;18.5
Fromage fondu, allégé en matière grasse;134;11.5;4.6;7.36
Fromage frais ou spécialité fromagère non affinée, ail et fines herbes, à tartiner, non allégée en matière grasse;320;8.03;2.7;30.8
Fromage frais ou spécialité fromagère non affinée, nature, à tartiner, en barquette, allégée en matière grasse;133;10.8;5.12;7.48
Fromage frais ou spécialité fromagère non affinée, nature, à tartiner, en barquette, non allégée en matière grasse;225;6.25;3.31;20.7
Fromage frais type petit suisse, aromatisé chocolat, sucré;165;4.21;22.5;6.48
Fromage frais type petit suisse, aromatisé, 2-3% MG, sucré;92.7;5.96;12.3;2.23
Fromage frais type petit suisse, aromatisé, 2-3% MG, sucré, enrichi en vitamine D;90.2;4.89;12.2;2.48
Fromage frais type petit suisse, aux fruits, 2-3% MG, sucré;101;6.39;12.9;2.64
Fromage frais type petit suisse, aux fruits, 2-3% MG, sucré, enrichi en vitamine D;57.6;3.43;4.68;2.44
Fromage frais type petit suisse, nature, 0% MG;56.5;9.9;4.2;0.1
Fromage frais type petit suisse, nature, 10% MG environ;137;9.19;2.61;9.89
Fromage frais type petit suisse, nature, 4% MG environ;88;9.71;3.11;3.9
Fromage pané au jambon, préemballé;262;17.4;15.3;14.6
Fromage pour tartiflette (pâte molle et croûte mixte);320;20.2;0.72;26.4
Fromage type feta, au lait de vache 100%;273;15.4;1.22;22.6
Fromage type feta, au lait de vache 100%, à l'huile et aux aromates;283;17.6;0.16;23.4
Fromage à effilocher ou à dérouler;307;23.8;2.68;22.4
Fromage à pâte molle et croûte fleurie, allégé en matière grasse (type camembert);178;22.6;1.07;9.3
Fromage à pâte molle et croûte fleurie, double crème environ 30% MG;346;16.6;0.64;30.9
Fromage à pâte molle et croûte fleurie, non allégé en matière grasse (type camembert);271;19.7;traces;21.5
Fromage à pâte molle et croûte lavée (aliment moyen);313;20;0.42;25.9
Fromage à pâte molle et croûte lavée, allégé en matière grasse;200;21.6;1;12.4
Fromage à pâte molle et croûte lavée, non allégé en matière grasse;311;20.3;traces;25.7
Fromage à pâte molle et croûte mixte (lavée et fleurie) colorée;336;18.2;1;29
Fromage à pâte molle type carré ou brique, à croûte fleurie, non allégé en matière grasse;330;17.8;traces;28.8
Fromage à pâte molle, triple crème, environ 38% MG;380;10.5;1.05;37.2
Fromage à pâte pressée cuite (aliment moyen);396;27.8;0.28;31.6
Fromage à pâte pressée cuite type emmental ou emmenthal, allégé en matière grasse;258;29.2;1.18;15.2
Fromage à pâte pressée demi-cuite;359;25.6;traces;28.8
Fromage à pâte pressée non cuite type maasdam, allégé en matière grasse;238;28.2;0.8;13.8
Fromage à pâte pressée non cuite type maasdam, non allégé en matière grasse;359;25.5;traces;28.4
Fromage à pâte pressée non cuite, enrobé de cire, allégé en matière grasse;208;25.5;traces;12
Fromage à pâte pressée non cuite, enrobé de cire, non allégé en matière grasse;303;21.5;traces;23.8
Fructose;399;0;99.8;0
Fruit confit;297;0.25;72.4;0.063
Fruit cru (aliment moyen);56.6;0.69;12.1;0.26
Fruit de la passion ou maracudja, chair sans peau, avec pépins, cru;102;2.13;10.9;3
Fruit séché (aliment moyen);267;2.13;61.3;0.56
Fruits de mer (aliment moyen);103;19.5;2.47;1.66
Fruits de mer, mélange ou cocktail, surgelés, cuits;79.5;13.5;2.83;1.57
Fruits à coques et cacahuète, salé (aliment moyen);630;20.4;17.6;50.1
Fruits à coques et cacahuète, sans sel ajouté (aliment moyen);632;15.5;10.5;55
Fucus vésiculeux (Fucus serratus ou Fucus vesiculosus), séché ou déshydraté;194;9.11;12.4;1.71
Fumet de poisson, prêt à consommer, préemballé;53.6;5.1;3.8;2
Fève à écosser, fraîche, crue;61.5;6.76;4.2;0.67
Fève, bouillie/cuite à l'eau;83.3;8.06;9.35;0.8
Fève, fraîche, surgelée, bouillie/cuite à l'eau;63.6;5.6;7.4;0.5
Fève, pelée, fraîche, surgelée, bouillie/cuite à l'eau;71.9;6.4;9;0.5
Fève, pelée, fraîche, surgelée, crue;99.3;9.55;12.2;0.26
Fève, sèche;301;26.1;33.3;1.53
Fécule de pomme de terre;348;0;86.3;0.2
Galantine;109;22;1.28;1.73
Galette de céréale(s) soufflée(s), aux graines;382;8.53;77.7;3.88
Galette de céréales au fromage (sans soja), préemballée;241;7;27.8;10.3
Galette de céréales aux légumes (sans soja), préemballée;211;5.31;28;7.6
Galette de céréales soufflées;388;10.1;77.9;2.9
Galette de maïs soufflé;387;7.02;83.5;1.9
Galette de maïs soufflé, nappée de chocolat;481;7.3;63.2;20.8
Galette de riz complet soufflé;381;8.39;77.9;3
Galette de riz soufflé, nappée de chocolat;494;7.32;60.7;23.2
Galette de sarrasin, nature, souple (à garnir) préemballée;161;5.32;30.5;1.74
Galette des rois feuilletée, fourrée frangipane, et Pithiviers;438;7.6;33.4;30
Galette des rois feuilletée, fourrée à la pomme;289;3.4;29.1;17.2
Galette ou pavé au blé (seitan) et légumes, préemballé;208;12.5;20.8;7.1
Galette ou pavé au blé et soja (convient aux véganes ou végétaliens), préemballé;215;16;8.15;11
Galette ou pavé au blé et soja (ne convient pas aux véganes ou végétaliens), préemballé;201;10.2;13.3;10.2
Galette ou pavé au soja;252;15.5;8.5;14.7
Galette ou pavé au soja et fromage, préemballé;204;16.8;6.08;12
Galette ou pavé au soja et légumes, préemballé;175;13.1;8.36;8.1
Galette ou pavé au soja, fromage et légumes, préemballé;180;15.1;7.72;9.1
Galette ou pavé aux lentilles, soja et légumes, préemballé;170;9.71;16.7;5.6
Gari, semoule de manioc fermentée et séchée;340;1.12;81.6;0.73
Gaufre bruxelloise ou liégeoise nature, artisanale;301;8;36.1;13.4
Gaufre croustillante (fine ou sèche), nature ou sucrée, préemballée;477;6.22;67.6;19.7
Gaufre fine fourrée au miel, au caramel ou à la vergeoise, préemballée;455;4.56;67;18.3
Gaufre moelleuse (type bruxelloise ou liégeoise), au chocolat, préemballée;460;5.59;54.4;23.9
Gaufre moelleuse (type bruxelloise ou liégeoise), nature ou sucrée, préemballée;455;6.19;52.1;24.1
Gaufrette (éventail, cigarette…), sans fourrage;437;6.51;80;9.7
Gaufrette fourrée et/ou enrobée de chocolat;534;6.63;56.6;30.5
Gaufrette fourrée, aux fruits;355;4.13;81;0.8
Gaufrette fourrée, aux fruits à coque (noisette, amande, praliné, etc.), avec ou sans chocolat;562;9;49;36.1
Gaufrette, fourrée vanille;538;5.75;60.1;30.1
Gelée au madère;136;24.4;9.75;0.01
Gelée au madère, déshydratée;262;47;18;0.2
Gelée de framboise (extra ou classique);249;0.56;61;0.1
Gelée de groseille (extra ou classique);244;0.25;59.7;0.044
Gelée de mûre (extra ou classique);245;0.53;60;0.28
Gelée, autres fruits ou mélange de fruits (extra ou classique);252;0.1;61.9;0.1
Germe de blé;375;27.2;35.1;9.5
Gibier à plumes, viande, cuit (aliment moyen);203;24.9;0;11.5
Gibier à poil, cuit (aliment moyen);160;30.2;0;4.36
Gin;265;0;0;0
Gingembre, poudre;335;8.98;58.3;4.24
Gingembre, racine fraîche;33.3;1.1;3.4;1.1
Glace au yaourt;126;3.45;22.7;2.2
Glace ou crème glacée, bac ou pot (aliment moyen);171;2.83;25;6.45
Glace ou crème glacée, bâtonnet enrobage chocolat;329;3.3;33.3;20
Glace ou crème glacée, bâtonnet enrobage fruits;160;1.52;26.8;5.14
Glace ou crème glacée, cône (taille standard);290;3.51;36.8;13.5
Glace ou crème glacée, en bac;191;2.55;26.1;8.4
Glace ou crème glacée, gourmande, en bac;231;3.32;29.4;11
Glace ou crème glacée, gourmande, en pot;256;3.94;29.2;13.6
Glace ou crème glacée, mini cône;351;3.89;40.2;19
Glace ou crème glacée, petit pot enfant;170;2.32;24.9;6.64
Glace ou crème glacée, pot individuel;233;3.64;23.3;13.8
Glace à l'eau;83.8;0.18;20.5;0.17
Glace à l'eau ou sorbet ou crème glacée, tout parfum (aliment moyen);249;2.73;32;11.9
Gnocchi à la pomme de terre, cuit;178;5.01;34.1;2.05
Gnocchi à la pomme de terre, à cuire;176;4.66;35;1.42
Gnocchi à la semoule, à cuire;200;6.2;37;2.6
Gombo, fruit, cru;31;1.93;3.8;0.19
Gombo, fruit, cuit;22.4;1.87;2.01;0.21
Gorgonzola;318;19.5;traces;26.9
Gouda;369;24.7;traces;30.2
Gouda au cumin;378;24.1;0.6;31
Gougère;399;16.2;22.7;26.6
Goyave, chair sans peau, crue;68.3;2.55;9.02;0.95
"Goûter sec fourré (""sandwiché"") parfum chocolat";471;6.31;67.5;18.5
"Goûter sec fourré (""sandwiché"") parfum chocolat, au blé complet";465;5.94;69.3;17.2
"Goûter sec fourré (""sandwiché"") parfum fruits";407;5.13;73.6;9.4
"Goûter sec fourré (""sandwiché"") parfum lait ou vanille";478;5;70;19
Gracilaire ou ogonori (Gracilaria verrucosa), séchée ou déshydratée;232;17.8;23.4;1.75
Graine de couscous (semoule de blé dur précuite), à cuire;366;12.3;72.7;1.32
"Graine germée de haricot mungo ou pousse de ""soja"", appertisée, égouttée";22.4;1.48;2.57;0.15
"Graine germée de haricot mungo ou pousse de ""soja"", crue";28.3;2.57;3.4;0.5
Graine germée de lentille, fraîche, crue;123;8.96;19;0.55
Graine germée de luzerne, crue;29.2;3.38;0.81;0.69
Grains de blé soufflés au miel ou caramel, enrichis en vitamines et minéraux;390;7.31;82.8;2
Grains de blé soufflés au miel ou caramel, non enrichis en vitamines et minéraux;382;8.93;77.6;2.52
Graisse d'oie;898;0;0;99.8
Graisse de canard;898;0;0;99.8
Graisse de dinde;898;0;0;99.8
Graisse de poulet;898;0;0;99.8
Grana Padano;399;33.9;1.17;28.5
Gratin d'aubergine, préemballé;105;1.5;5.5;8
Gratin dauphinois, préemballé;113;3.38;14.5;4.2
Gratin de chou-fleur, préemballé;86.3;3;3.3;6.5
Gratin de légumes en sauce blanche type béchamel, préemballé, cuit;105;3.64;6.74;6.5
Gratin de légumes, fait maison;107;3.15;3.59;8.51
Gratin de légumes, préemballé;106;3.44;6.91;6.7
Gratin de poisson et purée ou brandade aux pommes de terre ou parmentier de poisson, préemballé;117;6.39;8.57;6.15
Gratin de pâtes au jambon, préemballé;179;7.06;16.4;9.2
Gratin ou cassolette de poisson et / ou fruits de mer, préemballé, cru;105;6.13;8.39;5.1
Gratin ou cassolette de poisson et / ou fruits de mer, préemballé, cuit;117;6.69;5.28;7.5
Grenade, chair sans peau, avec pépins, crue;81;1.44;14.3;1.2
Grenadier (de roche), cru;68.9;15.4;traces;0.81
Grenouille, cuisse, crue;70;16.2;0.66;0.28
Grenouille, cuisse, grillée/poêlée;95.7;21.9;0.015;0.9
Gressin, au sésame;443;12.8;59.3;15.7
Gressin, au sésame, allégé en matière grasse;427;14;56.8;13.9
Gressin, nature (sans sésame);428;11.4;68.8;10.5
Grondin perlon, cru;97.4;20.3;traces;1.79
Grondin, cru;108;19;3.4;2
Groseille à maquereau, crue;39.4;0.88;4.45;0.58
Groseille, crue;67.2;1.56;7.06;0.7
Gruyère IGP France;415;28.2;0.7;33.2
Gruyère, sans précision (origine France ou Suisse);408;26.3;0.78;33.5
Guacamole, préemballé;191;1.82;4.64;17.2
Guimauve ou marshmallow;336;3.31;80.7;0.081
Guimauve ou marshmallow, enrobé de chocolat;383;4.4;67.5;10.5
Gâteau (aliment moyen);410;5.49;51.8;19.6
Gâteau au chocolat type fondant ou mi-cuit, préemballé;467;6;43;29.7
Gâteau au chocolat, coeur fondant, rayon frais;373;6.56;41.2;19.5
Gâteau au chocolat, préemballé;445;5.88;51;24
Gâteau aux amandes type financier, préemballé;447;8.26;44.3;25.7
Gâteau basque aux cerises;395;4.3;63.3;13.5
Gâteau basque à la crème pâtissière;340;3.75;51.5;13
Gâteau breton fourré à la crème de pruneaux, préemballé;453;5.17;59.3;21.3
Gâteau de riz au caramel, rayon frais;144;3.3;25.4;3.17
Gâteau de semoule aux raisins et caramel, rayon frais;146;3.79;24.5;3.57
Gâteau marbré au chocolat, préemballé;438;5.68;50.5;23.2
Gâteau moelleux au citron, préemballé;411;6.81;49.6;20.4
Gâteau moelleux aux fruits à coque, type gâteau creusois, préemballé;418;6.35;48.8;21.5
Gâteau moelleux aux fruits, préemballé;382;3;69;10
Gâteau moelleux aux pépites de chocolat, type mini-cake, préemballé;442;5.38;50.2;23.6
Gâteau moelleux fourré au chocolat et au lait, enrobé de chocolat, préemballé;446;5.81;52.9;23.1
Gâteau moelleux fourré au chocolat et au lait, enrobé de chocolat, préemballé, rayon frais;449;5.95;42.4;28
Gâteau moelleux fourré au chocolat et enrobé ou nappé de chocolat, préemballé;440;5;53.8;21.8
Gâteau moelleux fourré au chocolat, type mini-cake, mini-roulé, ourson…, préemballé;414;5.44;55.4;18.2
Gâteau moelleux fourré aux fruits type mini-roulé ou mini-cake fourré, préemballé;374;4.63;57.7;12.8
Gâteau moelleux nature type génoise, préemballé;378;6.7;57.6;13.2
Gâteau moelleux nature, préemballé;438;5.42;53.1;22.4
Gâteau moelleux sans gluten (cake, brownie…), au chocolat, préemballé;434;5.38;49.6;24.4
Gâteau moelleux sans gluten (cake, madeleine…), préemballé;443;4.74;50.7;24.2
Gâteau moka ou gâteau au café;386;4.1;23;30.8
Gâteau mousse de fruits sur génoise, type miroir, bavarois;265;2.79;30.8;14.5
Gâteau ou cake au yaourt, préemballé;409;5.88;52;19.1
Gâteau Paris-Brest (pâte à choux crème mousseline praliné);327;5.42;29.1;20.5
Gélatine, sèche;348;86.9;0;0.1
Gélifiant pour confitures;278;0;62;0
Gésier, canard, confit, appertisé;148;32.4;0;2.1
Gésier, poulet, cru;99.1;16.8;0;3.53
Hachis parmentier à la viande, préemballé;138;5.99;9.39;8.22
Haché de volaille;137;17.7;3.5;5.68
Haché végétal à base de soja, préemballé;143;11.5;7.01;5.8
Haché à base de boeuf et soja, préemballé;214;15;2.48;14.6
Haddock (fumé) ou églefin fumé;97;22.6;0;0.73
Hamburger, de restauration rapide;251;13.3;29.5;8.44
Hareng fumé, au naturel;167;16.5;0.5;11
Hareng fumé, doux;163;18.1;0.44;9.9
Hareng fumé, à l'huile;168;15.1;2;11
Hareng gras, cru;175;18.7;0.77;10.8
Hareng maigre, cru;111;18.3;0;4.22
Hareng mariné ou rollmops, préemballé;189;13.7;1.95;13.8
Hareng, cru;176;17.7;0;11.7
Hareng, frit;201;23;0;12.1
Hareng, grillé/poêlé;193;21.6;1;11.4
Haricot beurre, appertisé, égoutté;23.2;1.2;3.25;0.2
Haricot beurre, bouilli/cuit à l'eau;35;2.19;4.45;0.3
Haricot beurre, cru;37.6;1.82;5.6;0.12
Haricot beurre, surgelé, cru;33.1;1.8;4.59;0.21
Haricot blanc, appertisé, égoutté;85.5;5.88;10.9;0.5
Haricot blanc, bouilli/cuit à l'eau;112;6.75;12;1.1
Haricot blanc, sec;307;23.4;43.9;0.85
Haricot coco, bouilli/cuit à l'eau;130;9.63;13.7;0.5
Haricot de Lima ou pois savon ou pois du Cap ou pois souche, cru;105;6.84;15.3;0.86
Haricot de mer (Himanthalia elongata), séchée ou déshydratée;227;9.9;26.4;2.28
Haricot flageolet, appertisé, égoutté;92.9;6.1;12.2;0.79
Haricot flageolet, bouilli/cuit à l'eau;112;6.75;12;1.1
Haricot flageolet, frais, surgelé, cru;153;9.32;25.6;0.52
Haricot flageolet, vert, bouilli/cuit à l'eau;115;8.5;13;0.91
Haricot flageolet, vert, sec;315;19.1;42.1;2.6
Haricot mungo, frais, bouilli/cuit à l'eau;95.7;7.54;11.9;0.55
Haricot mungo, sec;343;25.2;47.6;1.64
Haricot plat, cru;32.4;1.93;4.47;0.12
Haricot rouge, appertisé, égoutté;108;8.31;13;0.97
Haricot rouge, bouilli/cuit à l'eau;116;9.63;12.3;0.6
Haricot rouge, sec;314;22.5;46.1;1.06
Haricot vert, appertisé, égoutté;23.2;1.34;2.07;0.32
Haricot vert, bouilli/cuit à l'eau;27;1.75;3.39;0.3
Haricot vert, cru;31.9;1.83;4.14;0.22
Haricot vert, cuit;29.4;2;3;0.17
Haricot vert, surgelé, cru;33.1;1.79;4.76;0.21
Haricot vert, surgelé, cuit;33.7;1.49;5.1;0.17
Haricots blancs à la sauce tomate, appertisés;80.5;4.83;11.7;0.5
Haricots verts, purée;56.3;1.7;4.2;2.9
Harissa (sauce au piment), préemballée;76.4;2.72;7.3;2.9
Herbes aromatiques fraîches (aliment moyen);51.2;3.26;4.69;0.93
Herbes de Provence, séchées;283;11.5;23.1;7.2
Hoki de Nouvelle-Zélande, cru;75.5;15.6;traces;1.46
Hoki, tout lieu de pêche, cru;92.3;17.8;traces;2.36
Homard, bouilli/cuit à l'eau;90.9;19.6;0.11;1.32
Homard, cru;85.5;17.9;0.94;1.15
Hot-dog, préemballé;278;10.9;26.3;13.8
Houmous, préemballé;258;8.06;9;19.9
Huile combinée (mélange d'huiles);897;0;0.49;99.5
Huile combinée, mélange d'huile d'olive et de graines;900;0;0;100
Huile d'amande;900;0;0;100
Huile d'arachide;899;0.25;0;99.9
Huile d'argan ou d'argane;889;0;0;98.7
Huile d'avocat;900;0;0;100
Huile d'olive vierge extra;899;0.25;traces;99.9
Huile de beurre ou beurre concentré;900;0.28;0;99.9
Huile de chanvre;900;0;0.5;100
Huile de colza;900;0;0;100
Huile de coton;900;0;0;100
Huile de foie de morue;900;0;0;100
Huile de germe de blé;900;0;0;100
Huile de hareng;900;0;0;100
Huile de lin;900;0;0.018;100
Huile de maïs;900;0;0;100
Huile de noisette;900;0;0;100
Huile de noix;900;0;0;100
Huile de noyaux d'abricot;900;0;0;100
Huile de palme, raffinée;900;0;0;100
Huile de pavot;900;0;0;100
Huile de pépins de raisin;900;0;0;100
Huile de sardine;900;0;0;100
Huile de saumon;900;0;0;100
Huile de soja;900;0;0;100
Huile de son de riz;900;0;0;100
Huile de sésame;900;0;0;100
Huile de tournesol;900;0.25;traces;100
Huile ou beurre de cacao;900;0;0;100
Huile ou beurre de karité;900;0;0;100
Huile ou graisse de coco (coprah), raffinée;900;0;0;100
Huile ou graisse de coco, sans précision;897;0;0.41;99.5
Huile ou graisse de coco, vierge;899;0.16;traces;99.9
Huile ou graisse de palmiste, sans précision;900;0;0;100
Huile pour friture, sans précision;900;0;0;100
Huile végétale (aliment moyen);899;0.18;0.032;99.9
Huître creuse, crue;67.2;8.64;3.86;1.91
Huître plate, crue;53.5;10.2;1.16;0.9
Huître, sans précision, crue;67.2;8.64;3.86;1.91
Igname cousse-couche, pulpe, cuit à la vapeur, prélevé à la Martinique;88.9;1.65;17.9;0.3
Igname jaune, pulpe, cuit à la vapeur, prélevé à la Martinique;127;2.04;27.6;0.37
Igname saint martin, pulpe, cuit à la vapeur, prélevé à la Martinique;93.3;2.25;18.4;0.3
Igname, crue;111;1.25;23.9;0.2
Igname, pelée, crue;111;1.53;23.7;0.17
Igname, épluchée, bouillie/cuite à l'eau;109;1.49;23.6;0.14
Ile flottante, rayon frais;131;4.7;21.4;3.05
Isolat de soja;402;80.5;1.76;3.39
Jambon cru;239;25.9;4.27;13.2
Jambon cru fumé;246;24.2;0.98;16.1
Jambon cru fumé, allégé en matière grasse;142;27.7;0.1;3.4
Jambon cuit, choix;125;19.5;1.7;4.5
Jambon cuit, choix, avec couenne;137;19.4;0.55;6.3
Jambon cuit, choix, découenné dégraissé;115;19.6;1.88;3.24
Jambon cuit, de Paris, découenné dégraissé;115;20;1.08;3.42
Jambon cuit, fumé;135;20;0.79;5.8
Jambon cuit, supérieur;113;21;0.76;2.83
Jambon cuit, supérieur, avec couenne;118;20.4;0.91;3.59
Jambon cuit, supérieur, découenné;117;20.5;0.77;3.52
Jambon cuit, supérieur, découenné dégraissé;115;20.3;0.14;3.66
Jambon cuit, supérieur, dégraissé découenne, à teneur réduite en sel;121;20.8;0.74;3.83
Jambon de Bayonne;243;28;4.51;12.6
Jambon de dinde ou blanc de dinde en tranche;99.3;20.9;0.023;1.67
Jambon de porc à cuire ou jambon à rôtir/cuire au four;163;18.8;1.75;9
Jambon de poulet ou blanc de poulet en tranche;105;20.7;1.39;1.79
Jambon de volaille ou blanc de volaille, à teneur réduite en sel, en tranche;108;21.3;1.6;1.65
Jambon en croûte;236;14.4;17.8;11.8
Jambon persillé en gelée;151;19;0.48;7.9
Jambon sec;230;28.7;0.48;12.6
Jambon sec de Parme;248;27.2;0.3;15.4
Jambon sec Serrano;235;30.4;0.76;12.3
Jambon à l'os braisé;198;21.6;0.3;12.3
Jambonneau, cuit;157;20;5.43;6
Joëls (petits poissons entiers) pour friture, crus;88.9;17.5;0;2.1
Julienne ou brunoise de légumes, surgelée, crue;27.9;1.19;4.08;0.25
Julienne ou lingue, crue;80.8;19.2;traces;0.44
Julienne ou lingue, cuite;98;24.5;0;traces
Jus d'ananas, pur jus;52.9;0.41;12.1;0.074
Jus d'ananas, à base de concentré;52.3;0.41;11.9;0.096
Jus d'orange sanguine, pur jus;45.6;0.63;10.2;0.1
Jus d'orange, frais;44.8;0.7;9.19;0.2
Jus d'orange, pur jus;45.4;0.61;9.61;0.11
Jus d'orange, à base de concentré;45.6;0.63;9.59;0.13
Jus de canneberge ou cranberry;49.8;;12.1;0.13
Jus de carotte, pur jus;29.4;0.4;6.55;0.1
Jus de cerise des Antilles ou d'acérola, frais;22.9;0.4;4.5;0.3
Jus de citron vert, frais;9.87;0.42;1.69;0.07
Jus de citron vert, pur jus;25.7;0.25;1.69;0.23
Jus de citron, fait maison;28.6;0.35;2.52;0.24
Jus de citron, pur jus;29.4;0.4;6.1;0.29
Jus de clémentine ou mandarine, pur jus;46.7;0.66;10.4;0.14
Jus de fruit de la passion ou maracudja, frais;61.7;0.67;14.3;0.18
Jus de fruit(s) et de légume(s), pur jus;42.8;0.85;9.5;traces
Jus de fruits (aliment moyen);46.8;0.53;10.2;0.13
Jus de fruits, pur jus (aliment moyen);46.6;0.51;10.2;0.11
Jus de fruits, à base de concentré (aliment moyen);47.6;0.55;10.4;0.13
Jus de grenade, frais;47.2;0.2;11.6;0
Jus de grenade, pur jus;54;0.15;12.7;0.29
Jus de légumes, pur jus (aliment moyen);24.3;0.72;4.69;0.13
Jus de mandarine commune, pur jus filtré pasteurisé, prélevée à la Martinique;37.6;;9.4;0
Jus de mandarine commune, pur jus filtré, prélevée à la Martinique;42.1;0.61;8.63;0.57
Jus de mandarine macaque, pur jus filtré, prélevée à la Martinique;45.5;0.6;10.8;0
Jus de mangue, frais;38.8;0.19;9.5;0
Jus de pamplemousse (pomelo), pur jus;42.5;0.49;8.89;0.083
Jus de pamplemousse (pomélo), frais;43.7;0.5;9.1;0.1
Jus de pamplemousse (pomélo), à base de concentré;40.9;0.52;8.41;0.1
Jus de pomme, pur jus;48.9;0.17;11.4;0.14
Jus de pomme, à base de concentré;48.5;0.24;11.3;0.098
"Jus de prune de cythère verte ""géante"" (variété locale), fruit mûr, pur jus filtré, prélevée à la Martinique";33.4;0.29;7.13;0.19
"Jus de prune de cythère verte ""géante"" (variété locale), fruit vert, pur jus filtré, prélevée à la Martinique";32;0.44;6.55;0.28
"""#
}
