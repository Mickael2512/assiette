/// Données CIQUAL 2025 (ANSES) embarquées en dur : 3 341 aliments, hors ligne,
/// 23 valeurs par aliment (kcal, protéines, glucides, lipides + 19 nutriments
/// détaillés). Généré depuis ciqual-extended.csv (batch 9), lui-même extrait de
/// la table officielle « Table Ciqual 2025 » (DOI 10.57745/RDMHWY, Licence
/// Ouverte). Ne pas éditer à la main : régénérer depuis la table officielle.
/// Colonnes : nom;kcal;p;g;l;eau;sucres;fibres;alcool;ags;agmi;agpi;cholesterol;
/// sel;sodium;calcium;fer;magnesium;potassium;zinc;vitC;vitD;vitE;vitK
/// (champ vide = inconnu ; 0 = traces ou sous le seuil de quantification).
enum CiqualData {
    static let csv1 = #"""
nom;kcal;p;g;l;eau;sucres;fibres;alcool;ags;agmi;agpi;cholesterol;sel;sodium;calcium;fer;magnesium;potassium;zinc;vitC;vitD;vitE;vitK
Abat, cuit (aliment moyen);159;27.4;2.2;4.6;64.1;0;0;0;1.5;1.1;0.6;322;0.97;396;9;7.8;19;261;4.9;9;0.6;0.2;
Abondance;393;27.1;0;31.6;37.2;0;0.1;0;20.1;7.5;0.9;106;1.73;690;760;0.1;28;120;3.5;0;0;0.8;2
Abricot au sirop (sans précision sur léger ou classique), appertisé, égoutté (aliment moyen);68;0.6;15.5;0;81.4;14.9;1.4;0;;;;0;0.03;12;16;0.1;5;132;0.1;1;;;0
Abricot au sirop léger, appertisé, non égoutté;62;0.8;14;0;83.5;14;0.8;0;0;0;0;0;0.03;10;14;0.1;5;136;0.1;2;0;0.6;0
Abricot au sirop léger, appertisé, égoutté;61;0.9;13.5;0;83;13.1;1.4;0;;;;0;0.02;10;18;0.1;5;140;0.1;2;;;0
Abricot au sirop, appertisé, non égoutté;70;0.3;16.3;0;81.4;15.1;0.8;0;;;;0;0.03;12;11;0.1;5;114;0;0;;;0
Abricot au sirop, appertisé, égoutté;70;0.5;16;0;81;15.3;1.4;0;;;;0;0.03;12;16;0.1;5;130;0.1;0;;;0
Abricot, dénoyauté, cru;44;0.8;9;0;87.1;6.7;1.7;0;0;0;0;0;0;0;15;0.2;8;260;0.1;3;0;0.7;0
Abricot, dénoyauté, sec;239;2.9;59.1;0.5;24.7;34.3;8.3;0;0.2;0.1;0.1;0;0;0;71;1.4;41;1400;0.3;0;0;5.5;0
Abricot, dénoyauté, sec, moelleux (réhydraté à 35-45%);200;2.3;51.1;0.4;39.3;29.9;3.5;0;0.2;0.1;0.1;0;0;0;53;0.9;32;980;0.3;0;0;3.5;0
Accra de poisson, préemballé;275;12.4;15.1;17.6;49.5;2.5;3;0;2.3;9.5;0.9;69;1.24;583;55;1.1;18;216;0.8;0;0;;
Agar (algue), frais, cru;28;0.5;6.2;0;91.3;0.3;0.5;0;0;0;0;0;0.02;9;54;1.9;67;226;0.6;0;0;0.9;2
Agneau, collier braisé ou bouilli;365;33.6;0;25.6;40.6;0;0;0;;;;93;;;;0.7;;;7.1;;;;
Agneau, collier cru;195;18;0;13.7;68.2;0;0;0;5.8;5.2;0.9;;0.2;80;;1.1;;;3.8;;;;
Agneau, côte découverte crue;205;16.3;1.4;15;66.5;0;0;0;5.7;5.8;0.7;;0.21;82;;1.6;;;3.8;;;;
Agneau, côte filet crue;232;17.6;0;18;64;0;0;0;7.8;6.8;1.3;;0.18;70;9;1.1;;;2.1;;;;
Agneau, côte filet grillée/poêlée;157;26.3;0;5.8;67.7;0;0;0;2.2;2;0.5;86;;;;1.3;;;3.5;;;;
Agneau, côte ou côtelette, crue (aliment moyen);262;16.6;0.3;21.5;60.6;0;0;0;9.4;8;1.2;;0.19;75;9;1.4;;;2.5;;;;
Agneau, côte ou côtelette, cuite (aliment moyen);157;26.3;0;5.8;67.7;0;0;0;2.2;2;0.5;86;;;;1.3;;;3.5;;;;
Agneau, côte ou côtelette, grillée/poêlée (aliment moyen);157;26.3;0;5.8;67.7;0;0;0;2.2;2;0.5;86;;;;1.3;;;3.5;;;;
Agneau, côte première crue;276;16.9;0;23.1;59.3;0;0;0;10;8.8;1.6;;0.2;81;8;1.1;;;1.8;;;;
Agneau, côte première grillée/poêlée;185;26.1;0;9;64.1;0;0;0;3.7;3.4;0.7;90;0.18;73;22;1.3;20;271;3.4;0;;0.1;
Agneau, côtelette crue;333;15.4;0;30.1;52.7;0;0;0;14;10.5;1.3;80;0.17;67;9;1.7;16;279;2.5;1;0.4;0.7;0
Agneau, côtelette grillée/poêlée;240;25.7;0;15.2;58;0;0;0;6.7;4.3;0.6;49;0.31;;20;;20;;3.5;;;;
Agneau, gigot braisé;222;35.2;0;9;55.2;0;0;0;3.5;3.3;0.8;;;;;1;;;5.3;;;;
Agneau, gigot cru;128;20;0.5;5.1;74.5;0;0;0;2;1.9;0.5;72;0.12;49;10;1.5;22;231;3;0;0.4;0.2;0
Agneau, gigot grillé/poêlé;174;27.6;0;7.1;64.8;0;0;0;2.6;2.5;0.6;;;;;1.5;;;4.2;;;;
Agneau, gigot rôti/cuit au four;169;26.8;0;6.8;65.9;0;0;0;2.6;2.5;0.6;98;0.19;76;22;1.4;31;301;4;0;;0.1;
Agneau, selle crue;236;17.5;0;18.4;63.8;0;0;0;8;7;1.3;74;0.14;55;15;1.2;21;214;2.1;0;0.4;0.2;0
Agneau, selle, partie maigre grillée/poêlée;153;26.1;0;5.5;68.3;0;0;0;2;1.9;0.5;;;;;1.3;;;3.7;;;;
Agneau, selle, partie maigre rôtie/cuite au four;153;26.1;0;5.5;68.3;0;0;0;2;1.9;0.5;91;0.16;64;18;1.2;23;246;3.7;0;0.1;0.1;5
Agneau, viande, cuite (aliment moyen);193;28.5;0;8.8;62.1;0;0;0;3.1;3;0.8;;;;;1.6;;;4.3;;;;
Agneau, épaule crue;170;18.3;0.5;10.6;70.2;0;0;0;3.9;4.4;0.5;72;0.2;79;16;1.6;21;230;3.4;0;0.4;0.2;3
Agneau, épaule maigre crue;139;19.6;0;6.8;73;0;0;0;2.4;2.7;0.6;66;0.18;70;15;1.7;24;274;4.8;0;0.1;0.2;3
Agneau, épaule maigre rôtie/cuite au four;197;24.9;0;10.8;63.3;0;0;0;4.1;4.4;0.9;87;0.17;68;19;2.1;25;265;6;0;0.1;0.2;4
Agneau, épaule rôtie/cuite au four;252;30.5;0;14.5;53.7;0;0;0;5.3;4.7;1.3;100;0.24;96;9;2.2;25;376;4.7;7;0;0.1;5
Ail séché, poudre;346;16.6;63.7;0.7;6.5;2.4;9;0;0.2;0.1;0.2;0;0.15;60;79;5.7;77;1190;3;1;0;0.7;0
Ail, cru;109;5.3;18.6;0;67.8;1.2;5.8;0;0;0;0;0;0.02;9;11;0.6;20;530;0.8;0;0;0;0
Ail, grillé/poêlé, sans matière grasse;130;6;22;0.4;63.5;1;5.8;0;0.2;0;0.1;0;0;0;12;0.8;22;580;1;4;;0.4;0
Ail, rôti/cuit au four;125;5.6;23.8;0;65.4;1.4;2.7;0;0;0;0;0;0;0;11;0.6;21;490;0.7;0;0;0.4;0
Alcool fort (type rhum), cuisiné (alcool évaporé);0;0;0;0;100;0;0;0;0;0;0;0;0;2;0;0.1;0;3;0.1;0;0;;0
Alcool pur;660;0;0;0;;0;0;94.3;0;0;0;0;0;0;0;0;0;0;0;0;0;;
Aligot (purée de pomme de terre à la tomme fraîche), préemballé;195;8.1;9.5;13.3;65.1;0.6;1.3;0;8.2;3.5;0.4;;1;398;;;;;;;;;
Amande, avec peau, sans sel ajouté;615;18.8;9.5;51.3;4.8;4.2;12.5;0;4.1;34.4;10.5;0;0;0;260;3.4;270;800;3.5;0;0;22.3;0
Amande, grillée, salée;647;20;12.2;53.9;2.4;3.9;8.5;0;5.7;33.1;13;0;0.95;380;268;3.7;279;713;3.3;0;0;23.9;0
Amande, grillée, salée, goût fumé;629;18.6;9;54;;4.6;8.2;0;4.3;;;0;1.23;480;;;;;;;;;
Amande, émondée, sans sel ajouté;631;21.4;8.8;52.5;4.5;4.6;9.9;0;4;33.4;12.4;0;0.05;19;236;3.3;268;659;3;0;0;23.8;0
Amarante, crue;369;13.5;58.6;7;11.3;1.7;6.7;0;1.5;1.7;2.8;0;0.01;4;159;7.6;248;508;2.9;4;0;1.2;0
Amidon de maïs ou fécule de maïs;365;0.3;90.4;0.1;8.3;0;0.9;0;0;0;0;0;0.02;9;2;0.5;3;3;0.1;0;0;0;0
Amidon de riz;343;0.6;85;0;14.2;;0;0;;;;0;;;;;;;;;0;;
Ananas au jus d'ananas, appertisé, non égoutté;55;0.2;12.9;0;84.9;12.6;0.9;0;;;;0;0;0;10;0.2;12;127;0.1;5;;;0
Ananas au jus d'ananas, appertisé, égoutté;56;0.2;12.9;0;84.5;12.8;1.4;0;;;;0;0;0;11;0.2;12;130;0.1;5;;;0
Ananas au sirop léger, appertisé, non égoutté;66;0.2;15.6;0.1;82.4;15.6;1;0;0;0;0;0;0;2;6;0.1;11;101;0;5;0;0;0
Ananas au sirop léger, appertisé, égoutté;66;0.2;15.3;0;82;15.3;1.6;0;;;;0;0;2;6;0.1;11;95;0.1;5;;;0
Ananas Victoria ou Queen Victoria, chair sans peau, crue, prélevé à La Réunion;70;0.9;15.1;0;81.3;14.9;2.4;0;0;0;0;0;0;0;6;0.2;15;130;0.1;18;;0;0
Ananas, chair sans peau, cru;52;0.2;11.7;0;85.5;10.5;1.2;0;0;0;0;0;0;0;8;0.2;15;140;0.1;46;0;0;0
Anchois, cru;129;18.6;0;6.1;71.8;0;0;0;1.6;1.1;1.7;124;0.18;73;86;2.6;22;294;1.9;0;11;0.6;0
Anchois, filets, marinés à l'huile, semi-conserve, égouttés;167;20.6;0.5;9.1;;0;0;0;1.7;;;;2.52;1008;;;;;;;;;
Anchois, filets, marinés à l'orientale (huile, piments…), semi-conserve, égouttés;165;19.6;0.5;9.2;60.2;;1.1;0;1.6;0.7;1.4;105;2.4;2230;120;2.8;102;159;1.9;;2.4;;
Anchois, filets, marinés, semi-conserve, égouttés (aliment moyen);186;20.3;0.5;11.3;54.5;;0.7;0;2;4.2;1.9;97;4.15;3070;141;2.5;120;177;1.9;;2.4;;
Anchois, filets, roulés aux câpres, salés, à l'huile, semi-conserve, égouttés;195;22.9;1.6;10.6;;;1;0;1.5;2.1;4.5;;13.9;;;;;;;;;;
Anchois, filets, salés, à l'huile d'olive, semi-conserve, égouttés;197;25;1.4;9.9;;;1.1;0;1.7;;;;13.6;;;;;;;;;;
Anchois, filets, salés, à l'huile de tournesol, semi-conserve, égouttés;211;24.5;0.5;12.3;;;0;0;1.6;;;;15.2;;;;;;;;;;
Anchois, filets, salés, à l'huile, semi-conserve, égouttés;199;24.9;0;11;;0;0;0;1.6;;;70;14.4;3600;;6.9;;215;1.7;0;4.6;;
Andouille;211;18.4;0.3;15.1;60.5;;0;0;;;;;2.08;820;;;;;;;;;
Andouille de Guéméné;234;18;0;18;;;0;0;;;;;;;;;;;;;;;
Andouille de Vire;238;19;0;18;;;0;0;;;;;;;;;;;;;;;
Andouille, réchauffée à la poêle;270;22.5;0;20;55.5;0;0;0;9.3;7.7;2.1;330;2.82;1130;18;2.4;12;104;3.4;0;0;0.5;
Andouillette de Troyes, à cuire;256;19.7;1;19;59.9;0;0.9;0;7.9;6.9;2.3;310;1.97;830;26;2.8;9;58;2.6;;0;;
Andouillette, grillée/poêlée;301;24.5;0.5;22.3;48.7;0;0;0;11.1;8.4;2.9;344;2.73;1090;36;2.3;10;64;4.3;0;0;0.4;
Andouillette, à cuire;225;18.8;0.5;16.3;63;0;0.7;0;6.9;6.2;1.7;284;1.46;584;34;1.7;12;56;2.6;;0;;
Aneth, frais;48;3.9;3.9;1.1;86;1.2;3.5;0;0.3;0.7;0.1;0;0.15;27;202;5.5;28;647;1.8;70;0;1.7;
Aneth, séché;315;20;42.2;4.4;7.3;;13.6;0;0.2;;;0;0.52;208;1780;48.8;451;3310;3.3;50;0;;
Anguille, bouillie/cuite à l'eau;197;20.5;0;12.7;62;0;0;0;3.3;6.4;1.8;;;;;;;;2.1;;;;
Anguille, crue;240;16.1;2.1;18.6;62.1;0;0;0;4.2;8.7;2.6;120;0.16;66;24;0.7;18;260;2.3;2;16;6;1
Anguille, cuite (aliment moyen);213;22.1;0;13.8;60.7;0;0;0;3.1;7.8;1.5;;;;;;;;2.1;;;;
Anguille, rôtie/cuite au four;229;23.6;0;15;59.3;0;0;0;3;9.2;1.2;161;0.16;65;26;0.6;26;349;2.1;2;;;
Anone ou chérimole, chair sans peau, crue;80;1.6;15.4;0.7;79.4;12.9;3;0;0.2;0.1;0.2;0;0.02;7;10;0.3;17;287;0.2;13;0;0.3;
Ao-nori (Ulva sp., ex Enteromorpha sp.), séchée ou déshydratée;225;13.6;19.5;2.5;8;1.4;35.1;0;0.6;0.3;0.6;0;10.2;4090;1550;205;2260;1810;5.5;49;0;;8
Apéritif anisé sans alcool, à diluer;6;0;1;0;;0;1;0;0;0;0;0;0.04;15;2;0;0;4;0;0;;;
Apéritif à base de vin ou vermouth;137;0.1;11.3;0;75.3;11.1;0;13.1;0;0;0;0;0.04;15;7;0.4;7;48;0;;0;;
Araignée de mer, bouillie/cuite à l'eau;108;18.3;0.2;3.8;75.3;0;0;0;1.1;1.1;1.2;115;0.96;385;230;2;64;260;5.9;0;0;6.4;0
Artichaut, appertisé, égoutté;40;1.5;6.5;0.2;89.9;1.5;3;0;0;;;;0.8;320;;;;;;;;;
Artichaut, coeur, appertisé, égoutté;24;1.8;2.3;0;90.5;1.2;3.2;0;0;0;0;;0.78;310;25;0.4;18;150;0.3;12;0;1.1;6
Artichaut, cru;45;3.3;4.8;0.1;84.9;1;5.4;0;0;0;0.1;0;0.24;94;44;1.3;60;370;0.5;12;0;0.2;15
Artichaut, cuit;33;2.5;1;0.3;85.8;1;8.3;0;0.1;0;0.1;0;0.15;60;43;0.7;45;427;0.3;9;0;0.2;15
Artichaut, cuit à la vapeur sous pression;46;2.6;3.2;0;81.4;1.9;10.9;0;0;0;0;;0.07;27;42;0.7;41;480;0.3;0;;0;1
Artichaut, fond, appertisé, égoutté;23;1.2;3;0;91.3;0.8;2.6;0;0;0;0;;0.73;293;36;0.4;20;140;0.2;18;0;0.4;2
Artichaut, fond, surgelé, cru;54;1.9;7;0.4;85.9;1.9;7.5;0;0.1;;;0;0.18;45;;;;;;;;;
Ascophylle noueux ou goémon noir (Ascophyllum nodosum), séché ou déshydraté;206;7.4;16.3;2.7;10.7;;43.6;0;0.1;0.2;0.2;0;7.18;2870;1600;19.3;831;2140;6;89;1;;1020
Asiago;356;32.1;0;25.6;;0;0;0;15.9;8.3;0.9;90;1.9;760;770;0.7;;97;2.2;0;0.2;;
Asperge blanche, bouillie/cuite à l'eau;17;1.4;1.6;0.3;94.9;1.2;1.3;0;0.1;0.1;0.1;;0.01;5;15;0.3;7;120;0.3;5;;0.4;0
Asperge verte, bouillie/cuite à l'eau;25;2.7;1.7;0.3;92.7;1.3;2.2;0;0.1;0;0.2;;0;0;21;0.6;10;220;0.5;5;;1.5;12
Asperge, appertisée, égouttée;20;1.6;1.2;0.7;94;1;1.6;0;0.1;0;0.3;0;0.72;287;16;1.8;10;172;0.4;18;0;1.2;41
Asperge, blanche ou violette, pelée, crue;21;2.2;1.6;0.1;93.2;1.6;2.1;0;0;0;0.1;0;0.01;2;24;2.1;14;202;0.5;6;0;1.1;42
Asperge, bouillie/cuite à l'eau (aliment moyen);21;2;1.7;0.3;94;1.2;1.7;0;0.1;0;0.1;;0.01;4;18;0.4;8;163;0.4;5;;0.9;6
Asperge, verte, crue;25;2.5;2;0.3;92.5;1.5;2.1;0;0.1;0;0.2;0;0.01;4;22;1;12;267;;16;0;;
Aubergine, chair et peau, rôtie/cuite au four;31;1.3;3.8;0;91;3.4;1.9;0;0;0;0;;0;0;13;0.6;20;310;0.1;0;;0;0
Aubergine, crue;23;1;2.7;0.2;92.3;2.7;3;0;0;0;0.1;0;0.01;2;9;0.2;14;229;0.2;2;0;0.3;4
Aubergine, cuite;27;0.8;4.2;0.2;89.7;3.2;2.5;0;0;0;0.1;0;0;1;20;0.2;15;123;0.1;1;0;0.4;3
Autruche, viande crue;159;20.2;0;8.7;71.1;0;0;0;;;;71;0.18;72;7;2.9;20;291;3.5;0;;0.2;
Autruche, viande cuite;168;26.2;0;7.1;67.1;0;0;0;;;;83;0.2;80;8;3.4;23;323;4.3;0;0.1;0.2;4
Avocat, chair sans peau, sans noyau, cru;203;1.6;0;20.6;70.3;0.4;3.6;0;4.5;12.3;2.8;0;0.01;6;9;0.3;21;430;0.4;0;0;2.2;14
Avoine, crue;378;16.9;55.7;6.9;8.2;1.2;10.6;0;1.2;2.2;2.5;0;0.01;2;54;4.7;177;429;4;0;0;1.1;
Baba au rhum, rayon frais;174;2.8;28.3;2.4;64.3;28.3;0.8;3.8;1.8;0.5;0.1;;0.33;96;;;;;;;;;
Baie de goji, séchée;300;12.1;49;2.9;18.4;48.4;11.8;0;0.8;0.5;1.2;2;0.91;362;56;4.9;89;1600;1;13;0;4.3;15
Baklava ou baklawa (pâtisserie orientale aux amandes et sirop);459;10.4;49.2;24.5;13.5;39.6;0;0;4.7;13.9;5.3;37;0.07;30;98;1.5;95;255;1.1;0;0.2;;
Bambou, pousse, crue;29;2.6;2.6;0.3;91;2.6;2.2;0;0.1;0;0.1;0;0.01;4;13;0.5;3;533;1.1;4;0;1;0
Bambou, pousses, appertisées, égouttées;19;1.6;1.9;0.3;95.1;1.9;1.2;0;0.1;0;0.1;0;0.19;74;10;0.3;4;307;0.6;1;0;0.6;0
Banane plantain, crue;132;1.3;29.6;0.4;65.3;;2.3;0;0.1;0;0.1;0;0.01;4;3;0.6;37;499;0.1;18;0;0.1;1
Banane plantain, cuite;125;0.8;28.9;0.2;67.3;14;2.3;0;0.1;0;0;0;0.01;5;2;0.6;32;465;0.1;11;0;0.1;1
Banane, chair sans peau, crue;88;1.1;19.7;0;75.8;15.6;2.7;0;0;0;0;0;0;0;5;0.2;28;320;0.1;7;0;0;0
Banane, chair sans peau, sèche;365;3.9;78.4;1.8;3;47.3;9.9;0;0.7;0.1;0.3;0;0.01;3;22;1.1;108;1490;0.6;7;0;0.4;2
Bar commun ou loup (Méditerranée), sauvage, cru;98;20.1;0;1.9;76.8;0;0;0;0.5;0.6;0.6;58;0.18;71;2;0.4;28;371;0.4;;3.6;0.7;
Bar commun ou loup (Méditerranée), élevage, cru;124;21.4;0;4.2;72.8;0;0;0;1;1.1;1.6;57;0.12;47;6;0.4;32;430;0.4;;2.3;1.4;
Bar commun ou loup, cru;86;19.1;0.9;0.7;78.1;0;0;0;0.2;0.2;0.2;48;0.23;92;10;0.3;27;390;0.3;1;5.6;0.8;0
Bar commun ou loup, rôti/cuit au four;151;22.2;1;6.5;69.1;0;0;0;1.3;2.4;2.1;63;0.17;69;11;0.3;30;410;0.4;;4.2;1;0
Bar rayé ou bar d'Amérique, cru;113;20.3;0;3.6;74.6;0;0;0;0.8;1.3;1.1;78;0.19;76;66;1.4;36;356;0.6;2;;;
Barre chocolat au lait avec nougat;532;5.8;60.5;29;0.6;60.1;2.9;0;17.4;8.9;1.1;25;0.11;45;150;2.3;50;260;1;0;0;0.8;3
Barre chocolatée aux fruits secs;494;7.2;57.6;26;4.4;45.1;1.5;0;9.5;9.9;1.9;6;0.38;151;122;1.3;14;47;0.6;0;0;4.3;
Barre chocolatée biscuitée;492;5.6;61.4;24.1;3.8;43.3;3.7;0;14;7.7;1.4;9;0.33;132;126;3.2;42;322;0.8;0;0;1.4;3
Barre chocolatée non biscuitée enrobée;496;3.7;66.4;24.1;3.8;47;0.6;0;14;7;1.5;25;0.5;200;100;2.5;51;171;0.6;1;0.1;;
"Barre céréalière ""équilibre"" au chocolat, enrichie en vitamines et minéraux";407;6;70.3;10.9;4.5;32.3;3.7;0;6.7;1.2;0.9;;0.7;277;607;6.9;35;180;1;57;1.1;;
"Barre céréalière ""équilibre"" aux fruits, enrichie en vitamines et minéraux";382;6.1;73.3;6.5;8.4;30.4;4.1;0;3.5;0.4;0.7;0;0.75;297;511;8.1;20;140;0.8;50;0;;
Barre céréalière au chocolat;451;6.5;73;14.9;2.5;32.9;4.5;0;7.4;3.5;1;3;0.51;201;260;3.1;45;217;1;0;0.6;1.4;16
Barre céréalière au chocolat et aux fruits;419;5.7;70.4;11.8;;34.8;4;0;7.5;3.6;0.7;;0.56;221;;;;;;41;;;
Barre céréalière aux amandes ou noisettes;444;8.7;60.6;18.2;6.5;20.4;4.6;0;4;10.4;2.9;;0.45;179;37;1.7;73;240;1.4;0;0;4.2;2
Barre céréalière aux fruits;379;5.5;74.1;7.1;8.7;29.6;3.8;0;3.4;1.6;2.1;0;0.63;249;84;2.2;91;392;1.6;0;0;;
Barre céréalière diététique hypocalorique;391;5.9;71;11.2;6.8;8.5;5.8;0;9.6;0.7;0.2;0;0.75;300;281;6.5;95;763;5.5;22;2.3;;
Barre céréalière pour petit déjeuner au lait, au chocolat ou non, enrichie en vitamines et minéraux;382;7.1;79.5;3.2;2.7;28.1;4.5;0;1.7;0.9;0.3;;0.54;217;752;9.7;30;320;1;;0;;
Barre glacée chocolatée;354;4.8;37;20.5;35.2;28.8;1.4;0;13;4.4;1.4;9;0.23;100;145;1.1;40;251;1.1;0;0;1.5;
Barre ou confiserie chocolatée au lait;551;8.8;50.9;34.2;2.3;43.3;1.7;0;16.6;13.8;2.2;18;0.23;90;262;0.6;91;282;5.3;1;0;;
Barre pâtissière, préemballée;378;5.4;54.7;14.9;21.8;26.8;1.4;0;1.6;8.8;3.7;49;1.28;512;15;0.5;10;140;0.4;0;0;3;18
Barre à la noix de coco, enrobée de chocolat;475;3.9;60.2;23.8;7.8;53;3;0;19.6;3.8;0.5;6;0.5;200;79;1.8;47;331;0.8;0;0;;
Base de pizza (pâte et sauce à la crème), crue;261;7.7;51.1;2.6;;1.8;1;0;0.8;;;;1.75;700;9;;;;;;;;
Base de pizza (pâte et sauce à la tomate), crue;232;6.9;44.6;2.7;;1.5;1;0;0.8;;;;1.75;700;12;;;;;;;;
Basilic, frais;35;3.1;3.4;0.6;92.1;0.3;1.6;0;0;0.1;0.4;0;0.01;4;177;3.2;64;295;0.8;18;0;0.8;415
Basilic, séché;244;23;10.1;4.1;10.4;1.7;37.7;0;2.2;1.2;0.5;0;0.19;76;2240;89.8;711;2630;7.1;1;0;10.7;1710
Batavia, crue;15;1.2;1.8;0;95.6;1.1;2.1;0;0;0;0;0;0.01;6;26;0.4;9;200;0.2;4;;0;21
Baudroie rousse ou Lotte, crue;70;16.7;0;0.4;81.5;0;0;0;0.1;0.1;0.1;44;0.32;127;1;0.3;29;339;0.4;;0.3;0.3;
Beaufort;404;26.7;0.7;33;34.3;0.1;0.1;0;21.4;5.8;;;1.06;440;845;0.2;;118;4.8;;;;
Beignet de crevette;260;6.5;35.5;10;44.6;11;1;0;0.5;7.1;0.8;;1.9;770;77;1;18;102;0.5;;;;
Beignet de légumes;140;4;12.1;8;69.9;4.5;2;0;0.9;4.8;2.3;34;0.54;214;52;0.7;18;209;0.4;13;0.2;;
Beignet de viande, volaille ou poisson, fait maison, cuit;238;18.7;10;13.5;55.9;0.9;0.4;0;2.9;6.8;3;85;0.71;285;37;1.2;25;272;1.6;0;0.3;;
Beignet ou donut fourré aux fruits (fourrage type confiture), préemballé;391;5.1;49.5;19;27.4;19;0.9;0;3.1;10.2;2.4;26;0.9;283;31;1.8;13;79;0.5;0;0;0.4;7
Beignet ou donut fourré ou nappé goût chocolat ou chocolat noisette, préemballé;407;5.3;48;21;20.3;20;2.6;0;4.2;9.5;5.5;45;0.83;280;80;2;32;180;0.8;0;0;3.2;10
Beignet ou donut rond moelleux, sans fourrage, saupoudré de sucre;404;7.2;39.4;23.7;26;10.7;2;0;9.5;9.4;3.7;19;1.11;444;24;0.7;18;93;0.6;0;0;4.3;5
Bette ou blette, côte (sans feuille), crue;13;1;1.6;0;95.4;1.2;1.8;0;0;0;0;0;0.57;;25;0.8;17;300;0.1;3;0;0.2;0
Bette ou blette, côte (sans feuille), cuite;11;0.7;1.2;0;95.3;0.8;2.5;0;0;0;0;;0.25;100;56;0.3;18;240;0.1;0;0;0.4;
Bette ou blette, côte et feuille, bouillie/cuite à l'eau;16;0.9;1.4;0.3;95.2;1;2.5;0;0.1;0.1;0.1;;0.19;77;60;0.5;10;160;0.1;0;;0;8
Betterave rouge, crue;40;1.6;6.3;0.2;87.6;6.3;2.8;0;0;0;0.1;0;0.2;78;16;0.8;23;325;0.3;5;0;0;0
Betterave rouge, cuite;42;1.4;7.1;0.4;88.3;6.7;2.5;0;0.1;0.1;0.1;0;0.23;90;24;0.3;17;320;0.3;0;0;0;0
Beurre de cacahuète ou pâte d'arachide;643;22.2;17.3;51.4;1.2;10.5;5;0;10.1;25.5;12.3;0;1.07;426;49;1.7;168;558;2.5;0;0;9.1;0
Beurre ou assimilé allégé (léger ou à teneur réduite en matière grasse), doux (aliment moyen);367;0.3;3.7;39.1;56.3;1;0;0;25.2;9.5;1;103;0.4;159;21;0.2;2;39;0.3;0;0.4;1.7;
Beurre ou assimilé sans précision sur la teneur en matière grasse, doux (aliment moyen);731;0.6;0.9;80.5;17.7;0.7;0;0;58;18.4;1.8;227;0.06;22;20;0.2;3;36;0.5;0;0.5;2;6
Beurre sans précision sur la teneur en matière grasse (allégé ou non), demi-sel (aliment moyen);712;0.8;0.5;78.6;17.1;0.5;0;0;55.3;20.5;2.5;216;1.85;742;20;0.2;5;41;0.1;0;1.1;2.1;7
Beurre à 39-41% MG, léger, demi-sel;376;0;4;40;51;1.5;0;0;26;9.7;1.2;;1.38;550;23;0.1;8;80;;;0;;
Beurre à 39-41% MG, léger, doux;390;0.3;3.6;41.7;54.1;1.3;0;0;26.2;10.7;1;84;0.45;178;;0.1;;;;;;;
Beurre à 60-62% MG, à teneur réduite en matière grasse, demi-sel;555;0.9;0.5;61;37;0.5;0;0;39.6;14.5;1.9;106;1.13;450;48;1.1;5;71;0.3;0;1;1.6;5
Beurre à 60-62% MG, à teneur réduite en matière grasse, doux;550;0.6;0.7;60.6;37.7;0;0;0;40.1;14;1.5;181;0.04;18;18;0;2;27;0.1;0;0;1.4;
Beurre à 80% MG minimum, doux;753;0.6;0.7;83;15.4;0.7;0;0;60;19;1.8;235;0.04;14;20;0;3;36;0;0;0;2;6
Beurre à 80% MG minimum, doux, tendre;755;0.7;0.5;83.4;15.6;;0;0;;;;;0.06;;;;;;;;;;
Beurre à 80% MG, demi-sel;725;0.8;0.5;80;15.5;0.5;0;0;56.5;20.9;2.5;223;1.9;762;18;0.1;5;39;0.1;0;1.1;2.1;7
Beurre à 80% MG, salé;732;0.5;0.7;80.8;15.7;0;0;0;52.9;19.7;1.9;245;2.52;1010;24;0.2;7;35;0.2;0;0;1.8;6
Bicarbonate de soude;0;0.1;0;0;0.2;0;0;0;0;0;0;0;;27400;0;0;0;0;0;0;0;0;0
Bigorneau, cuit;109;16.3;3;3.5;74.9;0;0;0;0.3;2.1;0.9;106;0.48;193;0;0;310;0;0;0;0;2.2;3
Biscotte au blé complet;389;11.3;66;5.9;3.5;5;11;0;1.1;3.3;1.4;0;1.23;492;41;2.7;81;339;1.8;0;0;0.6;1
Biscotte au germe de blé;386;10.1;69.9;5.4;6.2;5.1;6.6;0;1;3.2;1.1;0;1.28;513;26;1.3;40;207;1.3;0;0;0.4;1
Biscotte aux céréales;404;11.5;68.1;7.3;2.9;4.8;7.6;0;1;3.6;2.5;0;1.79;716;39;1.8;62;255;1.4;0;0;1.6;2
Biscotte briochée;440;8.6;72.1;11.3;0.3;9.9;5.7;0;5;4.3;1.6;8;1.15;460;56;0.9;23;243;0.7;0;0;1.7;3
Biscotte classique;394;10;73.2;5.4;2.8;6.9;4.3;0;1.3;2.7;0.9;0;1.36;509;29;1.1;24;160;0.8;0;0;0.8;2
Biscotte, sans sel ajouté;402;10.6;74.7;5.1;3.3;6.9;5.6;0;1;3;1.1;0;0.01;3;25;1.4;30;186;0.9;0;0;2;1
Biscuit (génoise), fourré aux fruits (ex : orange, cerise…), nappé de chocolat;395;3.9;66.6;11.7;13.3;45.2;3.2;0;5.8;4.1;1;28;0.31;122;24;2.9;33;148;0.6;0;0;0;5
Biscuit (génoise), nappé aux fruits, type barquette;341;4.4;74.4;2.1;15.5;51.1;2.8;0;0.8;0.8;0.4;71;0.12;48;19;0.7;11;110;0.4;2;0;0.5;2
Biscuit (génoise), nappé de chocolat, type barquette;489;7.4;59.5;23.9;5;42.4;3.1;0;3;14.1;5.2;60;0.31;122;83;3.9;43;297;0.9;0;0;5.3;27
Biscuit apéritif, crêpe dentelle fourrée, préemballée;555;9.3;48.8;35.6;;14.2;1.2;0;23.3;;;34;1.73;692;;;;;;;;;
Biscuit apéritif, mini-chou fourré, préemballé;651;9.8;28.2;54.7;;5.5;1.4;0;41.9;;;;1.49;595;;;;;;;;;
"Biscuit au chocolat fourré (""sandwiché"") parfum vanille, rond, noir et blanc";480;5.1;69.2;19.6;1.8;35.7;3.2;0;5.9;9.6;3.3;0;0.65;261;21;2.3;34;226;0.6;0;0;3.9;11
Biscuit de Savoie;260;5.9;56.3;0.8;33.2;;1.5;0;0.1;0.1;0.4;0;1.87;749;140;0.5;12;93;0.1;0;;;
Biscuit meringué fourré (chocolat, noisette, noix de coco…), nappé ou sur base de chocolat;540;7.7;54.5;31.5;;45.9;4;0;20;;;;0.24;;;;;;;;;;
Biscuit moelleux fourré à l'orange et enrobé de sucre glace;359;4.1;80;2.1;13.3;47;1.7;0;0.4;0.6;0.3;18;0;6;;0.7;10;81;0.4;0;0;0.7;
Biscuit ou cracker apéritif (aliment moyen);480;10.2;61.2;20.9;1.5;4.4;3.3;0;10.6;7.3;1.9;3;2.59;1030;28;2.5;30;153;0.8;0;;;
Biscuit ou cracker apéritif, feuilleté (flûtes, torsades, palmiers…), au fromage;524;13.1;50.2;29.6;2.3;2.1;2.2;0;19.1;5.7;0.9;;2.53;1010;;;;;;;;;
Biscuit ou cracker apéritif, feuilleté (flûtes, torsades, palmiers…), sans fromage;476;10.9;59.7;20.7;2.5;1.7;3.7;0;13.1;5.9;1.2;;2.55;1020;;;;;;;;;
Biscuit ou cracker apéritif, gaufrette fourrée;585;10.4;39.6;42.4;2.5;9.4;2.2;0;37.4;2.8;1.9;;1.86;738;;;;;;;;;
Biscuit ou cracker apéritif, mini bretzel ou sticks;376;11.2;73.7;3.1;2.9;2;4.3;0;1.4;1.4;0.3;0;4.43;1770;21;1.3;28;160;0.8;;;1.1;1
Biscuit ou cracker apéritif, soufflé, goût bacon;513;6.5;62.2;25.9;;1.6;2.5;0;8.6;6.6;5.5;;2.2;880;;;;490;;;;;
Biscuit ou cracker apéritif, soufflé, goût cacahuète;487;13.3;54.8;22.9;2.3;3.1;4;0;5.9;9.3;5.4;;1.88;749;;;;;;;;;
Biscuit ou cracker apéritif, soufflé, goût fromage;510;7.3;57.6;27.3;2.2;3.3;2.6;0;12.8;11.3;3.2;;2.24;890;;;;;;;;;
Biscuit ou cracker apéritif, soufflé, goût pomme de terre;475;4.6;60.6;23;3.5;1.4;3.7;0;6.5;10.5;2.4;;3.08;1230;34;1.4;40;710;0.7;;;;
Biscuit ou cracker apéritif, soufflé, nature;464;7.2;64;19.2;3;3.7;3.5;0;7.8;9;2.4;;2.67;1070;;;;500;;;;;
Biscuit ou cracker apéritif, soufflé, sans précision (aliment moyen);535;10.5;48.8;32.6;2.5;9.6;2.1;0;27.3;2.8;1.9;;1.61;642;;;;;;;;;
Biscuit ou cracker apéritif, tuile, à base de pomme de terre;521;4.6;59.1;28.8;1.9;2.9;3.3;0;9;10;;38;1.62;651;;;;;;;;;
Biscuit ou cracker apéritif, à base de blé, assortiment;501;8.9;58.2;25.3;;6.9;2.8;0;5.8;;;;1.88;751;;;;;;;;;
Biscuit ou cracker apéritif, à base de blé, au fromage;519;14.8;47;29.4;2.4;4.4;3.9;0;13.8;8.1;2.8;0;1.88;750;236;3.3;26;148;1.4;;0;;
Biscuit ou cracker apéritif, à base de blé, nature ou aromatisé;499;10.4;59.1;23.8;0.9;5.5;3.1;0;12.2;8.6;2.3;0;2.32;923;28;2.8;30;152;0.8;0;;;
Biscuit ou cracker apéritif, à base de blé, nature, allégé en matière grasse;410;6.5;73.1;9.3;4;4;3.7;0;4.7;3.5;1.1;0;3;1200;72;2.9;29;152;0.8;0;0;;
Biscuit ou cracker apéritif, à base de riz et cacahuètes enrobées, mélange japonais;409;10.8;72;8.3;;10.1;1.9;0;1.9;;;;1;401;;;;;;;;;
Biscuit pour bébé;439;7.5;73.3;12.3;3;24.8;2.4;0;4.3;5.5;1.7;24;0.36;145;145;3.4;32;227;0.8;0;0;2.9;
Biscuit sec (tartelette), nappé au chocolat, préemballé;504;6.6;59.7;25.6;2.7;31.5;3.7;0;15.2;7.3;1.8;21;0.51;166;58;0.1;59;360;1;0;0;2.5;4
Biscuit sec (tartelette), nappé aux fruits, préemballé;424;4.6;71.3;13;6.8;34.5;1.9;0;6.8;4.8;1.3;;0.43;157;;;;70;;;;;
Biscuit sec au chocolat, enrichi en vitamines et minéraux;461;9;61.9;18.3;;20.1;6.5;0;3.8;;;;0.6;;236;7;172;;;26;0.9;;
Biscuit sec au chocolat, non enrichi;507;7.8;59.5;25.6;1.7;44.2;3.9;0;9.7;12.4;2.9;5;0.39;154;112;3.3;63;422;1.3;5;0;4.7;6
Biscuit sec au chocolat, sans sucres ajoutés, avec édulcorants, enrichi en vitamines;448;6.8;64.6;21.8;;1.7;3.7;0;9;;;;0.57;;;;65;;;;3.2;;
Biscuit sec au soja, enrichi en vitamines et minéraux;444;10.9;60.3;16.1;3.4;20.3;6.6;0;2.2;8.7;4.5;;0.71;285;179;3;149;423;2.4;3;;9.6;16
Biscuit sec au sésame, enrichi en vitamines et minéraux;485;11.5;60;21;;18.5;4.9;0;2;;;;0.68;;350;7;179;;;;;;
Biscuit sec au sésame, non enrichi;496;9.2;60;23.3;;21;4.8;0;6.3;;;;0.55;;;2.3;74;;1.9;;;;
Biscuit sec aux céréales complètes;462;7.8;63;18.4;3.1;19.5;6.6;0;5;8;3.7;34;0.37;146;44;1.8;61;205;1.4;0;0;7.1;9
Biscuit sec aux fruits, hyposodé ou à teneur réduite en sel;448;8.9;64;16;4.1;17.9;5.4;0;1.4;8.5;4.4;0;0.02;8;44;1.5;34;427;0.8;0;0;4;24
Biscuit sec aux oeufs à la cuillère (cuiller) ou boudoir;366;7.8;74.5;3.4;10.8;48.8;2.9;0;1.2;1.4;0.9;101;0.3;120;25;1;13;117;0;0;0;0.5;0
Biscuit sec avec tablette de chocolat;485;5.6;68.8;20;1.2;40.8;3.5;0;11.3;6.7;1.6;6;0.35;139;59;3.1;33;198;0.7;0;0;1.1;3
Biscuit sec avec tablette de chocolat et fourrage au lait;512;6.8;62.3;25.6;1.4;35.6;2.7;0;14.9;8.2;1.9;10;0.45;180;90;3;38;253;0.8;0;0;1.4;5
Biscuit sec croquant aux amandes (ex. canistrelli);454;9;68.2;15.4;;37.6;3.2;0;2.9;;;;0.27;134;;;;;;;;;
Biscuit sec feuilleté, type palmier ou autres, artisanal;499;5.9;47.8;30.4;6.1;21.8;5.3;0;14.4;8.4;2.1;28;1.16;463;16;0.6;12;84;0;0;0;3.2;
Biscuit sec feuilleté, type palmier ou autres, nappé de chocolat;532;5.9;59.7;29.4;;30.3;2.3;0;16.6;;;;1.02;;;;;;;;;;
Biscuit sec feuilleté, type palmier ou autres, préemballé;528;6.1;56.8;30;2.4;18.8;3.4;0;15.4;9.5;2.5;19;1.15;460;17;0.9;15;94;0;0;0;3.3;4
Biscuit sec fin ou tuile, aux amandes;471;7.8;68;18.1;3.2;49.1;2.1;0;5.7;8.4;2.2;44;0.21;82;49;0.8;40;170;0.7;0;0;4.2;1
Biscuit sec fin ou tuile, saveur citron ou orange;419;6.4;69.7;9.7;;31.6;13.6;0;4.2;3;;;0.55;207;;;;;;;;;
Biscuit sec fourré aux fruits, allégé en matière grasse;391;4.7;75.3;7.2;8.8;39.9;3;0;2.8;3;1.4;13;0.58;230;59;0;16;152;0;;0;3.2;
Biscuit sec fourré à la pâte ou purée de fruits (ex : figue);421;4.9;71.6;12.3;11.1;27.2;2;0;5.2;4.2;1.4;4;0.38;151;64;1;294;269;0.3;0;0;2.5;6
Biscuit sec nature;438;7.1;74.9;11.5;2.2;25.4;3.3;0;5.3;4.4;1.4;0;0.74;294;25;0.9;17;139;0;0;0;1.2;0
Biscuit sec ou galette à l'avoine;491;5.6;63.9;22.9;;34.6;3.4;0;11.7;;;;0.74;;;;;;;;;;
Biscuit sec ou galette à l'avoine, nappée de chocolat;509;5.7;61.3;26;;39.6;3.6;0;14.6;;;;0.59;;;;;;;;;;
Biscuit sec petit beurre;450;7.8;73.4;13.3;1.4;22;2.5;0;8.6;2.8;0.6;40;1.04;462;34;0.8;18;150;0.5;0;0;0.5;1
Biscuit sec petit beurre au blé complet;439;9.2;66.6;13.4;2.2;18.8;7.2;0;2;6.8;3.6;3;0.37;149;32;2.2;72;280;2;0;0;6.4;11
Biscuit sec petit beurre au chocolat (tablette ou pépites);496;6.9;63.8;22.8;1;35.4;4;0;14.2;6.3;1;25;0.59;236;92;4.6;46;288;0.9;0;0;0.7;4
Biscuit sec pour petit déjeuner, allégé en sucres;444;7.8;66.2;15;;19.5;6.7;0;5;;;;0.69;270;200;4.2;112;;;;;;
Biscuit sec pour petit déjeuner, au chocolat, non enrichi;447;8.1;62.9;16.4;3.1;27.3;7.6;0;6.2;7.8;1.7;0;0.86;343;53;6.4;74;377;1.5;0;0;3.6;3
Biscuit sec pour petit déjeuner, sans chocolat, non enrichi;452;7.8;65.8;16.3;2.1;21;5.5;0;2.8;8.8;3.9;3;1.19;477;250;4;140;190;0.9;0;0;3.2;17
Biscuit sec pour petit déjeuner, tous parfums, enrichi en vitamines et minéraux;454;7.1;67.3;16.1;2.2;27.2;5.8;0;6.2;6.4;2.2;0;0.53;210;136;5.9;76;254;1.3;0;0;4.1;7
Biscuit sec sans chocolat, allégé en matière grasse;388;6;71;6;1.5;35;13;0;2.5;2.6;0.9;40;0.34;311;199;0;26;211;0;;0;;
Biscuit sec sans gluten, au chocolat;504;5;64;24.7;;27.5;3;0;12.2;;;;0.5;;;;;;;;;;
Biscuit sec sans gluten, petit beurre;460;3.8;79.3;14;;21;0.9;0;8.5;;;;1.1;;;;;;;;;;
Biscuit sec à la noix de coco;493;6.3;65.4;22.1;2.7;25.3;3.5;0;13.1;4.5;0.7;;0.71;345;;;;;;;;;
Biscuit sec à teneur garantie en vitamines;457;9.6;72.3;14.2;1.8;23.3;0.8;0;6.1;4;3.3;16;0.16;62;;2;54;275;1.5;3;0.6;6.3;
Biscuit sec à teneur garantie en vitamines et minéraux;472;10.8;61.1;19.8;1.3;22.1;3.5;0;8.4;6.8;3.3;2;0.44;177;;6.4;195;256;1.9;0;0;31.2;
Biscuit sec, assortiment;515;6.4;61.4;26.4;1.6;39.4;2.9;0;6.2;15.3;3.6;20;0.46;185;55;2.6;35;200;0.7;0;0;2.1;4
Biscuit sec, avec matière grasse végétale;436;7.2;74;11.7;1.4;23.4;3.1;0;5.4;;;;0.75;301;58;2.2;34;90;0.9;;;;
Biscuit sec, sablé, fourré aux fruits type lunette de Romans;449;6.1;69.2;16;6;31.9;2;0;9.5;3.8;0.9;;0.2;112;;;;;;;;;
Biscuit sec, sablé, galette ou palet, au beurre;481;6.8;66.8;20;2;22.2;3.2;0;12;4.3;1;61;0.96;382;22;0.8;17;117;0.5;0;0;0.8;2
Biscuit sec, sablé, galette ou palet, au beurre, au chocolat;499;6.3;63.5;23.7;3.6;33.6;3.1;0;11.9;5.8;6;;0.5;378;;;;;;;;;
Biscuit sec, sablé, galette ou palet, autre que pur beurre;495;5.7;64.5;23.1;;25.8;3.3;0;10.9;;;;0.72;;;;;;;;;;
Biscuit sec, sablé, galette ou palet, aux fruits;482;5.8;66.3;21;3.3;30.9;2.4;0;12.2;6.7;2;26;0.56;169;35;1;32;210;0.7;0;0;2.2;2
Biscuit sec, sablé, nappé de chocolat;495;6.6;63.5;22.9;1.6;27.7;4.1;0;12.4;8.3;2;4;0.74;295;65;3;36;221;0.7;0;0;2.4;4
Biscuit sec, sans précision;433;7.8;67.8;13.8;2.8;25;3;0;3.5;7.7;1.9;0;1.02;407;10;0.4;14;157;0.6;0;0;0.1;6
Biscuit sec, sans sucres ajoutés, avec édulcorant;429;6.2;72.1;15.7;;0.1;3.9;0;3.3;;;;0.79;;;2.3;;;;;;;
Biscuit sec, type batonnet, stick, vrille ou torsade, nappé de chocolat;510;6.9;63.1;25.1;1.6;34.6;2.4;0;14.1;8;1.8;;0.42;110;;;;;;;;;
Biscuit sec, type langue de chat ou cigarette russe;475;5.3;72.7;17.8;3;39.7;1.6;0;9.4;4.2;1.2;67;0.49;207;22;0.6;15;135;0.3;0;0;;
"Bière ""coeur de marché"" (4-5° alcool)";39;0.4;3.1;0;92;0.1;0;3.6;0;0;0;0;0;2;6;0;7;37;0;0;0;0;0
"Bière ""de spécialités"" ou d'abbaye, régionales ou d'une brasserie (degré d'alcool variable)";47;0.5;3.2;0;91.3;0.2;0;4.6;0;0;0;0;0.01;4;5;0;8;42;0;0;0;0;0
"Bière ""spéciale"" (5-6° alcool)";56;0.5;4.5;0;90.8;0;0;5.1;0;0;0;0;0;2;6;0;10;49;0;0;0;;
Bière blanche;61;0.5;7.5;0;86.9;0;0;4.1;0;0;0;0;0.01;3;6;0;8;58;0;0;0;0;0
Bière brune;40;0.4;4.1;0;92.7;4.1;0;3.2;0;0;0;0;0.03;12;7;0;10;45;0.2;0;0;;
Bière faiblement alcoolisée (3° alcool);35;0.3;4.6;0;94.9;1.3;0;2.2;0;0;0;0;0;2;7;0;6;34;0;0;0;0;0
Bière forte (>8° alcool);62;0.5;4.6;0;88.8;;0;6;0;0;0;0;0.02;7;4;0;9;64;0;0;0;0;0
Bière sans alcool (<1,2° alcool) et sans sucres ajoutés, aromatisée ou non;29;0.2;6.1;0.1;94;3.3;0;0.6;0;0;0;0;0.01;2;5;0;6;29;0;;0;;
Bière sans alcool, sucrée, aromatisée ou au jus de fruits;31;0.2;7.4;0;;5.5;0.2;0;0;0;0;0;0;;;;;;;;;;
Blanquette de veau, préemballée;113;15.4;3.1;4;75.1;0.3;0.8;0;2;1.4;0.3;57;0.74;295;15;0.9;12;190;3.2;0;0;0.4;3
Bleu de Gex ou fromage bleu du Haut-Jura ou bleu de Septmoncel;364;22.5;0;30.7;43.6;0;0;0;20.2;9.1;1.4;;1.44;575;600;;;;;;;;
Blinis;270;5.9;34.6;11.5;45.9;4.6;2.2;0;1.5;4.4;5.7;25;1.26;360;39;0.6;14;137;0.5;0;0;;
Blé de Khorasan, cru;342;14.5;59.5;2.1;11.1;7.7;11.1;0;0.2;0.2;0.6;0;0.01;5;22;3.8;130;403;3.7;0;;0.6;2
Blé dur (grains entiers), précuit, cuit, sans sel ajouté;153;5.4;28.2;1.1;61.5;0.2;3.5;0;0.2;0.1;0.4;0;0.04;17;16;0.4;17;87;0;0;0;0;
Blé dur complet, cru;342;13.7;59.3;2.5;10.9;1.8;11.8;0;0.5;0.3;1;0;0.01;2;34;3.5;144;431;4.2;0;0;1.4;
Blé dur complet, précuit, à cuire;359;13.7;67.7;1.8;8.8;0.8;6.7;0;0.4;0.8;0.1;0;0.01;4;55;0;50;950;0;0;0;;
Blé dur précuit, cuisiné, en sachet micro-ondable;188;4.9;29.6;4.8;57;2.2;2.6;0;1.1;;;;1.16;463;;;;;;40;0;9;
Blé khorasan complet soufflé;378;6.7;80.5;2;5.1;23.4;4.4;0;0.5;0.6;0.5;;0.03;11;;;;;;;;;
Boeuf aux carottes, préemballé;95;13.2;2.9;3.1;78.5;;1.1;0;1.2;1.5;;47;0.58;231;16;0.9;11;119;3.5;;;;
Boeuf bourguignon, préemballé;84;10.3;4.2;2.6;78.4;2;1.5;0;0.9;1.2;0.4;64;0.88;354;17;1.8;13;230;2.9;1;0.5;;
Boeuf braisé;240;32.1;0;12.4;55.7;0;0;0;5.7;5;0.3;;0.15;;;5.9;24;;10.5;;;;
Boeuf, basse-côte crue;201;19;1.4;13.2;65.8;0;0;0;5.9;5.1;0.3;;0.17;68;;2.8;;;6;;;;
Boeuf, bavette d'aloyau crue;133;20.4;0;5.7;73.7;0;0;0;2.2;2.3;0.3;65;0.09;34;25;3.3;22;328;6.8;0;;0.3;1
Boeuf, bavette d'aloyau grillée/poêlée;162;25;0;6.9;67.8;0;0;0;2.7;2.8;0.4;53;;;;3.4;25;;8.3;;;;
Boeuf, boule de macreuse crue;118;21.8;0;3.4;74.5;0;0;0;1.2;1.2;0.2;59;0.1;38;6;2.9;22;354;4.6;0;;0.1;
Boeuf, boule de macreuse grillée/poêlée;144;26.7;0;4.1;68.8;0;0;0;1.5;1.5;0.3;;;;;2.9;;;5.6;;;;
Boeuf, boule de macreuse rôtie/cuite au four;147;27.3;0;4.2;68.2;0;0;0;1.6;1.6;0.3;;;;;3;;;5.7;;;;
Boeuf, collier braisé;184;33;0;5.8;;0;0;0;2;2;0.3;59;;;;4.5;;;9.3;;;;
Boeuf, collier cru;198;20.1;0.8;12.7;66.7;0;0;0;5.4;5.6;0.4;;0.17;68;;2.4;;;6.1;;;;
Boeuf, côte crue;251;18.7;0;19.6;;0;0;0;;;;;0.16;65;11;2.8;18;355;;0;;;
Boeuf, entrecôte crue;231;19.4;0;17.1;62.5;0;0;0;8.1;6.4;0.5;68;0.07;30;8;2.2;20;246;4.2;0;0.1;0.7;2
Boeuf, entrecôte, partie maigre grillée/poêlée;198;25.5;0;10.7;62.3;0;0;0;4.8;4.1;0.4;45;0.15;58;12;2.5;23;279;6.3;0;0.1;;2
Boeuf, faux-filet cru;152;22.3;0.6;6.7;70.5;0;0;0;;;;75;0.08;32;24;2.3;21;315;3.3;0;0.6;0.4;1
Boeuf, faux-filet grillé/poêlé;182;27.1;0;8.2;64.3;0;0;0;3.4;3.3;0.3;60;0.14;56;20;2.3;22;336;4;0;0.2;0.4;2
Boeuf, faux-filet rôti/cuit au four;194;28.8;0;8.7;62;0;0;0;3.6;3.6;0.3;;;;;2.4;;;4.2;;;;
Boeuf, filet cru;132;21.6;0.2;5;72.8;0;0;0;2.1;1.9;0.2;;0.15;62;;2.6;;;3.2;;;;
Boeuf, gîte à la noix cru;187;20.7;0;11.5;66.9;0;0;0;4.5;5;0.4;73;0.14;56;20;1.7;22;327;3.8;0;0.4;0.3;1
Boeuf, gîte à la noix cuit;102;21;0.2;1.9;;0;0;0;0.8;;;;;;;;;;;;;;
Boeuf, hampe crue;154;19;0;8.6;71.5;0;0;0;3.9;3;0.5;71;0.15;59;6;3.7;19;242;4.5;0;0.1;0.1;2
Boeuf, hampe grillée/poêlée;174;21.6;0;9.8;67.6;0;0;0;4.4;3.3;0.5;;;;;3.8;;;5.1;;;;
Boeuf, jarret bouilli/cuit à l'eau;161;31;0;4.1;;0;0;0;1.1;1.6;0.2;50;;;;3.9;;;11;;;;
Boeuf, joue crue;136;22.3;0.4;5;73.2;0;0;0;1.8;1.8;0.5;;0.18;71;;3.2;;;2.7;;;;
Boeuf, joue, braisée ou bouillie/cuite à l'eau;236;39.2;0;8.8;52.9;0;0;0;3.2;3.1;0.9;;;;;2;;;4.8;;;;
Boeuf, onglet cru;138;19.9;0.6;6.2;72.4;0;0;0;2.8;2.3;0.2;;0.18;71;;3.6;;;4.7;;;;
Boeuf, onglet grillé/poêlé;171;23;0;8.8;;0;0;0;;;;76;;;;4;;;6;;;;
Boeuf, paleron cru;144;21.2;0;6.5;72.3;0;0;0;2.6;2.6;0.3;67;0.12;49;11;2.5;25;343;5.5;0;0.1;0.2;2
Boeuf, paleron, braisé ou bouilli/cuit à l'eau;251;36.8;0.2;11.4;51.8;0;0;0;4.5;4.5;0.6;113;0.17;67;14;1.6;22;298;9.6;0;0.1;0.1;2
Boeuf, plat de côtes braisé ou bouilli/cuit à l'eau;269;37.3;0;13.3;48.9;0;0;0;5.6;5.3;0.5;66;0.13;50;12;1.4;15;224;8;0;0.7;0.3;2
Boeuf, plat de côtes cru;287;18.4;0;23.7;58.2;0;0;0;10.6;9.6;0.6;76;0.12;49;9;1.9;14;232;3.1;0;;;
Boeuf, queue bouillie/cuite à l'eau;196;28;0;9.3;;0;0;0;3.7;4.4;0.2;82;;;;2.9;;;8;;;;
Boeuf, queue crue;203;21.5;0.2;12.9;65;0;0;0;4.4;6.8;0.4;;0.28;111;;2.5;;;4.5;;;;
Boeuf, rond de gîte cru;111;22.9;0.4;2;74;0;0;0;0.7;0.8;0.1;;0.15;60;;2.1;;;3.3;;;;
Boeuf, rosbif rôti/cuit au four;126;24.1;0.3;3.2;71.1;0;0;0;0.6;0.7;0.3;18;0;70;10;3.1;32;369;5.4;;0;0.2;
Boeuf, rumsteck cru;118;23.5;0.4;2.5;72.6;0;0;0;0.8;0.9;0.2;62;0.14;54;13;2.3;12;312;3.7;0;0.5;0.2;2
Boeuf, rumsteck grillé/poêlé;138;29;0;2.1;67.9;0;0;0;0.8;0.8;0.3;68;0.16;63;6;2.6;28;406;4.8;0;0;0.2;
Boeuf, steak haché 10% MG cru;170;20;0;10;69.5;0;0;0;3.9;4.2;0.3;65;0.17;66;12;2.2;20;321;4.8;0;0.1;0.2;1
Boeuf, steak haché 10% MG cuit;210;26.1;0;11.8;61.2;0;0;0;4.6;4.9;0.4;88;0.17;68;13;2.7;22;333;6.4;0;0;0.1;1
Boeuf, steak haché 15% MG cru;215;20.2;0.5;14.8;65.4;0;0;0;6.9;7.2;0.5;68;0.1;42;15;2.6;18;295;4.8;0;0.1;0.2;1
Boeuf, steak haché 15% MG cuit;239;23.6;0;16.1;59.1;0;0;0;5.9;6.7;0.5;76;0.21;84;15;2.6;30;318;4.9;0;0;0.1;1
Boeuf, steak haché 20% MG cru;249;17.2;0;20;61.9;0;0;0;7.6;8.8;0.5;71;0.17;66;18;1.9;17;270;4.2;0;0.1;0.2;2
Boeuf, steak haché 20% MG cuit;265;23;0;19.2;56.7;0;0;0;8.1;7.9;0.5;76;0.19;75;24;2.5;20;304;4.3;0;0;0.1;2
Boeuf, steak haché 5% MG cru;130;21.9;0.3;4.6;74;0;0;0;1.6;1.9;0.3;62;0.1;38;9;2.6;22;346;4.5;0;0.1;0.2;0
Boeuf, steak haché 5% MG cuit;155;25.5;0;5.8;68.9;0;0;0;2.9;2.6;0.3;88;0.16;65;7;2.8;22;347;6.4;0;0;0.1;1
Boeuf, steak haché, cuit (aliment moyen);229;23.8;0;14.9;60.2;0;0;0;5.6;6.2;0.5;78;0.2;82;14;2.6;28;321;5.1;0;0;0.1;1
Boeuf, steak ou bifteck cru;229;18.7;0.1;17.2;62;0;0;0;6.9;7.4;0.6;66;0.15;59;7;1.9;19;306;3.8;0;0.6;0.5;0
Boeuf, steak ou bifteck grillé/poêlé;128;27.6;0;1.9;69.1;0;0;0;1;0.9;0.1;91;0.16;64;7;2.2;29;371;5.4;;;;
Boeuf, tende de tranche crue;116;23.1;0.6;2.3;74.8;0;0;0;0.8;0.8;0.2;60;0.08;31;13;2.8;12;317;3.5;0;0.4;0.2;2
Boeuf, tende de tranche grillée/poêlée;141;28.7;0;2.9;68.5;0;0;0;1;1;0.2;;;;;2.8;;;4.3;;;;
Boeuf, tende de tranche rôtie/cuite au four;146;29.8;0;3;67.4;0;0;0;1;1.1;0.2;;;;;2.9;;;4.5;;;;
Boeuf, à bourguignon ou pot-au-feu, cru;164;24;0;7.5;;0;0;0;2.7;2.6;0.2;;0.1;42;18;2.1;;;;;;;
Boeuf, à bourguignon ou pot-au-feu, cuit;172;34;0;4;59.4;0;0;0;2.8;1.1;0.1;75;0.15;;;4.3;;;9.7;;;;
Boeuf, épaule crue;130;21.4;0;5;72.6;0;0;0;2;2.4;0.6;66;0.18;72;12;2.6;25;395;6.8;0;0.6;0.2;2
Bogue, crue;92;17.9;0.5;2;78.5;0;0;0;;;;38;0.28;110;52;2.3;22;309;1;0;0;;
Boisson au riz, nature, préemballée;52;0.2;10.8;1;87.6;5.6;0;0;0.1;0.3;0.6;0;0.07;30;5;0;3;16;0;0;0;0.5;0
Boisson au soja et jus de fruits concentrés, préemballée;56;2.3;9.5;1;;5.8;0;0;;0.1;0.3;0;0.22;87;;;;;;;;;
Boisson au soja, aromatisée, sucrée, enrichie en calcium, préemballée;43;3;2.9;1.8;90.6;2.7;1.1;0;0.3;0.4;1;0;0.12;48;53;0.4;21;137;0.2;0;0;0.2;3
Boisson au soja, aromatisée, sucrée, non enrichie, préemballée;62;3.1;7.5;1.8;86.3;6;0.7;0;0.3;0.4;1;0;0.11;42;23;0.5;21;170;0;0;0;0.3;4
Boisson au soja, nature, enrichie en calcium, préemballée;44;3.4;2.2;2;90.8;2.2;1;0;0.3;0.4;1;0;0.1;39;98;0.5;13;86;0.2;;1.2;;4
Boisson au soja, nature, non enrichie, préemballée;42;3.2;1.9;2.1;91.5;0.5;0.7;0;0.3;0.4;1.1;0;0.05;21;17;0.6;19;160;0;0;0;0.3;6
Boisson au soja, préemballée (aliment moyen);46;3.2;2.9;2;90.5;1.8;0.8;0;0.3;0.4;1.1;0;0.07;28;30;0.5;19;150;0.2;0;0.4;0.3;5
Boisson au thé, aromatisée, sans précision sur la teneur en sucres et édulcorants (aliment moyen);21;0;5.3;0;93.5;5.1;0.1;0;0;0;0;0;0.02;24;2;0;1;12;0;21;0;;
Boisson au thé, aromatisée, sans sucres ajoutés, avec édulcorants;1;0;0.2;0;99.5;0.1;0.1;0;0;0;0;0;0.03;40;0;0;2;0;0;0;0;;
Boisson au thé, aromatisée, sucrée;23;0;5.8;0;93.1;5.7;0.1;0;0;0;0;0;0.02;23;2;0;1;13;0;22;0;;
Boisson au thé, aromatisée, sucrée, avec édulcorants;17;0;4.2;0;;4.2;0.1;0;0;0;0;;0.03;0;;;;;;;;;
Boisson au thé, aromatisée, à teneur réduite en sucres;15;0;3.8;0;;3.6;0.1;0;0;0;0;;0.01;;;;;;;;;;
Boisson au(x) fruit(s) et au lait;48;0.7;10.7;0;87.5;9.9;0.5;0;0;0;0;0;0;12;60;0.2;8;68;0.1;9;0.4;;
Boisson aux fruits avec de la purée de fruits type smoothie (teneur en fruits >= 50%), sans sucres ajoutés, rayon frais;68;0.8;12.1;1.4;;11.8;1.4;0;1.1;0;0;0;0;;;;;;;;;;
Boisson aux fruits avec de la purée de fruits type smoothie (teneur en fruits >=50%), enrichie en vitamine(s);51;0.5;11.5;0.5;;9.9;0.5;0;0.4;0;0;;0.01;;;;;;;19;;;
Boisson aux fruits pour bébé dès 4/6mois;35;0.2;8.6;0;90.2;8.2;0;0;0;0;0;0;0;1;7;0.1;5;70;0;27;0;0.1;0
"Boisson concentrée à diluer, sans sucres ajoutés, avec édulcorants, type ""sirop 0%""";20;0.2;3.8;0;93.8;0.7;0.7;0;0;0;0;0;0.03;11;7;0;2;57;0;0;;0;0
Boisson gazeuse aromatisée, sans fruit, sans précision sur la teneur en sucres et édulcorants (aliment moyen);28;0;6.9;0;93.1;6.8;0;0;0;0;0;0;0.01;9;2;0.1;2;3;0;0;0;0;0
Boisson gazeuse aromatisée, sans fruit, sans sucres ajoutés, avec édulcorants;0;0;0.1;0;99.5;0.1;0;0;0;0;0;0;0.01;12;;0.1;0;6;0;0;0;0;0
Boisson gazeuse aromatisée, sans fruit, sucrée;34;0;8.3;0;91.2;8.3;0;0;0;0;0;0;0.01;36;3;0.2;1;1;0.1;0;0;0;0
Boisson gazeuse aromatisée, sans fruit, sucrée, avec édulcorants;22;0;5.6;0;;5.6;0.1;0;0;0;0;;0.01;0;;;;;;;;;
Boisson gazeuse aux fruits (teneur en fruits < 10%), sans sucres ajoutés, avec édulcorants;2;0.1;0.5;0;99.2;0.4;0;0;0;0;0;0;0.02;10;0;0;0;8;0;0;0;;
Boisson gazeuse aux fruits (teneur en fruits < 10%), sans sucres ajoutés, sans édulcorants;17;0;4.2;0;;4;0;0;0;0;0;0;0;5;;;;;;;;;
Boisson gazeuse aux fruits (teneur en fruits < 10%), sucrée;34;0;8.4;0;90.5;8.2;0;0;0;0;0;;0.01;10;;;2;;;;;;
Boisson gazeuse aux fruits (teneur en fruits < 10%), sucrée, avec édulcorants;27;0;6.8;0;;6.7;0;0;0;0;0;;0.01;3;;;;;;;;;
Boisson gazeuse aux fruits (teneur en fruits < 10%), à teneur réduite en sucres;29;0;7.2;0.1;;7.1;0;0;0;0;0;;0.01;;;;;;;;;;
Boisson gazeuse aux fruits (teneur en fruits >= 10% et < 50%), sans sucres ajoutés, avec édulcorants;4;0;0.9;0;98;0.8;0;0;0;0;0;0;0.01;6;6;;2;64;;4;;;
Boisson gazeuse aux fruits (teneur en fruits >= 10% et < 50%), sucrée;46;0;11.3;0;88.2;9.5;0;0;0;0;0;0;0.01;14;5;0;3;26;0;12;0;;
Boisson gazeuse aux fruits (teneur en fruits >= 10% et < 50%), sucrée, avec édulcorants;28;0;6.9;0;;6.7;0.1;0;0;0;0;;0.01;23;;;;;;12;;;
Boisson gazeuse aux fruits (teneur en jus non spécifiée), sucrée (aliment moyen);45;0;10.9;0;88.5;9.3;0;0;0;0;0;0;0.01;13;5;0;3;26;0;12;0;;
Boisson gazeuse à la pomme (teneur en fruits >= 50%), sans sucres ajoutés;30;0;7.5;0;;6.5;0;0;0;0;0;0;0.01;0;3;0.1;2;60;0;0;0;;
Boisson infantile céréales lactées (aliment moyen);86;2.2;12.6;2.8;81;4.7;1.1;0;1.2;1;0.5;;0.07;26;63;5.4;54;256;0.7;10;1.5;;
Boisson infantile céréales lactées aux fruits pour le goûter dès 4/6 mois;68;1.8;7.7;3;85.8;6.8;1.5;0;1.2;1.1;0.6;2;0.1;38;70;0.9;8;119;0.6;4;1.2;1.3;
Boisson infantile céréales lactées aux légumes pour dîner dès 4/6 mois;82;2.1;11.6;2.8;82.2;3.7;0.9;0;1.4;0.9;0.3;1;0.09;36;94;1.2;6;;0.6;6;1.4;1.4;9
Boisson infantile céréales lactées pour le petit déjeuner;86;1.9;12.7;2.9;81.6;4.7;0.6;0;1.2;1;0.5;1;0.08;33;71;1.2;6;;0.7;5;1.5;1.4;
Boisson infantile céréales lactées pour le petit déjeuner dès 12 mois;86;2.2;12.6;2.8;81;4.7;1.1;0;1.2;1;0.5;;0.07;26;63;5.5;55;259;0.7;10;1.5;;
Boisson infantile céréales lactées pour le petit déjeuner dès 4/6 mois;81;2;12.1;2.7;81.2;5.7;0;0;1.3;0.9;0.4;;0.08;32;50;5.8;18;115;0.6;11;1.5;;
Boisson infantile céréales lactées pour le petit déjeuner dès 8/9 mois;81;2.4;11.6;2.8;81.3;5.6;0;0;1.3;0.9;0.4;;0.08;33;127;2.4;10;84;0.9;16;1.6;;
Boisson infantile lactées aux fruits pour le goûter dès 4/6 mois (sans céréales);72;1.9;10.4;2.6;83.1;5.8;0;0;1.1;0.9;0.4;;0.05;19;64;0.8;7;95;0.6;;;;
Boisson lactée aromatisée (sans précision sur l'arôme), sucrée, au lait partiellement écrémé, enrichie et/ou restaurée en vitamine(s) et/ou minéraux (aliment moyen);61;2.6;10.7;0.8;86.9;10.4;0.2;0;0.6;0.2;0;3;0.11;51;103;0.3;9;133;0.3;1;0.8;0;
Boisson lactée aromatisée au café, sucrée, au lait partiellement écrémé, enrichie en vitamine(s) et/ou minéraux;51;3;8.9;0.4;;8.9;0;0;0.2;;;;0.19;;101;;;;;;;;
Boisson lactée aromatisée au café, sucrée, au lait partiellement écrémé, non enrichie;70;3.1;8.8;2.3;;8.6;0.9;0;1.5;;;;0.13;;;;;;;;;;
Boisson lactée aromatisée au chocolat, sucrée, au lait partiellement écrémé, enrichie en vitamine(s) et/ou minéraux;66;3;10.8;1.1;;10.3;0.6;0;0.7;;;;0.12;43;110;0;9;149;0.2;1;0.8;;
Boisson lactée aromatisée au chocolat, sucrée, au lait partiellement écrémé, non enrichie;73;3.5;11;1.6;84.7;10.5;0.5;0;1;0.3;0;7;0.12;38;114;0.3;20;160;0.5;0;0.1;0;
Boisson lactée aromatisée à la fraise, sucrée, au lait partiellement écrémé, enrichie en vitamine D;59;2.5;10.7;0.7;86.9;10.4;0;0;0.5;0.2;0;3;0.1;56;102;0;9;125;0.4;1;0.8;0;
Boisson lactée aromatisée à la vanille, sucrée, au lait partiellement écrémé, enrichie en vitamine D;57;2;11;0.6;;11;0;0;0.4;;;;0.1;40;80;0;;138;0.2;1;0.8;;
Boisson plate au(x) fruits et au(x) légume(s);43;0.3;10;0.1;91.4;9.1;0.7;0;0;0;0;;0.05;240;14;;8;250;;22;;;
Boisson plate aux fruits (teneur en fruits < 10%), sans sucres ajoutés, avec édulcorants;4;0.1;1;0;;1;0;0;0;0;0;0;0.05;20;;;;;;;;;
Boisson plate aux fruits (teneur en fruits < 10%), sucrée;26;0.1;6.4;0.1;;6.1;0;0;0;0;0;;0.01;7;;;;;;;;;
Boisson plate aux fruits (teneur en fruits < 10%), sucrée, rayon frais, enrichie en vitamine(s);34;0;8.4;0;;8.3;0;0;0;0;0;;0.01;;;;;;;38;;;
Boisson plate aux fruits (teneur en fruits >= 10% et < 50%), sans sucres ajoutés;13;0.1;3.2;0;;3.1;0;0;0;0;0;0;0.01;13;;;;;;;;;
Boisson plate aux fruits (teneur en fruits >= 10% et < 50%), sucrée;41;0.1;9.9;0.1;89.3;8.9;0.2;0;0;0;0;0;0.01;0;6;0.6;3;34;0;13;0;;
Boisson plate aux fruits (teneur en fruits >= 10% et < 50%), sucrée, avec édulcorants;23;0.1;5.8;0.1;;5.4;0;0;0;0;0;;0.01;13;;;;;;8;;;
Boisson plate aux fruits (teneur en fruits >= 10% et < 50%), sucrée, enrichie en vitamine(s);38;0;9.5;0;;9.2;0.2;0;0;0;0;;0.01;;;;;;;16;;;
Boisson plate aux fruits (teneur en fruits >= 10% et < 50%), à teneur réduite en sucres;19;0.2;4.7;0.2;94.5;4.7;0;0;0;0;0;0;0.01;7;0;0;0;2;0;0;0;;
Boisson plate aux fruits (teneur en fruits >= 50%), rayon ambiant;42;0.2;10;0.1;;9.4;0.4;0;0;0;0;;0.01;;;;;;;12;;;
Boisson plate aux fruits (teneur en fruits >= 50%), rayon ambiant, enrichie en vitamine(s);45;0.2;10.9;0;;10.3;0.7;0;0;0;0;;0.01;;;;;;;16;;;
Boisson plate aux fruits (teneur en fruits non spécifiée), sans précision sur la teneur en sucres et édulcorants ni sur l'enrichissement (aliment moyen);39;0.2;9.4;0.1;88.7;8.5;0.2;0;0;0;0;0;0.01;36;9;0.5;4;48;0.1;13;0;;
Boisson plate aux fruits (teneur en fruits non spécifiée), sucrée;46;0.1;11.2;0.1;88.3;10.6;0;0;0;0;0;0;0;1;13;0.1;5;48;0.1;4;0;;
Boisson pour le sport, sucrée;22;0;5.4;0;94.4;5;0;0;0;0;0;0;0.08;50;31;0;16;6;0.9;16;1.5;;
Boisson pour le sport, sucrée, avec édulcorants;19;0;4.8;0;;3.7;0;0;0;0;0;;0.1;;;;30;40;0.8;;;;
"Boisson préparée à partir de boisson concentrée à diluer type menthe, fraise, etc, sans sucres ajoutés, avec édulcorants, type ""sirop 0%"", diluée dans l'eau";6;0.2;1.5;0;93.4;1;0;0;;0;0;0;0.03;10;;;;61;;;;;
Boisson préparée à partir de sirop ou de boisson concentrée à diluer type menthe, fraise, etc, diluée dans l'eau, sans précision sur la teneur en sucres et édulcorants (aliment moyen);29;0.1;7.2;0;92.3;7.2;0;0;0;0;0;0;0.01;5;8;0;3;10;0;1;0;;
Boisson préparée à partir de sirop à diluer type menthe, fraise, etc, sucré, dilué dans l'eau;31;0.1;7.7;0;92.2;7.7;0;0;0;0;0;0;0.01;5;8;0;3;5;0;1;0;;
Boisson rafraîchissante sans alcool (aliment moyen);28;0.1;6.9;0;92.2;6.6;0.1;0;0;0;0;0;0.01;13;5;0.1;3;13;0;5;0;;
Boisson végétale, préemballée (aliment moyen);44;2.7;2.4;2.3;91.5;1.3;0.6;0;0.3;0.8;1;0;0.06;26;26;0.4;16;121;0.2;0;0.4;0.5;4
Boisson à base de plantes pour bébé;23;0.2;5.8;0;94.2;5;0;0;0;0;0;0;0;1;7;0;3;4;0;0;0;0;
Boisson à l'aloe vera, sucrée;33;0.1;8.1;0;;6.4;0.1;0;0;0;0;;0.02;;;;;;;;;;
Boisson à l'amande, nature, sans sucres ajoutés, non enrichie, préemballée;36;1.1;0.7;3.2;94.6;0;0;0;0.3;2;0.6;0;0.05;20;12;0.1;8;31;0.1;0;0;1;0
Boisson à l'amande, préemballée (aliment moyen);36;1.1;0.7;3.2;94.6;0;0;0;0.3;2;0.6;0;0.05;20;12;0.1;8;31;0.1;0;0;1;0
Boisson à l'amande, sucrée, enrichie en calcium, préemballée;44;0.7;4;2.8;92;3.4;0;0;0.6;1.6;0.5;0;0.1;38;54;0.3;12;32;0.1;0;0;0.7;0
Boisson à l'avoine, nature, sans sucres ajoutés, non enrichie, préemballée;41;0.2;7.8;1.1;90.5;5;0;0;0.2;0.4;0.5;0;0.07;26;1;0;2;32;0;0;0;0.4;0
Boisson à l'eau minérale ou de source, aromatisée, sans précision sur la teneur en sucres et édulcorants (aliment moyen);2;0;0.5;0;;0.5;0.1;0;0;0;0;0;0.01;6;;;5;3;;;;;
Boisson à l'eau minérale ou de source, aromatisée, sans sucres ajoutés, avec édulcorants;0;0;0;0;;0;0;0;0;0;0;0;0;5;;;;;;;;;
Boisson à l'eau minérale ou de source, aromatisée, sans sucres ajoutés, sans édulcorants;0;0;0;0;;0;0;0;0;0;0;0;0.02;7;;;5;3;;;;;
Boisson à l'eau minérale ou de source, aromatisée, sucrée;16;0;4;0;;4;0.1;0;0;0;0;0;0;5;12;0;2;0;0;0;0;;
Boisson à la châtaigne, nature, préemballée;68;0.2;13.5;1.4;83.9;9;0.6;0;0.2;0.5;0.7;0;0.08;31;77;0.2;9;42;0.1;0;0;0.5;0
Boisson à la noix de coco, nature, préemballée;30;0.2;2.8;2.1;94.6;2.5;0;0;1.9;0.1;0;0;0.09;36;3;0;2;14;0;0;0;0;0
Boisson à la sève de bouleau;3;0.1;0.7;0.1;;0.6;0;0;0;0;0;0;0.01;;;;;;;;;;
Boisson énergisante, sans précision sur la teneur en sucres et édulcorants (aliment moyen);35;0.1;8.8;0;88;8.7;0.1;0;0;0;0;0;0.09;50;0;0;0;0;0;30;0;;
Boisson énergisante, sans sucres ajoutés, avec édulcorants, enrichie en vitamines;9;0.1;2.1;0;;1.7;0.1;0;0;0;0;0;0.08;68;;;;;;23;;;
Boisson énergisante, sucrée;41;0.1;10.2;0;88;10.2;0.1;0;0;0;0;0;0.1;46;0;0;0;0;0;32;0;;
Boisson énergisante, sucrée, avec édulcorants;28;0;6.9;0;;6.2;0.1;0;0;0;0;;0.1;;;;;;;25;;;
Bonbon dragéifié;378;0.5;89.9;1.9;;71.9;0.1;0;1;;;;0.1;12;;;;;;;;;
Bonbon dur et sucette;384;0.2;95.3;0.2;1.3;70.4;0.9;0;0.1;0;0;0;0.09;34;3;0.3;3;5;0;0;0;0;0
Bonbon dur et sucette, sans sucres;235;0.1;96;0.4;;0.1;0;0;0.3;;;;0.07;;;;;;;;;;
Bonbon dur type collier, sifflet, sucette, pastille, au dextrose;376;0;91.1;1.4;;85.6;0;0;1.2;;;;0.3;;;;;;;;;;
Bonbon dur, au caramel;416;1.3;86.6;7.1;2.7;72.7;0.1;0;4.8;1.8;0.2;0;0.87;229;;0;;;0;0;0;;
Bonbon gélifié;339;4.9;76.9;0.5;14.9;58.4;1.5;0;0.2;0.1;0;;0.02;8;0;0;1;13;0;0;0;0;
Bonbon gélifié à la réglisse, type rouleau ou batonnet;347;3.6;75.6;1.6;;46.3;8.2;0;0.7;;0;;1.05;;;;;;;;;;
Bonbon tendre;392;0.9;84.3;5.1;7.3;66.5;1.5;0;3;1.4;0.3;;0.06;25;0;0;0;7;0;0;;0.1;
Bonbon tendre, au caramel;415;2.2;79.1;10;1.4;59.8;0.2;0;5.6;1.7;0.2;9;0.56;182;96;0.6;17;154;0.3;0;0;;
Bonbon tendre, au caramel enrobé de chocolat;446;3.3;69.6;16.8;6;55.5;1.8;0;11.1;4.9;0.8;;0.4;160;;;;;;;;;
Bonite ou bonite à dos rayé, crue;161;22.3;0;8;70;0;0;0;2.4;4.6;1.1;;1.35;540;16;2.1;10;35;0.7;;;;
Bouchée apéritive de fromage au lait de vache non affiné, fourrée ou enrobée;274;11.3;2.9;24;58.9;1.7;0;0;16.3;5.7;0.7;84;1.63;652;70;0.4;12;184;1.2;;0;1.4;4
Bouchée chocolat fourrage fruits à coques et/ou praliné;558;9.1;51.5;34.7;;46.2;2.1;0;13.6;;;;0.34;130;275;;52;;;;;;
Bouchée à la reine, au poisson et fruits de mer, faite maison;208;6.7;13.7;13.8;63.1;2.4;1.1;0;7.4;4.1;0.8;44;1.13;451;70;1.2;19;144;0.8;1;0.8;;
Bouchée à la reine, garnie (aliment moyen);252;6.4;19.1;16.3;55;2.5;1.4;0;8.5;5.1;1.2;40;1.2;475;55;0.8;15;157;0.7;1;0.5;;
Bouchée à la reine, à la viande/volaille/quenelle;296;6.1;24.5;18.9;46.8;2.6;1.6;0;9.7;6.2;1.7;36;1.27;498;40;0.4;12;170;0.5;0;0;1.3;3
Bouchée/bonbon au chocolat fourrage gaufrettes ou biscuit;521;6.5;55.1;29.4;;42.9;4.9;0;17.8;;;3;0.32;128;40;3.6;;;;0;;;
Bouchées ou émincé au soja et blé (ne convient pas aux véganes ou végétaliens), préemballé;185;17.6;8.2;7;58.9;2.1;5.2;0;0.6;4;2.1;0;1.24;494;74;1.8;59;570;0.9;3;0;1.8;6
Bouchées ou émincé végétal au soja et blé (convient aux véganes ou végétaliens), préemballé;157;19.5;6.8;3.7;61.2;2.6;4.9;0;0.7;1.2;1.6;;1.68;670;72;2.8;84;680;2;0;0;0.4;7
Boudin antillais, à cuire;231;11.5;9.2;16.5;63.9;5.1;0;0;6.9;;;;1.22;544;;;;;;;;;
Boudin blanc truffé, à cuire;247;10.6;9;18.4;58.8;1.7;1.4;0;7.4;;;;1.63;711;54;1.9;15;142;1.3;;;;
Boudin blanc, grillé/poêlé;220;9.9;6.6;17.1;60.1;2;0;0;6.5;8.5;2.2;61;1.64;655;44;0.5;11;160;0.9;0;0.6;;
Boudin blanc, à cuire;244;10;3.6;21;64.2;3.6;0;0;7.9;9.6;2.5;;1.42;523;;;;;;;;;
Boudin noir, grillé/poêlé;246;11.9;3.8;20.3;61.8;2.9;0;0;7.5;9.1;2.7;74;1.31;525;27;22.8;8;155;0.7;0;0.8;0.1;0
Boudin noir, à cuire;297;12.2;0.3;27.1;57.2;0.2;1.4;0;9.6;10.9;3.5;82;1.29;574;22;17.4;7;162;0.4;;0;;
Boudin, grillé/poêlé (aliment moyen);238;11.3;4.6;19.4;61.3;2.6;0;0;7.2;8.9;2.6;70;1.41;563;32;16.3;9;157;0.8;0;0.7;0.1;0
Bouillon de boeuf, déshydraté;232;10.2;18;13.3;2.6;2;0;0;7;2.6;1.4;5;33;13200;33;0.3;22;344;0.3;0;0;2.2;
Bouillon de boeuf, déshydraté reconstitué;6;0.8;0.4;0.1;97.6;0;0;0;0.1;0.1;0;0;0.33;290;6;0.2;2;0;0;0;0;0;0
Bouillon de légumes, déshydraté;287;9.7;26;16;1.6;;0;0;7.8;5.8;;3;47.7;19100;51;1;27;557;0.8;0;13.8;;
Bouillon de légumes, déshydraté reconstitué;5;0.3;0.5;0.2;98;0.2;0;0;0.1;0;0;0;0.61;240;1;0.1;2;8;;0;;;
Bouillon de viande et légumes type pot-au-feu, dégraissé, déshydraté;197;10.8;30.9;3.1;2.5;2.2;0;0;1.1;1.6;0.2;13;48.2;19300;34;0.3;16;600;0.2;;0;1;12
Bouillon de viande et légumes type pot-au-feu, non dégraissé, déshydraté;212;11.6;28.9;5.4;2.4;2.8;0;0;1.4;2.8;1;5;48.4;19400;23;0.3;15;300;0.2;;0;2;9
Bouillon de viande et légumes type pot-au-feu, prêt à consommer;6;0.5;0.2;0.3;98.1;0;0;0;0.1;0.1;0.1;0;0.82;326;1;0.1;2;15;;0;;;
Bouillon de volaille, déshydraté;193;13;17;8;8.1;4;0.5;0;5;1.9;0.4;;56.4;22500;;;;;;;;;
Bouillon de volaille, déshydraté reconstitué;7;1.2;0.3;0.1;97.4;0;0;0;0.1;0;0;0;0.51;312;5;0.1;1;10;0;0;;;
Boules de maïs soufflées au miel, enrichies en vitamines et minéraux;384;5.6;86.6;0.9;2.3;22.9;3.2;0;0.2;0.2;0.5;0;0.89;357;0;7.7;17;104;0;0;5.8;0;0
Boules de maïs soufflées au miel, non enrichies en vitamines et minéraux;389;5.8;87.3;1.4;2.3;26.3;2;0;0.2;1.1;0.1;1;0.65;320;86;2.6;21;110;0.5;0;0;0.5;0
Boulette d'Avesne;355;20.9;0;30;44.1;0;0;0;19.8;6.9;0.9;83;1.99;797;600;0.5;26;150;2.9;;0;1;8
Boulette végétale au soja et/ou blé, préemballée;211;17.6;8;10.6;54.7;3.5;5.5;0;1.1;4.5;4.5;5;1.51;605;73;2.4;64;620;1;0;0;4.6;13
Boulettes au boeuf et à l'agneau (type kefta), préemballées, crues;220;14.9;9.7;13.3;;5;0.8;0;6.8;;;;1.08;;;;;;;;;;
Boulettes au boeuf et à l'agneau (type kefta), préemballées, cuites;235;15.7;7.5;15.7;55.5;1.2;0;0;5.8;7.5;1.3;56;1.03;413;24;2.4;26;330;3.1;;0;1;14
Boulettes au boeuf, cuites;217;18.5;5.7;13.3;62;2;0.6;0;4.8;5.2;0.4;37;1.13;452;29;2.2;27;326;2.9;7;0.2;;
Boulettes au boeuf, à la sauce tomate, préemballées;117;9;5.5;6.5;;;0;0;;;;;;;;;;;;;;;
Boulettes au porc et au boeuf (à la suédoise), préemballées, crues;254;17.4;4.8;18.2;;1.5;0.8;0;7.5;;;;1.05;;;;;;;;;;
Boulettes au porc et au boeuf (à la suédoise), préemballées, cuites;258;14.4;7.7;18.6;55.6;0.8;0;0;7;8.5;2.1;55;1.51;603;12;1.2;16;250;2.1;;0;0.3;4
Boulgour de blé, cru;347;11.7;65.8;1.4;9;0.4;10.5;0;0.2;0.2;0.5;0;0.04;17;35;2.5;164;410;1.9;0;0;0.1;2
Boulgour de blé, cuit, sans sel ajouté;131;4.3;24.1;1;66.5;0;3.7;0;0.2;0.2;0.4;0;0.03;13;31;0.7;28;67;0.8;0;0;2.7;0
Bresaola;172;32.8;0.5;4.3;56.7;0;0;0;2;2.1;0.2;65;5.15;2060;35;7.1;;323;4.1;0;0.5;;
Bretzel, pain frais;330;9.2;54.6;7.1;21.5;3.6;3.8;0;0.9;3.9;1.9;;3.35;1340;53;0.8;25;170;0.9;0;;1.4;6
Brick à l'oeuf, fait maison, cuit;255;10.4;12.3;18.1;56.2;1.6;0.5;0;;;;264;1.35;538;71;1.4;14;132;0.8;4;1.2;;
Brick à la pomme de terre, fait maison, cuit;215;3.2;19.6;13.4;60.2;1.5;1.7;0;;;;31;1;400;26;0.6;14;252;0.3;9;0.1;;
Brie de Meaux;276;21.4;1.2;20.7;53.4;0;0.1;0;14.5;4.2;0.5;84;2.02;806;310;0.1;15;120;2.3;0;0;0.4;0
Brie de Melun;288;22;0;22.2;52.1;0;0;0;15.2;5;0.4;89;1.89;755;180;0.1;17;210;0.8;0;0;0.6;2
Brie, sans précision;345;17.6;0.7;30.4;51.4;0.1;0.1;0;21.5;7.8;0.8;193;1.43;655;420;0.4;18;142;2.4;0;0.4;0.5;2
Brioche (ou briochettes) aux pépites de chocolat ou fourrée au chocolat, préemballée;352;8.2;51.1;12.1;24;17.4;3;0;3.1;7.2;1.8;43;0.91;376;52;3.5;31;170;0.8;0;0;1.9;9
Brioche fourrée aux fruits, préemballée;326;5.8;52.4;9;25.8;24.4;5.5;0;2.1;4.6;1.7;24;0.99;395;20;0.7;13;108;0.6;0;0;0.7;7
"Brioche fourrée crème pâtissière (type ""chinois""), préemballée";267;5.8;45.7;6;37.7;20.3;3.4;0;1.9;2.7;1.2;18;0.83;330;56;0.6;14;137;0.5;0;0;0.8;3
Brioche nature, artisanale;420;11.3;50.7;19.1;20.1;5.7;0;0;8.5;4.9;1.1;109;1.47;590;30;1.1;26;188;0.7;0;0;1.2;
Brioche nature, préemballée;356;8;52.7;12.1;23.7;14.5;2.1;0;4.7;4.3;1.8;59;0.98;401;32;0.9;18;120;0.7;0;0;1.9;7
Brioche pur beurre (ex : gâche vendéenne) nature, préemballée;361;8.2;51.1;13.3;24;13;2;0;8.7;3.4;0.9;105;0.99;384;30;0.8;19;110;0.7;0;0;0.5;2
Brioche, sans précision (aliment moyen);363;8.4;52.1;13;23.5;13.9;1.9;0;5.1;4.7;1.6;64;1.04;423;34;1.2;20;136;0.7;0;0;1.8;7
Brochet, cru;88;18.8;1;0.9;79.1;0;0;0;0.3;0.2;0.3;44;0.13;52;33;0.9;21;228;1;4;4.3;0.5;0
Brochet, rôti/cuit au four;100;23.1;0;0.9;74.7;0;0;0;0.1;0.2;0.3;50;0.12;49;73;0.7;40;331;0.8;4;2.7;;
Brochette d'agneau;137;13.2;2.5;7.9;72.8;1.6;1.3;0;3;4.3;0.6;40;0.38;161;16;1.3;20;240;0.9;12;0;;
Brochette de boeuf, cuite;136;21.9;0.3;5.2;69.2;;0;0;1.8;2.4;0.7;60;0.86;345;23;2.4;25;430;4.4;11;0;0.7;4
Brochette de crevettes;140;16.4;1.6;7.4;74.3;0.8;0.7;0;0.9;2.6;0.7;120;1.92;384;81;1.9;37;169;0.5;8;0.2;;
Brochette de poisson;127;18;0.9;5.7;73.8;0.8;0.3;0;1;3.1;1;44;0.56;223;26;0.7;28;320;0.2;6;1.4;;
Brochette de porc, crue;131;15.6;2.1;6.5;;1.1;1;0;2.4;;;;0.81;324;;;;;;;;;
Brochette de volaille, cuite;134;23.1;1.4;4;68;;0;0;1;1.7;1;77;0.75;299;13;0.6;33;520;1.1;8;0;0.7;2
Brochette mixte de viande;208;19.7;1;13.8;63.4;1;0.3;0;2.5;3.7;6.8;50;0.61;247;11;1.4;21;273;1;9;0;;
Brocoli, bouilli/cuit à l'eau (aliment moyen);22;2.2;1;0.5;93.8;0.6;3;0;0.1;0.1;0.2;;0.03;13;43;0.3;11;90;0.2;18;;1.7;50
Brocoli, bouilli/cuit à l'eau, croquant;22;2.5;1.2;0.4;92.9;0.8;2.6;0;0.1;0.1;0.2;;0.04;17;42;0.4;12;110;0.2;23;;2.4;23
Brocoli, bouilli/cuit à l'eau, fondant;22;2.2;1;0.5;93.8;0.6;3;0;0.1;0.1;0.2;;0.03;13;43;0.3;11;90;0.2;18;;1.7;50
Brocoli, cru;32;2.9;2.1;0.4;90;1.7;2.6;0;0;0;0.1;0;0.07;30;48;0.8;23;321;0.4;91;0;0.8;102
Brocoli, cuit (aliment moyen);30;3.2;1.8;0.6;91.6;1.1;2.6;0;0.2;0.2;0.2;;0.04;14;39;0.5;17;217;0.4;19;;2;36
Brocoli, cuit à la vapeur;38;4.1;2.5;0.7;89.4;1.5;2.2;0;0.2;0.2;0.2;;0.04;16;36;0.6;23;340;0.5;21;;2.3;23
Brocoli, purée;29;2.5;2.8;0.4;91.7;1.6;2.4;0;;;;;0.02;8;87;0.9;;;;;;;
Brocoli, surgelé, cru;26;2.8;1.5;0.4;90.6;1.2;2.8;0;0.1;0;0.2;0;0.05;18;41;0.7;16;250;0.3;68;0;1.4;101
Brousse (fromage de brebis frais au lactosérum);142;9.4;4.8;9.4;74.3;4.8;0;0;5.7;1.7;0.3;84;0.76;303;260;0;23;168;0.8;;0;0.8;1
Brownie au chocolat et aux fruits à coques, préemballé;466;6.6;45.9;27.7;12.6;32;3.2;0;6.7;14.2;4.4;;0.47;148;60;;39;;0.8;;;;
Brownie au chocolat, préemballé;458;5.9;50.6;25.4;12.8;35.1;3.4;0;7.3;12.3;4.5;68;0.35;138;42;5;47;330;0.9;0;0;4;28
Brèdes chou de Chine ou bok choy ou pak choï, tiges et feuilles, cuites à la vapeur, prélevées à La Réunion (Brassica rapa subsp. Chinensis);16;1.7;1.7;0;94.1;0.4;1.3;0;0;0;0;;0.04;15;88;0.9;17;330;0.3;10;;1.5;54
Brème, cru;108;16.9;1;4;77;0;0;0;0.8;2.1;0.7;66;0.11;43;63;0.4;26;350;0.4;0;5.5;1.3;0
Bulot ou buccin, cru;131;23.8;7.6;0.6;66;0;0;0;0.2;0.1;0.2;65;0.52;206;57;5;86;347;1.6;4;0;0.1;0
Bulot ou buccin, cuit;98;20.7;2.7;0.5;74.1;0;0;0;0.1;0;0.2;127;0.97;387;64;0.6;144;173;1.6;3;0;0.8;
Burger au poisson, de restauration rapide;263;12.2;26.7;11.5;46.1;3.9;1.5;0;4.9;2.9;3;26;1.1;440;55;0.5;22;210;0.6;0;0.8;2.8;9
Burger au poulet, de restauration rapide;249;12.7;23.8;11;49;2.9;1.2;0;1.9;5.8;2.7;28;1.16;463;66;0.6;22;220;0.7;0;0;2.1;9
Burger au poulet, préemballé;230;12.4;25.2;8.4;;3.3;2;0;3.6;;;;1.55;;;;;;;;;;
Burrata;259;10.8;0.9;23.4;63.2;0.6;0;0;15.4;5.2;0.6;89;0.53;213;208;0;10;35;1.7;;0;0.5;3
Burritos au boeuf;170;8;14.3;8.5;62.5;1.9;1.9;0;4.3;3.2;0.9;29;0.75;299;88;1.1;20;260;1.8;6;0;0.6;8
Bâtonnet pané soja et blé (convient aux véganes ou végétaliens), préemballée;245;16.9;18.8;10;46.2;0;5.4;0;1.1;4.7;3.7;;1.13;452;70;2.5;59;350;1.3;0;0;2.5;3
Bûche de Noël pâtissière;363;4.2;39.8;20.4;33.7;31.8;1;0.1;11.1;5.5;1.1;104;0.24;95;32;2.7;21;141;0.5;0;0;1.4;3
Bûche glacée;219;2.8;29.8;9.6;;25.6;1;0;6.4;;;;0.16;41;;;;;;;;;
Cabillaud ou morue du Pacifique, cru;65;15.3;0;0.4;84;0;0;0;0.1;0.1;0.2;47;0.76;303;8;0.2;20;235;0.3;0;0.5;0.5;0
Cabillaud, cru;77;18.1;0;0.6;79.8;0;0;0;0.1;0.1;0.2;44;0.23;65;4;0.5;26;357;0.4;1;;0.4;0
Cabillaud, cuit à la vapeur;106;24.5;0;0.9;73.4;0;0;0;0.2;0.1;0.3;46;0.16;65;10;0.1;21;360;0.5;0;0;0.5;0
Cabillaud, cuit, sans précision (aliment moyen);100;23.3;0;0.8;74.8;0;0;0;0.2;0.1;0.3;51;0.2;78;14;0.2;25;327;0.5;1;0.6;0.6;0
Cabillaud, rôti/cuit au four;95;22.3;0;0.6;76;0;0;0;0.2;0.1;0.3;56;0.23;90;18;0.3;29;297;0.5;1;1.2;0.7;0
Cacahuète caramélisée ou chouchou;544;12.9;51.4;29.7;;44.7;6.1;0;4;;;;0.01;5;;;;;;;;;
Cacahuète enrobée d'un biscuit salé ou aromatisé, pour apéritif;518;15.8;45.4;29.7;;4.5;3.2;0;7.8;;;;2.82;1120;;;;;;;;;
Cacahuète enrobée de chocolat dragéifiée;499;9.5;55.9;25;1.7;50.5;5.9;0;9.9;12.7;1.2;;0.12;47;100;2.9;95;500;1.4;;0.8;2.3;2
Cacahuète, grillée à sec, salée;615;21.6;17.9;47.7;2.3;3.7;7.4;0;7;35.3;5.4;2;1.8;700;;;;;;;;;
Cacahuète, grillée, aromatisée;598;22.8;14.6;46.6;;3.6;7.8;0;8.7;;;0;1.92;769;;;;;;;;;
Cacahuète, grillée, salée;635;22.9;14.2;50.8;1.2;4.2;8.1;0;8.6;26.1;12.5;0;1.26;501;47;1.2;169;531;2.9;0;0;;0
Cacahuète, grillée, sans sel ajouté;644;23.5;14.4;51.9;2.1;6;5.7;0;6;40.1;2.9;0;0;0;52;1.7;176;656;2.9;0;0;9.6;0
Cacahuète, sans sel ajouté;623;22.8;14.8;49.1;2.2;5.9;8.6;0;8.4;25.5;12.9;0;0.02;9;57;1.6;190;700;3;0;0;2.5;0
Cacao, sans sucres ajoutés, poudre soluble;387;22.4;11.6;20.6;3.5;0.9;29.5;0;12.4;6.7;0.6;0;0.11;45;140;48.5;500;3900;6.4;0;2.7;0.6;4
Café au lait ou cappuccino au chocolat, poudre soluble;384;11.2;63;9;;59;3.5;0;8.1;0.8;0.1;;1.25;500;;;;;;;;;
Café au lait ou cappuccino, poudre soluble;416;12.2;70.1;8.8;1;52;3.3;0;7.5;0.7;0.2;;0.79;316;;;;;;;;;
Café au lait, café crème ou cappuccino, instantané ou non, sans sucres ajoutés, prêt à boire;22;1.4;2.3;0.8;95.3;2.3;0;0;0.5;0.2;0;2;0.06;23;62;0.1;9;109;0.2;;0;;
Café décaféiné, instantané, sans sucres ajoutés, prêt à boire;2;0.1;0.4;0;98.9;0;0;0;0;0;0;0;0.01;4;4;0;4;36;0;0;0;0;0
Café décaféiné, non instantané, sans sucres ajoutés, prêt à boire;4;0.1;0.6;0.2;98.6;0;0;0;0;0;0;0;0.02;8;2;0.1;42;84;0;0;0;0;0
Café expresso, non instantané, sans sucres ajoutés, prêt à boire;7;0.2;1.2;0.2;97.8;0;0;0;0.1;0;0.1;0;0.01;3;4;0;8;150;0;0;0;0;0
Café, décaféiné, poudre soluble;352;11.6;76;0.2;3.2;0;0;0;0.1;0;0.1;0;0.06;23;140;3.8;311;3500;0.1;0;0;0;2
Café, instantané, sans sucres ajoutés, prêt à boire;2;0.1;0.3;0;99.1;0;0;0;0;0;0;0;0.01;4;4;0;4;30;0;0;0;0;0
Café, moulu;341;13.9;20.3;13.9;3.5;;39.7;0;;;;0;0.1;39;116;9.3;212;2050;0.8;0;0;2.7;0
Café, non instantané, sans sucres ajoutés, prêt à boire;6;0.2;1.4;0;97.8;0;0;0;0;0;0;0;0.01;3;4;0;9;150;0;0;0;0;0
Café, poudre soluble;291;18.5;41.9;1.1;4.4;0;20;0;0.2;0;0.2;0;0.2;80;148;4.8;391;3710;0.7;0;0;0;2
Caille, viande crue;128;21.8;0;4.5;70;0;0;0;1.3;1.3;1.2;70;0.13;51;13;4.5;25;237;2.7;7;;;
Caille, viande et peau crues;140;19.6;0;6.8;69.7;0;0;0;1.9;2.4;1.7;76;0.13;53;13;4;23;216;2.4;6;0.5;;
Caille, viande et peau cuites;206;26.8;0;10.9;60.5;0;0;0;3.5;4.3;3.1;86;0.13;52;15;4.4;22;216;3.1;2;0.2;0.7;4
Cake aux fruits (confits et/ou raisins secs), préemballé;360;4.2;55.2;12.6;23.5;35.8;2.1;1.2;1.6;7.2;3.2;61;0.59;234;42;0.8;13;190;0.4;0;1.3;2.6;18
Cake salé (garniture : fromage, légumes, viande, poisson, volaille, etc.), préemballé;321;11.6;25.6;18.4;42.2;2.7;2.3;0;4.7;8.1;4.6;76;1.64;657;170;1.3;16;165;1.4;;;;
Calisson d'Aix en Provence;440;8;59.8;18;10;49.6;3.1;0;1.7;12;3.5;;0.03;12;81;;67;210;6.4;0;0;6.3;1
Calmar ou calamar ou encornet, bouilli/cuit à l'eau;149;32.5;1.6;1.4;61.1;0;0;0;0.2;0.2;0.3;224;1.86;744;180;5.8;60;637;3.5;8;;;
Calmar ou calamar ou encornet, cru;77;14.4;2.2;1.2;80.9;0;0;0;0.3;0.1;0.4;247;0.61;243;18;0.2;44;227;1.1;5;0.4;1.4;0
Calmar ou calamar ou encornet, frit ou poêlé avec matière grasse;173;17.9;8.4;7.5;64.5;0;0;0;1.9;2.8;2.1;260;0.77;306;39;1;38;279;1.7;4;;;
Calmar ou calamar ou encornet, à la romaine (beignet), préemballé;229;8.7;26.7;9.5;51.5;2.5;1;0;1;3.5;4.4;90;2.13;852;32;0;20;89;0;0;0;1.8;
Camembert au lait cru ou thermisé;267;20.7;0;20.3;55.9;0;0;0;14.1;4.3;0.4;65;1.45;580;380;0.1;18;160;2.8;;0;0.5;3
Camembert au lait pasteurisé;275;19.2;1.3;21.5;55.1;0;0;0;12.6;3.6;0.4;71;1.43;570;476;0;20;122;2.6;;0;0.7;3
Camembert, sans précision sur le type de lait (pasteurisé ou cru);280;19.5;0;22.5;54.8;0;0;0;15.8;4.7;0.4;73;1.45;579;439;0.2;19;148;2.5;0;0.4;0.6;4
Canard en sauce (poivre vert, chasseur, etc.), préemballé;145;9.6;10.2;7.3;;;0;0;;;;;;;;;;;;;;;
Canard, cuisse avec peau, sans os, crue;104;18.7;0.3;3.1;72.3;;0;0;1.1;1.5;0.4;;0.26;103;;;;;;;;;
Canard, magret cru;337;17.9;0.1;29.4;53.2;0.1;0;0;8.9;;;;0.21;54;5;;;;;;;;
Canard, magret fumé;362;18;0.5;32;;0.5;0;0;12;;;;2.75;1100;;;;;;;;;
Canard, magret grillé/poêlé;188;26.7;0;9.1;61.9;0;0;0;3.4;3.6;1.6;106;1.09;435;5;4.8;31;390;2.1;4;0.9;0.5;
Canard, viande crue;127;18.3;0;6;73.8;0;0;0;2.3;1.5;0.8;77;0.19;74;11;2.4;19;271;1.9;6;0.1;0.7;3
Canard, viande et peau crues;273;17.4;0;22.6;58.6;0;0;0;7.5;11.3;2.7;77;0.14;57;5;2.2;20;310;2.1;0;0.7;0.7;0
Canard, viande et peau rôties/cuites au four;331;19;0;28.4;51.8;0;0;0;9.7;12.9;3.6;84;0.15;59;11;2.7;16;204;1.9;0;0.1;0.7;5
Canard, viande rôtie/cuite au four;194;23.3;0;11.2;63.1;0;0;0;4;3.9;1.5;119;0.39;154;7;3.4;36;392;1.9;0;0.1;0.7;4
Cancoillotte (spécialité fromagère fondue);151;13.8;0.5;10.5;72.5;0;0;0;7.1;2.4;0.2;26;1.73;692;260;0.1;8;59;1.4;0;0.2;;
Canelé;298;5;61;3.2;26.3;41.2;2.6;0;2.1;0.8;0.3;15;0.1;74;57;;;;;;;;
Canneberge ou cranberry, séchée, sucrée;332;0.2;76.4;1;14.6;72.8;5.7;0;0.2;0.6;0.1;0;0;0;8;0.2;4;58;0;0;0;1.9;5
Cannelle, poudre;243;4;27.5;1.2;10.6;2.2;53.1;0;0.3;0.2;0.1;0;0.03;10;1000;8.3;60;431;1.8;4;0;2.3;31
Cantal;378;25.3;0;31;;0;0;0;24.2;5.9;0.9;;2.15;768;817;;;;;;;;
Cantal entre-deux;383;26.6;0;30.5;37.1;0;0;0;19.9;7.3;0.8;99;1.85;741;791;;;;;;;;
Cantal jeune;363;24.7;0;29.1;40.6;0;0;0;18.8;6;0.7;73;1.81;723;730;0;28;98;3.5;;0;0.6;2
Capelan, cru;90;18.7;0;1.7;78.6;0;0;0;;;;;0.27;;;;;;;;;;
Carambole, chair et peau, crue;28;1;3.8;0.3;91.4;3.8;2.8;0;0;0;0.2;0;0.01;2;3;0.1;10;133;0.1;34;0;0.1;0
Caramel liquide ou nappage caramel;324;0;81;0;;61;0;0;0;;;0;0.01;5;;;;;;;;;
Carangue, cru;104;19.9;0;2.7;;0;0;0;;;;;0.22;89;47;0.7;30;415;0.4;0;;;
Cardamome, poudre;321;10.8;40.5;6.7;8.3;;28;0;;;;0;0.04;18;383;14;229;1120;7.5;21;0;;
Cardine franche, crue;93;19.9;0;1.5;;0;0;0;0.4;0.2;;43;;;;;;;;;;;
Cardon, cru;14;0.7;1.7;0.1;94;1.5;1.6;0;0;0;0;0;0.43;170;70;0.7;42;400;0.2;2;0;;
Cardon, cuit;22;0.8;3.6;0.1;93.5;;1.7;0;0;0;0;0;0.44;176;72;0.7;43;392;0.2;2;0;;
Carotte, appertisée, égouttée;22;0.7;3.3;0.2;93;2.5;1.9;0;0.1;0;0.1;0;0.57;229;25;0.6;8;179;0.3;3;0;0.7;10
Carotte, bouillie/cuite à l'eau (aliment moyen);30;0.2;5.7;0;90.1;5.1;3.3;0;0;0;0;;0.12;46;28;0.2;9;140;0.2;1;;0.8;3
Carotte, bouillie/cuite à l'eau, croquante;33;0.8;6.3;0;89.2;5.9;3.2;0;0;0;0;;0.11;45;27;0.2;8;170;0.2;2;;0.8;2
Carotte, bouillie/cuite à l'eau, fondante;30;0.2;5.7;0;90.1;5.1;3.3;0;0;0;0;;0.12;46;28;0.2;9;140;0.2;1;;0.8;3
Carotte, crue;30;0.8;5.2;0;90;4.8;2.9;0;0;0;0;0;0.12;49;36;0;14;274;0;4;0;0.2;6
Carotte, cuite (aliment moyen);33;0.4;6.2;0.2;89.3;5.7;3.4;0;0;0;0;;0.11;46;27;0.2;10;172;0.2;1;;0.8;3
Carotte, cuite à la vapeur;40;0.6;7.3;0.3;87.7;6.9;3.7;0;0.1;0.1;0.1;;0.11;45;26;0.2;10;240;0.2;1;;0.8;2
Carotte, déshydratée;317;8.1;56;1.5;4;38.8;23.6;0;0.3;0.1;0.7;0;0.69;275;212;3.9;118;2540;1.6;15;0;5.5;108
Carotte, purée;30;0.9;5.1;0;90.1;4.8;3.1;0;0;0;0;0;0.13;52;30;0.3;8;230;0.2;0;;1.2;2
Carotte, purée cuisinée à la crème, préemballée;44;1.4;4.6;1.6;89.6;4.4;3;0;1;0.3;0.1;6;0.53;212;30;0.2;6;190;0.2;0;;1;6
Carotte, surgelée, crue;34;0.8;5;0.5;90;4.7;3.3;0;0;0;0.3;0;0.17;68;36;0.4;12;235;0.3;2;0;0.6;18
Carpaccio de boeuf, avec marinade (huile, herbes, fromage), fait maison;271;15.2;0.6;23;57;0.5;0.4;0;7.4;10;4;56;1.12;437;112;1.8;23;242;2.8;6;0.4;;
Carpaccio de saumon avec marinade, fait maison;238;16.9;0.2;18.8;64.3;;0.3;0;2.9;8.1;3.8;52;0.58;231;15;0.6;25;279;0.6;4;4.2;;
Carpe,  élevage, crue;114;17.7;0;4.8;77.3;0;0;0;1.3;2.4;0.9;58;0.08;31;29;1.6;24;310;0.6;1;3.8;0.5;0
Carpe, rôtie/cuite au four;151;21.6;0;7.2;69.6;0;0;0;1.3;2.7;1.7;84;0.16;63;52;1.6;38;427;1.6;2;3.2;;
Carrelet ou plie ou plie commune, cru;89;20;0;0.9;77.7;0;0;0;0.2;0.2;0.2;44;0.2;80;127;0.2;28;352;0.5;2;1.1;0.7;0
Carrelet ou plie ou plie commune, cuit à la vapeur;93;19;0;1.9;78;0;0;0;0.2;0.4;0.7;;;;;;;;0.7;;;;
Carrelet ou plie ou plie commune, pané, frit;271;14.3;15.2;16.8;51.3;0;1;0;2;3.4;10.7;60;0.59;237;50;0.5;21;222;0.7;0;0;;0
Carré de l'Est;318;18.4;0.8;27;;0.3;0;0;18.9;;;;1.6;630;450;;20;140;6;;;;
Carvi, graine;334;19.8;11.9;14.6;9.9;0.6;38;0;0.6;7.1;3.3;0;0.04;17;689;16.2;258;1350;5.5;21;0;2.5;0
Cassis, cru;70;1.4;9.7;0.4;80.9;9.7;7.1;0;0;0.1;0.2;0;0.01;2;55;1.5;24;322;0.3;181;0;;
Cassoulet au canard ou oie, appertisé;161;10.5;10.1;7.9;68.6;1.1;3.9;0;2.4;2.6;0.9;;1.05;416;;;;307;;;;;
Cassoulet au porc, appertisé;132;8.3;8.6;6.3;71.1;1.8;4;0;2.2;;;;1.1;500;;;;293;;;;;
Cassoulet, appertisé;129;8.1;9.4;5.8;70.6;1.1;3.5;0;2.1;2.8;0.9;21;0.97;388;46;1.2;35;289;0.9;3;0;;
Caviar d'aubergine, préemballé;154;1.3;4.4;13.8;;2.7;3.6;0;1.2;5;7.6;;1.17;562;;;;;;;;;
Caviar de tomates;218;2.2;6.8;19.2;64.3;6.5;3.5;0;1.9;7.3;9.1;;2.09;835;61;1;24;470;0.3;0;0;11.4;21
Caviar, semi-conserve;254;25;0;17.1;;0;0;0;3.2;4.9;7.3;;;;;;;;0.8;;;;
Cerf, viande crue;114;23;0;2.4;73.6;0;0;0;0.9;0.7;0.5;85;0.13;51;5;3.4;23;318;2.1;0;;0.2;1
Cerf, viande rôtie/cuite au four;150;30.2;0;3.2;65.2;0;0;0;1.2;0.9;0.6;112;0.14;54;7;4.5;24;335;2.8;0;;;
Cerfeuil, frais;48;3.3;6.2;0.6;86.8;0.6;2.5;0;0.2;0;0.3;0;0.03;5;273;0.8;34;597;1.1;48;0;1.4;
Cerfeuil, séché;302;23.2;37.8;3.9;7.2;;11.3;0;0.2;1.4;1.8;0;0.21;83;1350;32;130;4740;8.8;50;0;;
Ceriser, chair et peau, sans noyau, crue;54;0.8;13;0;85.7;10;1.6;0;0;0;0;0;0;0;10;0.2;9;190;0.1;4;0;0;0
Cervelas;278;11.9;1.6;24.8;61.1;0.6;0.4;0;9.4;10.7;4.7;67;1.95;763;33;0.5;20;187;1;18;0;;
Cervelas obernois;305;13;1;27.5;;0.6;0.6;0;11.5;;;;2;800;;0.5;;;;;;;
Cervelas à l'ail, pur porc;297;12.5;0.2;27.4;55.3;;0;0;;;;;;;;;;;;;;;
Cervelle, agneau, crue;121;10.4;0.5;8.6;79.2;;0;0;2.2;1.6;0.9;1350;0.28;112;9;1.8;12;296;1.2;16;;;
Cervelle, agneau, cuite;142;12.6;0.2;10.2;75.7;;0;0;2.6;1.8;1;2040;0.34;134;12;1.7;14;205;1.4;12;;;
Cervelle, porc, braisée;174;12.4;0;13.8;73.8;;0;0;3.1;3.1;1.5;2430;0.33;131;14;1.5;15;230;1.2;14;0;0.7;0
Cervelle, porc, crue;128;10.3;1;9.2;78.4;;0;0;2.1;1.7;1.4;2200;0.3;120;10;1.6;14;258;1.3;14;;;
Cervelle, veau, crue;116;10.3;0.3;8.2;79.8;;0;0;1.9;1.6;0.9;1590;0.32;127;10;2.1;14;315;1.1;14;;;
Cervelle, veau, cuite;135;11.5;0.6;9.6;76.9;;0;0;2.2;1.7;1.5;3100;0.39;156;16;1.7;16;214;1.6;13;;;
Chabichou (fromage de chèvre);305;19.4;1.5;24.8;50.4;0;0;0;17.9;4.1;0.8;97;1.45;742;104;0.3;14;238;0.5;;0;0.3;
Chair à saucisse crue;323;14.7;0.6;29.1;54.2;;0;0;;;;;1.39;556;14;1.2;17;293;2.3;;;;
Chair à saucisse, pur porc, crue;258;16.9;0;21.2;61.1;;0;0;7.9;9.4;1.9;72;0.14;56;14;0.9;19;287;2.2;1;0;;
Champagne;76;0.3;1.4;0;86.8;1.4;0;9.9;0;0;0;0;0;2;7;0.1;8;23;0;0;0;;
Champignon de Paris ou champignon de couche, appertisé, égoutté;18;2;0.6;0.4;92.9;0;2.5;0;0.1;0;0.3;0;0.63;251;22;0.9;5;72;0.4;6;0;0.1;0
Champignon de Paris ou champignon de couche, bouilli/cuit à l'eau;29;2.2;3;0.5;91.1;2.3;2.2;0;0.1;0;0.2;0;0.01;2;6;1.7;12;356;0.9;4;0.2;0;0
Champignon de Paris ou champignon de couche, cru;21;2.1;1.8;0.4;93.9;1.6;1;0;0.1;0;0.1;0;0.1;39;3;0.3;10;364;0.5;3;0.3;0;0
Champignon de Paris ou champignon de couche, sauté/poêlé, sans matière grasse;38;4.4;4.5;0.6;88.4;0;0.9;0;0.2;0.2;0.2;0;0.03;11;3;0.3;14;540;0.8;0;0.2;0;0
Champignon de Paris ou champignon de couche, surgelé, cru;16;1.9;0.9;0.2;93.2;0.2;2;0;0.1;;;0;0.02;5;10;0.8;;;;4;;;
Champignon, chanterelle ou girolle, crue;25;1.5;1.8;0.5;89.9;1.2;3.8;0;0.5;;;0;0.02;9;15;3.5;13;506;0.7;6;5.3;0.1;
Champignon, cèpe, cru;29;3.2;2;0.5;90.3;1.3;2.1;0;0.1;0;0.4;0;0.05;21;23;1.1;12;361;0.4;3;3.1;0;
Champignon, lentin comestible ou shiitaké, cuit;61;1.6;12.3;0.2;83.5;3.8;2.1;0;0.1;0.1;0;0;0.01;4;3;0.4;14;117;1.3;0;0.7;0;0
Champignon, lentin comestible ou shiitaké, séché;316;9.6;63.9;1;9.5;2.2;11.5;0;0.2;0.3;0.1;0;0.03;13;11;1.7;132;1530;7.7;4;3.9;0;0
Champignon, morille, crue;24;3.1;0.1;0.6;89.6;0.1;2.8;0;0.1;0.1;0.4;0;0.05;21;43;1.2;19;411;2;5;5.1;0.1;
Champignon, pleurote, crue;27;3.3;1.5;0.4;89.2;1.1;2.3;0;0.1;0;0.1;0;0.04;18;3;1.3;18;420;0.8;4;0.7;0;0
Champignon, tout type, appertisé, égoutté;25;1.9;2.6;0.3;91.1;2.2;2.4;0;0;0;0.1;0;1.06;425;19;0.8;7;129;0.5;0;0.2;0;0
Champignon, tout type, cru;24;2.4;2.2;0.3;92.5;1.7;1.6;0;0.1;0;0.2;0;0.01;5;8;0.5;11;318;0.7;2;0.2;0;0
Champignons à la grecque, préemballés;76;2.1;3.5;5.5;85.2;2.3;2.4;0;0.4;1.5;1.6;0;1.17;500;20;1.1;14;277;0.4;7;0;;
Chanvre ou chènevis, graine décortiquée;617;30.8;5.4;48.8;5;1.5;4;0;4.6;5.4;38.1;0;0.01;5;70;8;700;1200;9.9;0;;0.8;
Chaource;278;17.3;0.6;22.9;56;0;0;0;15.8;4.8;0.6;83;1.9;760;110;0.1;12;130;0.6;0;0;0.6;1
Chapelure;365;9.4;74.3;1.6;7.6;4.3;5.4;0;0.5;0.3;0.8;0;0.72;288;27;1.1;31;208;0.8;0;0;0;0
Chapon, viande et peau crues;195;19.9;0;12.8;63.2;0;0;0;1.5;;;75;0.14;58;11;1.1;21;217;1.2;2;;0.3;2
Chapon, viande et peau rôties/cuites au four;221;29;0;11.7;58.7;;0;0;3.3;4.8;2.5;86;0.12;49;14;1.5;24;255;1.7;0;;;
Charcuterie (aliment moyen);241;18.6;1.9;17.5;58.8;0.7;0.3;0;6.7;7.4;2.1;78;2.22;889;16;2.1;21;351;2.2;;0.5;;
Charlotte aux fruits;200;5.2;28.2;6.6;55.7;21.7;2.8;0.1;3.3;2.1;0.8;74;0.04;15;38;0.8;19;138;0.5;8;0.2;1.8;
Chausson aux pommes;360;4.2;42.2;18.7;33.6;11.2;3.1;0;10.3;4.5;1.2;46;0.87;340;39;0.8;10;106;0.3;5;0.3;;
Chayote ou christophine ou chouchou, bouillie/cuite à l'eau;22;0.6;2.3;0.5;93.4;;2.8;0;0.1;;;0;0;1;13;0.2;12;173;0.3;8;0;;
Chayote ou christophine ou chouchou, chair sans peau, sans noyau, cuite à la vapeur, prélevée à La Réunion (Sechium edule);21;0.6;3.5;0;93.4;2.8;1.4;0;0;0;0;;0.02;7;14;0.5;8;170;0.1;0;;0;2
Chayote ou christophine ou chouchou, crue;19;0.8;2.8;0.1;94.2;1.7;1.7;0;0;0;0.1;0;0.01;2;17;0.3;12;125;0.7;8;0;0.1;4
Cheddar;399;24.7;1.2;32.6;36.4;0.1;0;0;20.1;7.3;0.8;103;1.77;707;739;0;28;80;3.8;0;0;1.3;3
Cheeseburger, de restauration rapide;290;13.7;22.3;15.8;44.9;3.9;1.4;0;4.9;7.1;2;39;1.23;491;88;1.4;23;210;2.4;0;0;1.2;12
Cheeseburger, préemballé;265;13.6;22.7;13;;4.5;1.5;0;5.2;;;;1.21;380;;;;;;;;;
Cheesecake, préemballé;337;5.4;34.1;19.7;39.2;21.3;0.7;0;11.4;4.7;1.1;86;0.44;174;55;0.3;12;110;0.4;0;0;0.9;3
Cheval, entrecôte crue;118;22.1;0;3.3;;0;0;0;1.1;1;0.6;;;;;2.8;;;2.5;;;;
Cheval, entrecôte grillée/poêlée;169;28.2;0;6.2;64.4;0;0;0;2;2;1;;;;;3.4;;;3.2;;;;
Cheval, faux-filet cru;121;22.2;0;3.6;;0;0;0;1.2;1.2;0.6;;;;;2.5;;;1.9;;;;
Cheval, faux-filet grillé/poêlé;163;26.6;0;6.3;65.5;0;0;0;2.1;2.3;1;;;;;3.3;;;2.2;;;;
Cheval, faux-filet rôti/cuit au four;173;28.3;0;6.7;63.2;0;0;0;2.2;2.4;1;;;;;3.3;;;2.4;;;;
Cheval, steak ou bifteck cru;129;21.4;0.4;4.6;72.6;0;0;0;1.4;1.6;0.7;52;0.13;53;6;3.8;24;360;2.9;1;;;
Cheval, tende de tranche crue;106;22.7;0;1.7;;0;0;0;0.5;0.4;0.4;;;;;3.1;;;2.3;;;;
Cheval, tende de tranche grillée/poêlée;135;27.9;0;2.6;68.7;0;0;0;0.8;0.7;0.5;;;;;4;;;3.3;;;;
Cheval, tende de tranche rôtie/cuite au four;144;29.7;0;2.8;66.6;0;0;0;0.8;0.7;0.6;;;;;4;;;3.5;;;;
Cheval, viande crue;132;20.2;0.5;5.5;72.6;0;0;0;2;2.2;1.3;63;0.14;56;9;3.8;24;321;3.5;1;0.5;0.2;0
Cheval, viande rôtie/cuite au four;138;28;0;2.9;68.6;0;0;0;2.4;0.3;0.2;84;0.1;40;5;3.4;28;333;3.1;0;0;1.1;
Chevreau, viande crue;103;20.6;0;2.3;75.8;0;0;0;0.7;1;0.2;57;0.21;82;13;2.8;;385;4;0;;;
Chevreau, viande cuite;136;27.1;0;3;68.2;0;0;0;0.9;1.4;0.2;75;0.22;86;17;3.7;;405;5.3;0;0;0.3;1
Chevreuil, viande crue;110;23;0;2;;0;0;0;1;;;;0.05;21;5;3.4;;;;;;;
Chevreuil, viande rôtie/cuite au four;174;32.6;0;4.8;61;0;0;0;1.2;0.9;0.6;112;0.17;70;18;6.1;28;348;3.3;0;;;2
Chevrot (fromage de chèvre);263;17.2;1.4;21.1;59.1;0.5;0;0;14.3;4.5;0.7;73;1.02;407;93;0.2;12;;0.3;;0;0.3;
Chewing-gum, sans précision sur la teneur en sucres (aliment moyen);263;0.2;79.9;0.4;3.7;25.4;2.7;0;0.2;0;0.1;0;0.02;7;2330;6.8;208;47;0.1;0;0;0.5;0
Chewing-gum, sans sucres;206;0.2;76;0.2;4.3;0.1;1.9;0;0.2;0;0.1;0;0.03;10;3700;5.2;130;73;0.1;0;0;0.2;0
Chewing-gum, sucré;360;0.2;86.4;0.7;2.6;68.1;4;0;0.3;0.1;0.1;0;0;0;18;9.5;340;4;0.1;0;0;1;0
Chia, graine, séchée;454;16.5;7.7;30.7;5.8;;34.4;0;3.3;2.3;23.7;0;0.04;16;631;7.7;335;407;4.6;2;;0.5;
Chicorée et café, instantané, sans sucres ajoutés, prête à boire (reconstituée avec de l'eau);28;0.6;6.1;0;92.2;0.4;0.6;0;;;;;0.02;9;11;0.2;35;160;0;0;0;0;0
Chicorée et café, instantané, sans sucres ajoutés, prête à boire (reconstituée avec du lait demi-écrémé);54;3.7;5.9;1.6;87;5;0.5;0;1;0.5;0.1;4;0.13;52;117;0.4;13;162;0.5;;0;;
Chicorée et café, poudre soluble;332;9.3;66.9;0.3;4.1;;12;0;0.1;0;0.1;0;0.72;289;103;4.8;213;3400;0.4;0;0;;
Chicorée rouge, crue;19;1.4;1.6;0.1;94;1.6;3;0;0;0;0.1;0;0.02;7;36;0.3;;180;0.2;10;0;;
Chicorée verte, crue;16;1.9;0.5;0.5;91.2;0.5;1;0;0.1;0;0.2;0;0.04;16;82;4.2;17;498;0.3;46;0;;
Chicorée, instantanée, sans sucres ajoutés, prête à boire (reconstituée avec du lait demi-écrémé);94;0;7.1;7.1;;;0.6;0;;;;;0.13;51;;;;;;;;;
Chicorée, poudre soluble;323;3.3;57.2;2.5;2.7;21.7;29.2;0;0.8;0.2;1.5;0;0.39;156;109;5.5;65;;0;0;0;;
Chili con carne, préemballé;118;7.1;13;3.4;74.2;2.6;3.6;0;1.1;1.4;0.4;15;0.93;371;33;1.6;27;282;1.2;2;0;;5
Chinchard gras, cru;147;19.6;0;7.7;71.7;0;0;0;1.8;2.6;2.1;45;0.14;55;6;0.8;32;382;0.4;;48.5;0.5;
Chinchard maigre, cru;97;18.7;0;2.4;77.4;0;0;0;0.7;0.8;0.8;50;0.16;62;20;1;32;386;0.4;;41.2;0.6;
Chinchard, cru;116;19;0;4.4;78;0;0;0;2.3;1.6;;47;;;92;;69;986;1.6;;;;
Chipolata crue;253;15.8;1;20.6;62.2;0.3;0.4;0;7.6;8.8;2.2;56;1.58;722;0;0.5;17;404;1.8;;0.2;;
Chipolata cuite;283;18.8;0.8;22.4;55.4;0.4;0;0;8.3;9.9;3.2;75;2.15;859;19;0.8;23;370;2;11;0.5;0.4;
Chips de maïs ou tortilla chips, aromatisé;499;6.5;59.1;25.4;2.6;2.8;4.2;0;10.4;10;3.2;;1.49;590;134;1.4;87;259;1.4;0;0;;1
Chips de maïs ou tortilla chips, nature;488;6.1;62.6;22.5;2.6;1.1;4.3;0;7.5;5.2;9.8;0;0.88;350;106;1.5;84;182;1.4;0;0;;21
Chips de pommes de terre nature ou aromatisées;532;6;51;32.7;1.4;1.5;4.7;0;2.9;24.2;2.1;0;1.35;652;27;1.2;66;1300;0.8;8;0;12.3;5
Chips de pommes de terre nature ou aromatisées, allégées en matière grasse (et assimilés );481;6.6;61.4;22.1;1.3;1.4;4.8;0;2;18.4;1.8;1;1.08;487;56;1.2;67;1300;0.9;;;3.3;3
Chips de pommes de terre nature ou aromatisées, sans sel ajouté;503;6.2;47.6;30.8;;0.8;5;0;2.9;;;;0.03;;;;;;;;;;
Chips de pommes de terre nature ou aromatisées, à l'ancienne;551;5.6;46.7;36.9;2;1;4.7;0;3.2;27.2;2.5;1;1.41;702;21;1;55;1100;0.6;5;0;15.3;5
Chips, beignet ou pétale à la crevette;508;3.1;63.7;26.6;3.5;7.1;1;0;2.4;9.4;14.8;13;1.53;610;46;1.4;16;42;0;;0;5.8;
Chocolat au lait aux céréales croustillantes, tablette;515;7.2;60.6;26.6;1.5;50.8;2.6;0;16.7;8.6;0.8;23;0.52;205;166;2.6;48;370;2.3;1;0;0.5;6
Chocolat au lait aux fruits secs (noisettes, amandes, raisins, praline), tablette;559;8.4;48.7;35.9;1.1;43.6;3.5;0;17;17;1.9;18;0.25;101;187;1.4;61;617;1;0;0;6.2;0
Chocolat au lait fourré au praliné, tablette;559;7.3;52.9;34.9;0.6;49.9;2.5;0;16.4;11.6;2;14;0.2;81;150;3.2;70;420;1.2;0;0;3.2;3
Chocolat au lait sans sucres ajoutés, avec édulcorants, tablette;487;5.8;54.2;34.6;;11.3;2;0;21.2;;;;0.34;135;130;;;;;;;;
Chocolat au lait, tablette;550;7.5;58.9;30.8;0.4;56.3;2.9;0;18.7;9.5;1;22;0.2;78;220;3.6;59;510;1.1;2;1.5;0.5;6
Chocolat blanc aux fruits secs (noisettes, amandes, raisins, praliné) , tablette;579;7.6;48;39.1;0.5;45.1;2.4;0;21.8;15.6;1.8;;0.29;115;230;;;;;;;;
Chocolat blanc, tablette;563;6.2;57.1;34.2;0.8;56;1;0;21.3;10;1.1;23;0.22;88;281;0.2;26;350;0.9;0;0;;
Chocolat chaud, boisson instantanée, sucrée, enrichie en vitamines, prête à boire (reconstituée avec du lait demi-écrémé);71;4.1;9.9;1.7;83.2;;0;0;1;0.4;;;;;;;;;;;;;
Chocolat chaud, boisson instantanée, sucrée, prête à boire (reconstituée avec du lait demi-écrémé);66;3.8;9.5;1.4;84.7;8.7;0;0;0.8;0.5;0.1;7;0.12;46;97;0.9;28;239;0.5;0;0.1;0;
Chocolat noir 40% de cacao et plus, à pâtisser, tablette;546;6.4;51.4;33.1;0.9;41.6;8.8;0;22;10.1;1;2;0.01;5;46;4.3;130;300;1.3;0;0;;
Chocolat noir 50 % de cacao environ, tablette;521;6;53;29.6;0.7;46.3;8.3;0;19;9.4;0.9;1;0.04;10;40;3.5;100;490;2;0;0;0.7;0
Chocolat noir 70 % de cacao environ, de dégustation, tablette;591;10.4;26.9;46.3;0.9;17.9;12.8;0;28.7;14;1.5;6;0.02;8;62;11;200;750;3;0;2.2;0.7;7
Chocolat noir aux fruits (orange, framboise, poire), tablette;539;6.8;45.3;34.4;1.2;35.7;10.3;0;22.5;10.7;1.2;2;0.08;31;76;4;102;;;0;;;
Chocolat noir aux fruits secs (noisettes, amandes, raisins, praline), tablette;567;8.7;40.7;39;0.9;38.2;8.4;0;17.5;15.8;2.1;1;0.03;12;64;8.7;140;510;2;0;1.1;5;5
Chocolat noir fourrage confiseur à la menthe;445;2.9;70.2;16;6.2;69;4;0;11;2.5;2.5;3;0;0;14;3;48;150;0.7;0;;0.3;0
Chocolat noir fourré praliné, tablette;559;6.4;52.4;34.8;0.5;48.8;5.1;0;16.9;14.3;2.1;8;0.04;14;70;6.1;110;400;1.7;0;0;4.2;2
Chocolat noir sans sucres ajoutés, avec édulcorants, en tablette;525;8.5;34.1;42.3;;2;10.2;0;26.6;;;;0.01;2;46;22.8;152;793;2.5;;;;
Chocolat, tablette (aliment moyen);552;7.6;50.4;34.2;0.7;45.2;6;0;20.3;10.9;1.3;13;0.13;52;142;5;93;519;1.6;1;1.1;1.3;5
Chop suey (porc ou poulet, légumes), préemballé;78;5;7.8;3;;;0;0;;;;;;;;;;;;;;;
Chorizo;425;23.5;1.2;36.1;34;1.2;0.9;0;14.3;16.3;;;4.24;1690;;;;;;;;;
Chorizo supérieur, doux ou fort, type charcuterie en tranches;320;22.6;1.5;23.9;43.6;1.5;0.3;0;8.8;10.2;3.8;75;4.3;1720;28;1.4;30;650;2.7;;0.7;1.6;
Chorizo supérieur, doux ou fort, type saucisse sèche;474;20.9;1.9;41.9;28;1.9;0.5;0;16;18.1;5.8;111;3.91;1560;24;1.8;27;490;2;;0.8;2.2;
Chou blanc, bouilli/cuit à l'eau;21;1;3.2;0;92.9;2.8;2.7;0;0;0;0;;0.02;7;42;0.2;6;120;0.1;13;;0.6;13
Chou blanc, cru;35;1.4;4.6;0.6;90;4.2;3.5;0;0.3;0.2;0.1;0;0.03;13;59;0.3;11;240;0.2;9;0;0;10
Chou chinois pak choï ou pak choy (feuilles vertes ressemblant à des blettes), cru;15;1.5;1.2;0.2;95.3;1.2;1;0;0;0;0.1;0;0.16;65;105;0.8;19;252;0.2;45;0;0.1;46
Chou chinois pak choï ou pak choy (feuilles vertes ressemblant à des blettes), cuit;13;1.6;0.8;0.2;95.6;0.8;1;0;0;0;0.1;0;0.09;34;93;1;11;371;0.2;26;0;0.1;34
Chou chinois pé-tsaï, cru;16;1.2;2.1;0.2;95.2;0.8;0.7;0;0;0;0.1;0;0.02;9;30;0.3;13;238;0.1;21;0;0.1;80
Chou chinois pé-tsaï, sauté/poêlé;19;1.1;2.8;0;94.2;2.7;1.6;0;0;0;0;;0.04;17;54;0.3;10;285;0;11;0;0.2;10
Chou de Bruxelles, appertisé, égoutté;38;2.5;4.1;0.5;88.9;2.5;3.3;0;0.1;0.1;0.4;0;0.57;222;26;0.7;12;252;0.2;18;0;;
Chou de Bruxelles, bouilli/cuit à l'eau;44;3.2;5.4;0;85.5;4.1;4.8;0;0;0;0;;0.02;9;35;0.5;19;410;0.3;55;;0.4;62
Chou de Bruxelles, cru;44;3.4;4.6;0.3;86;2.2;3.8;0;0.1;0;0.1;0;0.06;25;42;1.4;23;389;0.4;85;0;0.9;177
Chou de Bruxelles, surgelé, cru;45;3.8;4.7;0.4;87.1;2.4;3.8;0;0.1;0;0.2;0;0.03;10;26;0.9;20;370;0.3;74;0;0.3;250
Chou farci, préemballé;95;5.3;2;6.6;81.2;2;3.1;0;;;;;0.87;350;145;;41;;0.8;;;;
Chou frisé, cru;50;4.3;4.2;0.9;84;2.3;3.6;0;0.1;0.1;0.3;0;0.1;38;150;1.5;47;491;0.6;120;0;1.5;705
Chou frisé, cuit;30;1.9;3.6;0.4;91.2;1.2;2;0;0.1;0;0.2;0;0.06;23;72;0.9;18;228;0.2;41;0;0.8;817
Chou kale, cru;35;2.9;0.3;1.5;89.6;0.3;4.1;0;0.2;0.1;0.7;0;0.13;53;254;1.6;33;348;0.4;93;0;0.7;390
Chou romanesco ou brocoli à pomme, cru;30;3;2.2;0.3;89.8;2.2;3.2;0;0;0;0.1;0;0.06;23;33;0.7;20;300;0.6;88;0;0;20
Chou romanesco ou brocoli à pomme, cuit;34;3;2;0.8;91.5;1.6;4.3;0;0.3;0.2;0.3;;0;0;32;0.5;13;260;0.3;15;0;0.7;12
Chou rouge, bouilli/cuit à l'eau;25;1.5;3.3;0.1;90.8;3.3;2.6;0;0;0;0;0;0.07;28;55;0.7;12;262;0.1;34;0;0.1;48
Chou rouge, cru;26;1.1;4.3;0;90.7;3.9;2.8;0;0;0;0;0;0.04;14;36;0.2;10;260;0.1;19;0;0;6
Chou rouge, cuit (aliment moyen);32;1.3;5.1;0.1;89.5;4.2;2.9;0;0;0;0;;0.04;17;46;0.4;13;253;0.1;28;;0.1;12
Chou rouge, cuit à l'étouffée;34;1.2;5.7;0;89.1;4.5;3;0;0;0;0;;0.03;13;44;0.3;13;250;0.1;26;;0;1
Chou vert, bouilli/cuit à l'eau;19;1.6;1.8;0;92.7;1.4;3.3;0;0;0;0;;0.01;5;48;0.3;7;130;0.1;12;;0;10
Chou vert, cru;24;1.4;2.7;0.1;92.1;2.7;2.5;0;0;0;0.1;0;0.05;20;42;0.5;18;223;0.2;40;0;0.2;72
Chou vert, cuit;24;1;3;0.5;93.9;2.8;2.4;0;0.1;0;0;0;0.1;39;70;0.3;15;190;0.2;27;0;0.1;109
Chou à la crème chantilly, Saint-honoré;337;4.6;22.9;25;44.3;8.9;1;0;13.6;5.8;1.1;122;0.37;149;72;0;9;108;0;;0;1.4;
Chou à la crème pâtissière;225;4.3;34.9;7.3;51.7;10.7;1;0;3.4;2;0.5;63;0.25;100;72;0;10;100;0;;0;0.8;
Chou à la crème, sans précision (chantilly ou pâtissière);325;4.5;25.1;22.9;46.4;16.7;0;0;14.5;5.9;0.9;189;0.28;110;31;0.7;;360;0.1;0;;;
Chou-fleur, bouilli/cuit à l'eau;21;1.6;1.6;0.5;93.7;0;2;0;0.1;0;0.2;0;0;0;19;0.3;13;238;0.2;10;0;0.1;14
Chou-fleur, cru;25;1.8;2.1;0.7;92.9;1.7;2.2;0;0.2;0.1;0.2;0;0.01;6;23;0.3;10;270;0.2;48;0;0;3
Chou-fleur, cuit à la vapeur;30;2.6;3.4;0.3;91.1;2.4;1.8;0;0.1;0.1;0.1;;0.01;5;26;0.4;12;300;0.3;21;;0;8
Chou-fleur, surgelé, cru;25;2;2.5;0.3;92.5;2.2;2.3;0;0;0;0.1;0;0.06;24;22;0.5;12;193;0.2;49;0;0.1;15
Chou-rave, bouilli/cuit à l'eau;28;1.8;4.4;0.1;90.3;2.8;1.1;0;0;0;0.1;0;0.05;21;25;0.4;19;340;0.3;54;0;0.5;0
Chou-rave, cru;25;1.7;2.4;0.1;91;2.4;3.6;0;0;0;0;0;0.05;20;24;0.4;19;350;0;62;0;0.5;0
Choucroute cuisinée aux lardons, sans garniture, égouttée, cuite;76;1.4;0;6.6;85.6;0;4.5;0;2;3.1;1.1;8;1.26;505;43;0.3;7;83;0.1;17;0;0.4;31
Choucroute garnie, préemballée;109;5.1;2.8;8.1;82.4;0.7;2.7;0;3.2;3.5;1;35;1.39;552;27;0.8;18;98;0.8;9;0;;
Chouquette;408;9.1;40.6;22.9;24.4;18.4;1.5;0;11;7.2;2.1;211;1.06;422;55;1.7;15;122;0.8;0;0.8;2.6;3
Châtaigne ou marron, appertisé;145;2;28.8;1.4;62.7;3.9;4;0;0.4;;;0;0.13;52;21;0;24;359;;;;0;
Châtaigne, bouillie/cuite à l'eau;123;2;23;1.4;68.2;0;4.5;0;0.3;0.5;0.6;0;0.07;27;46;1.7;54;715;0.2;27;0;;
Châtaigne, crue;189;2;36.8;1.8;50.3;7.9;8.1;0;0.3;0.6;0.7;0;0.01;2;23;1;31;501;0.5;42;0;0.5;
Châtaigne, grillée;211;3.3;41.1;1.7;44.4;11.3;7.1;0;0.3;0.3;0.6;0;0;0;28;1.1;46;627;0.7;28;0;0;1
Ciboule ou ciboulette, fraîche;31;2.5;2.9;0.5;90.2;2.1;2.5;0;0.1;0.1;0.2;0;0.02;10;82;1.5;31;286;0.5;38;0;0.4;210
Cidre (aliment moyen);36;0.1;3.7;0;93.4;3.2;0;3.2;0;0;0;0;0.01;4;8;0.6;3;100;0;10;;;
Cidre aromatisé aux fruits;38;0.2;7.1;0;92;6.6;0;1.4;0;0;0;0;0.01;3;16;0.1;4;110;0;0;;;0
Cidre bouché demi-sec;44;0.2;4.4;0;93.7;3.7;0;3.7;0;0;0;0;0.01;3;17;0.2;3;120;0;0;;;0
Cidre brut;36;0;2.6;0;93.9;2.2;0;3.7;0;0;0;0;0.01;4;3;0.8;3;96;0;14;;;
Cidre doux;39;0.2;6.4;0;91.9;5.8;0;1.9;0;0;0;0;0.01;4;17;0.1;4;110;0;0;;;0
Cidre traditionnel;32;0;1.9;0;94.2;1.6;0;3.6;0;0;0;0;0.01;5;9;0.7;3;96;0;14;;;
Citron givré ou orange givrée (sorbet);133;0.1;29.1;1.8;;24.4;0;0;0;;;;0.03;14;;;;;;;;;
Citron vert ou lime, chair sans peau, sans pépins, cru;39;1.1;3.1;0;86.3;2.1;4.3;0;0;0;0;0;0.01;6;57;0.2;14;190;0.1;29;0;0.5;0
Citron, chair sans peau, sans pépins, cru;24;0.2;1.6;0;91.3;0.8;0;0;0;0;0;0;0;0;11;0.1;8;140;0.3;45;0;0;0
Citronnade, boisson plate au citron (teneur en fruits >= 10% et < 50%), sucrée;23;0;5.8;0;;5.6;0.2;0;0;0;0;;0.01;;;;;;;6;;;
Citrouille, chair sans peau, crue;30;1;5.8;0.1;91.6;2.8;0.5;0;0.1;0;0;0;0;1;21;0.8;12;340;0.3;9;0;1.1;1
Clafoutis aux fruits, rayon frais;198;5.2;29.4;6.4;58.5;22.1;1.5;0;4;2;0.4;68;0.19;77;84;0.6;15;182;0.4;0;0;;
Clam, praire ou palourde, bouilli/cuit à l'eau;99;16.2;5.3;1.5;74.1;0;0;0;0.1;0.1;0.4;50;1.56;625;72;9.7;13;432;2;22;0;;
Clam, praire ou palourde, cru;80;11.5;2.7;2.6;81.1;0;0;0;0.2;0.2;0.5;40;0.82;329;46;7.8;19;180;1;13;0;0.7;0
Clou de girofle;335;6;31.6;13;9.9;2.4;33.9;0;4;1.4;3.6;0;0.69;277;632;11.8;259;1020;2.3;0;0;8.8;142
Clémentine ou mandarine, chair sans peau, sans pépins, crue;46;0.8;9.2;0;87;8.6;1.7;0;0;0;0;0;0;0;23;0.1;9;140;0.1;49;0;0.2;0
Cocktail ou boisson apéritive sans alcool à base de jus de fruits et de sirop;46;0.4;10.9;0;86.4;10.8;0.4;0;;0;0;0;0.01;2;13;0.1;8;132;0;28;0;;
Cocktail ou boisson apéritive sans alcool à base de jus de fruits sans sirop;43;0;10.7;0;;9.8;0.1;0;0;0;0;;0.02;2;;;;;;12;;;
Cocktail type punch, 16% alcool, préemballé;159;0.6;17.8;0;;17.8;0;12.1;0;0;0;0;0.04;17;13;0.1;3;43;0.3;1;;0;
Cocktail à base de rhum;121;0;7.7;2.2;82.7;7.7;0.3;9.9;1.6;0.1;0;0;0.01;6;8;0.2;8;71;0.1;5;;0;0
Cocktail à base de whisky;166;0;15.8;0;69.2;15.8;0;14.6;0;0;0;0;0.12;47;46;0.1;3;4;0;0;;0;0
Coeur de palmier, appertisé, égoutté;42;2.5;5.5;0.6;90.2;1.5;2.2;0;0.1;0.1;0.2;0;0.81;324;58;3.1;38;177;1.1;8;0;;
Coeur, agneau, cru;118;16.5;0.2;5.7;76.7;0.2;0;0;2.2;1.6;0.6;135;0.22;89;6;4.6;17;316;1.9;5;0.5;;
Coeur, agneau, cuit;179;25;1.9;7.9;64.2;;0;0;3.1;2.2;0.8;249;0.16;63;14;5.5;24;188;3.7;7;;;
Coeur, boeuf, cru;103;18.5;0.6;3;79;0;0;0;0.7;0.6;0.6;124;0.2;82;7;5.1;21;287;1.5;2;0.9;0.2;0
Coeur, boeuf, cuit;133;23;0;4.5;;0;0;0;1.8;0.9;0.4;142;0.15;59;5;6.7;21;219;2.3;;0.1;0.3;0
Coeur, dinde, cru;135;16.7;0.4;7.4;74.5;0;0;0;1.9;2;2.1;225;0.32;129;18;3.7;21;179;3.2;3;0.4;0.3;0
Coeur, dinde, cuit;167;24.9;0;7.5;67.2;0;0;0;1.9;1.7;1.8;359;0.35;140;21;7;28;203;4.6;;0;0.1;0
Coeur, porc, cru;114;17.3;1.3;4.4;76.2;0;0;0;1.2;1;1.1;131;0.14;56;5;4.7;19;294;2.8;5;0.7;0.6;0
Coeur, poulet, cru;149;15.6;0.7;9.3;73.6;;0;0;2.7;2.4;2.7;136;0.19;74;12;6;15;176;6.6;3;;;
Coeur, poulet, cuit;177;26.4;0.1;7.9;64.9;;0;0;2.3;2;2.3;242;0.12;48;19;9;20;132;7.3;2;;;
Coeur, veau, cru;105;17.2;0.1;4;77.7;;0;0;1.1;0.8;1.1;104;0.19;77;5;4.2;18;261;1.5;8;1;0.8;0
Coing, cru;59;0.4;12.5;0.1;83.8;6.3;1.9;0;0;0;0.1;0;0.01;4;11;0.7;8;197;0;15;0;;
Cola, sans précision sur la teneur en sucres et édulcorants (aliment moyen);28;0;6.9;0;93.3;6.8;0;0;0;0;0;0;0.01;8;2;0.1;2;3;0;0;0;0;0
Cola, sans sucres ajoutés, avec édulcorants;1;0;0.2;0;99.7;0;0;0;0;0;0;0;0.01;10;2;0.1;2;6;0;0;0;0;0
Cola, sans sucres ajoutés, avec édulcorants, sans caféine;0;0.1;0.1;0.1;99.7;0.1;0;0;0;0;0;0;0.01;7;3;0;0;7;0;0;0;0;0
Cola, sucré;40;0;10;0;90.3;10;0;0;0;0;0;0;0.01;7;2;0.1;2;2;0;0;0;0;0
Cola, sucré, avec édulcorants;24;0;6.1;0;95;6;0.2;0;0;0;0;0;0.01;4;0;0;0;10;0;0;0;;
Cola, sucré, sans caféine;41;0.1;10.2;0.1;89.6;10.2;0;0;0;0;0;0;0;10;2;0;0;3;0;0;0;0;0
Compote d'abricot, préemballée;103;0.7;24.1;0.1;67.5;23.3;1.5;0;0;;;0;0.02;2;;;;;;11;;;
Compote de pomme, allégée en sucres, rayon ambiant;64;0.2;15.1;0.1;82.9;14.3;1.3;0;0.1;0;0;0;0;0;4;0.1;4;120;0;8;0;0.3;0
Compote de pomme, préemballée;107;0.2;25.8;0.2;72.9;22.6;1.5;0;0;0;0.1;0;0.03;0;4;0.1;5;104;0;14;0;0.2;1
Compote de pomme, sans précision sur la teneur en sucres ni sur le rayon (aliment moyen);94;0.2;22.4;0.2;76.1;20;1.5;0;0;0;0;0;0.02;0;4;0.1;5;109;0;12;0;0.2;1
Compote de pêche, préemballée;106;0.6;24.9;0.1;;24.3;1.6;0;0;;;0;0.02;2;;;;;;36;;;
Compote de rhubarbe, préemballée;111;0.6;25.8;0.1;;24.4;2.4;0;0;;;0;0.03;2;;;;;;;;;
Compote ou assimilé, tout type de fruits, sans précision sur la teneur en sucres (allégée en sucres ou non, sans sucres ajoutés…) ni sur le rayon (aliment moyen);80;0.3;19.1;0.2;78.9;17.2;1.6;0;0;0;0;0;0.01;2;7;0.1;5;128;0;19;0;0.4;1
Compote, autres fruits, préemballée;101;0.2;23.9;0.1;73.1;23.1;2;0;0;0;0;0;0;0;18;0.1;6;150;0.1;42;0;0.9;2
Compote, tout type de fruits autres que pomme seule, allégée en sucres, préemballée, rayon ambiant;66;0.2;15.4;0.2;82.9;14.6;1.6;0;0.1;;;0;0;0;6;0.1;6;140;0;12;0;0.5;0
Compote, tout type de fruits, allégée en sucres, préemballée, rayon frais;64;0.2;14.7;0.1;83.9;14.1;1.9;0;0;0;0;0;0;4;5;0.1;5;120;0;10;;0.4;
Comté;413;27.8;0;33.8;33.2;0;0;0;21.7;10.2;2;115;0.84;403;907;0.5;44;116;3.8;;;;
Concombre, chair et peau, cru;17;0.7;2.9;0.1;95.2;1.7;0.5;0;0;0;0;0;0.01;5;19;0.1;14;157;0.1;3;0;0;16
Concombre, chair sans peau, cru;11;0.6;2.2;0;96.3;1.8;0.8;0;0;0;0;0;0;0;16;0.1;9;140;0.1;4;0;0;3
Confiserie au chocolat dragéifiée;505;5.5;64.9;24.3;2;57.4;2;0;15;7.8;1.1;12;0.28;113;164;12.5;41;112;1;1;0.5;5.7;
Confit de canard, appertisé;273;25.7;0.1;18.8;49.7;0.1;0.4;0;7.3;9.6;1.9;132;1.44;568;5;2.7;19;241;5.7;0;1.8;0.5;
Confit de canard, viande (cuisse), sans peau, appertisé, réchauffé;195;32;0;7.4;58;;0;0;2.3;3.6;1.1;112;1.89;757;13;2.3;17;300;5.5;0;1.1;0.6;0
Confit de foie de porc;320;15.4;1.3;28.1;;1;0.5;0;10.4;;;;1.61;605;;;;;;;;;
Confit de foie de volaille;361;13.7;6.2;31;46.7;0.4;1;0;11;;;;1.46;575;;;;;;;;;
Confiture d'abricot (extra ou classique);246;0.2;59.7;0.3;39.2;56.8;1.1;0;0;0.1;0;0;0.01;5;9;0.1;4;110;0.1;6;0;0.7;0
Confiture d'abricot, allégée en sucres;167;0.4;40.5;0.1;55.2;39.5;1.3;0;0;0;;0;0.03;4;12;0;6;90;0;0;;;
Confiture de cerise (extra ou classique);238;0.5;58.1;0.2;39.5;57.5;1.1;0;0;;;0;0.01;7;12;0.2;7;110;0;20;;;1
Confiture de figue (extra ou classique);243;0.6;59.1;0.2;38;56.8;1.3;0;0;;;0;0.01;7;;;;;;;;;
Confiture de fraise (extra ou classique);248;0.2;60.5;0.5;38.4;60.1;0.7;0;0.1;0.1;0.1;0;0.02;7;9;0.2;6;77;0;11;;0.3;0
Confiture de fraise, allégée en sucres;166;0.3;40.3;0.1;54.3;39.6;1.4;0;0;0;;0;0.02;7;12;0;8;62;0;0;;;
Confiture de framboise (extra ou classique);232;0.6;55.2;0.2;39.9;55.2;2.7;0;0.1;;;0;0.01;5;10;0.3;10;100;0.1;3;;;2
Confiture de framboise, allégée en sucres;167;0.7;39.2;0.1;;37.9;3;0;0;;;0;0.02;6;;;;;;;;;
Confiture de lait;340;6.8;61.7;7.3;25.4;49.7;0;0;4.5;2.1;0.4;29;0.32;129;251;0.2;22;350;0.8;3;0.2;0.2;
Confiture de myrtille (extra ou classique);245;0.2;58.9;0.4;37.8;58.9;2.1;0;0;;;0;0;0;9;0.1;3;35;0.1;0;0;0.5;0
Confiture de mûre (extra ou classique);245;0.4;58.3;0.6;38.5;56.9;1.3;0;0.3;0.1;0.1;0;0.01;3;16;0.4;12;94;0;6;0;0.9;0
Confiture de prune, par ex. mirabelle, quetsche, reine-claude (extra ou classique);240;0.3;58.9;0.1;39.3;58;1.3;0;0;;;0;0.01;16;;;;;;;;;
Confiture de pêche (extra ou classique);242;0.3;59.5;0.1;;57.4;1.2;0;0;;0;0;0.01;15;;;;;;;;;
Confiture de rhubarbe (extra ou classique);239;0.3;58.6;0.1;;57.7;1.5;0;0;;;0;0.01;2;;;;;;;;;
Confiture ou marmelade ou gelée, tout type de fruits, non allégée en sucres (aliment moyen);244;0.3;59.3;0.3;38.7;57.7;1.3;0;0.1;;0;0;0.01;7;;;;;;16;;;
Confiture ou marmelade, tout type de fruits, sans précision sur la teneur en sucres (aliment moyen);235;0.4;57.1;0.3;40.5;55.7;1.3;0;0.1;;0;0;0.01;7;12;0.2;6;89;0.1;15;;;
Confiture, autres fruits ou mélange de fruits (extra ou classique);244;0.4;59.8;0.1;38.4;57.3;1.5;0;0.1;;0;0;0.02;2;;;;;;39;;;
Confiture, autres fruits ou mélange de fruits, allégée en sucres (extra ou classique);162;0.8;38;0.2;58.2;38;1.8;0;0;;;0;0.02;9;13;0.2;7;110;0.1;10;0;0.5;1
Congre ou congre commun, cru;127;18.3;3.1;4.6;73.2;0;0;0;;;;78;0.13;50;71;1.3;20;240;0.9;0;0;;
Cookie au chocolat et aux fruits à coque (noisettes, amandes, noix de pécan…), préemballé;507;6.8;57;27.1;3.7;30.5;4;0;11.2;12.3;3.6;;0.77;224;31;2.1;57;83;1.2;;;;
Cookie au chocolat, préemballé;493;6.4;61;23.8;2.8;31.4;4.3;0;11.4;9.2;2.1;15;0.86;345;39;6.1;55;258;0.9;0;0;3.5;4
Cookie aux cranberries et au chocolat blanc, préemballé;488;4.8;65.9;22.4;;41;2.1;0;10.9;;;;1.2;;;;;;;;;;
Cookie aux pépites de chocolat et à la noix de coco, préemballé;519;5.9;54.5;29.8;2.9;28.3;4.8;0;16.3;8.3;0;;0.83;;;;;;;;;;
Coppa;284;25;1;20;;0.5;0;0;6.8;5.9;;;5.3;1800;;;;;;;;;
Coq au vin;133;13;4;7;;1;1;0;1;;;65;0.75;300;14;1.3;16;145;0.2;2;0;;
Coque, cuite;87;13.6;5.6;1.1;77.6;0;0;0;0.3;0.1;0.3;51;0.96;384;208;14;63;139;1.4;0;0;1.9;0
Coquille Saint-Jacques, noix et corail, crue;83;17;0.8;1.3;79.3;0;0;0;0.2;0.1;0.4;42;0.48;191;220;1.2;51;388;2.9;0;0;1.2;0
Coquille Saint-Jacques, noix et corail, cuite;110;20.2;3.2;1.8;73;0;0;0;0.3;0.1;0.7;44;0.46;183;17;1.4;63;348;2.9;0;0;0;0
Coquille Saint-Jacques, noix, crue;84;17.9;1.1;0.8;78.7;0;0;0;0.1;0;0.2;38;0.34;137;12;0.6;44;392;1.6;;0;1;
Corb, cru;87;20;0;0.8;78;0;0;0;;;;;;;74;;61;527;2.1;;;;
Cordon bleu de volaille, préemballé;226;14;14.6;12.2;54.1;2.2;0.8;0;3.2;4.2;3.2;38;1.73;683;61;0.7;38;336;1.2;0;0;2.4;
Coriandre, fraiche;22;2.1;0.9;0.5;92.2;0.9;2.8;0;0;0.3;0;0;0.12;46;67;1.8;26;521;0.5;27;0;2.5;310
Coriandre, graine;345;12.4;13;17.8;8.9;;41.9;0;1;13.6;1.8;0;0.09;35;709;16.3;330;1270;4.7;21;0;;
Corne de gazelle (pâtisserie orientale aux amandes en forme de croissant recouverte de sucre glace);474;8.6;60.2;22.1;8.2;32;0;0;7.8;9.9;3.9;;0.15;59;68;1;45;165;0.7;;;;
Corned-beef, appertisé;191;23.2;0;10.9;63.4;0;0;0;4.5;5.9;0.5;76;2.8;1120;14;2.2;14;244;3.6;0;0.2;0.1;2
Cornichon, aigre-doux;36;1.2;5;0.3;91.5;4;1.5;0;0;;;;0.94;376;;;;;;;;;
Cornichon, au vinaigre;16;1.1;0.8;0;93.7;0.6;1.5;0;0;0;0;0;1.72;689;65;0.2;23;120;0.1;0;0;0.5;43
Corégone lavaret ou lavaret, cru;115;20.5;0;3.7;74.7;0;0;0;0.9;1.3;1.6;56;0.13;50;43;0.4;32;349;0.8;0;7.5;1.4;0
Coulirou, cru;71;17.5;0;0.1;;0;0;0;;;;;0.15;61;50;0.4;30;614;;0;;;
Coulis de fruits rouges (framboises, fraises, groseilles, cassis);124;0.6;27.7;0.5;70.1;27.6;1.8;0;0.2;0.1;0.1;0;0;0;13;0.6;11;138;0;13;0;1.4;0
Coulommiers;280;18.8;0;23;51.8;0;0;0;16.1;6;0.7;85;1.45;590;382;0.2;22;165;3.3;;;;
"""#
}
