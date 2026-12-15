/// USDA FoodData Central (Foundation + SR Legacy), CC0, embarqué.
enum UsdaData {
    static let csv1 = #"""
nom;kcal;p;g;l;eau;sucres;fibres;alcool;ags;agmi;agpi;cholesterol;sel;sodium;calcium;fer;magnesium;potassium;zinc;vitC;vitD;vitE;vitK
APPLEBEE'S, 9 oz house sirloin steak;189;26.85;0;9.08;61.88;0;;;3.477;4.35;0.532;79;;604;16;2.07;24;350;5.35;;;0.37;
APPLEBEE'S, Double Crunch Shrimp;323;12.31;25.96;18.9;40.12;1.07;2.6;;3.366;4.235;9.682;86;;838;45;1.03;23;97;0.78;;;1.97;29.1
APPLEBEE'S, KRAFT, Macaroni & Cheese, from kid's menu;143;5.01;21.08;4.34;68.28;3.7;1.3;;1.312;1.951;0.952;7;;288;79;0.84;22;163;0.57;;;0.52;
APPLEBEE'S, chicken tenders platter;297;19.62;17.98;16.24;43.38;0.36;1;;2.849;4.385;7.042;52;;740;23;0.9;30;336;0.71;;;1.45;
APPLEBEE'S, chicken tenders, from kids' menu;296;19.25;18.36;16.15;43.42;0.39;1.2;;2.852;3.568;7.894;51;;763;23;0.9;30;337;0.71;;;1.28;25.1
APPLEBEE'S, chili;157;12.56;4.57;9.79;71.31;2.27;1.4;;4.15;4.809;0.644;45;;381;34;1.46;18;320;2.23;1.1;;1.15;
APPLEBEE'S, coleslaw;120;0.79;13.17;7.09;78.15;9.33;2.8;;1.061;1.404;3.819;2;;178;36;0.26;10;156;0.19;13.7;;0.5;65.1
APPLEBEE'S, crunchy onion rings;356;4.58;40.17;19.61;33.09;4.48;3.1;;3.574;4.408;10.255;;;833;22;0.67;17;135;0.43;;;1.27;41.1
APPLEBEE'S, fish, hand battered;202;13.23;16.65;9.14;58.82;0.51;0.9;;1.613;2.014;4.559;34;;607;13;0.35;20;241;0.34;;;0.88;
APPLEBEE'S, french fries;290;3.31;39.5;13.17;41.29;0;3.9;;2.333;3.31;5.802;1;;618;19;1.01;29;538;0.49;0.7;;0.93;33.4
APPLEBEE'S, mozzarella sticks;316;14.87;22.87;18.37;40.65;2.8;2.1;;6.73;4.217;4.58;33;;838;319;0.43;20;106;2;;;0.71;22.2
ARBY'S, roast beef sandwich, classic;242;15.17;22.21;10.3;49.91;3.84;1.3;;3.399;3.987;1.762;30;;653;55;2.64;23;224;2.27;;;;
Abiyuch, raw;69;1.5;17.6;0.1;79.9;8.55;5.3;;0.014;;;;;20;8;1.61;24;304;0.31;54.1;;;
Acerola juice, raw;23;0.4;4.8;0.3;94.3;4.5;0.3;0;0.068;0.082;0.09;0;;3;10;0.5;12;97;0.1;1600;;0.18;1.4
Acerola, (west indian cherry), raw;32;0.4;7.69;0.3;91.41;;1.1;0;0.068;0.082;0.09;0;;7;12;0.2;18;146;0.1;1677.6;;;
Acorn stew (Apache);95;6.81;9.22;3.47;79.78;0.34;0.7;;1.28;1.68;0.297;20;;130;14;1;12;110;1.6;0;;0.3;0
Agave, cooked (Southwest);135;0.99;32;0.29;65.4;20.87;10.6;0;;;;0;;13;460;3.55;39;59;0.25;0.3;0;0.36;4.9
Agave, dried (Southwest);341;1.71;81.98;0.69;11.64;50.7;15.6;0;;;;0;;14;770;3.64;207;767;12.1;0.3;0;0.76;0.5
Agave, raw (Southwest);68;0.52;16.23;0.15;81.83;2.58;6.6;0;;;;0;;14;417;1.8;55;127;0.15;4;0;0.23;5.3
Agutuk, fish with shortening (Alaskan ice cream) (Alaska Native);470;9;10.5;43.5;34;;;;8.6;15.6;17.3;26;;24;;0.2;16;206;0.47;;;4;
Agutuk, fish/berry with seal oil (Alaskan ice cream) (Alaska Native);353;3.4;13.4;31.8;47.3;;0.5;;7.7;14.4;8.4;10;;21;8;0.3;7;70;0.18;2.9;;2.36;
Agutuk, meat-caribou (Alaskan ice cream) (Alaska Native);258;21.7;0.9;18.6;55.2;;;;5.1;8.7;3.6;89;;95;16;4.55;20;228;3.83;2.2;;;
Alcoholic Beverage, wine, table, red, Barbera;85;0.07;2.79;0;86.29;;;10.6;;;;;;;;;;;;;;;
Alcoholic Beverage, wine, table, red, Burgundy;86;0.07;3.69;0;85.62;;;10.3;;;;;;;;;;;;;;;
Alcoholic Beverage, wine, table, red, Cabernet Franc;83;0.07;2.45;0;86.59;;;10.6;;;;;;;;;;;;;;;
Alcoholic Beverage, wine, table, red, Cabernet Sauvignon;83;0.07;2.6;0;86.56;;;10.5;;;;;;;;;;;;;;;
Alcoholic Beverage, wine, table, red, Carignane;74;0.07;2.4;0;87.88;;;9.3;;;;;;;;;;;;;;;
Alcoholic Beverage, wine, table, red, Claret;83;0.07;3.01;0;86.38;;;10.2;;;;;;;;;;;;;;;
Alcoholic Beverage, wine, table, red, Gamay;78;0.07;2.38;0;87.49;;;9.8;;;;;;;;;;;;;;;
Alcoholic Beverage, wine, table, red, Lemberger;80;0.07;2.46;0;87.02;;;10.2;;;;;;;;;;;;;;;
Alcoholic Beverage, wine, table, red, Merlot;83;0.07;2.51;0;86.59;0.62;0;10.6;;;;;;4;8;0.46;12;127;0.14;0;;;
Alcoholic Beverage, wine, table, red, Mouvedre;88;0.07;2.64;0;85.81;;;11.2;;;;;;;;;;;;;;;
Alcoholic Beverage, wine, table, red, Petite Sirah;85;0.07;2.68;0;86.22;;;10.7;;;;;;;;;;;;;;;
Alcoholic Beverage, wine, table, red, Pinot Noir;82;0.07;2.31;0;86.94;;;10.4;;;;;;;;;;;;;;;
Alcoholic Beverage, wine, table, red, Sangiovese;86;0.07;2.62;0;86.17;;;10.9;;;;;;;;;;;;;;;
Alcoholic Beverage, wine, table, red, Syrah;83;0.07;2.58;0;86.53;;;10.5;;;;;;;;;;;;;;;
Alcoholic Beverage, wine, table, red, Zinfandel;88;0.07;2.86;0;85.71;;;11.1;;;;;;;;;;;;;;;
Alcoholic beverage, beer, light;29;0.24;1.64;0;94.88;0.09;0;3.1;0;0;0;0;;4;4;0.03;5;21;0.01;0;0;0;0
Alcoholic beverage, beer, light, BUD LIGHT;29;0.25;1.3;0;95;;0;3.3;;;;0;;3;3;0;7;26;0;;;;
Alcoholic beverage, beer, light, BUDWEISER SELECT;28;0.2;0.87;0;95.3;;0;3.4;;;;0;;3;4;0;6;26;0.01;;;;
Alcoholic beverage, beer, light, higher alcohol;46;0.25;0.77;0;92.88;0.09;0;6;0;0;0;0;;4;4;0.03;5;21;0.01;0;0;0;0
Alcoholic beverage, beer, light, low carb;27;0.17;0.73;0;95.4;0;0;3.3;0;0;0;0;;3;4;0;4;17;0.01;0;0;0;0
Alcoholic beverage, beer, regular, BUDWEISER;41;0.36;2.97;0;92.77;;0;3.9;;;;0;;3;4;0;7;33;0;;;;
Alcoholic beverage, beer, regular, all;43;0.46;3.55;0;91.96;0;0;3.9;0;0;0;0;;4;4;0.02;6;27;0.01;0;0;0;0
Alcoholic beverage, creme de menthe, 72 proof;371;0;41.6;0.3;28.3;41.6;0;29.8;0.014;0.015;0.167;0;;5;0;0.07;0;0;0.04;0;0;0;0
Alcoholic beverage, daiquiri, canned;125;0;15.7;0;74.6;;0;9.6;0;;;0;;40;0;0.01;1;11;0.03;1.3;;;
Alcoholic beverage, daiquiri, prepared-from-recipe;186;0.06;6.94;0.06;69.74;5.58;0.1;23.1;0.006;0.006;0.016;0;;5;3;0.09;2;21;0.04;1.6;;0.03;0.1
Alcoholic beverage, distilled, all (gin, rum, vodka, whiskey) 100 proof;295;0;0;0;57.5;;0;42.5;0;0;0;0;;1;0;0.04;0;2;0.04;0;;;
Alcoholic beverage, distilled, all (gin, rum, vodka, whiskey) 80 proof;231;0;0;0;66.6;0;0;33.4;0;0;0;0;;1;0;0.04;0;2;0.04;0;0;0;0
Alcoholic beverage, distilled, all (gin, rum, vodka, whiskey) 86 proof;250;0;0.1;0;63.9;0;0;36;0;0;0;0;;1;0;0.04;0;2;0.04;0;0;0;0
Alcoholic beverage, distilled, all (gin, rum, vodka, whiskey) 90 proof;263;0;0;0;62.1;0;0;37.9;0;0;0;0;;1;0;0.04;0;2;0.04;0;0;0;0
Alcoholic beverage, distilled, all (gin, rum, vodka, whiskey) 94 proof;275;0;0;0;60.3;;0;39.7;0;0;0;0;;1;0;0.04;0;2;0.04;0;;;
Alcoholic beverage, distilled, rum, 80 proof;231;0;0;0;66.6;0;0;33.4;0;0;0;0;;1;0;0.12;0;2;0.07;0;0;0;0
Alcoholic beverage, distilled, vodka, 80 proof;231;0;0;0;66.6;0;0;33.4;0;0;0;0;;1;0;0.01;0;1;0;0;;;
Alcoholic beverage, distilled, whiskey, 86 proof;250;0;0.1;0;63.9;0.1;0;36;0;0;0;0;;0;0;0.02;0;1;0.02;0;;;
Alcoholic beverage, liqueur, coffee with cream, 34 proof;327;2.8;20.9;15.7;46.5;19.76;0;13.8;9.664;4.458;0.669;58;;92;16;0.13;2;32;0.16;0.2;0;0.45;1.3
Alcoholic beverage, liqueur, coffee, 53 proof;336;0.1;46.8;0.3;31;38.3;0;21.7;0.106;0.022;0.105;0;;8;1;0.06;3;30;0.03;0;0;0;0
Alcoholic beverage, liqueur, coffee, 63 proof;308;0.1;32.2;0.3;41.4;32.2;0;26;0.106;0.022;0.105;0;;8;1;0.06;3;30;0.03;0;;;
Alcoholic beverage, malt beer, hard lemonade;68;0;10.07;0;85.74;9.77;0;4;0;0;0;0;;5;4;0.03;4;27;0.01;2.8;0;0.02;0
Alcoholic beverage, pina colada, canned;237;0.6;27.6;7.6;54.9;;0.1;9;6.571;0.442;0.137;0;;71;1;0.03;6;83;0.2;1.5;;;
Alcoholic beverage, pina colada, prepared-from-recipe;174;0.42;22.66;1.88;64.99;22.33;0.3;9.9;1.636;0.082;0.033;0;;6;8;0.21;8;71;0.13;4.9;;0.02;0.1
Alcoholic beverage, rice (sake);134;0.5;5;0;78.4;0;0;16.1;0;0;0;0;;2;5;0.1;6;25;0.02;0;0;0;0
Alcoholic beverage, tequila sunrise, canned;110;0.3;11.3;0.1;78.8;;0;9.4;;;;0;;57;0;0.02;7;10;0.6;19.3;;;
Alcoholic beverage, whiskey sour;149;0;13.17;0.03;72.6;;0;14.1;0.005;0.001;0.012;0;;20;1;0.08;1;5;0.06;1.6;;;
Alcoholic beverage, whiskey sour, canned;119;0;13.4;0;76.9;;0.1;9.5;;;;0;;44;0;0.01;1;11;0.06;1.6;;;
Alcoholic beverage, whiskey sour, prepared from item 14028;153;0.06;12.82;0.06;72.44;12.78;0;14.5;0.005;0.001;0.011;0;;61;1;0.08;1;18;0.06;1.6;;0;0
Alcoholic beverage, whiskey sour, prepared with water, whiskey and powder mix;164;0.1;15.85;0.02;69.15;15.81;0;14.6;0.003;0.001;0.006;0;;47;46;0.08;3;4;0.04;0.4;;0;0
Alcoholic beverage, wine, cooking;50;0.5;6.3;0;88.9;1.55;0;3.3;0;0;0;0;;626;9;0.4;10;88;0.08;0;0;0;0
Alcoholic beverage, wine, dessert, dry;152;0.2;11.67;0;72.53;1.09;0;15.3;0;0;0;0;;9;8;0.24;9;92;0.07;0;;0;0
Alcoholic beverage, wine, dessert, sweet;160;0.2;13.69;0;70.51;7.78;0;15.3;0;0;0;0;;9;8;0.24;9;92;0.07;0;0;0;0
Alcoholic beverage, wine, light;49;0.07;1.17;0;92.23;1.15;0;6.4;0;0;0;0;;7;9;0.4;10;88;0.08;0;0;0;0
Alcoholic beverage, wine, table, all;83;0.07;2.72;0;86.58;0.79;0;10.4;0;0;0;0;;5;8;0.37;11;99;0.13;0;0;0;0
Alcoholic beverage, wine, table, red;85;0.07;2.61;0;86.49;0.62;0;10.6;0;0;0;0;;4;8;0.46;12;127;0.14;0;0;0;0.4
Alcoholic beverage, wine, table, white;82;0.07;2.6;0;86.86;0.96;0;10.3;0;0;0;0;;5;9;0.27;10;71;0.12;0;0;0;0.4
Alcoholic beverage, wine, table, white, Chardonnay;84;0.07;2.16;0;86.85;0.96;0;10.7;;;;;;5;9;0.27;10;71;0.12;0;;;
Alcoholic beverage, wine, table, white, Chenin Blanc;80;0.07;3.31;0;86.78;;;9.6;;;;;;;;;;;;;;;
Alcoholic beverage, wine, table, white, Fume Blanc;82;0.07;2.27;0;86.98;;;10.5;;;;;;;;;;;;;;;
Alcoholic beverage, wine, table, white, Gewurztraminer;81;0.07;2.6;0;87.03;;;10.1;;;;;;;;;;;;;;;
Alcoholic beverage, wine, table, white, Muller Thurgau;76;0.07;3.48;0;87.28;;;9;;;;;;;;;;;;;;;
Alcoholic beverage, wine, table, white, Muscat;82;0.07;5.23;0;85.69;;;8.8;;;;;;;;;;;;;;;
Alcoholic beverage, wine, table, white, Pinot Blanc;81;0.07;1.94;0;87.14;;;10.6;;;;;;;;;;;;;;;
Alcoholic beverage, wine, table, white, Pinot Gris (Grigio);83;0.07;2.06;0;86.98;;;10.7;;;;;;;;;;;;;;;
Alcoholic beverage, wine, table, white, Riesling;80;0.07;3.74;0;86.56;;;9.5;;;;;;;;;;;;;;;
Alcoholic beverage, wine, table, white, Sauvignon Blanc;81;0.07;2.05;0;87.16;;;10.5;;;;;;;;;;;;;;;
Alcoholic beverage, wine, table, white, Semillon;82;0.07;3.12;0;86.54;;;10.1;;;;;;;;;;;;;;;
Alcoholic beverage, wine, table, white, late harvest;112;0.07;13.39;0;77.76;;;8.5;;;;;;;;;;;;;;;
Alcoholic beverage, wine, table, white, late harvest, Gewurztraminer;108;0.07;11.39;0;79.4;;;8.9;;;;;;;;;;;;;;;
Alcoholic beverages, beer, higher alcohol;58;0.9;0.27;0;91;0;0;7.7;0;0;0;0;;4;8;0.03;12;62;0.01;0;0;0;0
Alcoholic beverages, wine, rose;83;0.36;3.8;0;86.4;3.8;0;9.6;0;0;0;0;;5;10;0.2;10;59;0.11;0;0;0;0
Alfalfa seeds, sprouted, raw;23;3.99;2.1;0.69;92.82;0.2;1.9;0;0.069;0.056;0.409;0;;6;32;0.96;27;79;0.92;8.2;0;0.02;30.5
Amaranth grain, cooked;102;3.8;18.69;1.58;75.16;;2.1;;;;;;;6;47;2.1;65;135;0.86;;;0.19;
Amaranth grain, uncooked;371;13.56;65.25;7.02;11.29;1.69;6.7;0;1.459;1.685;2.778;0;;4;159;7.61;248;508;2.87;4.2;0;1.19;0
Amaranth leaves, cooked, boiled, drained, with salt;21;2.11;4.11;0.18;91.49;;;;0.05;0.041;0.08;0;;257;209;2.26;55;641;0.88;41.1;0;;
Amaranth leaves, cooked, boiled, drained, without salt;21;2.11;4.11;0.18;91.49;;;;0.05;0.041;0.08;0;;21;209;2.26;55;641;0.88;41.1;0;;
Amaranth leaves, raw;23;2.46;4.02;0.33;91.69;;;;0.091;0.076;0.147;0;;20;215;2.32;55;611;0.9;43.3;0;;1140
Andrea's, Gluten Free Soft Dinner Roll;257;5.65;40.24;8.2;44.6;2.98;2.9;;;;;;;544;41;0.89;42;165;0.77;;;0.52;
Animal fat, bacon grease;897;0;0;99.5;0;0;0;0;39.004;44.874;11.144;95;;150;0;0;0;0;0.11;0;2.5;0.6;0
Apple juice, canned or bottled, unsweetened, with added ascorbic acid;46;0.1;11.3;0.13;88.24;9.62;0.2;0;0.022;0.006;0.039;0;;4;8;0.12;5;101;0.02;38.5;0;0.01;0
Apple juice, canned or bottled, unsweetened, with added ascorbic acid, calcium, and potassium;48;0.12;11.49;0.17;87.92;9.47;0.3;0;0.029;0.008;0.051;0;;5;70;0.13;5;184;0.04;30.3;0;0.01;0
Apple juice, canned or bottled, unsweetened, without added ascorbic acid;46;0.1;11.3;0.13;88.24;9.62;0.2;0;0.022;0.006;0.039;0;;4;8;0.12;5;101;0.02;0.9;0;0.01;0
Apple juice, frozen concentrate, unsweetened, diluted with 3 volume water without added ascorbic acid;47;0.14;11.54;0.1;87.9;10.93;0.1;0;0.018;0.002;0.031;0;;7;6;0.26;5;126;0.04;0.6;0;0.01;0
Apple juice, frozen concentrate, unsweetened, diluted with 3 volume water, with added ascorbic acid;47;0.14;11.54;0.1;87.9;;0.1;;0.018;0.002;0.031;0;;7;6;0.26;5;126;0.04;25;0;;
Apple juice, frozen concentrate, unsweetened, undiluted, with added ascorbic acid;166;0.51;41;0.37;57;38.83;;;0.06;0.015;0.108;0;;25;20;0.91;17;448;0.13;88.9;0;;
Apple juice, frozen concentrate, unsweetened, undiluted, without added ascorbic acid;166;0.51;41;0.37;57;38.83;0.4;0;0.06;0.015;0.108;0;;25;20;0.91;17;448;0.13;2.1;0;0.04;0
Apples, canned, sweetened, sliced, drained, heated;67;0.18;16.84;0.43;82.28;14.84;2;0;0.07;0.017;0.126;0;;3;4;0.24;3;70;0.05;0.2;0;0.21;0.6
Apples, dehydrated (low moisture), sulfured, stewed;74;0.28;19.91;0.12;79.36;;2.6;;0.02;0.005;0.036;0;;26;4;0.43;5;136;0.06;0.6;0;;
Apples, dehydrated (low moisture), sulfured, uncooked;346;1.32;93.53;0.58;3;81.13;12.4;0;0.095;0.024;0.171;0;;124;19;2;22;640;0.29;2.2;0;0.75;4.3
Apples, dried, sulfured, stewed, with added sugar;83;0.2;20.73;0.07;78.76;;1.9;;0.011;0.003;0.02;0;;19;3;0.31;3;98;0.04;0.9;0;;
Apples, dried, sulfured, stewed, without added sugar;57;0.22;15.32;0.07;84.13;13.32;2;0;0.012;0.003;0.022;0;;20;3;0.33;4;105;0.05;1;0;0.12;0.7
Apples, dried, sulfured, uncooked;243;0.93;65.89;0.32;31.76;57.19;8.7;0;0.052;0.013;0.093;0;;87;14;1.4;16;450;0.2;3.9;0;0.53;3
Apples, frozen, unsweetened, heated (Includes foods for USDA's Food Distribution Program);47;0.29;12;0.33;87.16;;1.3;;0.053;0.013;0.095;0;;3;5;0.19;3;76;0.05;0.4;0;;
Apples, frozen, unsweetened, unheated (Includes foods for USDA's Food Distribution Program);48;0.28;12.31;0.32;86.85;10.1;1.3;;0.053;0.013;0.095;0;;3;4;0.18;3;77;0.05;0.1;0;;
Apples, fuji, with skin, raw;65;0.15;15.7;0.16;83.6;;2.1;;;;;;;1;6;0.02;4.7;104;0.02;;;;
Apples, gala, with skin, raw;61;0.13;14.8;0.15;84.6;;2.1;;;;;;;0;7;0.06;5;106;0.02;;;;
Apples, granny smith, with skin, raw;59;0.27;14.2;0.14;85.1;;2.5;;;;;;;0;5;0.07;5.1;116;0.02;;;;
Apples, honeycrisp, with skin, raw;60;0.1;14.7;0.1;85;;1.7;;;;;;;0;4;0;4.2;98;0.02;;;;
Apples, raw, fuji, with skin (Includes foods for USDA's Food Distribution Program);63;0.2;15.22;0.18;84.16;11.68;2.1;;;;;;;1;7;0.1;5;109;0.04;;;0.18;1
Apples, raw, gala, with skin (Includes foods for USDA's Food Distribution Program);57;0.25;13.68;0.12;85.76;10.37;2.3;;;;;;;1;7;0.12;5;108;0.05;;;0.18;1.3
Apples, raw, golden delicious, with skin;57;0.28;13.6;0.15;85.81;10.04;2.4;;;;;;;2;6;0.13;5;100;0.04;;;0.18;1.8
Apples, raw, granny smith, with skin (Includes foods for USDA's Food Distribution Program);58;0.44;13.61;0.19;85.46;9.59;2.8;;;;;;;1;5;0.15;5;120;0.04;;;0.18;3.2
Apples, raw, red delicious, with skin (Includes foods for USDA's Food Distribution Program);59;0.27;14.06;0.2;85.33;10.48;2.3;;;;;;;1;6;0.11;5;104;0.04;;;0.24;2.6
Apples, raw, with skin (Includes foods for USDA's Food Distribution Program);52;0.26;13.81;0.17;85.56;10.39;2.4;0;0.028;0.007;0.051;0;;1;6;0.12;5;107;0.04;4.6;0;0.18;2.2
Apples, raw, without skin;48;0.27;12.76;0.13;86.67;10.1;1.3;0;0.021;0.005;0.037;0;;0;5;0.07;4;90;0.05;4;0;0.05;0.6
Apples, raw, without skin, cooked, boiled;53;0.26;13.64;0.36;85.47;11.01;2.4;0;0.058;0.014;0.104;0;;1;5;0.19;3;88;0.04;0.2;0;0.05;0.6
Apples, raw, without skin, cooked, microwave;56;0.28;14.41;0.42;84.63;11.61;2.8;0;0.068;0.017;0.122;0;;1;5;0.17;3;93;0.04;0.3;0;0.05;0.7
Apples, red delicious, with skin, raw;62;0.19;14.8;0.21;84.7;;2;;;;;;;0;5;0;4.7;95;0.02;;;;
Applesauce, canned, sweetened, with salt;76;0.18;19.91;0.18;79.58;;1.2;;0.03;0.007;0.054;0;;28;4;0.35;3;61;0.04;1.7;0;;
Applesauce, canned, sweetened, without salt;68;0.16;17.49;0.17;81.98;14.67;1.2;0;0.03;0.007;0.054;0;;2;3;0.12;3;75;0.03;1.7;0;0.18;0.6
Applesauce, canned, unsweetened, with added ascorbic acid;42;0.17;11.27;0.1;88.22;9.39;1.1;;0.008;0.002;0.014;0;;2;4;0.23;3;74;0.03;21.2;0;0.16;0.5
Applesauce, canned, unsweetened, without added ascorbic acid (Includes foods for USDA's Food Distribution Program);42;0.17;11.27;0.1;88.22;9.39;1.1;0;0.008;0.002;0.014;0;;2;4;0.23;3;74;0.03;1;0;0.16;0.5
Apricot nectar, canned, with added ascorbic acid;56;0.17;13.63;0.45;85.63;12.79;0.1;0;0.033;0.186;0.087;0;;8;11;0.1;5;67;0.03;29.7;0;0.41;1.2
Apricots, canned, extra heavy syrup pack, without skin, solids and liquids;96;0.55;24.85;0.04;74.33;;1.6;;0.003;0.017;0.008;0;;13;8;0.62;8;126;0.1;2.4;0;;
Apricots, canned, extra light syrup pack, with skin, solids and liquids (Includes foods for USDA's Food Distribution Program);49;0.6;12.5;0.1;86.3;;1.6;;0.007;0.043;0.02;0;;2;10;0.3;6;140;0.08;4;0;;
Apricots, canned, heavy syrup pack, with skin, solids and liquids;83;0.53;21.47;0.08;77.56;19.87;1.6;0;0.005;0.033;0.015;0;;4;9;0.3;7;140;0.11;3.1;0;0.6;2.2
Apricots, canned, heavy syrup pack, without skin, solids and liquids;83;0.51;21.45;0.09;77.66;;1.6;;0.006;0.037;0.017;0;;11;9;0.43;8;134;0.1;2.8;0;;
Apricots, canned, heavy syrup, drained;83;0.64;21.31;0.11;77.56;18.65;2.7;0;0.007;0.045;0.021;0;;4;10;0.3;7;143;0.11;3.1;0;0.89;3.3
Apricots, canned, juice pack, with skin, solids and liquids;48;0.63;12.34;0.04;86.62;10.74;1.6;0;0.003;0.017;0.007;0;;4;12;0.3;10;165;0.11;4.9;0;0.6;2.2
Apricots, canned, light syrup pack, with skin, solids and liquids;63;0.53;16.49;0.05;82.56;14.89;1.6;0;0.003;0.021;0.01;0;;4;11;0.39;8;138;0.11;2.7;0;0.6;2.2
Apricots, canned, water pack, with skin, solids and liquids;27;0.71;6.39;0.16;92.36;4.79;1.6;0;0.011;0.069;0.031;0;;3;8;0.32;7;192;0.11;3.4;0;0.6;2.2
Apricots, canned, water pack, without skin, solids and liquids;22;0.69;5.48;0.03;93.43;;1.1;;0.002;0.013;0.006;0;;11;8;0.54;9;154;0.11;1.8;0;;
Apricots, dehydrated (low-moisture), sulfured, stewed;126;1.93;32.62;0.24;63.6;;;;0.017;0.105;0.047;0;;5;24;2.48;25;728;0.39;7.1;0;;
Apricots, dehydrated (low-moisture), sulfured, uncooked;320;4.9;82.89;0.62;7.5;;;;0.043;0.268;0.121;0;;13;61;6.31;63;1850;1;9.5;0;;
Apricots, dried, sulfured, stewed, with added sugar;113;1.17;29.26;0.15;68.45;;4.1;;0.01;0.064;0.029;0;;3;15;1.52;15;443;0.24;1.4;0;;
Apricots, dried, sulfured, stewed, without added sugar;85;1.2;22.15;0.18;75.56;19.57;2.6;0;0.006;0.026;0.026;0;;4;19;0.94;11;411;0.14;0.3;0;1.53;1.1
Apricots, dried, sulfured, uncooked;241;3.39;62.64;0.51;30.89;53.44;7.3;0;0.017;0.074;0.074;0;;10;55;2.66;32;1162;0.39;1;0;4.33;3.1
Apricots, frozen, sweetened;98;0.7;25.1;0.1;73.3;;2.2;0;0.007;0.044;0.02;0;;4;10;0.9;9;229;0.1;9;0;;
Apricots, raw;48;1.4;11.12;0.39;86.35;9.24;2;0;0.027;0.17;0.077;0;;1;13;0.39;10;259;0.2;10;0;0.89;3.3
Archway Home Style Cookies, Chocolate Chip Ice Box;497;4.28;65.02;24.4;5.01;34.06;2;;8.08;8.94;1.43;13;;270;14;2.63;;127;;0;;;
Archway Home Style Cookies, Coconut Macaroon;460;3.02;61.23;22.55;11.5;45.16;5.1;;20.1;1.61;0.81;0;;200;5;0.82;;123;;0;;;
Archway Home Style Cookies, Date Filled Oatmeal;400;4.67;68.16;12.05;13.49;34.27;2.1;;2.76;4.82;1.11;6;;331;28;2.26;;159;;;;;
Archway Home Style Cookies, Dutch Cocoa;431;4.5;69.44;14.99;9.32;35.35;2.6;;3.62;5.94;1.18;7;;384;13;3.36;;239;;;;;
Archway Home Style Cookies, Frosty Lemon;430;4.41;64.78;17.11;12.03;33.35;0.7;;5.83;5.75;0.92;0;;449;41;1.62;;92;;0;;;
Archway Home Style Cookies, Iced Molasses;420;3.5;69.12;14.43;10.34;38.43;1;;4.16;4.75;2.44;12;;605;24;4.1;;125;;;;;
Archway Home Style Cookies, Iced Oatmeal;435;4.89;66.76;16.53;9.99;37.2;2;;4.61;5.61;2.72;8;;377;32;2.19;;185;;0;;;
Archway Home Style Cookies, Molasses;403;4.25;69.41;12.06;11.43;36.35;1.2;;2.81;4.86;1.05;25;;577;29;4.68;;117;;0;;;
Archway Home Style Cookies, Oatmeal;421;5.48;68.17;14.08;10.28;34.5;2.9;;3.2;5.66;1.33;10;;394;35;2.45;;219;;0;;;
Archway Home Style Cookies, Oatmeal Raisin;406;5.17;69.27;12.08;11.53;39.55;2.7;;2.75;4.85;1.16;8;;339;38;2.4;;285;;0;;;
Archway Home Style Cookies, Old Fashioned Molasses;406;4.27;70.55;11.83;10.41;36.09;1.1;;2.77;4.8;1;25;;561;32;4.99;;;;0;;;
Archway Home Style Cookies, Old Fashioned Windmill Cookies;468;5.17;72.23;17.55;3;32.64;1.8;;3.75;7.82;1.67;1;;471;36;3.06;;113;;0;;;
Archway Home Style Cookies, Peanut Butter;480;9;58.48;24.28;6.35;32.55;2.8;;5.39;10.21;4.23;37;;404;35;2.72;;209;;0;;;
Archway Home Style Cookies, Raspberry Filled;400;4.35;65.92;13.26;14.99;31.76;2.2;;5.16;4.14;1.1;6;;334;20;2.32;;118;;;;;
Archway Home Style Cookies, Reduced Fat Ginger Snaps;424;4.67;76.23;11.14;5.22;36.28;1.1;;2.6;3.58;1.65;1;;406;62;12.57;;309;;;;;
Archway Home Style Cookies, Strawberry Filled;400;4.35;65.92;13.26;14.99;31.76;2.2;;5.16;4.14;1.1;6;;377;20;2.32;;118;;;;;
Archway Home Style Cookies, Sugar Free Oatmeal;442;5.54;67.2;20.92;5;1.26;1.9;;4.9;7.86;1.31;0;;308;20;1.96;;87;;0;;;
Arrowhead, cooked, boiled, drained, with salt;78;4.49;16.14;0.1;77.08;;;;;;;0;;254;7;1.21;49;881;0.22;0.3;0;;
Arrowhead, cooked, boiled, drained, without salt;78;4.49;16.14;0.1;77.08;;;;;;;0;;18;7;1.21;49;881;0.22;0.3;0;;
Arrowhead, raw;99;5.33;20.23;0.29;72.48;;;;;;;0;;22;10;2.57;51;922;0.28;1.1;0;;
Arrowroot flour;357;0.3;88.15;0.1;11.37;;3.4;;0.019;0.002;0.045;0;;2;40;0.33;3;11;0.07;0;0;;
Arrowroot, raw;65;4.24;13.39;0.2;80.75;;1.3;;0.039;0.004;0.092;0;;26;6;2.22;25;454;0.63;1.9;0;;
Artichokes, (globe or french), cooked, boiled, drained, with salt;51;2.89;11.39;0.34;84.08;0.99;5.7;0;0.079;0.011;0.145;0;;296;21;0.61;42;286;0.4;7.4;0;0.19;14.8
Artichokes, (globe or french), cooked, boiled, drained, without salt;53;2.89;11.95;0.34;84.08;0.99;5.7;0;0.079;0.011;0.145;0;;60;21;0.61;42;286;0.4;7.4;0;0.19;14.8
Artichokes, (globe or french), frozen, cooked, boiled, drained, with salt;45;3.11;9.18;0.5;86.5;0.84;4.6;;0.119;0.015;0.216;0;;289;21;0.56;31;264;0.36;5;0;0.16;12.6
Artichokes, (globe or french), frozen, cooked, boiled, drained, without salt;45;3.11;9.18;0.5;86.5;0.84;4.6;0;0.119;0.015;0.216;0;;53;21;0.56;31;264;0.36;5;0;0.16;12.6
Artichokes, (globe or french), frozen, unprepared;38;2.63;7.75;0.43;88.59;;3.9;;0.099;0.012;0.179;0;;47;19;0.5;27;248;0.32;5.3;0;;
Artichokes, (globe or french), raw;47;3.27;10.51;0.15;84.94;0.99;5.4;0;0.036;0.005;0.064;0;;94;44;1.28;60;370;0.49;11.7;0;0.19;14.8
Artificial Blueberry Muffin Mix, dry;407;4.7;77.45;8.7;6.4;;;;1.865;3.742;1.679;;;760;;;;;;;;;
Arugula, raw;25;2.58;3.65;0.66;91.71;2.05;1.6;0;0.086;0.049;0.319;0;;27;160;1.46;47;369;0.47;15;0;0.43;108.6
Ascidians (tunughnak) (Alaska Native);20;3.8;0;0.5;90.4;;;;0.1;0.12;0.2;7;;656;47;3.3;;102;;0;;;
Asparagus, canned, drained solids;19;2.14;2.46;0.65;93.98;1.06;1.6;0;0.147;0.021;0.284;0;;287;16;1.83;10;172;0.4;18.4;0;1.22;41.3
Asparagus, canned, no salt added, solids and liquids;15;1.8;2.48;0.18;94.32;1;1;0;0.041;0.006;0.079;0;;26;15;0.6;9;172;0.47;16.5;0;0.29;39
Asparagus, canned, regular pack, solids and liquids;15;1.8;2.48;0.18;94.32;;1;0;0.044;0.006;0.085;0;;284;15;0.6;9;172;0.47;16.5;0;1.16;
Asparagus, cooked, boiled, drained;22;2.4;4.11;0.22;92.63;1.3;2;0;0.048;0;0.105;0;;14;23;0.91;14;224;0.6;7.7;0;1.5;50.6
Asparagus, cooked, boiled, drained, with salt;22;2.4;4.11;0.22;92.63;1.3;2;0;0.048;0;0.105;0;;240;23;0.91;14;224;0.6;7.7;0;1.5;50.6
Asparagus, frozen, cooked, boiled, drained, with salt;18;2.95;1.92;0.42;94.1;0.32;1.6;;0.096;0.013;0.185;0;;240;18;0.56;10;172;0.41;24.4;0;1.2;80
Asparagus, frozen, cooked, boiled, drained, without salt;18;2.95;1.92;0.42;94.1;0.32;1.6;0;0.096;0.013;0.185;0;;3;18;0.56;10;172;0.41;24.4;0;1.2;80
Asparagus, frozen, unprepared;24;3.23;4.1;0.23;91.82;;1.9;0;0.052;0.007;0.101;0;;8;25;0.73;14;253;0.59;31.8;0;;
Asparagus, raw;20;2.2;3.88;0.12;93.22;1.88;2.1;0;0.04;0;0.05;0;;2;24;2.14;14;202;0.54;5.6;0;1.13;41.6
Avocados, raw, California;167;1.96;8.64;15.41;72.33;0.3;6.8;;2.126;9.799;1.816;0;;8;13;0.61;29;507;0.68;8.8;0;1.97;21
Avocados, raw, Florida;120;2.23;7.82;10.06;78.81;2.42;5.6;;1.96;5.513;1.676;0;;2;10;0.17;24;351;0.4;17.4;0;2.66;
Avocados, raw, all commercial varieties;160;2;8.53;14.66;73.23;0.66;6.7;0;2.126;9.799;1.816;0;;7;12;0.55;29;485;0.64;10;0;2.07;21
BANQUET, Salisbury Steak With Gravy, family size, frozen, unprepared;155;6.89;6.96;11.1;73.47;0.28;1;;4.282;5.158;1.656;36;;517;51;0.98;17;142;0.73;;;0.29;
BURGER KING, CROISSAN'WICH with Egg and Cheese;283;10.35;24.79;15.78;46.4;4.03;0.7;;4.766;6.668;2.93;139;;650;231;1.9;17;168;1.04;0;;1.11;9.5
BURGER KING, CROISSAN'WICH with Sausage and Cheese;376;13.73;23;25.45;35.08;3.36;0.7;;8.595;12.025;3.114;43;;782;107;1.87;19;205;1.43;0;;0.98;6.5
BURGER KING, CROISSAN'WICH with Sausage, Egg and Cheese;308;12.09;15.9;21.78;48.1;3.12;1.8;;8.342;7.838;4.212;123;;577;90;1.65;17;158;1.14;0;;1.54;9.5
BURGER KING, Cheeseburger;286;14.57;23.71;14.81;44.59;4.49;1;;6.842;5.704;1.521;45;;602;93;2.5;24;178;2.4;0.2;;0.1;5.7
BURGER KING, Chicken Strips;292;18.2;20.49;15.25;43.02;0;1.3;;2.699;4.202;7.371;44;;859;13;0.62;27;315;0.7;1.1;;3.93;6.3
BURGER KING, DOUBLE WHOPPER, no cheese;252;13.94;13.74;15.66;55.29;3.52;1.4;;5.773;6.117;3.016;46;;289;35;2.8;18;192;3;0.2;;;14.1
BURGER KING, DOUBLE WHOPPER, with cheese;266;14.47;13.52;17.06;53.28;3.61;1.6;;6.998;6.298;2.987;47;;387;78;5.3;19;189;3.5;0.2;;0.06;11.5
BURGER KING, Double Cheeseburger;282;16.83;17.43;16.13;47.37;4.17;;;6.922;6.079;1.215;;;562;120;2.33;23;231;2.92;;;;
BURGER KING, Hamburger;261;14.85;26.76;10.55;45.97;5.6;1;;3.821;4.249;1.244;35;;461;76;2.87;25;217;2.38;0.2;;0.04;5.5
BURGER KING, Hash Brown Rounds;302;2.8;29.37;19.3;46.34;0.63;2.3;;3.285;5.466;8.984;0;;568;15;0.71;20;364;0.37;4.3;;4.4;
BURGER KING, Onion Rings;417;3.86;43.58;25.23;24.52;5.43;2.7;;4.194;6.885;12.149;;;776;115;0.78;19;167;0.51;1.4;;4.92;
BURGER KING, Original Chicken Sandwich;286;12.14;26.22;14.69;44.7;3.02;2.4;;2.723;3.704;7.22;31;;638;46;1.79;23;196;0.62;0.2;;;23.7
BURGER KING, Premium Fish Sandwich;260;10.29;26.69;12.45;48.44;3.53;0.9;;1.949;2.595;6.257;31;;602;37;1.5;25;206;0.49;0.2;;;22.5
BURGER KING, Vanilla Shake;168;3.19;19.03;8.74;68.13;11.67;0;;5.335;2.47;0.434;31;;100;104;0.42;12;153;0.67;0;;0.32;
BURGER KING, WHOPPER, no cheese;233;10.74;18.55;12.84;56.43;4.22;1.8;;4.25;4.685;3.389;30;;313;39;4.37;18;169;2.83;0.2;;0.15;19.5
BURGER KING, WHOPPER, with cheese;250;11.19;16.7;15.33;54.92;4.11;1;;5.782;5.058;3.784;36;;453;82;2;18;169;1.6;0.2;;0.08;19.1
BURGER KING, french fries;280;3.23;38.7;12.48;43.95;0.51;2.9;;2.137;3.27;5.946;;;279;17;0.73;27;467;0.44;2.2;;2.45;11.1
BURGER KING, french toast sticks;349;6;41.21;17.74;33.57;9.89;1.4;;3.989;9.502;2.566;0;;428;53;1.92;19;111;0.51;0;;0.88;14.5
Babyfood, Baby MUM MUM Rice Biscuits;391;12.5;83.21;0.87;2.42;12.5;0;0;0.238;0.224;0.255;0;;313;0;0;47;504;0.65;0;0;0.17;0
Babyfood, GERBER, 2nd Foods, apple, carrot and squash, organic;64;1.1;14.82;0;83.83;9.09;1.2;0;0;0;0;2;;20;6;0.15;5;106;0.22;2732;0;0.07;1
Babyfood, GERBER, 3rd Foods, apple, mango and kiwi;48;0.47;12.88;0;86.34;10.18;2;0;0;0;0;0;;2;9;0.17;6;123;0.06;23.3;0;0.41;5.9
Babyfood, GERBER, Banana with orange medley;69;1.06;20.41;0;77.91;14.27;2.1;0;0;0;0;0;;10;0;0.23;18;265;0.12;24.5;0;0.49;2.3
Babyfood, GERBER, GRADUATES Lil Biscuits Vanilla Wheat;407;7.97;72.48;9.27;5.83;24.9;5.9;0;0.81;6.559;1.55;7;;259;1278;18.87;63;318;14.15;9.1;0.5;24.66;14.2
Babyfood, Multigrain whole grain cereal, dry fortified;407;6.67;80.06;6.67;4.58;26.67;6.7;0;1.058;1.291;2.596;0;;33;800;30;95;467;10.67;58.3;0;4.22;7
Babyfood, Snack, GERBER, GRADUATES, LIL CRUNCHIES, baked whole grain corn snack;503;0;61.59;28.57;2.6;0;0;0;4.669;14.682;7.698;13;;500;285;6.4;69;214;3.57;0;0.1;8.57;9.8
Babyfood, apple yogurt dessert, strained;93;0.8;19.5;1.6;77.9;12.02;0.5;0;1.034;0.438;0.044;6;;20;6;0;15;70;0.28;35.1;0;0.02;0.2
Babyfood, apple-banana juice;51;0.2;12.3;0.1;87.1;11;0.2;0;0.018;0.004;0.034;0;;4;7;0.2;6;123;0.04;27.9;0;0.02;0
Babyfood, apples with ham, strained;62;2.6;10.9;0.9;85.3;7.98;1.8;0;0.25;0.36;0.111;8;;9;4;0.3;7;120;0.4;0.1;0.1;0.07;0.5
Babyfood, apples, dices, toddler;50;0.19;11.56;0.36;87.68;10.48;1.9;0;0.02;0.004;0.03;0;;2;4;0.08;4;86;0.02;64.5;0;0.22;0.6
Babyfood, baked product, finger snacks cereal fortified;421;6.4;76.68;9.9;3.7;28;2.3;0;1.646;3.13;3.638;0;;0;400;22.5;27;114;4;10;0;3.9;15
Babyfood, banana apple dessert, strained;68;0.3;16.3;0.2;83.1;14.66;1;0;0.058;0.018;0.047;0;;7;3;0.1;8;71;0.05;12.3;0;0.02;0.1
Babyfood, banana juice with low fat yogurt;86;2.5;17.54;0.8;78.5;13.28;0.4;0;0.517;0.219;0.022;3;;37;79;0.2;10;160;0.14;33.9;0;0.05;0.4
Babyfood, banana no tapioca, strained;91;1;21.34;0.2;76.7;11.36;1.6;0;0.072;0.028;0.041;0;;2;4;0.3;26;290;0.05;21.9;0;0.25;0.5
Babyfood, banana with mixed berries, strained;92;1.01;21.31;0.36;76.68;15;1;0;0.081;0.036;0.123;0;;0;0;0;23;283;0.23;18.2;0;0.37;6.3
Babyfood, beverage, GERBER, GRADUATES, FRUIT SPLASHERS;29;0;7.35;0;92.5;6.12;0;0;0;0.002;0.015;0;;11;71;0;3;22;0.71;35.3;0;0;0.2
Babyfood, carrots and beef, strained;59;3.4;5.7;2.5;87.3;2.04;2.6;0;0.96;1.06;0.13;8;;69;22;0.5;13;226;0.8;0.8;0;0.65;7.4
Babyfood, carrots, toddler;21;0.6;5.23;0.3;93.5;2.5;2.3;0;0.052;0.012;0.148;0;;48;19;0.2;6;129;0.2;0.7;0;0.59;7.9
Babyfood, cereal, Oatmeal, dry, GERBER, SINGLE GRAIN, fortified;396;10.94;73.57;6.42;4.21;12.27;7;0;0.844;2.588;2.969;0;;23;1245;64.03;109;597;12.33;0;12.7;4.95;1.3
Babyfood, cereal, barley, dry fortified;376;13.2;69.4;6.6;6.8;13.2;6.6;0;0.894;1.45;3.859;0;;33;643;48.21;115;467;3.13;0;7.1;5;2.3
Babyfood, cereal, barley, prepared with whole milk;84;3.73;9.94;3.26;82.19;5.1;0.6;0;1.76;0.802;0.309;10;;43;162;3.49;18;151;0.57;0.2;1.2;0.43;0.4
Babyfood, cereal, brown rice, dry, instant;406;8.7;85.98;3;1;0.72;6.5;0;0.61;1.085;1.072;0;;12;55;47.6;28;386;0;0;0;0.65;0.7
Babyfood, cereal, egg yolks and bacon, junior;79;2.5;6.2;5;85.9;;0.9;0;1.64;2.207;0.641;94;;48;28;0.47;5;35;0.27;0.9;;;
Babyfood, cereal, high protein, prepared with whole milk;111;8.7;11.6;3.8;74.5;;;;;;;;;49;218;12.14;48;349;1.04;;;;
Babyfood, cereal, high protein, with apple and orange, dry;374;25.4;57.6;6.5;5.3;;7.1;0;0.96;1.231;3.429;0;;104;751;47.5;159;1330;2.7;3.1;;;
Babyfood, cereal, high protein, with apple and orange, prepared with whole milk;112;6.9;13.4;3.9;74.4;;;;;;;;;58;223;14.42;37;346;0.76;;;;
Babyfood, cereal, mixed, dry fortified;399;6.66;78.21;6.66;6.7;26.66;6.7;0;0.769;1.206;1.697;0;;33;800;30;100;467;10.66;58.3;0;4.21;1.5
Babyfood, cereal, mixed, prepared with whole milk;96;4.14;12.3;3.38;79.21;4.78;0.8;0;1.745;0.855;0.359;9;;42;220;10.43;20;166;0.59;0.3;1.1;0.47;0.4
Babyfood, cereal, mixed, with applesauce and bananas, junior, fortified;84;0.71;18.79;0.51;79.6;11.1;1;0;0.072;0.108;0.152;0;;5;91;6.81;7;111;1.01;15.9;0;0.68;0.3
Babyfood, cereal, mixed, with applesauce and bananas, strained;82;0.71;18.38;0.51;80;11.1;1;0;0.09;0.135;0.191;0;;5;91;6.81;7;111;1.01;15.9;0;0.03;0.3
Babyfood, cereal, mixed, with bananas, dry;391;10.7;77.1;4.6;4.5;6.68;7.8;0;0.846;1.223;1.734;0;;0;696;47.5;90;668;1.4;3.6;0;0.51;3.5
Babyfood, cereal, mixed, with bananas, prepared with whole milk;86;3.82;10;3.46;81.81;5.9;0.4;0;1.808;0.859;0.342;10;;48;153;3.63;18;178;0.49;0.4;1.2;0.44;0.5
Babyfood, cereal, mixed, with honey, prepared with whole milk;115;5;15.9;3.6;74.2;;;;;;;;;48;294;11.27;28;171;0.72;;;;
Babyfood, cereal, oatmeal, dry fortified;394;10.99;73.48;6.36;4.56;11.67;7.3;0;0.841;1.564;1.748;0;;21;1160;64.1;110;549;12.68;0;12.7;12.23;1.4
Babyfood, cereal, oatmeal, prepared with whole milk;116;5;15.3;4.1;74.5;;1.1;;2.258;;;11;;46;220;12.14;35;204;0.92;1.3;;;
Babyfood, cereal, oatmeal, with applesauce and bananas, junior, fortified;76;0.89;16.03;0.89;81.8;8.85;0.9;0;0.126;0.216;0.253;0;;4;6;7.5;11;97;7.5;13.9;0;0.59;0.6
Babyfood, cereal, oatmeal, with applesauce and bananas, strained;75;0.89;15.62;0.89;82.2;8.85;0.9;0;0.125;0.216;0.253;0;;4;6;7.5;11;97;7.5;13.9;0;0.59;2.2
Babyfood, cereal, oatmeal, with bananas, dry;399;6.67;78.07;6.67;4.7;26.66;5.2;0;1.267;1.429;2.186;0;;33;800;45;118;600;1.9;58.3;0;5;3
Babyfood, cereal, oatmeal, with bananas, prepared with whole milk;86;3.82;10;3.46;81.81;5.9;0.4;0;1.82;0.859;0.345;10;;48;153;3.63;18;178;0.49;0.4;1.2;0.44;0.5
Babyfood, cereal, oatmeal, with honey, dry;391;13.5;69.3;7;5.8;;;;;;;;;47;1154;67.23;146;259;3.7;0;;;
Babyfood, cereal, oatmeal, with honey, prepared with whole milk;115;5;15.3;3.9;74.5;;;;;;;;;49;289;11.09;35;170;0.93;;;;
Babyfood, cereal, rice with pears and apple, dry, instant fortified;389;6.6;88.5;0.9;2;1.35;2.6;0;0.185;0.252;0.231;0;;2;38;9;37;414;3.3;250;0;0.13;0.3
Babyfood, cereal, rice, dry fortified;390;6.65;83.14;2.19;5.13;4.85;1.3;0;0.234;0.42;0.784;0;;32;860;53.01;37;281;10.92;2.4;8.5;5;0.5
Babyfood, cereal, rice, prepared with whole milk;85;3.45;10.31;3.38;81.96;4.87;0;0;1.793;0.846;0.333;10;;42;168;3.63;25;151;0.49;0.2;1.2;0.44;0.2
Babyfood, cereal, rice, with applesauce and bananas, strained;80;1.2;17.1;0.4;81;2.24;1;0;0.114;0.104;0.102;0;;4;17;6.73;3;28;0.08;31.6;0;0.04;0.2
Babyfood, cereal, rice, with bananas, dry;404;8.7;79.9;4.2;4.7;16.7;1;0;0.978;0.986;1.503;0;;0;691;47.5;141;769;1.5;2;0;0.37;3.8
Babyfood, cereal, rice, with bananas, prepared with whole milk;86;3.57;10.49;3.32;81.81;6.13;0.1;0;1.798;0.826;0.294;10;;47;156;3.63;20;180;0.46;0.2;1.2;0.09;0.5
Babyfood, cereal, rice, with honey, prepared with whole milk;115;3.9;17.1;3.3;74.4;;;;;;;;;49;291;10.81;45;141;0.65;0;;;
Babyfood, cereal, whole wheat, with apples, dry fortified;402;6.6;83.2;4.8;1.7;26.66;6.7;0;0.639;1.277;1.866;0;;66;600;45;140;500;2.6;58.3;0;50;8.3
Babyfood, cereal, with egg yolks, junior;52;1.9;7.1;1.8;88.7;;0.9;0;0.61;0.79;0.3;63;;33;24;0.51;3;35;0.29;0.7;;;
Babyfood, cereal, with egg yolks, strained;51;1.9;7;1.8;88.8;;0.9;0;0.61;0.79;0.3;63;;33;24;0.47;3;39;0.29;0.7;;;
Babyfood, cereal, with eggs, strained;58;2.2;8;1.5;87.2;;;;0.49;0.61;0.33;51;;38;27;0.54;3;44;0.33;0.8;;;
Babyfood, cherry cobbler, junior;78;0.3;19.2;0.1;79.8;10.39;0.2;0;0.02;0.02;0.03;0;;0;5;0.1;2;45;0.05;9.3;0;0.03;0.5
Babyfood, cookie, baby, fruit;435;6.8;73.7;12.6;5.7;24.2;3.4;0;2.7;4.865;4.334;4;;9;83;2.9;30;425;0.8;1.5;0;1.48;3.2
Babyfood, cookies;433;11.8;67.1;13.2;5.9;24.2;0.2;0;2.352;5.99;2.878;12;;300;101;4.18;49;501;1.1;7;0;0.46;1.1
Babyfood, cookies, arrowroot;424;7.6;75.4;10;5.6;;0.2;;1.048;7.922;0.591;0;;319;32;3;22;156;0.53;5.5;0;3.86;0.5
Babyfood, corn and sweet potatoes, strained;68;1.26;15.23;0.28;82.62;4;1.8;0;0.053;0.071;0.123;1;;14;18;0.31;10;154;0.19;5;0;0.51;0.6
Babyfood, crackers, vegetable;477;8.4;66.85;19.6;2;13;4;0;1.966;15.779;1.022;0;;633;41;4.2;37;245;0.9;50.5;0;8.05;7.1
Babyfood, dessert, banana pudding, strained;68;1;14.14;0.8;83.5;10.55;0.8;0;0.264;0.277;0.111;29;;54;11;0.3;5;90;0.12;12;0.1;0.07;0.2
Babyfood, dessert, banana yogurt, strained;78;1.1;17.35;0.52;80.7;12.2;0.5;0;0.37;0.12;0.03;1;;14;30;0.14;10;100;0.26;13.9;0;0.02;0.1
Babyfood, dessert, blueberry yogurt, strained;77;0.5;17.05;0.7;81.4;13.62;0.4;0;0.452;0.192;0.019;4;;14;25;0.2;13;62;0.14;12.4;0;0.4;13.3
Babyfood, dessert, cherry vanilla pudding, junior;69;0.2;18.4;0.2;81;16.98;0.3;0;0.058;0.07;0.036;10;;0;5;0.17;2;33;0.03;1.1;0;0.01;0.2
Babyfood, dessert, cherry vanilla pudding, strained;68;0.2;17.8;0.3;81.5;9.15;0.3;0;0.087;0.105;0.053;10;;0;5;0.19;2;34;0.04;1.1;0;0.01;0.2
Babyfood, dessert, custard pudding, vanilla, junior;86;1.76;17.58;0.98;79.31;12.2;0.2;0;0.325;0.364;0.128;38;;26;54;0.22;5;68;0.3;0.4;0.5;0.09;0
Babyfood, dessert, custard pudding, vanilla, strained;85;1.6;16;2;79.9;11.5;0;0;1.01;0.68;0.16;8;;0;55;0.24;5;66;0.28;0.8;0.5;0.23;0
Babyfood, dessert, dutch apple, junior;79;0.2;19.18;0.16;80.32;17.89;1.4;0;0.025;0.006;0.045;0;;3;3;0.11;4;67;0.03;18;0;0.04;0.5
Babyfood, dessert, dutch apple, strained;75;0.2;19.74;0.4;79.5;17.89;1.4;0;0.19;0.08;0.01;0;;0;5;0.2;2;33;0.01;21.4;0;0.04;0.5
Babyfood, dessert, fruit dessert, without ascorbic acid, junior;63;0.3;17.2;0;82.2;12;0.6;0;0;0;0;0;;0;9;0.21;5;95;0.05;3;0;0.29;1.5
Babyfood, dessert, fruit dessert, without ascorbic acid, strained;59;0.3;16;0;83.4;12.6;0.6;0;0;0;0;0;;0;9;0.22;5;94;0.04;2.5;0;0.29;1.5
Babyfood, dessert, fruit pudding, orange, strained;80;1.1;17.7;0.9;79.8;;0.6;0;0.545;0.257;0.038;3;;20;32;0.1;5;86;0.17;9.1;;;
Babyfood, dessert, fruit pudding, pineapple, strained;81;1.3;20.3;0.3;77.6;10.28;0.7;0;0.099;0.109;0.041;0;;0;31;0.18;9;81;0.2;27.2;0;0;0
Babyfood, dessert, peach cobbler, junior;67;0.3;18.3;0;81.2;11.89;0.7;0;0;0;0;0;;0;4;0.1;2;56;0.03;20.5;0;0.31;1.1
Babyfood, dessert, peach cobbler, strained;65;0.3;17.8;0;81.8;10.62;0.7;0;0;0;0;0;;7;4;0.1;2;54;0.3;20.5;0;0.31;1.1
Babyfood, dessert, peach melba, junior;60;0.3;16.4;0;83;;;;;;;;;9;11;0.3;2;93;0.28;26;;;
Babyfood, dessert, peach melba, strained;60;0.2;16.5;0;82.9;;;;;;;;;9;10;0.33;2;83;0.28;31.4;;;
Babyfood, dessert, peach yogurt;77;0.9;17.6;0.18;80.87;11.11;0.4;0;0.117;0.048;0.005;4;;14;27;0.4;13;102;0.18;11.7;0;0;0
Babyfood, dessert, tropical fruit, junior;60;0.2;16.4;0;83.2;;;;;;;;;7;10;0.26;5;58;0.05;18.8;;;
Babyfood, dinner, apples and chicken, strained;65;2.16;10.88;1.38;85.4;6.06;1.8;0;0.347;0.411;0.35;5;;12;18;0.38;6;95;0.36;0.2;0;0.07;0.6
Babyfood, dinner, beef and rice, toddler;82;5;8.8;2.9;81.9;0;;;;;;;;32;11;0.69;8;120;0.92;3.9;;;
Babyfood, dinner, beef lasagna, toddler;77;4.2;10;2.1;82.3;0;;;;;;;;41;18;0.87;11;122;0.7;1.9;;;
Babyfood, dinner, beef noodle, junior;57;2.5;7.3;1.9;87.8;1.45;1.1;0;0.766;0.838;0.094;8;;26;8;0.43;7;46;0.4;1.4;0;0.47;4.6
Babyfood, dinner, beef noodle, strained;63;2.44;8.18;2.26;86.84;1.42;1.3;0;0.937;0.941;0.141;8;;15;10;0.41;10;87;0.6;0.1;0;0.31;1.6
Babyfood, dinner, beef with vegetables;96;2.03;6.36;6.93;84.3;2.16;1.8;0;2.84;3.12;0.9;12;;38;19;0.33;15;127;0.35;0;0;0.57;11.6
Babyfood, dinner, broccoli and chicken, junior;62;3.59;6.34;2.48;86.92;1.43;1.4;0;0.51;0.77;0.43;13;;17;37;0.52;12;170;0.39;17.7;0;0.6;73.5
Babyfood, dinner, chicken and rice;51;1.6;9.2;0.9;88;0.55;1.1;0;0.211;0.392;0.188;10;;25;18;0.2;8;60;0.25;1;0;0.11;1.8
Babyfood, dinner, chicken noodle, junior;74;3.53;7.8;3.23;85.05;2.67;1.7;0;0.341;1.814;1.07;8;;25;27;0.49;13;143;0.41;0.1;0;0.15;1.6
Babyfood, dinner, chicken noodle, strained;74;3.53;7.81;3.22;85.05;2.69;1.7;0;0.341;1.814;1.07;8;;25;27;0.49;13;143;0.41;0.1;0.1;0.21;1.9
Babyfood, dinner, chicken soup, strained;50;1.6;7.2;1.7;89.1;1.72;1.1;0;0.278;0.425;0.9;4;;16;37;0.27;5;66;0.22;1;0.1;0.51;6.9
Babyfood, dinner, chicken stew, toddler;78;5.2;6.4;3.7;83.3;1.68;0.6;0;1.1;1.7;0.77;29;;25;36;0.66;10;92;0.41;1.9;0.2;0.22;3.7
Babyfood, dinner, macaroni and cheese, junior;61;2.6;8.2;2;86.5;1.32;0.3;0;1.175;0.534;0.132;6;;183;51;0.3;7;44;0.32;1.3;0;0.03;0.2
Babyfood, dinner, macaroni and cheese, strained;67;3.14;8.95;2.11;85.25;1.27;0.7;0;1.291;0.581;0.103;7;;88;66;0.21;8;67;0.4;0.1;0;0.02;0.2
Babyfood, dinner, macaroni and tomato and beef, junior;59;2.5;9.4;1.1;86.7;2.43;1.1;0;0.411;0.447;0.079;4;;35;14;0.36;7;72;0.36;1.5;0;0.81;6.7
Babyfood, dinner, macaroni and tomato and beef, strained;61;2.36;9.45;1.47;86.34;2.09;1.2;0;0.486;0.594;0.193;7;;38;17;0.46;12;112;0.54;0.3;0;2.62;29.3
Babyfood, dinner, macaroni, beef and tomato sauce, toddler;82;4.34;11.53;1.9;81.81;0.37;1.1;0;0.705;0.782;0.14;7;;35;12;0.8;15;148;0.48;1.9;0;0.09;0.4
Babyfood, dinner, mixed vegetable, junior;34;1.01;7.88;0.11;90.6;3.08;1;0;0;0;0;0;;40;17;0.31;13;112;0.24;3.3;0;0.3;5.7
Babyfood, dinner, mixed vegetable, strained;41;1.2;9.5;0.1;88.7;;;;;;;;;38;22;0.33;11;121;0.16;2.8;;;
Babyfood, dinner, pasta with vegetables;60;1.7;8.4;2.1;87.3;1.2;1.5;0;1.23;0.58;0.144;5;;11;14;0.5;24;133;0.4;2.9;0;0.23;2.1
Babyfood, dinner, spaghetti and tomato and meat, junior;68;2.57;11.42;1.37;84.17;2.72;1.1;0;0.543;0.497;0.185;5;;30;15;0.53;11;122;0.53;0.2;0;0.07;0.8
Babyfood, dinner, spaghetti and tomato and meat, toddler;75;5.3;10.8;1;81.6;;;;;;;;;239;22;0.9;15;163;0.48;4.1;;;
Babyfood, dinner, sweet potatoes and chicken, strained;74;2.51;11.04;2.17;83.7;2.65;1.3;0;0.572;0.98;0.48;11;;22;30;0.45;13;200;0.37;0;0.1;0.58;1.3
Babyfood, dinner, turkey and rice, junior;56;2.37;9.57;0.92;86.64;1.25;1;0;0.239;0.304;0.233;4;;23;24;0.41;9;86;0.47;0.3;0;0.31;3
Babyfood, dinner, turkey and rice, strained;52;2.27;7.94;1.24;88.22;1.66;0.9;0;0.338;0.446;0.308;5;;19;18;0.29;8;91;0.4;0.2;0;0.14;1.5
Babyfood, dinner, turkey, rice, and vegetables, toddler;60;3.8;7.5;1.6;86.3;1.12;0.8;0;0.5;0.555;0.309;7;;176;11;0.4;14;107;0.61;0.3;0;0.15;2.5
Babyfood, dinner, vegetables and beef, junior;77;2.21;8.84;3.6;84.94;2.34;1.3;0;1.367;1.289;0.298;7;;31;17;0.35;10;145;0.38;0.2;0;0.49;5.2
Babyfood, dinner, vegetables and beef, strained;77;2.21;8.84;3.6;84.94;2.34;1.3;0;0.87;0.82;0.19;7;;31;17;0.35;10;145;0.38;0.2;0;0.49;5.2
Babyfood, dinner, vegetables and chicken, junior;53;2.04;8.66;1.12;87.76;1.46;1.1;0;0.302;0.402;0.269;7;;34;27;0.33;8;83;0.3;0.2;0;0.16;2.1
Babyfood, dinner, vegetables and dumplings and beef, junior;48;2.1;8;0.8;88.6;0;;;;;;;;52;14;0.47;7;47;0.33;0.8;;;
Babyfood, dinner, vegetables and dumplings and beef, strained;48;2;7.7;0.9;88.9;0;;;;;;;;49;14;0.39;6;46;0.4;0.8;;0.24;
Babyfood, dinner, vegetables and lamb, junior;51;2.1;7.1;1.7;88.6;0.94;1.1;0;0.696;0.69;0.154;5;;13;13;0.34;7;95;0.22;1.7;0;0.24;
Babyfood, dinner, vegetables and noodles and turkey, junior;52;1.8;7.6;1.5;88.7;;1.1;;;;;;;17;32;0.26;9;73;0.3;0.8;;;
Babyfood, dinner, vegetables and noodles and turkey, strained;44;1.2;6.8;1.2;90.3;;1.1;;;;;;;21;32;0.19;8;63;0.27;0.8;;;
Babyfood, dinner, vegetables and turkey, junior;53;1.72;7.55;1.74;88.5;1.36;0.9;0;0.485;0.687;0.391;4;;45;16;0.36;9;98;0.3;0.4;0;0.31;4.8
Babyfood, dinner, vegetables and turkey, strained;48;2.32;7.62;0.9;88.82;1.54;1.5;0;0.236;0.294;0.241;4;;20;27;0.37;13;102;0.7;0.7;0;0.3;3.9
Babyfood, dinner, vegetables chicken, strained;59;2.47;8.42;1.73;86.9;1.58;2.1;0;0.496;0.712;0.374;11;;24;27;0.53;14;158;0.48;0.1;0.1;0.32;3.4
Babyfood, dinner, vegetables, noodles and chicken, junior;64;1.7;9.1;2.2;86.2;;1.1;;;;;;;26;26;0.49;11;59;0.32;0.8;;;
Babyfood, dinner, vegetables, noodles and chicken, strained;63;2;7.9;2.5;87.2;;1.1;;;;;;;20;28;0.35;10;55;0.25;0.7;;;
Babyfood, finger snacks, GERBER, GRADUATES, PUFFS, apple and cinnamon;344;6.19;85.79;2.3;3.62;17.84;3.8;0;0.143;0.306;0.527;0;;13;535;24.74;60;196;17.46;1.3;0;10.33;1.3
Babyfood, fortified cereal bar, fruit filling;344;5.43;68.63;5.3;14;42;1.7;0;0.453;3.107;1.541;1;;157;1053;13.16;19;180;0.59;2.4;0;0.9;4.1
Babyfood, fruit and vegetable, apple and sweet potato;64;0.3;15.3;0.22;84;11.6;1.4;0;0.041;0.008;0.079;0;;3;8;0.2;6;149;0.1;6.4;0;0.16;0.8
Babyfood, fruit dessert, mango with tapioca;70;0.3;19;0.2;80;13;1.1;0;0.039;0.06;0.03;0;;4;8;0.2;6;66;0.03;15.8;0;0.66;2.5
Babyfood, fruit supreme dessert;73;0.5;17.18;0.2;81.6;14.87;2;0;0.03;0.025;0.068;0;;1;6;0.17;7;129;0.08;12.7;0;0.79;5.1
Babyfood, fruit, apple and blueberry, junior;62;0.2;16.6;0.2;82.8;8.83;1.8;0;0.024;0.019;0.073;0;;1;5;0.4;3;65;0.04;13.9;0;0.27;8.8
Babyfood, fruit, apple and blueberry, strained;61;0.2;16.3;0.2;83.1;13.93;1.8;0;0.024;0.019;0.073;0;;1;4;0.2;3;69;0.03;27.8;0;0.12;3.5
Babyfood, fruit, apple and raspberry, junior;58;0.2;15.4;0.2;84;12.96;2.1;0;0.032;0.008;0.063;0;;0;5;0.22;4;72;0.03;28.9;0;0.07;0.8
Babyfood, fruit, apple and raspberry, strained;58;0.2;15.6;0.2;83.8;12.96;2.1;0;0.033;0.008;0.062;0;;0;5;0.22;4;80;0.03;26.8;0;0.21;0.8
Babyfood, fruit, applesauce and apricots, junior;47;0.2;12.4;0.2;86.9;8.72;1.8;0;0.028;0.03;0.051;0;;0;6;0.26;4;109;0.03;17.9;0;0.04;0.5
Babyfood, fruit, applesauce and apricots, strained;44;0.2;11.64;0.2;87.7;9.25;1.8;0;0.024;0.037;0.045;0;;0;6;0.25;4;120;0.04;18.9;0;0.18;1
Babyfood, fruit, applesauce and cherries, junior;51;0;14.1;0;85.6;10.61;1.1;0;0;0;0;0;;1;1;0.3;4;132;0.03;42.8;0;0.06;1.2
Babyfood, fruit, applesauce and cherries, strained;51;0;14.1;0;85.63;10.81;1.1;0;0;0;0;0;;1;1;0.3;4;132;0.03;42.8;0;0.12;2
Babyfood, fruit, applesauce and pineapple, junior;39;0.1;10.5;0.1;89.1;;1.5;0;0.011;0.009;0.032;0;;2;4;0.1;4;76;0.03;26.8;;0.6;
Babyfood, fruit, applesauce and pineapple, strained;37;0.1;10.1;0.1;89.5;;1.5;0;0.01;0.009;0.032;0;;2;4;0.1;3;78;0.02;28.1;;0.6;
Babyfood, fruit, applesauce with banana, junior;66;0.37;16.16;0.1;83.14;4.35;1.6;0;0.04;0.01;0.05;0;;3;5;0.24;9;131;0.05;17.3;0;0.02;0.3
Babyfood, fruit, applesauce, junior;37;0;10.3;0;89.5;8.48;1.7;0;0;0;0;0;;1;5;0.22;3;77;0.04;37.8;0;0.6;0.3
Babyfood, fruit, applesauce, strained;41;0.2;10.8;0.2;88.6;9.87;1.7;0;0.032;0.008;0.056;0;;0;4;0.22;3;71;0.02;38.3;0;0.6;0.5
Babyfood, fruit, apricot with tapioca, junior;63;0.3;17.3;0;82.1;1.4;1.5;0;0;0;0;0;;0;8;0.27;4;125;0.04;17.9;0;0.6;0.4
Babyfood, fruit, apricot with tapioca, strained;60;0.3;16.3;0;83.1;1.41;1.5;0;0;0;0;0;;0;9;0.3;4;121;0.05;21.6;0;0.1;0.4
Babyfood, fruit, banana and strawberry, junior;109;0.71;25.78;0.37;72.23;19.29;1.4;0;0.121;0.036;0.084;0;;1;0;0.14;30;395;0.23;12.9;0;0.12;0.6
Babyfood, fruit, bananas and pineapple with tapioca, junior;68;0.2;18.4;0.1;81.1;8.41;1.6;0;0.036;0.009;0.02;0;;0;7;0.13;6;78;0.03;21.2;0;0.02;0.6
Babyfood, fruit, bananas and pineapple with tapioca, strained;65;0.2;17.8;0;81.7;10.73;1.6;0;0;0;0;0;;0;7;0.23;6;68;0.04;19.2;0;0.06;0.6
Babyfood, fruit, bananas with apples and pears, strained;83;0.9;19.31;0.22;79;12.76;1.4;0;0.106;0.028;0.085;0;;2;5;0.3;25;233;0.1;13.9;0;0.08;0.6
Babyfood, fruit, bananas with tapioca, junior;67;0.4;17.8;0.2;81.5;7.1;1.6;0;0.076;0.018;0.037;0;;0;8;0.3;12;108;0.07;25.7;0;0.6;0.2
Babyfood, fruit, bananas with tapioca, strained;56;0.4;15.3;0.1;84;0.38;1.6;0;0.035;0.01;0.019;0;;0;5;0.2;10;88;0.06;16.7;0;0.6;0
Babyfood, fruit, guava and papaya with tapioca, strained;63;0.2;17;0.1;82.5;;;;;;;;;4;7;0.2;5;74;0.06;80.9;;;
Babyfood, fruit, papaya and applesauce with tapioca, strained;70;0.2;18.9;0.1;80.6;;1.4;;;;;;;5;7;0.44;5;79;0.03;113.1;;;
Babyfood, fruit, peaches, junior;65;0.94;14.48;0.33;83.65;11.5;1.3;0;0.02;0.01;0.04;0;;4;4;0.23;7;195;0.11;46.1;0;1.99;6.6
Babyfood, fruit, peaches, strained;65;0.94;14.48;0.33;83.65;11.5;1.3;0;0.02;0.01;0.04;0;;4;4;0.23;7;195;0.11;46.1;0;1.99;6.6
Babyfood, fruit, pears and pineapple, junior;44;0.3;11.4;0.2;87.8;7.36;2.6;0;0.013;0.031;0.058;0;;0;10;0.21;7;118;0.13;16.8;0;0.08;3
Babyfood, fruit, pears and pineapple, strained;41;0.3;10.9;0.1;88.5;7.79;2.6;0;0.007;0.016;0.029;0;;0;10;0.25;7;116;0.07;27.5;0;0.04;1.6
Babyfood, fruit, pears, junior;44;0.3;11.6;0.1;87.8;7.34;2.8;0;0.006;0.021;0.023;0;;1;8;0.25;9;115;0.08;22;0;0.6;3.4
Babyfood, fruit, pears, strained;42;0.3;10.8;0.2;88.4;6.98;2.8;0;0.012;0.042;0.046;0;;1;8;0.24;8;130;0.08;24.5;0;0.09;3.2
Babyfood, fruit, plums with tapioca, without ascorbic acid, junior;74;0.1;20.5;0;79.2;13.64;1.2;0;0;0;0;0;;0;6;0.22;4;83;0.08;0.8;0;0.6;3.4
Babyfood, fruit, plums with tapioca, without ascorbic acid, strained;71;0.1;19.7;0;80;13.34;1.2;0;0;0;0;0;;0;6;0.2;4;85;0.08;1.1;0;0.14;3.5
Babyfood, fruit, prunes with tapioca, without ascorbic acid, junior;70;0.6;18.7;0.1;80.1;10.97;2.7;0;0.008;0.066;0.022;0;;2;15;0.33;10;162;0.1;0.8;;0.11;15.8
Babyfood, fruit, prunes with tapioca, without ascorbic acid, strained;69;0.6;18.5;0.1;80.3;10.97;2.7;0;0.008;0.066;0.022;0;;5;15;0.35;10;177;0.09;0.8;0;0.6;15.6
Babyfood, fruit, tutti frutti, junior;69;0.4;16;0.4;82.9;9.41;0.4;0;0.11;0.148;0.061;15;;17;14;0.3;4;47;0.19;7.2;0;0.15;0.6
Babyfood, fruit, tutti frutti, strained;66;0.4;15.48;0.3;83.5;9.29;0.6;0;0.087;0.113;0.043;15;;25;15;0.2;4;46;0.8;12.4;0;0.11;0.4
Babyfood, grape juice, no sugar, canned;62;0;15.38;0;84.4;15.3;0;0;0;0;0;0;;10;12;0.3;10;90;0.05;33.8;0;0;16.9
Babyfood, green beans and turkey, strained;51;4.1;5.35;1.5;87.5;1.39;1.4;0;0.5;0.27;0.42;11;;11;31;0.7;22;188;0.6;2.2;;0.45;14.8
Babyfood, green beans, dices, toddler;29;1.2;5.7;0.2;92.6;1.06;1.3;0;0.044;0.008;0.102;0;;37;27;0.4;19;116;0.1;1.7;0;0.31;11
Babyfood, juice treats, fruit medley, toddler;347;0;86.68;0.02;12.89;57.4;0;0;0;0;0;0;;89;12;0.24;7;54;0.03;8;0;0.01;0
Babyfood, juice, apple;47;0;11.7;0.1;88;10.7;0.1;0;0.018;0.002;0.031;0;;8;4;0.57;3;91;0.03;57.9;0;0.6;0
Babyfood, juice, apple - cherry;47;0.2;11.2;0.1;88.2;10.5;0.3;0;0.02;0;0.03;0;;4;7;0.35;3;110;0.03;32.1;0;0.02;0.2
Babyfood, juice, apple and grape;46;0.1;11.34;0.2;88.1;10.9;0.1;0;0.04;0.009;0.059;0;;0;6;0.39;6;90;0.04;31.5;0;0;0
Babyfood, juice, apple and peach;43;0.2;10.5;0.1;89;9.59;0.1;0;0.018;0.002;0.031;0;;0;3;0.56;3;97;0.03;58.5;0;0.15;0.5
Babyfood, juice, apple and prune;72;0.2;18.1;0.1;81.3;10.58;0.1;0;0.018;0.006;0.031;0;;8;9;0.95;7;148;0.05;67.5;0;0.05;1.3
Babyfood, juice, apple, with calcium;46;0.06;11.1;0.1;88.3;9;0.4;0;0.018;0.005;0.032;0;;3;127;0.2;6;92;0.03;21.2;0;0;0
Babyfood, juice, apple-sweet potato;47;0.3;11.4;0.1;87.9;9.6;0.5;0;0.03;0.01;0.05;0;;5;15;0.3;7;137;0.08;34.1;0;0.34;0.7
Babyfood, juice, fruit punch, with calcium;52;0.2;12.7;0.1;86.5;10.6;0.4;0;0.02;0.004;0.029;0;;4;64;0.3;7;86;0.04;21.2;0;0.01;0.1
Babyfood, juice, mixed fruit;47;0.1;11.7;0.1;87.9;8.46;0.1;0;0.015;0.006;0.039;0;;8;8;0.34;5;101;0.03;63.6;0;0.04;0.9
Babyfood, juice, orange;45;0.6;10.2;0.3;88.5;8.26;0.1;0;0.035;0.05;0.06;0;;0;12;0.17;9;184;0.06;62.5;0;0.04;0.1
Babyfood, juice, orange and apple;43;0.4;10.1;0.2;88.9;;;;;;;;;3;10;0.2;5;138;0.03;76.9;;;
Babyfood, juice, orange and apple and banana;47;0.4;11.5;0.1;87.6;10.03;0.1;0;0.016;0.007;0.027;0;;0;5;0.35;6;134;0.03;32.1;0;0.02;0.1
Babyfood, juice, orange and apricot;46;0.8;10.9;0.1;87.8;;0.1;0;0.011;0.022;0.02;0;;6;6;0.38;7;199;0.04;85.9;;0.6;
Babyfood, juice, orange and banana;50;0.7;11.9;0.1;86.9;;;;;;;;;3;17;0.11;14;200;0.09;34;;;
Babyfood, juice, orange and pineapple;48;0.5;11.7;0.1;87.3;;0.1;0;0.01;0.014;0.024;0;;2;8;0.42;9;141;0.04;53.4;;0.6;
Babyfood, juice, orange-carrot;43;0.5;9.9;0.1;89.1;8.4;0.4;0;0.01;0.01;0.03;0;;10;16;0.2;10;174;0.07;34.1;0;0.29;1.5
Babyfood, juice, pear;43;0;11.86;0;87.9;7.28;0.1;0;0;0;0;0;;8;12;0;8;130;0.08;33.8;0;0.09;3.4
Babyfood, juice, prune and orange;70;0.6;16.8;0.3;81.9;;;;;;;;;2;12;0.87;8;181;0.04;63.8;;;
Babyfood, macaroni and cheese, toddler;82;3.5;11.2;2.6;81.7;0.79;0.5;0;1.53;0.7;0.17;7;;264;102;0.6;9;18;0.43;0;0;0.03;0.2
Babyfood, mashed cheddar potatoes and broccoli, toddlers;48;1.11;7.47;1.47;88.97;1.17;1.2;0;0.875;0.37;0.092;4;;176;20;0.16;8;118;0.16;1.5;0;0.09;8.1
Babyfood, meat, beef with vegetables, toddler;69;3.5;8.72;2.1;85.23;1.18;1.8;0;0.847;0.92;0.108;12;;26;11;0.5;11;168;0.87;2.5;0;0.37;3.2
Babyfood, meat, beef, junior;81;12.03;2.43;2.52;82.44;0;0;0;1.18;0.95;0.16;51;;41;5;0.98;11;187;2.22;2.1;0.4;0.37;0.6
Babyfood, meat, beef, strained;81;12.03;2.43;2.52;82.44;0;0;0;1.18;0.95;0.16;51;;41;5;0.98;11;187;2.22;2.1;0.4;0.37;0.6
Babyfood, meat, chicken sticks, junior;188;14.6;1.5;14.4;68.3;1.4;0.2;0;4.094;6.267;2.986;78;;267;73;1.56;14;106;1.01;1.7;0.1;0.37;0.4
Babyfood, meat, chicken, junior;146;14;0;9.6;76;0;0;0;2.47;4.33;2.33;59;;49;55;0.99;11;122;1.01;1.5;0;0.4;1.7
Babyfood, meat, chicken, strained;130;13.7;0.1;7.9;77.5;0;0;0;2.03;3.56;1.92;61;;49;64;1.4;13;141;1.21;1.7;0.3;0.25;1
Babyfood, meat, ham, junior;97;11.3;3.7;3.8;80.5;0;0;0;1.271;1.804;0.516;29;;44;5;1.01;11;210;1.7;2.1;0.4;0.4;0
Babyfood, meat, ham, strained;97;11.3;3.7;3.8;80.5;0;0;0;1.267;1.803;0.51;24;;44;6;1.03;13;204;2.25;2.1;0.4;0.13;0
Babyfood, meat, lamb, junior;112;15.2;0;5.2;79.6;0;0;0;2.56;2.06;0.22;38;;42;7;1.66;10;211;2.6;1.7;0.1;0.4;
Babyfood, meat, lamb, strained;94;14.07;0.85;3.41;81.06;0;0;0;1.65;1.27;0.31;36;;43;7;1.19;13;193;2.43;1.2;0.1;0.19;0.6
Babyfood, meat, meat sticks, junior;184;13.4;1.1;14.6;69.5;0.8;0.2;0;5.82;6.48;1.59;70;;267;34;1.38;11;114;1.9;2.4;0.2;0.28;0.5
Babyfood, meat, pork, strained;124;14;0;7.1;78.4;0;0;0;2.4;3.58;0.78;48;;42;5;1;10;223;2.27;1.8;;0.4;
Babyfood, meat, turkey sticks, junior;188;13.7;1.4;14.2;69.8;1.4;0.2;0;4.143;4.671;3.615;65;;295;83;0.92;10;120;2.4;1.5;0.4;0.12;0
Babyfood, meat, turkey, junior;111;11.5;1.4;6.2;80.32;0;0;0;1.641;2.384;1.741;58;;49;41;0.7;12;135;1.77;0;0.8;0.08;0
Babyfood, meat, turkey, strained;111;11.5;1.4;6.2;80.32;0;0;0;1.641;2.384;1.741;58;;49;41;0.7;12;135;1.77;2.2;0.8;0.08;0
Babyfood, meat, veal, strained;81;13.12;1.51;2.45;82.37;0;0;0;1.063;1.054;0.157;33;;39;6;0.76;11;170;2.5;0;0.7;0.28;0
Babyfood, mixed fruit juice with low fat yogurt;74;2.4;14.68;0.8;81.5;10.8;0.4;0;0.517;0.219;0.022;3;;36;81;0.2;10;137;0.14;33.9;0;0.03;0.2
Babyfood, mixed fruit yogurt, strained;75;0.8;16.23;0.8;81.8;11.74;0.4;0;0.517;0.219;0.022;0;;16;28;0.2;4;62;0.11;11.7;0;0.13;0.5
Babyfood, oatmeal cereal with fruit, dry, instant, toddler fortified;402;10.5;74.1;7.05;5.4;11.09;7.8;0;1.572;3.008;2.29;0;;0;286;14.3;107;346;5.7;2.7;0;2.48;7.5
Babyfood, peaches, dices, toddler;51;0.5;11.8;0.2;87.4;9.49;0.8;0;0.016;0.046;0.078;0;;9;6;0.2;8;83;0.12;31.3;0;0.83;2.9
Babyfood, pears, dices, toddler;57;0.3;13.6;0.1;85.6;8.66;1.2;0;0.01;0.043;0.046;0;;6;10;0.2;7;51;0.09;31.3;0;0.11;4
Babyfood, peas and brown rice;64;3.4;11.49;0.5;84.1;2.89;2.5;0;0.1;0.18;0.18;0;;6;14;1.5;25;93;0.46;3;0;0.07;12.6
Babyfood, peas, dices, toddler;64;3.9;10.3;0.8;84.6;4.13;3.9;0;0.14;0.07;0.37;0;;48;21;1;19;81;0.5;6;0;0.45;18
Babyfood, plums, bananas and rice, strained;57;1.1;12.7;0.3;85.6;9.3;1.3;0;0.06;0.12;0.07;0;;0;3;0;11;265;0.13;12.3;0;0.24;5.7
Babyfood, potatoes, toddler;52;1;11.73;0.1;86.8;0.91;0.9;0;0.015;0.002;0.025;0;;57;4;0.2;15;110;0.17;10.5;0;0.02;0.2
Babyfood, pretzels;397;10.8;82.2;2;4;3.08;2.3;0;0.4;0.238;1.054;0;;269;25;3.77;28;137;0.78;3.8;0;0.28;0.3
Babyfood, prunes, without vitamin c, strained;100;1;23.52;0.2;74.3;14.28;2.7;0;0.02;0.13;0.04;0;;1;21;0.4;17;306;0.2;1.3;0;0.55;22.1
Babyfood, ravioli, cheese filled, with tomato sauce;99;3.6;16.3;2.2;76.5;0.59;0.1;0;0.96;0.57;0.48;7;;282;54;0.8;7;32;0.35;0.1;0;0.42;9.4
Babyfood, rice and apples, dry;396;6.7;86.89;2.4;3.2;3.22;3;0;0.503;0.615;0.92;0;;16;850;37;15;410;1.4;0;0;0.22;1.5
Babyfood, rice cereal, dry, EARTHS BEST ORGANIC WHOLE GRAIN, fortified only with iron;386;7.5;78.06;4.9;8.61;0.12;0.5;0;0.919;1.26;2.06;0;;7;15;47.53;112;184;1.84;2.4;0;5;0
Babyfood, snack, GERBER GRADUATE FRUIT  STRIPS, Real Fruit Bars;330;0.82;76.61;2.24;19.09;68.65;2;0;0.364;0.092;0.664;0;;14;18;1.05;9;312;0.14;179.9;0;0.96;2.5
Babyfood, snack, GERBER, GRADUATES, YOGURT MELTS;380;14.29;71.82;4;6;57.14;2.3;0;2.236;0.968;0.194;0;;286;457;0;53;714;1.77;57.1;0.1;6.43;12.2
Babyfood, tropical fruit medley;46;0.31;12.22;0.14;87.14;9.78;1.3;0;0;0;0;0;;0;0;0;5;141;0.05;15.9;0;0.1;0.8
Babyfood, vegetable and brown rice, strained;69;1.9;12.1;1.5;84.1;2.39;1.1;0;0.14;0.97;0.32;0;;14;14;0.4;15;135;0.22;0.3;0;0.15;13.4
Babyfood, vegetable, butternut squash and corn;50;2;9.26;0.6;87.3;2.93;2;0;0.095;0.166;0.28;0;;5;32;0.4;26;352;0.3;4.9;0;0.08;2.4
Babyfood, vegetable, green beans and potatoes;62;2.2;9;1.9;86.2;2.35;1.4;0;1.117;0.539;0.132;5;;18;60;0.5;20;148;0.3;1.1;0;0.08;1.4
Babyfood, vegetables, beets, strained;34;1.3;7.7;0.1;90.1;6.09;1.9;0;0.016;0.019;0.036;0;;83;14;0.32;14;182;0.12;2.4;0;0.03;0.2
Babyfood, vegetables, carrots, junior;32;0.8;7.2;0.2;91;3.16;1.7;0;0.036;0.009;0.093;0;;49;23;0.39;11;202;0.18;5.5;0;0.52;12.5
Babyfood, vegetables, carrots, strained;26;0.8;6;0.1;92.3;3.64;1.7;0;0.018;0.004;0.047;0;;69;22;0.37;9;196;0.15;5.7;0;0.52;14.4
Babyfood, vegetables, corn, creamed, junior;65;1.4;16.25;0.4;81.4;1.48;2.1;0;0.074;0.116;0.178;1;;52;4;0.27;8;81;0.23;2.2;0;0.04;0
Babyfood, vegetables, corn, creamed, strained;57;1.4;14.1;0.4;83.6;1.23;2.1;0;0.076;0.116;0.176;1;;43;20;0.28;8;90;0.19;2.1;0;0.04;0
Babyfood, vegetables, garden vegetable, strained;32;2.3;6.8;0.2;90;2.57;1.5;0;0.035;0.011;0.09;0;;31;28;0.83;21;168;0.26;5.7;0;0.52;24.5
Babyfood, vegetables, green beans, junior;24;1.2;5.8;0.1;92.5;1.08;1.9;0;0.023;0.004;0.052;0;;5;65;1.08;22;128;0.19;8.4;0;0.32;11.1
Babyfood, vegetables, green beans, strained;27;1.2;6.29;0.17;91.85;1.88;2.2;0;0.039;0;0.116;0;;7;39;0.67;20;146;0.22;0.3;0;0.07;42.4
Babyfood, vegetables, mix vegetables junior;36;1.4;8.2;0.4;89.4;1.78;1.5;0;0.079;0.025;0.186;0;;36;11;0.41;11;170;0.27;2.5;0;0.52;7.4
Babyfood, vegetables, mix vegetables strained;36;1;8.25;0.5;89.8;1.57;1.5;0;0.089;0.118;0.194;0;;0;13;0.32;10;127;0.15;1.7;0;0.24;7
Babyfood, vegetables, peas, strained;50;3.27;8.36;0.43;87.52;2.01;2;0;0.07;0.05;0.2;0;;5;18;0.95;17;106;0.47;0.6;0;0.02;15.5
Babyfood, vegetables, spinach, creamed, strained;37;2.5;5.7;1.3;89.6;2.33;1.8;0;0.702;0.332;0.133;5;;49;89;0.62;55;191;0.31;8.7;0;0.83;196.7
Babyfood, vegetables, squash, junior;24;0.81;5.73;0.2;92.66;3.24;0.9;0;0.02;0.02;0.04;0;;5;24;0.32;14;185;0.19;0.3;0;0.55;4.7
Babyfood, vegetables, squash, strained;28;0.81;5.73;0.2;92.66;3.37;0.9;0;0.02;0.02;0.04;0;;5;24;0.32;14;185;0.19;0.3;0;0.55;4.7
Babyfood, vegetables, sweet potatoes strained;57;1.1;13.2;0.1;84.8;4.05;1.5;0;0.021;0.004;0.044;0;;22;16;0.37;13;263;0.21;9.9;0;0.52;1.4
Babyfood, vegetables, sweet potatoes, junior;60;1.1;14;0.1;84.1;4.24;1.5;0;0.021;0.004;0.044;0;;18;16;0.39;12;243;0.11;9.6;0;0.52;1.5
Babyfood, water, bottled, GERBER, without added fluoride;0;0;0;0;99.9;0;0;0;0;0;0;0;;0;0;0;0;0;0;0;0;0;0
Babyfood, yogurt, whole milk, with fruit, multigrain cereal and added DHA fortified;98;3.4;13.22;3.53;79.16;11.46;0.3;0;1.84;0.916;0.367;14;;41;107;0.15;15;149;0.59;1.4;0.1;0.07;0.3
Babyfood, yogurt, whole milk, with fruit, multigrain cereal and added iron fortified;92;3.05;13;3.08;80.21;11.46;0.6;0;1.582;0.74;0.405;10;;38;98;4.18;15;143;0.54;3.6;0;0.09;0.9
Bacon and beef sticks;517;29.1;0.8;44.2;21.6;0.8;0;0;16;21.9;4.3;102;;1420;14;1.86;17;385;3.23;0;;;1.6
Bacon bits, meatless;476;32;28.6;25.9;8;0;10.2;0;4.055;6.225;13.548;0;;1770;101;0.72;95;145;1.87;1.9;0;6.9;0
Bacon, meatless;309;11.69;5.31;29.52;48.98;0;2.6;0;4.622;7.095;15.441;0;;1465;23;2.41;19;170;0.42;0;0;6.9;0
Bacon, pre-sliced, reduced/low sodium, unprepared;407;12.53;0.83;39.27;45.01;0.83;0;0;;;;;;470;4;0.42;12;506;1.19;0;;0.43;0
Bacon, turkey, low sodium;253;13.33;4.8;20;58.93;0;0;0;6.667;8.571;4.275;100;;900;10;0.72;19;156;1.61;24;0.2;2.7;10.8
Bacon, turkey, microwaved;368;29.5;4.24;25.87;34.46;4.24;0;0;6.933;9.382;6.871;153;;2021;163;2.63;30;666;4.71;0;1.2;0.14;0
Bacon, turkey, unprepared;226;15.94;1.89;16.93;61.83;;;0;4.52;6.223;4.699;86;;1069;80;1.4;16;349;2.54;;;0.11;
Bagels, cinnamon-raisin;274;9.8;55.2;1.7;32;5.98;2.3;0;0.274;0.175;0.671;0;;407;19;3.8;28;148;1.13;0.7;0;0.31;0.7
Bagels, cinnamon-raisin, toasted;294;10.6;59.3;1.8;26.9;6.43;2.5;0;0.295;0.188;0.722;0;;370;20;4.09;23;163;0.81;0.6;0;0.34;0.8
Bagels, egg;278;10.6;53;2.1;32.7;;2.3;;0.421;0.42;0.642;24;;505;13;3.98;25;68;0.77;0.6;;;
Bagels, multigrain;241;9.9;47.47;1.24;39.4;8.66;6.2;0;0;0.314;0.7;6;;359;124;2.23;85;204;1.52;0;0;0.66;0.6
Bagels, oat bran;255;10.7;53.3;1.2;32.9;1.63;3.6;0;0.191;0.249;0.486;0;;590;12;3.08;31;115;0.9;0.2;0;0.33;0.4
Bagels, plain, enriched, with calcium propionate (includes onion, poppy, sesame);264;10.56;52.38;1.32;33.81;8.43;1.6;0;0.36;0.39;0.526;0;;422;219;3.57;29;107;0.83;0;0;7.46;0.2
Bagels, plain, enriched, with calcium propionate (includes onion, poppy, sesame), toasted;287;11.14;57.39;1.43;28.27;9.14;1.8;0;0.229;0.245;0.554;0;;457;15;4.5;24;116;1.3;0;0;0.12;1
Bagels, plain, enriched, without calcium propionate (includes onion, poppy, sesame);275;10.5;53.4;1.6;32.6;;2.3;;0.22;0.131;0.696;0;;534;18;3.56;29;101;0.88;0;;;
Bagels, plain, unenriched, with calcium propionate (includes onion, poppy, sesame);275;10.5;53.4;1.6;32.6;;2.3;;0.22;0.131;0.696;0;;534;74;1.36;29;101;0.88;0;;;
Bagels, plain, unenriched, without calcium propionate(includes onion, poppy, sesame);275;10.5;53.4;1.6;32.6;;2.3;;0.22;0.131;0.696;0;;534;18;1.36;29;101;0.88;0;;;
Bagels, wheat;250;10.2;48.89;1.53;37.55;6.12;4.1;0;0;0.29;0.936;0;;439;20;2.76;51;165;1.1;0;0;0.32;1.5
Bagels, whole grain white;255;9.3;54.52;0;34.52;9.3;4.7;0;0;0;0;0;;372;93;4.19;41;176;1.62;0;0;0.24;0.5
Baking chocolate, MARS SNACKFOOD US, M&M's Milk Chocolate Mini Baking Bits;502;4.78;68.4;23.36;1.5;62.54;2.7;;14.466;;;15;;68;116;1.23;;;;0.6;;;
Baking chocolate, MARS SNACKFOOD US, M&M's Semisweet Chocolate Mini Baking Bits;517;4.44;65.96;26.15;1.27;53.07;6.7;;15.618;;;3;;2;34;2.91;;;;0;;;
Baking chocolate, mexican, squares;426;3.64;77.41;15.59;1.59;69.4;4;0;8.606;5.044;1.162;0;;3;34;2.18;95;397;1.26;0.1;0;0.36;2.2
Baking chocolate, unsweetened, liquid;472;12.1;36.2;47.7;0.9;0;18.1;;25.29;9.23;10.7;0;;12;54;4.15;265;1166;3.68;0;;;
Baking chocolate, unsweetened, squares;642;14.32;28.42;52.31;1.34;0.91;16.6;0;32.277;16.068;1.551;2;;24;101;17.4;327;830;9.63;0;0;0.4;9.7
Balsam-pear (bitter gourd), leafy tips, cooked, boiled, drained, with salt;32;3.6;6.16;0.2;88.69;1.04;1.9;;;;;0;;249;42;1.02;94;602;0.3;55.6;0;1.45;163.1
Balsam-pear (bitter gourd), leafy tips, cooked, boiled, drained, without salt;34;3.6;6.68;0.2;88.69;1.04;1.9;0;0.032;0.005;0.083;0;;13;42;1.02;94;602;0.3;55.6;0;1.45;163.1
Balsam-pear (bitter gourd), leafy tips, raw;30;5.3;3.29;0.69;89.25;;;;;;;0;;11;84;2.04;85;608;0.3;88;0;;
Balsam-pear (bitter gourd), pods, cooked, boiled, drained, with salt;19;0.84;4.32;0.18;93.95;1.95;2;;;;;0;;242;9;0.38;16;319;0.77;33;0;0.14;4.8
Balsam-pear (bitter gourd), pods, cooked, boiled, drained, without salt;19;0.84;4.32;0.18;93.95;1.95;2;0;0.014;0.033;0.078;0;;6;9;0.38;16;319;0.77;33;0;0.14;4.8
Balsam-pear (bitter gourd), pods, raw;17;1;3.7;0.17;94.03;;2.8;;;;;0;;5;19;0.43;17;296;0.8;84;0;;
Bamboo shoots, canned, drained solids;19;1.72;3.22;0.4;94.32;1.89;1.4;0;0.092;0.009;0.178;0;;7;8;0.32;4;80;0.65;1.1;0;0.63;0
Bamboo shoots, cooked, boiled, drained, with salt;11;1.53;1.52;0.22;95.92;;1;;0.051;0.005;0.098;0;;240;12;0.24;3;533;0.47;0;0;;
Bamboo shoots, cooked, boiled, drained, without salt;12;1.53;1.92;0.22;95.92;;1;;0.051;0.005;0.098;0;;4;12;0.24;3;533;0.47;0;0;;
Bamboo shoots, raw;27;2.6;5.2;0.3;91;3;2.2;0;0.069;0.007;0.134;0;;4;13;0.5;3;533;1.1;4;0;1;0
Bananas, dehydrated, or banana powder;346;3.89;88.28;1.81;3;47.3;9.9;0;0.698;0.153;0.337;0;;3;22;1.15;108;1491;0.61;7;0;0.39;2
Bananas, overripe, raw;85;0.73;20.1;0.22;78.3;;1.7;;;;;;;;;;;;;9.7;;;0.2
Bananas, raw;89;1.09;22.84;0.33;74.91;12.23;2.6;0;0.112;0.032;0.073;0;;1;5;0.26;27;358;0.15;8.7;0;0.1;0.5
Bananas, ripe and slightly ripe, raw;97;0.74;23;0.29;75.3;;1.7;;;;;;;0;5;0;28;326;0.16;12.3;;;0.1
Baobab powder;250;3.69;79.65;0.47;10.92;;44.5;;0.244;0.169;0.163;;;10;342;8.42;158;2189;0.92;173.2;;;
Barbecue loaf, pork, beef;173;15.84;6.4;8.9;64.82;;0;;3.17;4.14;0.81;37;;1334;55;1.16;17;329;2.46;0;0.9;;
Barley flour or meal;345;10.5;74.52;1.6;12.11;0.8;10.1;0;0.335;0.205;0.771;0;;4;32;2.68;96;309;2;0;0;0.57;2.2
Barley malt flour;361;10.28;78.3;1.84;8.21;0.8;7.1;0;0.386;0.254;0.953;0;;11;37;4.71;97;224;2.06;0.6;0;0.57;2.2
Barley, hulled;354;12.48;73.48;2.3;9.44;0.8;17.3;0;0.482;0.295;1.108;0;;12;33;3.6;133;452;2.77;0;0;0.57;2.2
Barley, pearled, cooked;123;2.26;28.22;0.44;68.8;0.28;3.8;0;0.093;0.057;0.214;0;;3;11;1.33;22;93;0.82;0;0;0.01;0.8
Barley, pearled, raw;352;9.91;77.72;1.16;10.09;0.8;15.6;0;0.244;0.149;0.56;0;;9;29;2.5;79;280;2.13;0;0;0.02;2.2
Basil, fresh;23;3.15;2.65;0.64;92.06;0.3;1.6;0;0.041;0.088;0.389;0;;4;177;3.17;64;295;0.81;18;0;0.8;414.8
Beans, adzuki, mature seed, cooked, boiled, with salt;128;7.52;24.77;0.1;66.29;;7.3;;0.036;0.009;0.021;0;;244;28;2;52;532;1.77;0;0;;
Beans, adzuki, mature seeds, canned, sweetened;237;3.8;55.01;0.03;40.58;;;;0.011;0.003;0.006;0;;218;22;1.13;31;119;1.56;0;0;;
Beans, adzuki, mature seeds, cooked, boiled, without salt;128;7.52;24.77;0.1;66.29;;7.3;;0.036;0.009;0.021;0;;8;28;2;52;532;1.77;0;0;;
Beans, adzuki, mature seeds, raw;329;19.87;62.9;0.53;13.44;;12.7;;0.191;0.05;0.113;0;;5;66;4.98;127;1254;5.04;0;0;;
Beans, baked, canned, no salt added;105;4.8;20.49;0.4;72.6;7.78;5.5;0;0.103;0.035;0.172;0;;1;50;0.29;32;296;1.4;3.1;0;0.15;0.8
Beans, baked, canned, plain or vegetarian;94;4.75;21.14;0.37;72;7.96;4.1;0;0.071;0.095;0.121;0;;343;34;1.19;27;224;2.28;0;0;0.15;0.8
Beans, baked, canned, with beef;121;6.38;16.91;3.45;71.33;;;;1.677;1.385;0.205;22;;475;45;1.6;25;320;1.2;1.8;0;;
Beans, baked, canned, with franks;142;6.75;15.39;6.57;69.34;6.53;6.9;0;2.352;2.83;0.836;6;;430;48;1.73;28;235;1.87;2.3;0;0.16;1
Beans, baked, canned, with pork;106;5.19;19.99;1.55;71.46;;5.5;;0.599;0.673;0.199;7;;414;53;1.7;34;309;1.46;2;0;;
Beans, baked, canned, with pork and sweet sauce;105;4.52;21.57;0.89;71.48;8.23;4.4;0;0.231;0.222;0.4;7;;391;39;1.4;30;231;0.51;0;0;0.04;0.4
Beans, baked, canned, with pork and tomato sauce;94;5.15;18.69;0.93;73.5;5.67;4;0;0.293;0.277;0.157;7;;437;56;3.24;34;295;5.48;3;0;0.1;0.5
Beans, baked, home prepared;155;5.54;21.63;5.15;65.17;;5.5;;1.948;2.133;0.74;5;;422;61;1.99;43;358;0.73;1.1;0;;
Beans, black turtle, mature seeds, canned;91;6.03;16.55;0.29;75.64;0.23;6.9;0;0.075;0.025;0.125;0;;384;35;1.9;35;308;0.54;2.7;0;0.62;2.3
Beans, black turtle, mature seeds, cooked, boiled, with salt;130;8.18;24.35;0.35;65.74;0.32;8.3;0;0.089;0.03;0.149;0;;239;55;2.85;49;433;0.76;0;0;0.87;3.3
Beans, black turtle, mature seeds, cooked, boiled, without salt;130;8.18;24.35;0.35;65.74;0.32;8.3;0;0.089;0.03;0.149;0;;3;55;2.85;49;433;0.76;0;0;0.87;3.3
Beans, black turtle, mature seeds, raw;339;21.25;63.25;0.9;11;2.12;15.5;0;0.232;0.078;0.387;0;;9;160;8.7;160;1500;2.2;0;0;0.21;5.6
Beans, black, mature seeds, canned, low sodium;91;6.03;16.55;0.29;75.64;0.23;6.9;0;0.075;0.025;0.125;0;;138;35;1.9;35;308;0.54;2.7;0;0.62;2.3
Beans, black, mature seeds, cooked, boiled, with salt;132;8.86;23.71;0.54;65.74;0.32;8.7;0;0.139;0.047;0.231;0;;237;27;2.1;70;355;1.12;0;0;0.87;3.3
Beans, black, mature seeds, cooked, boiled, without salt;132;8.86;23.71;0.54;65.74;0.32;8.7;0;0.139;0.047;0.231;0;;1;27;2.1;70;355;1.12;0;0;0.87;3.3
Beans, black, mature seeds, raw;341;21.6;62.36;1.42;11.02;2.12;15.5;0;0.366;0.123;0.61;0;;5;123;5.02;171;1483;3.65;0;0;0.21;5.6
Beans, chili, barbecue, ranch style, cooked;97;5;16.9;1;75.5;5.25;4.2;0;0.145;0.077;0.555;0;;725;31;1.86;45;450;2;1.7;0;0.21;0.4
Beans, cranberry (roman), mature seeds, canned;83;5.54;15.12;0.28;77.56;;6.3;;0.072;0.024;0.12;0;;332;34;1.55;32;260;0.84;0.8;0;;
Beans, cranberry (roman), mature seeds, cooked, boiled, with salt;136;9.34;24.46;0.46;64.65;;8.6;;0.119;0.04;0.199;0;;237;50;2.09;50;387;1.14;0;0;;
Beans, cranberry (roman), mature seeds, cooked, boiled, without salt;136;9.34;24.46;0.46;64.65;;8.6;;0.119;0.04;0.199;0;;1;50;2.09;50;387;1.14;0;0;;
Beans, cranberry (roman), mature seeds, raw;335;23.03;60.05;1.23;12.39;;24.7;;0.316;0.106;0.527;0;;6;127;5;156;1332;3.63;0;0;;
Beans, fava, in pod, raw;88;7.92;17.63;0.73;72.6;9.21;7.5;0;0.118;0.104;0.342;0;;25;37;1.55;33;332;1;3.7;0;1.16;40.9
Beans, french, mature seeds, cooked, boiled, with salt;129;7.05;24.02;0.76;66.57;;9.4;;0.083;0.052;0.453;0;;242;63;1.08;56;370;0.64;1.2;0;;
Beans, french, mature seeds, cooked, boiled, without salt;129;7.05;24.02;0.76;66.57;;9.4;;0.083;0.052;0.453;0;;6;63;1.08;56;370;0.64;1.2;0;;
Beans, french, mature seeds, raw;343;18.81;64.11;2.02;10.77;;25.2;;0.221;0.138;1.207;0;;18;186;3.4;188;1316;1.9;4.6;0;;
Beans, great northern, mature seeds, canned;114;7.37;21.02;0.39;69.89;1.41;4.9;0;0.12;0.018;0.161;0;;370;53;1.57;51;351;0.65;1.3;0;0.79;3
Beans, great northern, mature seeds, canned, low sodium;114;7.37;21.02;0.39;69.89;1.41;4.9;0;0.12;0.018;0.161;0;;177;53;1.57;51;351;0.65;1.3;0;0.79;3
Beans, great northern, mature seeds, cooked, boiled, with salt;118;8.33;21.09;0.45;69;;7;;0.14;0.021;0.187;0;;238;68;2.13;50;391;0.88;1.3;0;;
Beans, great northern, mature seeds, cooked, boiled, without salt;118;8.33;21.09;0.45;69;;7;;0.14;0.021;0.187;0;;2;68;2.13;50;391;0.88;1.3;0;;
Beans, great northern, mature seeds, raw (Includes foods for USDA's Food Distribution Program);339;21.86;62.37;1.14;10.7;2.26;20.2;0;0.356;0.053;0.477;0;;14;175;5.47;189;1387;2.31;5.3;0;0.22;6
Beans, kidney, all types, mature seeds, canned;84;5.22;14.5;0.6;78.04;1.85;4.3;;0.141;0.382;0.263;0;;296;34;1.17;27;237;0.46;1.2;0;0.02;4.1
Beans, kidney, all types, mature seeds, cooked, boiled, with salt;127;8.67;22.8;0.5;66.94;0.32;6.4;0;0.072;0.039;0.275;0;;238;28;2.94;45;403;1.07;1.2;0;0.87;3.3
Beans, kidney, all types, mature seeds, cooked, boiled, without salt;127;8.67;22.8;0.5;66.94;0.32;6.4;0;0.073;0.039;0.278;0;;1;35;2.22;42;405;1;1.2;0;0.03;8.4
Beans, kidney, all types, mature seeds, raw;333;23.58;60.01;0.83;11.75;2.23;24.9;0;0.12;0.064;0.457;0;;24;143;8.2;140;1406;2.79;4.5;0;0.22;19
Beans, kidney, california red, mature seeds, cooked, boiled, with salt;124;9.13;22.41;0.09;66.93;;9.3;;0.014;0.007;0.052;0;;240;66;2.98;48;419;0.86;1.2;0;;
Beans, kidney, california red, mature seeds, cooked, boiled, without salt;124;9.13;22.41;0.09;66.93;;9.3;;0.014;0.007;0.052;0;;4;66;2.98;48;419;0.86;1.2;0;;
Beans, kidney, california red, mature seeds, raw;330;24.37;59.8;0.25;11.75;;24.9;;0.036;0.019;0.138;0;;11;195;9.35;160;1490;2.55;4.5;0;;
Beans, kidney, mature seeds, sprouted, cooked, boiled, drained, with salt;33;4.83;4.72;0.58;89.3;;;;0.083;0.045;0.318;0;;243;19;0.89;23;194;0.44;35.6;0;;
Beans, kidney, mature seeds, sprouted, cooked, boiled, drained, without salt;33;4.83;4.72;0.58;89.3;;;;0.083;0.045;0.318;0;;7;19;0.89;23;194;0.44;35.6;0;;
Beans, kidney, mature seeds, sprouted, raw;29;4.2;4.1;0.5;90.7;;;;0.072;0.039;0.276;0;;6;17;0.81;21;187;0.4;38.7;0;;
Beans, kidney, red, mature seeds, canned, drained solids;124;7.98;21.49;1.05;68.11;3.8;5.5;0;0.181;0.029;0.193;0;;231;57;1.5;30;277;0.75;0.2;0;;
Beans, kidney, red, mature seeds, canned, drained solids, rinsed in tap water;121;8.12;20.8;0.93;68.86;;6;0;0.328;0.052;0.35;0;;208;58;1.5;29;250;0.74;0.2;0;0.03;5.7
Beans, kidney, red, mature seeds, canned, solids and liquid, low sodium;81;5.22;14.83;0.36;77.96;1.85;5.3;0;0.125;0.147;0.174;0;;117;29;1.25;30;260;0.62;0.8;0;0.02;4.1
Beans, kidney, red, mature seeds, canned, solids and liquids;81;5.22;14.83;0.36;77.96;1.85;4.3;0;0.125;0.147;0.174;0;;256;29;1.25;30;260;0.62;0.8;0;0.02;4.1
Beans, kidney, red, mature seeds, cooked, boiled, with salt;127;8.67;22.8;0.5;66.94;0.32;7.4;;0.072;0.039;0.275;0;;238;28;2.94;45;403;1.07;1.2;0;0.03;8.4
Beans, kidney, red, mature seeds, cooked, boiled, without salt;127;8.67;22.8;0.5;66.94;0.32;7.4;0;0.072;0.039;0.275;0;;2;28;2.94;45;403;1.07;1.2;0;0.03;8.4
Beans, kidney, red, mature seeds, raw;337;22.53;61.29;1.06;11.75;2.1;15.2;0;0.154;0.082;0.586;0;;12;83;6.69;138;1359;2.79;4.5;0;0.21;5.6
Beans, kidney, royal red, mature seeds, cooked, boiled with salt;123;9.49;21.85;0.17;66.99;;9.3;;0.024;0.013;0.093;0;;241;44;2.77;42;378;0.9;1.2;0;;
Beans, kidney, royal red, mature seeds, cooked, boiled, without salt;123;9.49;21.85;0.17;66.99;;9.3;;0.024;0.013;0.093;0;;5;44;2.77;42;378;0.9;1.2;0;;
Beans, kidney, royal red, mature seeds, raw;329;25.33;58.33;0.45;11.9;;24.9;;0.065;0.035;0.249;0;;13;131;8.7;138;1346;2.66;4.5;0;;
Beans, liquid from stewed kidney beans;47;1.8;2.8;3.2;91.5;0;0.1;0;1.174;1.536;0.34;4;;2;13;1.96;37;408;0.49;0;0;0;0
Beans, mung, mature seeds, sprouted, canned, drained solids;12;1.4;2.14;0.06;96.1;0.7;0.8;0;0.016;0.008;0.02;0;;42;14;0.43;9;27;0.28;0.3;0;0.04;13.4
Beans, navy, mature seeds, canned;113;7.53;20.45;0.43;70.45;0.28;5.1;0;0.112;0.038;0.186;0;;336;47;1.85;47;288;0.77;0.7;0;0.78;2.9
Beans, navy, mature seeds, cooked, boiled, with salt;140;8.23;26.05;0.62;63.81;0.37;10.5;0;0.032;0.046;0.159;0;;237;69;2.36;53;389;1.03;0.9;0;0.01;0.6
Beans, navy, mature seeds, cooked, boiled, without salt;140;8.23;26.05;0.62;63.81;0.37;10.5;0;0.098;0.142;0.49;;;0;69;2.36;53;389;1.03;0.9;0;0.01;0.6
Beans, navy, mature seeds, raw;337;22.33;60.75;1.5;12.1;3.88;15.3;0;0.17;0.128;0.873;;;5;147;5.49;175;1185;3.65;;0;0.02;2.5
Beans, navy, mature seeds, sprouted, cooked, boiled, drained, with salt;78;7.07;15.01;0.81;76.02;;;;0.098;0.06;0.468;0;;250;16;2.11;111;317;0.97;17.3;0;;
Beans, navy, mature seeds, sprouted, cooked, boiled, drained, without salt;78;7.07;15.01;0.81;76.02;;;;0.098;0.06;0.468;0;;14;16;2.11;111;317;0.97;17.3;0;;
Beans, navy, mature seeds, sprouted, raw;67;6.15;13.05;0.7;79.15;;;;0.085;0.052;0.407;0;;13;15;1.93;101;307;0.89;18.8;0;;
Beans, pink, mature seeds, cooked, boiled, with salt;149;9.06;27.91;0.49;61.2;0.36;5.3;;0.126;0.042;0.21;0;;238;52;2.3;65;508;0.96;0;0;0.98;3.7
Beans, pink, mature seeds, cooked, boiled, without salt;149;9.06;27.91;0.49;61.2;0.36;5.3;0;0.126;0.042;0.21;0;;2;52;2.3;65;508;0.96;0;0;0.98;3.7
Beans, pink, mature seeds, raw;343;20.96;64.19;1.13;10.06;2.14;12.7;0;0.292;0.098;0.487;0;;8;130;6.77;182;1464;2.55;0;0;0.21;5.7
Beans, pinto, canned, drained solids;114;6.99;20.22;0.9;70.6;0.54;5.5;0;0.158;0.153;0.273;0;;239;63;1.33;32;274;0.61;0.1;0;;
Beans, pinto, immature seeds, frozen, cooked, boiled, drained, with salt;162;9.31;30.87;0.48;58.01;;5.4;;0.058;0.035;0.276;0;;319;52;2.71;54;646;0.69;0.7;0;;
Beans, pinto, immature seeds, frozen, cooked, boiled, drained, without salt;162;9.31;30.87;0.48;58.01;;5.4;;0.058;0.035;0.276;0;;83;52;2.71;54;646;0.69;0.7;0;;
Beans, pinto, immature seeds, frozen, unprepared;170;9.8;32.5;0.5;55.8;;5.7;;0.061;0.037;0.291;0;;92;58;3;60;756;0.77;1;0;;
Beans, pinto, mature seeds, canned, drained solids, rinsed in tap water;117;7.04;20.77;0.97;70;;;0;;;;0;;212;64;1.27;30;234;0.59;0.1;0;;
Beans, pinto, mature seeds, canned, solids and liquids;82;4.6;15.18;0.56;78.19;1.02;4.6;0;0.123;0.114;0.203;0;;268;47;1.47;33;276;0.56;0.7;0;0.55;2.1
Beans, pinto, mature seeds, canned, solids and liquids, low sodium;82;4.6;15.18;0.56;78.19;1.02;4.6;0;0.116;0.114;0.203;0;;146;47;1.47;33;276;0.56;0.7;0;0.55;2.1
Beans, pinto, mature seeds, cooked, boiled, with salt;143;9.01;26.22;0.65;62.95;0.34;9;;0.109;0.106;0.188;0;;238;46;2.09;50;436;0.98;0.8;0;0.94;3.5
Beans, pinto, mature seeds, cooked, boiled, without salt;143;9.01;26.22;0.65;62.95;0.34;9;0;0.136;0.133;0.235;0;;1;46;2.09;50;436;0.98;0.8;0;0.94;3.5
Beans, pinto, mature seeds, raw (Includes foods for USDA's Food Distribution Program);347;21.42;62.55;1.23;11.33;2.11;15.5;0;0.235;0.229;0.407;0;;12;113;5.07;176;1393;2.28;6.3;0;0.21;5.6
Beans, pinto, mature seeds, sprouted, cooked, boiled, drained, with salt;20;1.86;3.5;0.32;93.39;;;;0.039;0.024;0.185;0;;287;15;0.66;18;98;0.17;6.1;0;;
Beans, pinto, mature seeds, sprouted, cooked, boiled, drained, without salt;22;1.86;4.1;0.32;93.39;;;;0.039;0.024;0.185;0;;51;15;0.66;18;98;0.17;6.1;0;;
Beans, pinto, mature seeds, sprouted, raw;62;5.25;11.6;0.9;81.3;;;;0.109;0.067;0.523;0;;153;43;1.97;53;307;0.5;21.7;0;;
Beans, shellie, canned, solids and liquids;30;1.76;6.19;0.19;90.69;0.63;3.4;0;0.023;0.014;0.11;0;;334;29;0.99;15;109;0.27;3.1;0;0.03;8
Beans, small white, mature seeds, cooked, boiled, with salt;142;8.97;25.81;0.64;63.24;;10.4;;0.166;0.056;0.276;0;;238;73;2.84;68;463;1.09;0;0;;
Beans, small white, mature seeds, cooked, boiled, without salt;142;8.97;25.81;0.64;63.24;;10.4;;0.166;0.056;0.276;0;;2;73;2.84;68;463;1.09;0;0;;
Beans, small white, mature seeds, raw;336;21.11;62.25;1.18;11.71;;24.9;;0.304;0.102;0.507;0;;12;173;7.73;183;1542;2.81;0;0;;
Beans, snap, canned, all styles, seasoned, solids and liquids;16;0.83;3.49;0.2;94.3;;1.5;;0.045;0.008;0.102;0;;373;22;0.47;13;93;0.14;3.1;0;;
Beans, snap, green, canned, no salt added, drained solids;22;1.12;4.32;0.46;93.38;0.78;1.9;0;0.103;0.019;0.234;0;;2;38;1.06;13;96;0.2;2.8;0;0.03;38.9
Beans, snap, green, canned, no salt added, solids and liquids;15;0.8;3.5;0.1;94.68;;1.5;0;0.023;0.004;0.052;0;;14;24;0.9;13;92;0.2;3.4;0;0.14;
Beans, snap, green, canned, regular pack, drained solids;21;1.05;4.19;0.41;93.52;1.44;1.9;0;0.093;0.017;0.211;0;;268;37;0.89;13;96;0.19;2.8;0;0.03;38.9
Beans, snap, green, canned, regular pack, solids and liquids;15;0.72;3.27;0.17;95.06;1.25;1.5;0;0.04;0.007;0.09;0;;192;29;1.02;13;92;0.36;2.2;0;0.02;29
Beans, snap, green, cooked, boiled, drained, with salt;35;1.89;7.88;0.28;89.22;3.63;3.2;;0.064;0.011;0.145;0;;239;44;0.65;18;146;0.25;9.7;0;0.46;47.9
Beans, snap, green, cooked, boiled, drained, without salt;35;1.89;7.88;0.28;89.22;3.63;3.2;0;0.064;0.011;0.145;0;;1;44;0.65;18;146;0.25;9.7;0;0.46;47.9
Beans, snap, green, frozen, all styles, microwaved;33;1.98;6.98;0.41;89.93;2.6;3.4;;0.092;0.016;0.214;;;3;61;0.8;29;237;0.31;11;;0.42;57.7
Beans, snap, green, frozen, all styles, unprepared (Includes foods for USDA's Food Distribution Program);33;1.79;7.54;0.21;89.93;2.21;2.6;0;0.047;0.008;0.108;0;;3;42;0.85;22;186;0.26;12.9;0;0.42;44.8
Beans, snap, green, frozen, cooked, boiled, drained without salt;28;1.49;6.45;0.17;91.42;1.88;3;0;0.044;0.008;0.083;0;;1;42;0.66;19;159;0.24;4.1;0;0.04;38.1
Beans, snap, green, frozen, cooked, boiled, drained, with salt;28;1.49;6.45;0.17;91.42;1.88;3;0;0.044;0.008;0.083;0;;245;42;0.66;19;159;0.24;4.1;0;0.04;38.1
Beans, snap, green, microwaved;33;2.31;6.41;0.5;90.04;3.22;3.4;;;;;;;3;55;0.83;28;323;0.38;7.3;;;
Beans, snap, green, raw;31;1.83;6.97;0.22;90.32;3.26;2.7;0;0.05;0.01;0.113;0;;6;37;1.03;25;211;0.24;12.2;0;0.41;43
Beans, snap, yellow, canned, no salt added, drained solids;20;1.15;4.5;0.1;93.3;0.78;1.3;0;0.022;0.004;0.051;0;;2;26;0.9;13;109;0.29;4.8;0;0.03;38.9
Beans, snap, yellow, canned, no salt added, solids and liquids;15;0.8;3.5;0.1;94.68;0.62;1.5;0;0.023;0.004;0.052;0;;14;24;0.9;13;98;0.2;4;0;0.23;31.2
Beans, snap, yellow, canned, regular pack, drained solids;20;1.15;4.5;0.1;93.3;0.78;1.3;0;0.022;0.004;0.051;0;;251;26;0.9;13;109;0.29;4.8;0;0.29;39.3
Beans, snap, yellow, canned, regular pack, solids and liquids;15;0.8;3.5;0.1;94.68;0.62;1.5;0;0.023;0.004;0.052;0;;259;24;0.9;13;98;0.2;3.4;0;0.03;31.2
Beans, snap, yellow, cooked, boiled, drained, with salt;35;1.89;7.88;0.28;89.22;3.63;3.3;;0.064;0.011;0.145;0;;239;46;1.28;25;299;0.36;9.7;0;0.46;47.9
Beans, snap, yellow, cooked, boiled, drained, without salt;35;1.89;7.88;0.28;89.22;3.63;3.3;0;0.064;0.011;0.145;0;;3;46;1.28;25;299;0.36;9.7;0;0.46;47.9
Beans, snap, yellow, frozen, all styles, unprepared;33;1.8;7.58;0.21;89.88;2.22;2.8;0;0.047;0.008;0.108;0;;3;42;0.86;22;186;0.26;12.9;0;0.05;45
Beans, snap, yellow, frozen, cooked, boiled, drained, with salt;28;1.49;6.45;0.17;91.42;1.88;3;0;0.044;0.008;0.083;0;;245;49;0.88;24;126;0.48;4.1;0;0.04;38.1
Beans, snap, yellow, frozen, cooked, boiled, drained, without salt;28;1.49;6.45;0.17;91.42;1.88;3;0;0.044;0.008;0.083;0;;9;49;0.88;24;126;0.48;4.1;0;0.04;38.1
Beans, snap, yellow, raw;31;1.82;7.13;0.12;90.27;3.27;3.4;0;0.026;0.005;0.059;0;;6;37;1.04;25;209;0.24;16.3;0;0.41;43.2
Beans, white, mature seeds, canned;114;7.26;21.2;0.29;70.1;0.29;4.8;;0.074;0.025;0.123;0;;340;73;2.99;51;454;1.12;0;0;0.79;2.9
Beans, white, mature seeds, cooked, boiled, with salt;139;9.73;25.09;0.35;63.08;0.34;6.3;;0.091;0.031;0.152;0;;242;90;3.7;63;561;1.38;0;0;0.94;3.5
Beans, white, mature seeds, cooked, boiled, without salt;139;9.73;25.09;0.35;63.08;0.34;6.3;0;0.091;0.031;0.152;0;;6;90;3.7;63;561;1.38;0;0;0.94;3.5
Beans, white, mature seeds, raw;333;23.36;60.27;0.85;11.32;2.11;15.2;0;0.219;0.074;0.364;0;;16;240;10.44;190;1795;3.67;0;0;0.21;5.6
Beans, yellow, mature seeds, cooked, boiled, with salt;144;9.16;25.28;1.08;62.98;0.34;10.4;0;0.279;0.094;0.466;0;;241;62;2.48;74;325;1.06;1.8;0;0.94;3.5
Beans, yellow, mature seeds, cooked, boiled, without salt;144;9.16;25.28;1.08;62.98;0.34;10.4;0;0.279;0.094;0.466;0;;5;62;2.48;74;325;1.06;1.8;0;0.94;3.5
Beans, yellow, mature seeds, raw;345;22;60.7;2.6;11.1;;25.1;;0.671;0.226;1.118;0;;12;166;7.01;222;1042;2.83;0;0;;
Bear, black, meat (Alaska Native);155;20.1;0;8.3;71.2;;;;;;;;;;;7.2;;;;;;;
Bear, polar, meat, raw (Alaska Native);130;25.6;0;3.1;70.3;;;;0.63;2;0.46;;;;17;6.1;;40;;2;;;
Beef Pot Pie, frozen entree, prepared;220;7.25;22.05;11.39;58.05;;0.8;;4.149;5.312;1.462;21;;365;14;1.25;13;115;1.1;0.3;;0.26;2.7
Beef composite, separable lean only, trimmed to 1/8" fat, choice, cooked;203;28.73;0;9.16;61.51;0;0;0;3.536;4.059;0.455;82;;53;11;2.49;22;298;5.84;0;0.1;0.27;1.5
Beef macaroni with tomato sauce, frozen entree, reduced fat;113;5.89;17.99;1.96;73;3.8;1.4;0;0.443;0.816;0.228;10;;178;12;1.3;17;202;1.08;3.9;0;0.65;2.6
Beef stew, canned entree;99;4.41;7.85;5.53;80.78;1.76;0.9;0;2.185;2.543;0.251;13;;388;12;2.48;8;163;1;0.7;0;0.27;6.2
Beef, Australian, imported, Wagyu, external fat, Aust. marble score 4/5, raw;596;6.54;0;63.27;30.25;0;0;;22.504;31.583;1.575;73;;37;2;1;;;;0;;;
Beef, Australian, imported, Wagyu, external fat, Aust. marble score 9, raw;639;5.54;0.97;68.07;25.17;0;0;;22.395;35.821;2.448;95;;43;4;0.81;;;;0;;;
Beef, Australian, imported, Wagyu, loin, tenderloin steak/roast, boneless, separable lean and fat, Aust. marble score 4/5, raw;206;19.71;0;14.09;65.2;0;0;0;6.105;6.167;0.531;60;;63;4;2.2;;;;0;;;
Beef, Australian, imported, Wagyu, loin, tenderloin steak/roast, boneless, separable lean and fat, Aust. marble score 9, raw;248;18.5;0.58;19.11;60.9;0;0;0;7.788;8.926;0.746;74;;61;4;2.37;;;;0;;;
Beef, Australian, imported, Wagyu, loin, tenderloin steak/roast, boneless, separable lean only, Aust. marble score 4/5, raw;191;20.19;0;12.3;66.47;0;0;0;5.507;5.246;0.494;59;;64;4;2.24;;;;0;;;
Beef, Australian, imported, Wagyu, loin, tenderloin steak/roast, boneless, separable lean only, Aust. marble score 9, raw;237;18.87;0.57;17.73;61.91;0;0;0;7.377;8.17;0.698;74;;62;4;2.41;;;;0;;;
Beef, Australian, imported, Wagyu, loin, top loin steak/roast, boneless, separable lean and fat, Aust. marble score 4/5, raw;289;17.67;0.12;24.2;57.21;0;0;0;8.928;12.179;0.642;63;;56;4;1.69;;;;0;;;
Beef, Australian, imported, Wagyu, loin, top loin steak/roast, boneless, separable lean only, Aust. marble score 4/5, raw;223;20.15;0.2;15.69;63.07;0;0;0;5.909;8.022;0.441;58;;61;4;1.85;;;;0;;;
Beef, Australian, imported, Wagyu, loin, top loin steak/roast, boneless, separable lean only, Aust. marble score 9, raw;331;16.92;0.13;29.15;53.09;0;0;0;10.309;15.368;1.079;61;;68;4;1.71;;;;0;;;
Beef, Australian, imported, Wagyu, loin, top loin steak/roast, separable lean and fat, Aust. marble score 9, raw;392;14.58;0.14;36.98;47.68;0;0;0;12.765;19.457;1.333;68;;61;4;1.54;;;;0;;;
Beef, Australian, imported, Wagyu, rib, small end rib steak/roast, boneless, separable lean and fat, Aust. marble score 4/5, raw;317;17.07;0;27.64;54.63;0;0;0;10.329;13.685;0.763;76;;52;4;1.68;;;;0;;0;
Beef, Australian, imported, Wagyu, rib, small end rib steak/roast, boneless, separable lean and fat, Aust. marble score 9, raw;404;14.54;0.28;38.3;46.27;0;0;0;13.942;19.576;1.153;82;;57;3;1.82;;;;0;;;
Beef, Australian, imported, Wagyu, rib, small end rib steak/roast, boneless, separable lean only, Aust. marble score 4/5, raw;234;20.35;0;16.93;61.92;0;0;0;6.536;8.451;0.523;72;;58;4;1.89;;;;0;;0;
Beef, Australian, imported, Wagyu, rib, small end rib steak/roast, boneless, separable lean only, Aust. marble score 9, raw;330;17.61;0.46;28.61;52.58;0;0;0;11.123;14.343;0.789;77;;65;4;2.14;;;;0;;;
Beef, Australian, imported, Wagyu, seam fat, Aust. marble score 4/5, raw;594;6;0;63.3;30.44;;0;;23.155;30.887;1.555;95;;32;2;0.97;;;;0;;;
Beef, Australian, imported, Wagyu, seam fat, Aust. marble score 9, raw;627;5.16;0;67.33;28.13;0;0;;22.467;35.158;2.164;96;;27;2;0.91;;;;0;;;
Beef, Australian, imported, grass-fed,  external fat, raw;509;11.32;0.39;51.36;36.51;0;0;;22.65;21.426;1.419;66;;36;6;0.95;;;;0;;;
Beef, Australian, imported, grass-fed, ground, 85% lean / 15% fat, raw;239;17.72;0;18.12;63.56;0;0;0;7.938;7.969;0.699;66;;62;6;1.79;;;;0;;;
Beef, Australian, imported, grass-fed, loin, tenderloin steak/roast, boneless, separable lean and fat, raw;151;20.53;0.01;7.63;71.21;0;0;0;3.393;3.046;0.42;50;;62;4;2.21;;;;0;;;
Beef, Australian, imported, grass-fed, loin, tenderloin steak/roast, boneless, separable lean only, raw;138;20.85;0;6.11;72.42;0;0;0;2.725;2.408;0.386;49;;63;4;2.25;;;;0;;;
Beef, Australian, imported, grass-fed, loin, top loin steak/roast, boneless, separable lean and fat, raw;199;19.9;0.11;13.17;66.42;0;0;0;5.837;5.447;0.436;46;;60;5;1.46;;;;0;;;
Beef, Australian, imported, grass-fed, loin, top loin steak/roast, boneless, separable lean only, raw;131;21.79;0;4.87;72.95;0;0;0;2.09;2.067;0.225;41;;66;5;1.57;;;;0;;;
Beef, Australian, imported, grass-fed, loin, top sirloin cap-off steak/roast, boneless, separable lean and fat, raw;127;21.77;0.01;4.45;73.65;0;0;0;1.859;1.73;0.351;55;;59;5;2.51;;;;0;;;
Beef, Australian, imported, grass-fed, loin, top sirloin cap-off steak/roast, boneless, separable lean only, raw;122;21.9;0;3.87;74.1;0;0;0;1.601;1.495;0.338;54;;60;5;2.53;;;;0;;;
Beef, Australian, imported, grass-fed, rib, ribeye steak/roast lip-on, boneless, separable lean and fat, raw;217;19.8;0.11;15.21;64.6;0;0;0;6.782;6.344;0.467;52;;60;5;1.74;;;;0;;;
Beef, Australian, imported, grass-fed, rib, ribeye steak/roast lip-on, boneless, separable lean only, raw;160;21.47;0;8.2;70.09;0;0;0;3.596;3.522;0.285;50;;65;5;1.88;;;;0;;;
Beef, Australian, imported, grass-fed, round, bottom round steak/roast, boneless, separable lean and fat, raw;140;21.13;0.01;6.16;72.33;0;0;0;2.51;2.634;0.377;55;;70;5;2.08;;;;0;;;
Beef, Australian, imported, grass-fed, round, bottom round steak/roast, boneless, separable lean only, raw;130;21.4;0;4.93;73.31;0;0;0;1.959;2.129;0.349;54;;71;4;2.11;;;;0;;;
Beef, Australian, imported, grass-fed, round, top round cap-off steak/roast, boneless, separable lean and fat, raw;129;22.24;0;4.4;72.52;0;0;0;1.77;1.846;0.291;47;;59;5;2.28;;;;0;;;
Beef, Australian, imported, grass-fed, round, top round cap-off steak/roast, boneless, separable lean only, raw;129;22.41;0;4.43;73.05;0;0;0;1.783;1.86;0.293;48;;60;5;2.3;;;;0;;;
Beef, Australian, imported, grass-fed, seam fat, raw;562;9.58;1.06;57.73;31.2;0;0;;26.584;22.93;1.552;65;;34;3;0.89;;;;0;;;
Beef, New Zealand, imported, bolar blade, separable lean and fat, cooked, fast roasted;228;31.3;0;11.37;57.82;0;0;0;4.117;3.67;0.424;92;;33;6;2.54;18;177;5.93;0;0.2;0.7;
Beef, New Zealand, imported, bolar blade, separable lean and fat, raw;159;21.29;0;8.22;70.23;0;0;0;3.017;2.884;0.318;57;;54;4;1.97;22;313;3.46;0;0.1;0.37;
Beef, New Zealand, imported, bolar blade, separable lean only, cooked, fast roasted;193;33.53;0;6.57;60.46;0;0;0;1.881;2.366;0.341;91;;33;5;2.7;19;181;6.38;0;0.2;0.76;
Beef, New Zealand, imported, bolar blade, separable lean only, raw;129;22.09;0;4.49;73.11;0;0;0;1.347;1.68;0.242;56;;55;4;2.06;22;325;3.63;0;0.1;0.4;
Beef, New Zealand, imported, brisket navel end, separable lean and fat, cooked, braised;453;20.14;0;41.33;38.97;0;0;0;15.494;14.391;0.99;72;;33;11;1.29;11;137;3.61;0;0.3;0.43;
Beef, New Zealand, imported, brisket navel end, separable lean and fat, raw;345;15.81;0;31.27;53.33;0;0;0;12.915;10.892;0.766;62;;54;9;1.11;13;223;2.66;0;0.2;0.29;
Beef, New Zealand, imported, brisket navel end, separable lean only, cooked, braised;265;29.35;0;16.37;54.88;0;0;0;5.527;6.997;0.509;79;;39;7;1.84;14;142;5.76;0;0.2;0.71;
Beef, New Zealand, imported, brisket navel end, separable lean only, raw;194;19.74;0;12.75;67.95;0;0;0;4.351;5.484;0.385;53;;66;5;1.4;17;277;3.64;0;0.2;0.43;
Beef, New Zealand, imported, brisket point end, separable lean and fat, cooked, braised;250;31.94;0;13.6;54.66;0;0;0;4.796;5.031;0.551;92;;29;7;2.57;18;173;4.73;0;0.2;0.77;
Beef, New Zealand, imported, brisket point end, separable lean and fat, raw;163;20.05;0;9.23;70.11;0;0;0;3.685;3.768;0.359;55;;49;5;1.94;20;306;2.51;0;0.1;0.44;
Beef, New Zealand, imported, brisket point end, separable lean only, cooked, braised;202;34.51;0;7.05;58.64;0;0;0;2.22;2.976;0.435;95;;30;6;2.78;20;178;5.16;0;0.2;0.85;
Beef, New Zealand, imported, brisket point end, separable lean only, raw;125;20.92;0;4.62;73.75;0;0;0;1.648;2.279;0.264;54;;51;4;2.06;21;321;2.66;0;0.1;0.48;
Beef, New Zealand, imported, chuck eye roll, separable lean and fat, cooked, braised;252;29.92;0;14.74;55.95;0;0;0;5.199;5.04;0.494;95;;37;7;2.52;18;183;7.18;0;0.2;0.82;
Beef, New Zealand, imported, chuck eye roll, separable lean and fat, raw;181;19.38;0;11.45;68.67;0;0;0;4.437;4.042;0.377;61;;53;6;1.89;19;295;4.44;0;0.2;0.57;
Beef, New Zealand, imported, chuck eye roll, separable lean only, cooked, braised;208;32.08;0;8.89;59.68;0;0;0;2.894;3.172;0.382;98;;38;6;2.71;19;189;7.81;0;0.2;0.9;
Beef, New Zealand, imported, chuck eye roll, separable lean only, raw;131;20.46;0;5.41;73.5;0;0;0;1.756;1.996;0.248;61;;56;4;2.04;20;315;4.84;0;0.1;0.63;
Beef, New Zealand, imported, cube roll, separable lean and fat, cooked, fast roasted;286;27.79;0.03;19.45;52.86;0;0;0;7.012;6.037;0.491;91;;49;6;2.2;22;338;4.56;0;0.4;0.36;
Beef, New Zealand, imported, cube roll, separable lean and fat, raw;225;18.22;1.26;16.31;63.38;0;0;0;6.734;5.524;0.422;60;;43;5;1.91;18;297;3.32;0;0.2;0.34;
Beef, New Zealand, imported, cube roll, separable lean only, cooked, fast roasted;239;30.09;0;13.22;56.8;0;0;0;4.523;4;0.363;94;;52;5;2.38;23;361;4.99;0;0.4;0.4;
Beef, New Zealand, imported, cube roll, separable lean only, raw;161;19.77;1.38;8.51;69.43;0;0;0;3.689;3.054;0.261;59;;45;3;2.09;20;319;3.66;0;0.2;0.39;
Beef, New Zealand, imported, eye round, separable lean and fat, cooked, slow roasted;168;29.49;0;5.57;64.99;0;0;0;1.85;2.017;0.28;67;;43;4;1.88;24;372;3.92;0;0.1;0.59;
Beef, New Zealand, imported, eye round, separable lean and fat, raw;129;19.88;1.32;4.92;72.9;0;0;0;1.573;1.549;0.232;48;;39;4;1.37;21;346;2.72;0;0.1;0.45;
Beef, New Zealand, imported, eye round, separable lean only, cooked, slow roasted;164;29.68;0;4.98;65.38;0;0;0;1.623;1.831;0.269;67;;43;4;1.89;24;374;3.95;0;0.1;0.6;
Beef, New Zealand, imported, eye round, separable lean only, raw;116;20.15;1.35;3.35;74.14;0;0;0;0.875;1.009;0.198;47;;40;3;1.39;22;352;2.78;0;0.1;0.46;
Beef, New Zealand, imported, flank, separable lean and fat, cooked, braised;208;30.13;0;9.73;60.32;0;0;0;3.566;3.293;0.324;78;;28;5;2.36;18;190;6.73;0;0.3;0.93;
Beef, New Zealand, imported, flank, separable lean and fat, raw;161;20.12;0;8.9;71.79;0;0;0;3.292;2.888;0.23;49;;46;4;1.53;19;323;4.19;0;0.1;0.33;
Beef, New Zealand, imported, flank, separable lean only, cooked, braised;194;30.75;0;7.92;61.51;0;0;0;2.862;2.712;0.288;78;;28;5;2.41;18;192;6.89;0;0.3;0.95;
Beef, New Zealand, imported, flank, separable lean only, raw;142;20.53;0;6.67;73.62;0;0;0;2.299;2.121;0.179;49;;47;4;1.57;20;331;4.33;0;0.1;0.34;
Beef, New Zealand, imported, flat, separable lean and fat, cooked, braised;252;31.86;0;13.79;54.29;0;0;0;4.507;4.867;0.578;92;;30;6;3.09;17;170;4.33;0;0;1.1;
Beef, New Zealand, imported, flat, separable lean and fat, raw;177;20.57;0;10.55;68.68;0;0;0;3.847;3.894;0.38;58;;49;5;1.84;19;283;5.22;0;0;0.49;
Beef, New Zealand, imported, flat, separable lean only, cooked, braised;226;33.22;0;10.3;56.39;0;0;0;3.117;3.761;0.517;94;;30;6;3.23;18;172;4.54;0;0;1.16;
Beef, New Zealand, imported, flat, separable lean only, raw;154;21.3;0;7.69;70.81;0;0;0;2.525;3.144;0.328;55;;50;5;1.9;20;291;5.44;0;0;0.52;
Beef, New Zealand, imported, hind shin, separable lean and fat, cooked, braised;196;29.82;0.07;8.5;61.87;0;0;0;2.948;2.998;0.38;88;;43;7;2.6;19;211;5.85;0;0.2;0.7;
Beef, New Zealand, imported, hind shin, separable lean and fat, raw;147;20.61;0;7.2;71.41;0;0;0;2.711;2.53;0.233;57;;61;5;1.95;20;313;3.66;0;0;0.41;
Beef, New Zealand, imported, hind shin, separable lean only, cooked, braised;167;31.23;0;4.64;64.4;0;0;0;1.369;1.781;0.308;89;;44;6;2.72;20;217;6.15;0;0.2;0.74;
Beef, New Zealand, imported, hind shin, separable lean only, raw;114;21.46;0;3.12;74.57;0;0;0;0.881;1.257;0.146;56;;63;4;2.04;21;326;3.86;0;0;0.43;
Beef, New Zealand, imported, inside, raw;128;22.16;0.1;4.36;72.35;0;0;0;1.528;1.541;0.228;55;;40;4;2.27;22;338;2.93;0;0.3;0.2;
Beef, New Zealand, imported, intermuscular fat, cooked;560;7.9;3.39;57.22;31.16;0;0;0;25.25;17.852;1.27;87;;25;16;1.18;9;125;1.88;0;0.4;;
Beef, New Zealand, imported, intermuscular fat, raw;602;6.97;0.01;63.78;29.04;0;0;0;28.5;17.893;1.338;104;;32;11;0.76;7;143;1.09;0;0.3;;
Beef, New Zealand, imported, knuckle, cooked, fast fried;178;27.51;0;7.58;64.7;0;0;0;2.299;2.353;0.337;76;;49;5;2.25;26;405;4.66;0;0.1;0.38;
Beef, New Zealand, imported, manufacturing beef, cooked, boiled;126;24.21;0;3.26;73.1;0;0;0;1.154;0.897;0.246;67;;32;6;1.78;16;193;5.02;0;0.1;0.57;
Beef, New Zealand, imported, manufacturing beef, raw;119;21.23;0.23;3.68;73.84;0;0;0;1.65;1.219;0.226;49;;55;6;1.95;21;340;4.28;0;0.1;0.49;
Beef, New Zealand, imported, oyster blade, separable lean and fat, cooked, braised;197;29.79;0;8.68;62.23;0;0;0;3.013;3.094;0.352;87;;25;5;2.77;17;151;5.27;0;0.2;0.75;
Beef, New Zealand, imported, oyster blade, separable lean and fat, raw;178;21.27;0;10.31;69.48;0;0;0;3.815;3.583;0.328;56;;57;4;1.89;18;288;4.46;0;0.2;0.36;
Beef, New Zealand, imported, oyster blade, separable lean only, cooked, braised;196;29.87;0;8.46;62.38;0;0;0;2.925;3.022;0.348;87;;25;5;2.78;17;151;5.28;0;0.2;0.76;
Beef, New Zealand, imported, oyster blade, separable lean only, raw;155;21.83;0;7.56;71.68;0;0;0;2.589;2.648;0.268;56;;59;4;1.95;18;297;4.64;0;0.2;0.38;
Beef, New Zealand, imported, ribs prepared, cooked, fast roasted;197;27.23;0.09;9.74;61.82;0;0;0;3.585;2.975;0.236;69;;58;18;2.21;22;363;4.9;0;0.3;0.93;
Beef, New Zealand, imported, ribs prepared, raw;146;21.31;0;6.78;71.32;0;0;0;2.453;2.279;0.191;57;;54;15;1.82;20;337;3.95;0;0.2;0.74;
Beef, New Zealand, imported, rump centre, separable lean and fat, cooked, fast fried;192;30.01;0;7.96;61.45;0;0;0;2.795;2.776;0.406;78;;55;5;2.95;29;425;4.05;0;0.2;0.56;
Beef, New Zealand, imported, rump centre, separable lean and fat, raw;145;21.65;0;6.5;71.87;0;0;0;2.2;2.199;0.304;55;;49;4;2.29;22;341;3.43;0;0.1;0.31;
Beef, New Zealand, imported, rump centre, separable lean only, cooked, fast fried;188;30.17;0;7.48;61.77;0;0;0;2.609;2.622;0.398;78;;55;5;2.96;29;427;4.08;0;0.2;0.56;
Beef, New Zealand, imported, rump centre, separable lean only, raw;141;21.74;0;6.05;72.22;0;0;0;1.999;2.045;0.295;55;;49;4;2.3;22;343;3.46;0;0.1;0.32;
Beef, New Zealand, imported, striploin, separable lean and fat, cooked, fast fried;301;24.89;0.02;22.33;52.4;0;0;0;8.244;8.07;0.561;69;;50;8;1.72;21;325;2.92;0;0.3;0.44;
Beef, New Zealand, imported, striploin, separable lean and fat, raw;252;18.49;0.6;19.53;60.78;0;0;0;8.064;6.937;0.515;57;;43;7;1.38;17;268;2.31;0;0.2;0.28;
Beef, New Zealand, imported, striploin, separable lean only, cooked, fast fried;217;28.53;0;11.4;59.61;0;0;0;3.918;4.703;0.338;70;;55;6;1.96;24;364;3.41;0;0.3;0.53;
Beef, New Zealand, imported, striploin, separable lean only, raw;150;20.93;0.74;7;70.41;0;0;0;2.488;2.814;0.243;54;;47;4;1.61;20;309;2.76;0;0.2;0.35;
Beef, New Zealand, imported, subcutaneous fat, cooked;731;6.5;0;78.3;15.41;0;0;0;30.256;25.342;1.702;63;;25;17;0.47;7;129;0.43;0;0.3;;
Beef, New Zealand, imported, subcutaneous fat, raw;685;8.5;0;72.38;19.91;0;0;0;31.514;24.702;1.68;64;;26;20;0.38;5;93;0.36;0;0.3;;
Beef, New Zealand, imported, sweetbread, cooked, boiled;318;12.53;0;29.79;56.26;0;0;0;12.473;7.837;0.631;249;;52;4;1.12;16;258;1.2;0;0.6;0.79;
Beef, New Zealand, imported, sweetbread, raw;303;11.51;0;28.6;57.67;0;0;0;12.294;8.072;0.646;217;;64;4;1.15;15;318;1;0;0.6;0.69;
Beef, New Zealand, imported, tenderloin, separable lean and fat, cooked, fast fried;202;29.26;0.27;9.35;59.47;0;0;0;3.729;2.775;0.376;81;;45;4;2.99;30;425;3.33;0;0.2;0.81;
Beef, New Zealand, imported, tenderloin, separable lean and fat, raw;146;21.04;0;6.88;71.18;0;0;0;2.788;2.032;0.268;58;;39;4;2.18;24;359;2.32;0;0.1;0.59;
Beef, New Zealand, imported, tenderloin, separable lean only, cooked, fast fried;200;29.37;0.27;9.01;59.69;0;0;0;3.596;2.661;0.37;81;;45;4;3.01;31;427;3.34;0;0.2;0.81;
Beef, New Zealand, imported, tenderloin, separable lean only, raw;140;21.19;0;6.1;71.79;0;0;0;2.446;1.762;0.251;58;;39;4;2.21;24;362;2.34;0;0.1;0.6;
Beef, New Zealand, imported, variety meats and by-products liver, cooked, boiled;150;23.3;3.78;4.68;66.44;0;0;0;1.392;0.533;0.824;243;;55;4;7.17;21;336;3.4;0;0.1;1.28;
Beef, New Zealand, imported, variety meats and by-products, heart, cooked, boiled;179;31.29;0;6;62.27;0;0;0;1.825;1.025;1.052;201;;59;6;6.81;26;184;2.79;0;0.2;2.09;
Beef, New Zealand, imported, variety meats and by-products, heart, raw;105;18.52;0;3.4;78.07;0;0;0;0.857;0.533;0.579;124;;86;4;4.38;22;275;1.51;0;0.2;1.22;
Beef, New Zealand, imported, variety meats and by-products, kidney, cooked, boiled;157;27.28;0;5.27;66.44;0;0;0;1.173;0.65;1.238;1002;;123;14;5.7;18;144;2.6;0;0.8;1.53;
Beef, New Zealand, imported, variety meats and by-products, kidney, raw;87;15.68;0;2.64;80.52;0;0;0;0.616;0.345;0.606;404;;175;9;3.83;15;225;1.53;0;0.2;0.82;
Beef, New Zealand, imported, variety meats and by-products, liver, raw;133;20.5;3.6;4.05;70.39;0;0;0;1.185;0.464;0.88;254;;53;4;8.44;19;327;3;0;0;1.84;
Beef, New Zealand, imported, variety meats and by-products, tongue, cooked, boiled;271;18.31;3.68;20.34;56.95;0;0;0;7.019;6.63;0.715;105;;57;5;2.52;17;189;4.2;0;0.3;0.95;
Beef, New Zealand, imported, variety meats and by-products, tongue, raw;243;17.77;0;19.09;65.24;0;0;0;6.689;6.656;0.638;81;;73;4;1.81;16;252;2.7;0;0.3;0.95;
Beef, New Zealand, imported, variety meats and by-products, tripe cooked, boiled;103;19;0;2.98;77.71;0;0;0;0.922;0.718;0.159;199;;40;158;3.72;24;102;2.39;0;0.3;0.51;
Beef, New Zealand, imported, variety meats and by-products, tripe uncooked, raw;77;14.86;0;1.98;82.19;0;0;0;1.02;0.77;0.17;117;;81;112;4.44;19;217;1.72;0;0.2;0.45;
Beef, bologna, reduced sodium;310;11.7;2;28.4;54.8;0;0;0;11.676;13.299;1.051;56;;682;12;1.4;10;155;2;0;0.7;0.19;0.3
Beef, bottom sirloin, tri-tip roast, separable lean and fat, trimmed to 0" fat, all grades, cooked, roasted;211;26.05;0;11.07;62.63;0;0;0;;;;83;;53;19;1.66;22;323;4.67;0;;0.4;1.4
Beef, bottom sirloin, tri-tip roast, separable lean and fat, trimmed to 0" fat, all grades, raw;165;20.64;0;8.55;70.08;0;0;0;3.14;4.246;0.394;66;;52;25;1.49;21;317;3.58;0;;0.32;1.3
Beef, bottom sirloin, tri-tip roast, separable lean and fat, trimmed to 0" fat, choice, cooked, roasted;221;25.66;0;12.36;61.82;0;0;0;4.546;6.121;0.406;85;;50;17;1.7;20;308;4.52;0;;0.41;1.4
Beef, bottom sirloin, tri-tip roast, separable lean and fat, trimmed to 0" fat, choice, raw;174;20.64;0;9.51;69.37;0;0;0;3.493;4.724;0.438;68;;51;25;1.47;21;313;3.61;0;;0.33;1.3
Beef, bottom sirloin, tri-tip roast, separable lean and fat, trimmed to 0" fat, select, cooked, roasted;201;26.44;0;9.78;63.45;0;0;0;3.595;4.841;0.321;81;;56;21;1.62;23;338;4.82;0;;0.39;1.4
Beef, bottom sirloin, tri-tip roast, separable lean and fat, trimmed to 0" fat, select, raw;157;20.64;0;7.68;70.73;0;0;0;2.822;3.816;0.354;65;;53;24;1.51;21;321;3.54;0;;0.31;1.2
Beef, bottom sirloin, tri-tip roast, separable lean only, trimmed to 0" fat, all grades, raw;142;21.26;0;5.63;72.41;0;0;0;1.729;2.47;0.234;61;;54;23;1.54;22;333;3.85;0;;0.29;1.2
Beef, bottom sirloin, tri-tip roast, separable lean only, trimmed to 0" fat, choice, cooked, roasted;193;26.34;0;9.73;63.79;0;0;0;3.527;4.907;0.312;80;;54;15;1.77;22;324;4.9;0;;0.39;1.4
Beef, bottom sirloin, tri-tip roast, separable lean only, trimmed to 0" fat, choice, raw;154;21.17;0;7.06;71.33;0;0;0;2.132;3.045;0.288;64;;54;27;1.54;22;323;3.92;0;;0.31;1.2
Beef, bottom sirloin, tri-tip roast, separable lean only, trimmed to 0" fat, select, cooked, roasted;179;27.17;0;6.95;65.55;0;0;0;2.517;3.502;0.223;76;;58;20;1.68;24;359;5;0;;0.37;1.3
Beef, bottom sirloin, tri-tip roast, separable lean only, trimmed to 0" fat, select, raw;129;21.34;0;4.21;73.48;0;0;0;1.5;2.144;0.203;59;;54;22;1.55;23;344;3.85;0;;0.28;1.1
Beef, brisket, flat half, boneless separable lean only, trimmed to 0" fat, all grades, raw;132;21.47;0;5.11;72.7;0;0;0;1.844;2.728;0.253;67;;83;13;2.06;24;362;5.21;0;0.1;0.14;1.5
Beef, brisket, flat half, boneless, separable lean and fat, trimmed to 0" fat, all grades, raw;165;20.32;0;9.29;69.89;0;0;0;3.592;4.586;0.393;67;;80;13;2;22;344;4.98;0;0.1;0.14;1.5
Beef, brisket, flat half, boneless, separable lean and fat, trimmed to 0" fat, choice, raw;169;20.15;0;9.86;69.47;0;0;0;3.704;4.772;0.398;67;;79;13;1.98;22;349;4.93;0;0.1;0.16;1.5
Beef, brisket, flat half, boneless, separable lean and fat, trimmed to 0" fat, select, raw;158;20.57;0;8.45;70.52;0;0;0;3.424;4.307;0.384;69;;82;12;2.02;22;336;5.05;0;0.1;0.11;1.5
Beef, brisket, flat half, boneless, separable lean only, trimmed to 0" fat, choice, raw;137;21.28;0;5.75;72.21;0;0;0;1.993;2.96;0.262;67;;82;13;2.04;24;367;5.15;0;0.1;0.17;1.5
Beef, brisket, flat half, boneless, separable lean only, trimmed to 0" fat, select, raw;124;21.74;0;4.14;73.43;0;0;0;1.58;2.3;0.23;69;;85;13;2.08;24;353;5.3;0;0.1;0.11;1.5
Beef, brisket, flat half, separable lean and fat, trimmed to 0" fat, all grades, cooked, braised;213;32.9;0;8.01;58.9;0;0;0;3.152;3.444;0.296;92;;54;19;2.76;21;264;7.61;0;;0.44;1.6
Beef, brisket, flat half, separable lean and fat, trimmed to 0" fat, choice, cooked, braised;221;32.21;0;9.24;58.42;0;0;0;3.638;3.975;0.341;92;;52;17;2.75;21;254;7.23;0;;0.44;1.6
Beef, brisket, flat half, separable lean and fat, trimmed to 0" fat, select, cooked, braised;205;33.59;0;6.77;59.38;0;0;0;2.666;2.913;0.25;93;;57;20;2.78;22;275;8.01;0;;0.43;1.5
Beef, brisket, flat half, separable lean and fat, trimmed to 1/8" fat, all grades, cooked, braised;289;28.82;0;18.42;52.48;0;0;0;7.305;7.934;0.681;106;;48;16;2.43;19;232;6.69;0;;0.51;1.8
Beef, brisket, flat half, separable lean and fat, trimmed to 1/8" fat, all grades, raw;277;17.94;0;22.18;59.07;0;0;0;8.951;9.498;0.844;92;;59;16;1.59;18;276;4.32;0;;0.44;1.7
Beef, brisket, flat half, separable lean and fat, trimmed to 1/8" fat, choice, cooked, braised;298;28.66;0;19.47;51.58;0;0;0;8.219;8.388;0.72;107;;46;16;2.46;18;227;6.47;0;;0.52;1.8
Beef, brisket, flat half, separable lean and fat, trimmed to 1/8" fat, choice, raw;278;18.12;0.12;22.15;58.8;0;0;0;8.939;9.485;0.843;91;;61;15;1.68;19;281;4.42;0;;0.44;1.8
Beef, brisket, flat half, separable lean and fat, trimmed to 1/8" fat, select, cooked, braised;280;28.97;0;17.37;53.39;0;0;0;6.888;7.481;0.642;107;;49;17;2.4;19;237;6.92;0;0.3;0.5;1.8
Beef, brisket, flat half, separable lean and fat, trimmed to 1/8" fat, select, raw;276;17.77;0;22.21;59.34;0;0;0;8.963;9.511;0.845;94;;58;17;1.5;18;271;4.23;0;;0.43;1.7
Beef, brisket, flat half, separable lean only, trimmed to 0" fat, all grades, cooked, braised;205;33.26;0;6.99;59.55;0;0;0;2.647;2.978;0.244;100;;54;16;2.82;22;267;8;0;;0.43;1.5
Beef, brisket, flat half, separable lean only, trimmed to 0" fat, choice, cooked, braised;212;32.62;0;8.07;59.18;0;0;0;3.053;3.436;0.282;99;;52;14;2.83;21;256;7.61;0;;0.43;1.5
Beef, brisket, flat half, separable lean only, trimmed to 0" fat, select, cooked, braised;198;33.9;0;5.92;59.92;0;0;0;2.241;2.521;0.207;102;;56;17;2.87;23;279;8.38;0;;0.43;1.5
Beef, brisket, flat half, separable lean only, trimmed to 1/8" fat, all grades, cooked, braised;196;33.15;0;6;60.61;0;0;0;2.274;2.554;0.207;97;;54;16;2.81;22;266;7.98;0;;0.47;1.7
Beef, brisket, flat half, separable lean only, trimmed to 1/8" fat, all grades, raw;127;21.57;0;3.84;73.76;0;0;0;1.425;1.611;0.166;65;;74;16;1.92;23;336;5.52;0;;0.29;1.1
Beef, brisket, flat half, separable lean only, trimmed to 1/8" fat, choice, cooked, braised;203;33.13;0;6.79;59.82;0;0;0;2.572;2.889;0.235;97;;53;14;2.88;22;261;7.76;0;;0.5;1.8
Beef, brisket, flat half, separable lean only, trimmed to 1/8" fat, choice, raw;129;21.69;0;4.06;73.27;0;0;0;1.508;1.705;0.176;65;;75;15;2.04;23;335;5.53;0;;0.29;1.1
Beef, brisket, flat half, separable lean only, trimmed to 1/8" fat, select, cooked, braised;189;33.18;0;5.21;61.39;0;0;0;1.973;2.216;0.18;98;;55;17;2.81;22;273;8.19;0;;0.41;1.5
Beef, brisket, flat half, separable lean only, trimmed to 1/8" fat, select, raw;124;21.45;0;3.61;74.26;0;0;0;1.34;1.514;0.156;66;;76;18;1.83;22;333;5.57;0;;0.27;1.1
Beef, brisket, point half, separable lean and fat, trimmed to 0" fat, all grades, cooked, braised;358;23.53;0;28.5;46.05;0;0;0;11.24;12.7;0.96;92;;68;8;2.34;18;233;5.83;0;;;
Beef, brisket, point half, separable lean and fat, trimmed to 1/8" fat, all grades, cooked, braised;349;24.4;0;27.17;48.3;0;0;0;10.64;12.21;0.88;92;;69;8;2.43;19;241;6.13;0;;;
Beef, brisket, point half, separable lean and fat, trimmed to 1/8" fat, all grades, raw;267;17.65;0.59;20.98;59.96;0;0;0;8.42;9.53;0.69;71;;72;6;1.69;18;264;4.24;0;;;
Beef, brisket, point half, separable lean only, trimmed to 0" fat, all grades, cooked, braised;244;28.05;0;13.8;55.7;0;0;0;5.18;6.46;0.36;91;;77;6;2.79;22;273;7.39;0;;;
Beef, brisket, whole, separable lean and fat, trimmed to 0" fat, all grades, cooked, braised;291;26.79;0;19.52;51.54;0;0;0;7.53;8.68;0.67;93;;65;7;2.53;21;259;5.96;0;0.3;0.19;1.8
Beef, brisket, whole, separable lean and fat, trimmed to 1/8" fat, all grades, cooked, braised;331;25.85;0;24.5;49.58;0;0;0;9.44;10.89;0.85;93;;64;7;2.46;20;251;5.77;0;0.4;0.19;1.9
Beef, brisket, whole, separable lean and fat, trimmed to 1/8" fat, all grades, raw;253;18.42;0.56;19.06;61.08;0;0;0;7.53;8.52;0.66;68;;69;6;1.7;19;282;3.71;0;;;
Beef, brisket, whole, separable lean only, all grades, raw;157;20.72;0.6;7.37;70.29;0;0;0;2.59;3.46;0.23;62;;79;5;1.92;23;330;4.31;0;;0.32;1.3
Beef, brisket, whole, separable lean only, trimmed to 0" fat, all grades, cooked, braised;218;29.75;0;10.08;57.71;0;0;0;3.63;4.65;0.3;93;;70;6;2.81;23;285;6.89;0;0.2;0.14;1.6
Beef, carcass, separable lean and fat, choice, raw;291;17.32;0;24.05;57.26;;0;0;9.75;10.47;0.92;74;;59;8;1.83;17;267;3.57;0;;;
Beef, carcass, separable lean and fat, select, raw;278;17.48;0;22.55;58.21;;0;;9.16;9.82;0.86;74;;59;8;1.85;17;271;3.59;0;;;
Beef, chopped, cured, smoked;133;20.19;1.86;4.42;68.93;;0;;1.81;1.83;0.23;46;;1258;8;2.85;21;377;3.93;0;;;
Beef, chuck eye Country-Style ribs, boneless, separable lean and fat, trimmed to 0" fat, all grades, cooked, braised;296;27.69;0;20.55;51.91;0;0;0;9.009;9.997;0.884;96;;65;16;2.49;17;247;8.91;0;0.1;0.09;1.6
Beef, chuck eye Country-Style ribs, boneless, separable lean and fat, trimmed to 0" fat, all grades, raw;205;18.97;0;14.32;66.33;0;0;0;6.154;6.957;0.605;70;;77;14;2.1;16;291;6.65;0;0.1;0.16;1.5
Beef, chuck eye Country-Style ribs, boneless, separable lean and fat, trimmed to 0" fat, choice, cooked, braised;303;27.16;0;21.56;51.36;0;0;0;9.268;10.359;0.88;96;;65;16;2.51;16;241;8.93;0;0.2;0.11;1.6
Beef, chuck eye Country-Style ribs, boneless, separable lean and fat, trimmed to 0" fat, choice, raw;210;18.87;0;14.99;65.78;0;0;0;6.387;7.274;0.614;70;;76;15;2.16;16;302;7.02;0;0.1;0.18;1.5
Beef, chuck eye Country-Style ribs, boneless, separable lean and fat, trimmed to 0" fat, select, cooked, braised;285;28.47;0;19.03;52.74;0;0;0;8.621;9.454;0.891;95;;66;15;2.46;19;255;9.07;0;0.1;0.05;1.6
Beef, chuck eye Country-Style ribs, boneless, separable lean and fat, trimmed to 0" fat, select, raw;196;19.1;0;13.33;67.17;0;0;0;5.805;6.482;0.591;71;;77;14;1.97;16;271;5.89;0;0.1;0.12;1.5
Beef, chuck eye Country-Style ribs, boneless, separable lean only, trimmed to 0" fat, all grades, cooked, braised;228;31.41;0;11.43;57;0;0;0;4.99;5.75;0.55;99;;69;17;2.93;19;286;10.91;0;0.1;0.1;1.6
Beef, chuck eye Country-Style ribs, boneless, separable lean only, trimmed to 0" fat, all grades, raw;146;20.96;0;6.95;71.19;0;0;0;3.03;3.55;0.34;70;;82;15;2.24;18;317;7.44;0;0.1;0.17;1.5
Beef, chuck eye Country-Style ribs, boneless, separable lean only, trimmed to 0" fat, choice, cooked, braised;234;30.95;0;12.22;56.64;0;0;0;5.38;6.23;0.55;100;;69;17;2.97;18;279;10.98;0;0.2;0.12;1.6
Beef, chuck eye Country-Style ribs, boneless, separable lean only, trimmed to 0" fat, choice, raw;152;20.87;0;7.67;70.58;0;0;0;3.419;4.071;0.378;70;;81;15;2.31;18;330;7.86;0;0.1;0.2;1.5
Beef, chuck eye Country-Style ribs, boneless, separable lean only, trimmed to 0" fat, select, cooked, braised;221;32.1;0;10.24;57.54;0;0;0;3;6.4;0.69;99;;70;16;2.86;21;292;10.94;0;0.1;0.05;1.6
Beef, chuck eye Country-Style ribs, boneless, separable lean only, trimmed to 0" fat, select, raw;137;21.1;0;5.89;72.11;0;0;0;2.57;2.95;0.32;71;;82;15;2.08;18;293;6.53;0;0.1;0.12;1.5
Beef, chuck eye roast, boneless, America's Beef Roast, separable lean and fat, trimmed to 0" fat, all grades, cooked, roasted;236;24.63;0;15.29;60.3;0;0;0;6.354;7.243;0.664;83;;76;18;2.22;20;308;8.48;0;0.1;0.11;1.6
Beef, chuck eye roast, boneless, America's Beef Roast, separable lean and fat, trimmed to 0" fat, all grades, raw;180;19.18;0;11.48;68.8;0;0;0;5.042;5.837;0.526;69;;81;17;2.08;19;332;7.52;0;0.1;0.19;1.5
Beef, chuck eye roast, boneless, America's Beef Roast, separable lean and fat, trimmed to 0" fat, choice, cooked, roasted;241;24.47;0;15.87;59.63;0;0;0;6.462;7.509;0.59;84;;75;18;2.28;21;307;8.74;0;0.1;0.13;1.6
Beef, chuck eye roast, boneless, America's Beef Roast, separable lean and fat, trimmed to 0" fat, choice, raw;185;19.14;0;12.02;68.26;0;0;0;5.072;5.908;0.527;67;;80;17;2.08;19;310;7.54;0;0.1;0.21;1.5
Beef, chuck eye roast, boneless, America's Beef Roast, separable lean and fat, trimmed to 0" fat, select, cooked, roasted;229;24.86;0;14.41;61.29;0;0;0;6.192;6.843;0.679;81;;76;19;2.16;20;312;8.24;0;0.1;0.07;1.6
Beef, chuck eye roast, boneless, America's Beef Roast, separable lean and fat, trimmed to 0" fat, select, raw;173;19.25;0;10.67;69.61;0;0;0;4.998;5.732;0.525;73;;82;18;2.12;19;367;7.66;0;0.1;0.14;1.5
Beef, chuck eye roast, boneless, America's Beef Roast, separable lean only, trimmed to 0" fat, all grades, cooked, roasted;183;26.65;0;8.46;64.79;0;0;0;3.422;4.167;0.426;83;;80;19;2.47;22;344;9.73;0;0.1;0.12;1.6
Beef, chuck eye roast, boneless, America's Beef Roast, separable lean only, trimmed to 0" fat, all grades, raw;137;20.61;0;6.01;72.48;0;0;0;2.55;3.11;0.31;69;;85;18;2.18;21;357;8.21;0;0.1;0.2;1.5
Beef, chuck eye roast, boneless, America's Beef Roast, separable lean only, trimmed to 0" fat, choice, cooked, roasted;190;26.41;0;9.36;63.88;0;0;0;3.751;4.691;0.431;84;;79;18;2.52;22;339;9.93;0;0.1;0.14;1.6
Beef, chuck eye roast, boneless, America's Beef Roast, separable lean only, trimmed to 0" fat, choice, raw;139;20.67;0;6.21;72.16;0;0;0;2.354;2.938;0.299;67;;85;17;2.18;21;332;8.25;0;0.1;0.23;1.5
Beef, chuck eye roast, boneless, America's Beef Roast, separable lean only, trimmed to 0" fat, select, cooked, roasted;172;27.02;0;7.12;66.16;0;0;0;2.929;3.38;0.418;81;;81;20;2.42;22;351;9.56;0;0.1;0.08;1.6
Beef, chuck eye roast, boneless, America's Beef Roast, separable lean only, trimmed to 0" fat, select, raw;133;20.52;0;5.71;72.96;0;0;0;1.61;3.67;0.37;74;;86;19;2.21;21;393;8.29;0;0.1;0.15;1.5
Beef, chuck eye steak, boneless, separable lean and fat, trimmed to 0" fat, all grades, cooked, grilled;277;24.98;0;19.64;55.22;0;0;0;8.66;9.457;0.81;87;;71;16;2.45;22;325;8.68;0;0.1;0.1;1.6
Beef, chuck eye steak, boneless, separable lean and fat, trimmed to 0" fat, all grades, raw;223;18.86;0;16.35;64.48;0;0;0;6.963;7.739;0.666;68;;66;14;2.1;19;329;7.26;0;0.1;0.15;1.5
Beef, chuck eye steak, boneless, separable lean and fat, trimmed to 0" fat, choice, cooked, grilled;283;24.95;0;20.35;54.74;0;0;0;8.677;9.479;0.799;86;;71;15;2.46;21;333;8.63;0;0.1;0.1;1.6
Beef, chuck eye steak, boneless, separable lean and fat, trimmed to 0" fat, choice, raw;227;18.86;0;16.85;63.98;0;0;0;7.176;7.978;0.65;68;;66;14;2.1;19;330;7.3;0;0.1;0.15;1.5
Beef, chuck eye steak, boneless, separable lean and fat, trimmed to 0" fat, select, cooked, grilled;267;25.03;0;18.57;55.93;0;0;0;8.633;9.422;0.827;89;;70;17;2.42;22;307;8.78;0;0.1;0.09;1.6
Beef, chuck eye steak, boneless, separable lean and fat, trimmed to 0" fat, select, raw;216;18.86;0;15.6;65.24;0;0;0;6.644;7.381;0.689;68;;68;14;2.14;20;342;7.36;0;0.1;0.14;1.5
Beef, chuck eye steak, boneless, separable lean only, trimmed to 0" fat, all grades, cooked, grilled;209;27.94;0;10.79;60.79;0;0;0;4.83;5.39;0.48;88;;75;17;2.87;25;380;10.54;0;0.1;0.11;1.6
Beef, chuck eye steak, boneless, separable lean only, trimmed to 0" fat, all grades, raw;153;21.29;0;7.56;70.25;0;0;0;3.267;3.71;0.372;67;;70;15;2.28;22;371;8.39;0;0.1;0.17;1.5
Beef, chuck eye steak, boneless, separable lean only, trimmed to 0" fat, choice, cooked, grilled;215;27.97;0;11.47;60.35;0;0;0;4.895;5.461;0.478;86;;75;16;2.88;24;391;10.5;0;0.1;0.11;1.6
Beef, chuck eye steak, boneless, separable lean only, trimmed to 0" fat, choice, raw;160;21.31;0;8.29;69.48;0;0;0;3.605;4.088;0.359;66;;70;15;2.27;22;371;8.41;0;0.1;0.17;1.5
Beef, chuck eye steak, boneless, separable lean only, trimmed to 0" fat, select, cooked, grilled;199;27.88;0;9.77;61.45;0;0;0;2.9;6.13;0.58;91;;74;19;2.81;25;356;10.6;0;0.1;0.1;1.6
Beef, chuck eye steak, boneless, separable lean only, trimmed to 0" fat, select, raw;143;21.28;0;6.47;71.41;0;0;0;2.759;3.143;0.392;69;;73;15;2.33;23;388;8.54;0;0.1;0.15;1.5
Beef, chuck for stew, separable lean and fat, all grades, cooked, braised;191;32.41;0;6.82;60.08;0;0;0;2.8;3.5;0.45;99;;67;16;2.96;23;319;8.32;0;0.1;0.11;1.6
Beef, chuck for stew, separable lean and fat, all grades, raw;128;21.75;0.16;4.48;72.51;0;0;0;1.86;2.32;0.3;64;;80;13;2.12;21;367;5.43;0;0.1;0.17;1.5
Beef, chuck for stew, separable lean and fat, choice, cooked, braised;194;32.49;0;7.14;59.49;0;0;0;2.87;3.57;0.41;96;;65;17;3.06;22;315;8.27;0;0.1;0.13;1.6
Beef, chuck for stew, separable lean and fat, choice, raw;130;21.64;0.12;4.81;72.32;0;0;0;1.988;2.51;0.31;63;;79;13;2.09;21;373;5.41;0;0.1;0.18;1.5
Beef, chuck for stew, separable lean and fat, select, cooked, braised;186;32.29;0;6.34;60.97;0;0;0;2.514;3.164;0.432;102;;68;15;2.84;23;320;8.47;0;0.1;0.07;1.6
Beef, chuck for stew, separable lean and fat, select, raw;124;21.9;0.21;3.99;72.79;0;0;0;1.748;2.16;0.287;66;;81;14;2.2;20;359;5.51;0;0.1;0.15;1.5
Beef, chuck, arm pot roast, separable lean and fat, trimmed to 0" fat, all grades, cooked, braised;297;28.94;0;19.17;51.9;0;0;0;7.548;8.175;0.708;116;;47;16;2.42;19;231;6.66;0;0.2;0.51;1.8
Beef, chuck, arm pot roast, separable lean and fat, trimmed to 0" fat, select, cooked, braised;283;29.23;0;17.56;53.44;0;0;0;6.911;7.551;0.649;115;;48;17;2.38;19;235;6.87;0;;0.5;1.8
Beef, chuck, arm pot roast, separable lean and fat, trimmed to 1/8" fat, all grades, cooked, braised;302;30.12;0;19.22;50.45;0;0;0;7.62;8.276;0.73;120;;50;17;2.53;20;242;6.98;0;0.3;0.53;1.9
Beef, chuck, arm pot roast, separable lean and fat, trimmed to 1/8" fat, all grades, raw;244;19.23;0;17.98;62.33;0;0;0;7.254;7.697;0.684;91;;62;17;1.67;19;290;4.54;0;;0.4;1.6
Beef, chuck, arm pot roast, separable lean and fat, trimmed to 1/8" fat, choice, cooked, braised;309;30.2;0;19.93;49.35;0;0;0;7.902;8.583;0.757;121;;49;16;2.61;20;241;6.87;0;0.3;0.54;1.9
Beef, chuck, arm pot roast, separable lean and fat, trimmed to 1/8" fat, choice, raw;249;19.14;0;18.57;61.78;0;0;0;7.492;7.95;0.706;89;;63;16;1.73;19;290;4.56;0;;0.41;1.6
Beef, chuck, arm pot roast, separable lean and fat, trimmed to 1/8" fat, select, cooked, braised;295;30.05;0;18.5;51.56;0;0;0;7.337;7.969;0.704;119;;50;18;2.46;20;243;7.09;0;0.3;0.52;1.8
Beef, chuck, arm pot roast, separable lean and fat, trimmed to 1/8" fat, select, raw;239;19.33;0;17.39;62.88;0;0;0;7.016;7.444;0.661;93;;62;18;1.61;19;290;4.52;0;;0.4;1.6
Beef, chuck, arm pot roast, separable lean only, trimmed to 0" fat, choice, cooked, braised;212;33.36;0;7.67;58.83;0;0;0;2.903;3.267;0.268;100;;54;14;2.89;22;262;7.79;0;;0.44;1.6
Beef, chuck, arm pot roast, separable lean only, trimmed to 0" fat, select, cooked, braised;195;33.37;0;5.8;61.2;0;0;0;2.194;2.469;0.202;98;;55;17;2.77;22;270;8.09;0;;0.4;1.4
Beef, chuck, arm pot roast, separable lean only, trimmed to 1/8" fat, all grades, cooked, braised;214;34.66;0;7.36;57.84;0;0;0;2.788;3.132;0.273;104;;56;16;2.93;23;277;8.32;0;0.1;0.45;1.6
Beef, chuck, arm pot roast, separable lean only, trimmed to 1/8" fat, all grades, raw;132;22.11;0;4.19;73.32;0;0;0;1.553;1.756;0.181;65;;74;16;1.93;23;337;5.55;0;;0.28;1.1
Beef, chuck, arm pot roast, separable lean only, trimmed to 1/8" fat, choice, cooked, braised;224;34.72;0;8.37;56.39;0;0;0;3.17;3.561;0.308;106;;56;15;3.04;23;275;8.2;0;0.1;0.46;1.7
Beef, chuck, arm pot roast, separable lean only, trimmed to 1/8" fat, choice, raw;139;21.96;0;5.05;72.51;0;0;0;1.875;2.119;0.232;65;;74;15;2.02;23;332;5.48;0;0.1;0.29;1.2
Beef, chuck, arm pot roast, separable lean only, trimmed to 1/8" fat, select, cooked, braised;205;34.6;0;6.35;59.29;0;0;0;2.406;2.703;0.239;103;;57;17;2.89;23;281;8.43;0;0.1;0.43;1.5
Beef, chuck, arm pot roast, separable lean only, trimmed to 1/8" fat, select, raw;125;22.26;0;3.32;74.12;0;0;0;1.232;1.392;0.157;66;;77;18;1.86;23;339;5.68;0;0;0.28;1.1
Beef, chuck, blade roast, separable lean and fat, trimmed to 0" fat, all grades, cooked, braised;334;27.18;0;24.14;47.92;0;0;0;9.59;10.43;0.86;104;;65;13;3.18;20;236;8.58;0;0.4;0.2;2
Beef, chuck, blade roast, separable lean and fat, trimmed to 1/8" fat, all grades, cooked, braised;341;26.78;0;25.12;47.67;0;0;0;10;10.86;0.9;104;;65;13;3.13;19;233;8.41;0;0.4;0.2;2
Beef, chuck, blade roast, separable lean and fat, trimmed to 1/8" fat, all grades, raw;248;17.16;0;19.41;61.23;0;0;0;7.82;8.52;0.71;71;;68;10;2.04;17;271;4.98;0;;;
Beef, chuck, blade roast, separable lean and fat, trimmed to 1/8" fat, choice, cooked, braised;359;26.37;0;27.26;46.32;0;0;0;10.86;11.78;0.97;103;;64;13;3.08;19;230;8.23;0;0.4;0.21;2
Beef, chuck, blade roast, separable lean and fat, trimmed to 1/8" fat, choice, raw;268;16.98;0.97;21.31;59.93;0;0;0;8.59;9.36;0.78;72;;67;10;2.01;17;267;4.9;0;;;
Beef, chuck, blade roast, separable lean and fat, trimmed to 1/8" fat, select, cooked, braised;318;27.33;0;22.35;49.4;0;0;0;8.89;9.66;0.8;104;;66;13;3.2;20;237;8.65;0;;;
Beef, chuck, blade roast, separable lean and fat, trimmed to 1/8" fat, select, raw;230;17.37;0;17.33;62.83;0;0;0;6.99;7.6;0.63;71;;69;10;2.07;17;276;5.07;0;;;
Beef, chuck, blade roast, separable lean only, trimmed to 0" fat, all grades, cooked, braised;253;31.06;0;13.3;54.8;0;0;0;5.16;5.73;0.44;106;;71;13;3.68;23;263;10.27;0;0.2;0.14;1.7
Beef, chuck, clod roast, separable lean and fat, trimmed to 0" fat, all grades, cooked, roasted;207;25.7;0;10.84;61.09;0;0;0;3.904;5.179;0.455;69;;71;7;3.05;21;367;6.04;0;;0.16;
Beef, chuck, clod roast, separable lean and fat, trimmed to 0" fat, choice, cooked, roasted;216;24.61;0;12.26;60.38;0;0;0;4.285;5.87;0.461;67;;71;8;3.02;20;363;5.95;0;0.2;0.15;
Beef, chuck, clod roast, separable lean and fat, trimmed to 0" fat, select, cooked, roasted;196;27.3;0;8.76;62.13;0;0;0;3.349;4.173;0.446;73;;72;7;3.09;21;372;6.16;0;0.1;0.16;
Beef, chuck, clod roast, separable lean only, trimmed to 0" fat, all grades, cooked, roasted;172;26.82;0;6.34;64.32;0;0;0;2.037;3.27;0.287;67;;74;7;3.2;22;385;6.39;0;;0.17;
Beef, chuck, clod roast, separable lean only, trimmed to 0" fat, choice, cooked, roasted;171;25.95;0;6.69;64.39;0;0;0;1.96;3.51;0.25;87;;74;7;3.2;22;386;6.39;0;0.1;0.17;
Beef, chuck, clod roast, separable lean only, trimmed to 0" fat, select, cooked, roasted;172;28.09;0;5.82;64.21;0;0;0;2.15;2.92;0.34;90;;74;7;3.19;22;384;6.39;0;0.1;0.17;
Beef, chuck, clod roast, separable lean only, trimmed to 1/4" fat, all grades, cooked, roasted;173;26.36;0;6.75;64.92;0;0;0;2.144;3.294;0.29;71;;71;7;3.09;22;372;6.39;0;;0.17;
Beef, chuck, clod roast, separable lean only, trimmed to 1/4" fat, all grades, raw;129;19.63;0;5.02;73.41;0;0;0;1.414;1.965;0.286;59;;64;6;2.35;22;354;4.83;0;;0.13;
Beef, chuck, clod steak, separable lean only, trimmed to 1/4" fat, all grades, cooked, braised;189;29.34;0;7.04;60.02;0;0;0;2.271;3.45;0.308;94;;60;8;3.79;22;287;7.87;0;;0.13;
Beef, chuck, mock tender steak, boneless, separable lean and fat, trimmed to 0" fat, all grades, cooked, braised;220;32.07;0;10.18;57.29;0;0;0;3.638;4.225;1.044;113;;67;14;3.29;22;298;10.44;0;0.1;0.11;1.6
Beef, chuck, mock tender steak, boneless, separable lean and fat, trimmed to 0" fat, all grades, raw;128;21.13;0;4.79;73.3;0;0;0;2.059;2.457;0.377;67;;80;11;2.43;25;343;7.93;0;0.1;0.2;1.5
Beef, chuck, mock tender steak, boneless, separable lean and fat, trimmed to 0" fat, choice, cooked, braised;225;32.21;0;10.74;56.78;0;0;0;3.888;4.521;0.611;112;;66;15;3.38;22;303;10.46;0;0.1;0.11;1.6
Beef, chuck, mock tender steak, boneless, separable lean and fat, trimmed to 0" fat, choice, raw;131;21.19;0;5.18;72.83;0;0;0;2.114;2.576;0.365;67;;82;11;2.5;26;347;8;0;0.1;0.19;1.5
Beef, chuck, mock tender steak, boneless, separable lean and fat, trimmed to 0" fat, select, cooked, braised;211;31.86;0;9.34;58.05;0;0;0;3.263;3.782;0.569;115;;69;15;3.21;22;288;10.31;0;0.1;0.1;1.6
Beef, chuck, mock tender steak, boneless, separable lean and fat, trimmed to 0" fat, select, raw;122;21.05;0;4.2;74.01;0;0;0;1.976;2.279;0.396;68;;76;11;2.25;24;341;7.85;0;0.1;0.2;1.5
Beef, chuck, mock tender steak, boneless, separable lean only, trimmed to 0" fat, all grades, cooked, braised;190;33.31;0;6.34;59.82;0;0;0;2.52;3.043;0.511;115;;68;15;3.42;23;309;10.93;0;0.1;0.11;1.6
Beef, chuck, mock tender steak, boneless, separable lean only, trimmed to 0" fat, all grades, raw;123;21.3;0;4.17;73.71;0;0;0;1.7;2.1;0.35;67;;81;11;2.44;25;346;8;0;0.1;0.2;1.5
Beef, chuck, mock tender steak, boneless, separable lean only, trimmed to 0" fat, choice, cooked, braised;197;33.55;0;6.94;59.17;0;0;0;2.708;3.275;0.522;113;;67;15;3.53;23;315;11.01;0;0.1;0.11;1.6
Beef, chuck, mock tender steak, boneless, separable lean only, trimmed to 0" fat, choice, raw;127;21.36;0;4.6;73.2;0;0;0;1.884;2.328;0.348;67;;83;11;2.51;26;349;8.06;0;0.1;0.19;1.5
Beef, chuck, mock tender steak, boneless, separable lean only, trimmed to 0" fat, select, cooked, braised;181;32.96;0;5.44;60.8;0;0;0;2.238;2.695;0.493;117;;70;15;3.32;23;298;10.76;0;0.1;0.1;1.6
Beef, chuck, mock tender steak, boneless, separable lean only, trimmed to 0" fat, select, raw;117;21.22;0;3.53;74.46;0;0;0;1.47;1.7;0.32;68;;76;11;2.26;24;344;7.93;0;0.1;0.2;1.5
Beef, chuck, mock tender steak, separable lean and fat, trimmed to 0" fat, USDA choice, cooked, broiled;161;25.73;0;5.72;65.57;0;0;0;1.721;2.721;0.401;65;;73;8;3.02;23;293;7.83;0;;0.16;
Beef, chuck, mock tender steak, separable lean and fat, trimmed to 0" fat, USDA select, cooked, broiled;159;26.08;0;5.24;67.09;0;0;0;2.09;2.555;0.368;60;;68;7;2.8;23;293;7.81;0;;0.15;
Beef, chuck, mock tender steak, separable lean and fat, trimmed to 0" fat, all grades, cooked, broiled;160;25.87;0;5.52;66.19;0;0;0;1.871;2.654;0.387;63;;71;8;2.93;23;293;7.82;0;;0.16;
Beef, chuck, mock tender steak, separable lean only, trimmed to 0" fat, all grades, cooked, broiled;159;25.9;0;5.42;66.27;0;0;0;1.828;2.608;0.384;63;;71;8;2.93;23;293;7.83;0;;0.16;
Beef, chuck, mock tender steak, separable lean only, trimmed to 0" fat, choice, cooked, broiled;161;25.74;0;5.69;65.59;0;0;0;1.71;2.71;0.4;94;;73;8;3.02;23;293;7.83;0;;0.16;
Beef, chuck, mock tender steak, separable lean only, trimmed to 0" fat, select, cooked, broiled;157;26.13;0;5.02;67.26;0;0;0;2;2.46;0.36;99;;68;7;2.8;23;293;7.83;0;;0.16;
Beef, chuck, short ribs, boneless, separable lean and fat, trimmed to 0" fat, all grades, cooked, braised;305;25.48;0;22.58;52.01;0;0;0;10.04;11.436;0.972;100;;70;14;2.7;20;239;9.73;0;0.1;0.08;1.6
Beef, chuck, short ribs, boneless, separable lean and fat, trimmed to 0" fat, all grades, raw;235;17.48;0;18.33;63.84;0;0;0;7.979;9.206;0.726;75;;78;12;2.24;18;277;7.07;0;0.1;0.15;1.5
Beef, chuck, short ribs, boneless, separable lean and fat, trimmed to 0" fat, choice, cooked, braised;317;25.26;0;24.05;50.69;0;0;0;10.638;12.282;1.005;98;;70;14;2.67;20;228;9.64;0;0.2;0.09;1.6
Beef, chuck, short ribs, boneless, separable lean and fat, trimmed to 0" fat, choice, raw;240;17.22;0;19.03;63.23;0;0;0;8.141;9.532;0.723;73;;75;11;2.3;18;282;7.13;0;0.1;0.16;1.5
Beef, chuck, short ribs, boneless, separable lean and fat, trimmed to 0" fat, select, cooked, braised;287;25.81;0;20.38;53.99;0;0;0;9.144;10.166;0.922;104;;71;14;2.76;21;269;10.23;0;0.1;0.06;1.6
Beef, chuck, short ribs, boneless, separable lean and fat, trimmed to 0" fat, select, raw;227;17.87;0;17.28;64.76;0;0;0;7.738;8.716;0.729;78;;85;12;2.15;17;273;7.04;0;0.1;0.14;1.5
Beef, chuck, short ribs, boneless, separable lean only, trimmed to 0" fat, all grades, cooked, braised;240;28.82;0;13.8;57.05;0;0;0;3.89;8.89;0.78;105;;75;14;3.2;23;276;11.99;0;0.1;0.09;1.6
Beef, chuck, short ribs, boneless, separable lean only, trimmed to 0" fat, all grades, raw;169;19.68;0.05;10.02;69.33;0;0;0;4.312;5.278;0.426;76;;85;12;2.45;21;307;8.15;0;0.1;0.17;1.5
Beef, chuck, short ribs, boneless, separable lean only, trimmed to 0" fat, choice, cooked, braised;250;28.84;0;14.95;55.94;0;0;0;4.22;9.78;0.81;102;;75;14;3.19;23;264;11.95;0;0.2;0.1;1.6
Beef, chuck, short ribs, boneless, separable lean only, trimmed to 0" fat, choice, raw;175;19.38;0.29;10.7;68.73;0;0;0;4.55;5.723;0.427;73;;81;11;2.53;21;313;8.25;0;0.1;0.17;1.5
Beef, chuck, short ribs, boneless, separable lean only, trimmed to 0" fat, select, cooked, braised;224;28.79;0;12.08;58.71;0;0;0;3.54;7.7;0.76;108;;75;14;3.21;23;308;12.28;0;0.1;0.07;1.6
Beef, chuck, short ribs, boneless, separable lean only, trimmed to 0" fat, select, raw;161;20.14;0;8.99;70.24;0;0;0;3.94;4.59;0.41;80;;93;12;2.34;20;303;8.14;0;0.1;0.16;1.5
Beef, chuck, shoulder clod, shoulder tender, medallion, separable lean and fat, trimmed to 0" fat, all grades, cooked, grilled;177;26.22;0;7.2;65.65;0;0;0;2.833;2.933;0.41;78;;59;5;2.59;25;356;5.24;0;;0.17;0.2
Beef, chuck, shoulder clod, shoulder tender, medallion, separable lean and fat, trimmed to 0" fat, all grades, raw;144;20.54;0;6.22;72.8;0;0;0;2.088;2.136;0.34;57;;58;5;1.95;23;327;3.72;0;;0.09;0.2
Beef, chuck, shoulder clod, shoulder tender, medallion, separable lean and fat, trimmed to 0" fat, choice, cooked, grilled;181;26.07;0;7.68;65.57;0;0;0;2.737;2.872;0.381;76;;60;5;2.58;25;361;5.26;0;;0.17;0.2
Beef, chuck, shoulder clod, shoulder tender, medallion, separable lean and fat, trimmed to 0" fat, choice, raw;145;20.51;0;6.36;72.87;0;0;0;2.328;2.43;0.326;56;;59;5;2.01;23;339;3.98;0;;0.09;0.2
Beef, chuck, shoulder clod, shoulder tender, medallion, separable lean and fat, trimmed to 0" fat, select, cooked, grilled;172;26.45;0.33;6.43;65.79;0;0;0;1.7;3.284;0.49;80;;58;5;2.6;24;348;5.19;0;;0.17;0.2
Beef, chuck, shoulder clod, shoulder tender, medallion, separable lean and fat, trimmed to 0" fat, select, raw;142;20.93;0;5.79;72.79;0;0;0;1.988;1.979;0.337;58;;60;5;2.39;25;366;4.38;0;;0.09;0.2
Beef, chuck, shoulder clod, shoulder top and center steaks, separable lean and fat, trimmed to 0" fat, all grades, cooked, grilled;182;26.3;0.12;7.66;64.88;0;0;0;2.765;3.044;0.395;76;;60;5;2.79;26;361;7.09;0;;0.18;0.4
Beef, chuck, shoulder clod, shoulder top and center steaks, separable lean and fat, trimmed to 0" fat, all grades, raw;141;20.67;0;5.88;72.51;0;0;0;1.985;2.937;0.397;57;;60;4;2.31;24;355;5.49;0;;0.18;0.2
Beef, chuck, shoulder clod, shoulder top and center steaks, separable lean and fat, trimmed to 0" fat, choice, cooked, grilled;184;26.07;0;8.11;65.02;0;0;0;3.031;3.38;0.405;74;;59;5;2.57;24;342;6.85;0;;0.18;0.4
Beef, chuck, shoulder clod, shoulder top and center steaks, separable lean and fat, trimmed to 0" fat, choice, raw;143;20.39;0;6.12;72.49;0;0;0;2.083;3.439;0.554;57;;61;4;2.14;24;347;5.24;0;;0.18;0.2
Beef, chuck, shoulder clod, shoulder top and center steaks, separable lean and fat, trimmed to 0" fat, select, cooked, grilled;176;26.66;0;6.94;64.65;0;0;0;2.235;2.373;0.376;77;;62;5;3.23;28;401;7.58;0;;0.18;0.4
Beef, chuck, shoulder clod, shoulder top and center steaks, separable lean and fat, trimmed to 0" fat, select, raw;140;21.13;0;5.51;72.54;0;0;0;1.791;1.933;0.341;58;;58;4;2.64;25;370;5.99;0;;0.18;0.2
Beef, chuck, shoulder clod, top blade, steak, separable lean and fat, trimmed to 0" fat, all grades, cooked, grilled;222;24.93;0;12.79;62.04;0;0;0;5.095;5.33;0.563;83;;77;6;2.88;23;322;9.05;0;;0.14;0.9
Beef, chuck, shoulder clod, top blade, steak, separable lean and fat, trimmed to 0" fat, all grades, raw;176;18.99;0;10.52;70.46;0;0;0;3.945;4.144;0.475;66;;74;6;2.36;21;309;6.88;0;;0.17;0.6
Beef, chuck, shoulder clod, top blade, steak, separable lean and fat, trimmed to 0" fat, choice, cooked, grilled;228;24.7;0;13.59;61.93;0;0;0;5.432;5.711;0.558;83;;78;6;2.78;23;317;8.77;0;;0.14;0.9
Beef, chuck, shoulder clod, top blade, steak, separable lean and fat, trimmed to 0" fat, choice, raw;182;18.75;0;11.33;70;0;0;0;4.186;4.408;0.463;65;;74;5;2.23;20;302;6.58;0;;0.17;0.6
Beef, chuck, shoulder clod, top blade, steak, separable lean and fat, trimmed to 0" fat, select, cooked, grilled;212;25.29;0;11.52;62.22;0;0;0;4.423;4.568;0.572;83;;76;6;3.1;24;333;9.61;0;;0.14;0.9
Beef, chuck, shoulder clod, top blade, steak, separable lean and fat, trimmed to 0" fat, select, raw;166;19.38;0;9.22;71.19;0;0;0;3.464;3.616;0.498;66;;75;6;2.62;23;324;7.47;0;;0.16;0.6
Beef, chuck, top blade, separable lean and fat, trimmed to 0" fat, all grades, cooked, broiled;216;25.73;0;11.73;61.57;0;0;0;3.906;5.425;0.429;61;;67;7;2.76;24;299;8.73;0;;0.17;
Beef, chuck, top blade, separable lean and fat, trimmed to 0" fat, choice, cooked, broiled;227;25.77;0;12.93;60.69;0;0;0;4.162;6.269;0.459;58;;68;7;2.77;24;300;8.76;0;;0.18;
Beef, chuck, top blade, separable lean and fat, trimmed to 0" fat, select, cooked, broiled;200;25.67;0;9.99;62.86;0;0;0;3.533;4.195;0.385;67;;67;7;2.74;24;298;8.68;0;;0.16;
Beef, chuck, top blade, separable lean only, trimmed to 0" fat, all grades, cooked, broiled;203;26.13;0;10.16;62.72;0;0;0;3.25;4.753;0.369;60;;68;7;2.81;24;304;8.92;0;;0.17;
Beef, chuck, top blade, separable lean only, trimmed to 0" fat, choice, cooked, broiled;217;26.11;0;11.65;61.63;0;0;0;3.62;5.73;0.41;93;;68;7;2.81;24;304;8.92;0;;0.18;
Beef, chuck, top blade, separable lean only, trimmed to 0" fat, select, cooked, broiled;184;26.16;0;8;64.32;0;0;0;2.71;3.33;0.31;94;;68;7;2.8;24;304;8.92;0;;0.16;
Beef, chuck, under blade center steak, boneless, Denver Cut, separable lean and fat, trimmed to 0" fat, all grades, cooked, grilled;227;26.18;0.21;13.54;59.08;0;0;0;5.692;6.809;0.79;93;;73;13;3.26;23;310;9.85;0;0.1;0.08;1.6
Beef, chuck, under blade center steak, boneless, Denver Cut, separable lean and fat, trimmed to 0" fat, all grades, raw;182;18.99;0.36;11.64;68.11;0;0;0;4.831;5.643;0.579;69;;76;11;2.38;20;315;7.4;0;0.1;0.14;1.5
Beef, chuck, under blade center steak, boneless, Denver Cut, separable lean and fat, trimmed to 0" fat, choice, cooked, grilled;236;26.1;0.4;14.41;58.12;0;0;0;5.963;7.02;0.806;89;;73;12;3.27;23;313;9.66;0;0.1;0.09;1.6
Beef, chuck, under blade center steak, boneless, Denver Cut, separable lean and fat, trimmed to 0" fat, choice, raw;189;18.85;0.53;12.4;67.31;0;0;0;5.137;6.04;0.617;70;;75;11;2.37;20;312;7.32;0;0.1;0.15;1.5
Beef, chuck, under blade center steak, boneless, Denver Cut, separable lean and fat, trimmed to 0" fat, select, cooked, grilled;215;26.3;0;12.25;60.52;0;0;0;5.285;6.491;0.766;98;;73;16;3.31;23;301;10.19;0;0.1;0.07;1.6
Beef, chuck, under blade center steak, boneless, Denver Cut, separable lean and fat, trimmed to 0" fat, select, raw;172;19.2;0.09;10.5;69.3;0;0;0;4.37;5.047;0.522;68;;76;11;2.38;20;320;7.51;0;0.1;0.12;1.5
Beef, chuck, under blade center steak, boneless, Denver Cut, separable lean only, trimmed to 0" fat, all grades, cooked, grilled;220;26.5;0.14;12.64;59.72;0;0;0;5.28;6.384;0.761;93;;73;14;3.31;23;314;10.05;0;0.1;0.08;1.6
Beef, chuck, under blade center steak, boneless, Denver Cut, separable lean only, trimmed to 0" fat, all grades, raw;170;19.42;0.49;9.99;69.19;0;0;0;4.132;4.889;0.526;69;;77;11;2.42;20;321;7.58;0;0.1;0.14;1.5
Beef, chuck, under blade center steak, boneless, Denver Cut, separable lean only, trimmed to 0" fat, choice, cooked, grilled;228;26.49;0.28;13.42;58.83;0;0;0;5.565;6.607;0.777;89;;73;12;3.32;23;318;9.85;0;0.1;0.09;1.6
Beef, chuck, under blade center steak, boneless, Denver Cut, separable lean only, trimmed to 0" fat, choice, raw;178;19.23;0.67;10.96;68.24;0;0;0;4.588;5.45;0.576;70;;76;12;2.4;20;317;7.47;0;0.1;0.15;1.5
Beef, chuck, under blade center steak, boneless, Denver Cut, separable lean only, trimmed to 0" fat, select, cooked, grilled;209;26.53;0;11.46;61.06;0;0;0;4.73;4.73;0.71;98;;74;16;3.37;23;306;10.4;0;0.1;0.07;1.6
Beef, chuck, under blade center steak, boneless, Denver Cut, separable lean only, trimmed to 0" fat, select, raw;157;19.71;0.21;8.54;70.62;0;0;0;3.449;4.048;0.452;68;;77;11;2.43;20;329;7.76;0;0.1;0.12;1.5
Beef, chuck, under blade pot roast or steak, boneless, separable lean and fat, trimmed to 0" fat, all grades, raw;196;19.17;0;13.26;66.7;0;0;0;5.726;6.568;0.576;66;;76;12;2.19;20;336;6.99;0;0.1;0.16;1.5
Beef, chuck, under blade pot roast or steak, boneless, separable lean and fat, trimmed to 0" fat, choice, raw;202;19.15;0;13.93;66;0;0;0;5.896;6.794;0.588;66;;76;12;2.13;19;329;6.99;0;0.1;0.16;1.5
Beef, chuck, under blade pot roast or steak, boneless, separable lean and fat, trimmed to 0" fat, select, raw;187;19.2;0;12.27;67.76;0;0;0;5.473;6.229;0.557;67;;77;12;2.27;20;347;6.98;0;0.1;0.17;1.5
Beef, chuck, under blade pot roast or steak, boneless, separable lean only, trimmed to 0" fat, all grades, raw;140;21.13;0.31;6.07;71.41;0;0;0;2.58;3.16;0.31;66;;81;12;2.34;22;369;7.79;0;0.1;0.18;1.5
Beef, chuck, under blade pot roast or steak, boneless, separable lean only, trimmed to 0" fat, choice, raw;145;21.19;0.39;6.51;70.82;0;0;0;2.76;3.24;0.32;65;;80;12;2.27;22;361;7.82;0;0.1;0.17;1.5
Beef, chuck, under blade pot roast or steak, boneless, separable lean only, trimmed to 0" fat, select, raw;134;21.03;0.19;5.41;72.3;0;0;0;2.572;5.868;0.615;66;;81;12;2.43;23;380;7.74;0;0.1;0.18;1.5
Beef, chuck, under blade pot roast, boneless, separable lean and fat, trimmed to 0" fat, all grades, cooked, braised;291;26.7;0;20.49;52.51;0;0;0;8.261;9.478;0.857;99;;62;14;2.68;19;262;9.14;0;0.1;0.08;1.6
Beef, chuck, under blade pot roast, boneless, separable lean and fat, trimmed to 0" fat, choice, cooked, braised;306;26.39;0;21.48;51.93;0;0;0;8.532;9.954;0.856;100;;61;14;2.68;19;262;9.05;0;0.2;0.09;1.6
Beef, chuck, under blade pot roast, boneless, separable lean and fat, trimmed to 0" fat, select, cooked, braised;288;27.17;0;19.02;53.39;0;0;0;7.854;8.763;0.858;98;;64;14;2.67;20;261;9.28;0;0.1;0.06;1.6
Beef, chuck, under blade pot roast, boneless, separable lean only, trimmed to 0" fat, all grades, cooked, braised;216;30.54;0;10.46;58.22;0;0;0;4.002;5.068;0.519;104;;65;14;3.19;22;306;11.32;0;0.1;0.08;1.6
Beef, chuck, under blade pot roast, boneless, separable lean only, trimmed to 0" fat, choice, cooked, braised;231;30.45;0;11.14;57.85;0;0;0;4.344;5.67;0.519;105;;63;14;3.2;22;307;11.21;0;0.1;0.1;1.6
Beef, chuck, under blade pot roast, boneless, separable lean only, trimmed to 0" fat, select, cooked, braised;216;30.68;0;9.44;58.79;0;0;0;3.487;4.164;0.52;102;;67;14;3.18;22;306;11.49;0;0.1;0.06;1.6
Beef, chuck, under blade steak, boneless, separable lean and fat, trimmed to 0" fat, all grades, cooked, braised;275;28.23;0;18;53.8;0;0;0;7.256;8.325;1.319;96;;65;14;2.8;20;273;9.55;0;0.1;0.08;1.6
Beef, chuck, under blade steak, boneless, separable lean and fat, trimmed to 0" fat, choice, cooked, braised;284;27.6;0;19.3;52.71;0;0;0;7.666;8.944;1.347;98;;64;14;2.82;20;275;9.52;0;0.2;0.09;1.6
Beef, chuck, under blade steak, boneless, separable lean and fat, trimmed to 0" fat, select, cooked, braised;261;29.18;0;16.05;55.43;0;0;0;6.629;7.397;1.271;94;;66;14;2.76;20;270;9.59;0;0.1;0.05;1.6
Beef, chuck, under blade steak, boneless, separable lean only, trimmed to 0" fat, all grades, cooked, braised;219;31.35;0;10.41;58.11;0;0;0;3.981;5.041;0.516;107;;65;14;3.21;22;308;11.38;0;0.1;0.09;1.6
Beef, chuck, under blade steak, boneless, separable lean only, trimmed to 0" fat, choice, cooked, braised;222;30.91;0;10.91;57.56;0;0;0;4.253;5.551;0.508;106;;65;14;3.25;22;312;11.39;0;0.2;0.1;1.6
Beef, chuck, under blade steak, boneless, separable lean only, trimmed to 0" fat, select, cooked, braised;215;32.01;0;9.66;58.92;0;0;0;3.567;4.259;0.531;108;;66;14;3.15;22;303;11.37;0;0.1;0.06;1.6
Beef, composite of trimmed retail cuts, separable lean and fat, trimmed to 0" fat, all grades, cooked;230;28.4;0;12.42;58.61;0;0;0;4.853;5.573;0.66;89;;62;14;2.82;20;323;6.34;0;0.1;0.19;1.5
Beef, composite of trimmed retail cuts, separable lean and fat, trimmed to 0" fat, all grades, raw;167;20.95;0;9.3;69.03;0;0;0;3.845;4.365;0.532;65;;61;13;2.04;17;310;4.74;0;0.1;0.18;1.4
Beef, composite of trimmed retail cuts, separable lean and fat, trimmed to 0" fat, choice, cooked;233;28.17;0;12.53;58.7;0;0;0;5.016;5.84;0.657;86;;62;15;2.79;20;321;6.27;0;0.1;0.22;1.4
Beef, composite of trimmed retail cuts, separable lean and fat, trimmed to 0" fat, choice, raw;176;21.34;0;10.08;68;0;0;0;4.122;4.683;0.563;66;;61;13;2.07;17;306;4.82;0;0.1;0.2;1.4
Beef, composite of trimmed retail cuts, separable lean and fat, trimmed to 0" fat, select, cooked;203;28.61;0;9.18;61.79;0;0;0;3.69;4.142;0.548;85;;62;15;2.69;19;333;6;0;0.1;0.2;1.4
Beef, composite of trimmed retail cuts, separable lean and fat, trimmed to 0" fat, select, raw;157;21.2;0;8;70.16;0;0;0;3.351;3.788;0.495;64;;61;13;2.06;18;315;4.76;0;0.1;0.18;1.4
Beef, composite of trimmed retail cuts, separable lean and fat, trimmed to 1/8" fat, all grades, cooked;259;26.11;0;16.59;56.97;0;0;0;6.782;7.407;0.733;87;;50;13;2.2;20;271;5.1;0;0.2;0.31;1.4
Beef, composite of trimmed retail cuts, separable lean and fat, trimmed to 1/8" fat, all grades, raw;215;20.01;0;14.42;64.81;0;0;0;6.036;6.497;0.617;72;;52;17;1.69;19;283;3.99;0;0.1;0.28;1.5
Beef, composite of trimmed retail cuts, separable lean and fat, trimmed to 1/8" fat, choice, cooked;268;25.85;0;17.68;55.96;0;0;0;7.243;7.944;0.775;89;;49;13;2.24;20;265;5.06;0;0.1;0.33;1.6
Beef, composite of trimmed retail cuts, separable lean and fat, trimmed to 1/8" fat, choice, raw;224;19.79;0;15.42;63.98;0;0;0;6.43;6.92;0.655;72;;50;17;1.73;19;276;3.97;0;0.1;0.29;1.5
Beef, composite of trimmed retail cuts, separable lean and fat, trimmed to 1/8" fat, select, cooked;245;26.06;0;15.09;58.68;0;0;0;6.163;6.648;0.652;85;;51;13;2.11;20;262;4.89;0;0.1;0.28;1.4
Beef, composite of trimmed retail cuts, separable lean and fat, trimmed to 1/8" fat, select, raw;193;19.06;0;12.4;61.88;0;0;0;5.219;5.621;0.535;68;;51;17;1.52;19;279;3.84;0;0;0.25;1.3
Beef, composite of trimmed retail cuts, separable lean only, trimmed to 0" fat, all grades, cooked;203;29.9;0;8.37;61.02;0;0;0;3.247;3.909;0.419;90;;64;14;2.98;21;339;6.91;0;0.1;0.22;1.5
Beef, composite of trimmed retail cuts, separable lean only, trimmed to 0" fat, all grades, raw;138;22.15;0;5.54;71.58;0;0;0;2.151;2.563;0.307;63;;60;13;2.08;18;322;4.86;0;0.1;0.19;1.3
Beef, composite of trimmed retail cuts, separable lean only, trimmed to 0" fat, choice, cooked;206;29.51;0;8.87;60.93;0;0;0;3.374;4.22;0.423;89;;63;14;2.98;21;338;6.85;0;0.1;0.23;1.5
Beef, composite of trimmed retail cuts, separable lean only, trimmed to 0" fat, choice, raw;151;21.55;0;7.24;70.24;0;0;0;2.755;3.406;0.353;66;;66;14;2.16;20;335;5.36;0;0.1;0.18;1.4
Beef, composite of trimmed retail cuts, separable lean only, trimmed to 0" fat, select, cooked;188;29.88;0;7.12;62.48;0;0;0;2.7;3.186;0.398;89;;64;14;2.88;20;346;6.83;0;0.1;0.2;1.4
Beef, composite of trimmed retail cuts, separable lean only, trimmed to 0" fat, select, raw;133;22.03;0;4.99;72.3;0;0;0;1.973;2.644;0.337;64;;63;12;2.14;19;330;5.08;0;0.1;0.17;1.4
Beef, composite of trimmed retail cuts, separable lean only, trimmed to 1/8" fat, all grades, cooked;194;28.95;0;8.15;62.48;0;0;0;3.108;3.533;0.408;80;;54;12;2.4;23;303;5.8;0;0.1;0.28;1.6
Beef, composite of trimmed retail cuts, separable lean only, trimmed to 1/8" fat, all grades, raw;140;22.15;0;5.38;71.78;0;0;0;1.974;2.285;0.277;62;;56;17;1.84;21;316;4.59;0;0;0.25;1.3
Beef, composite of trimmed retail cuts, separable lean only, trimmed to 1/8" fat, choice, raw;142;22.01;0;6.05;71.22;0;0;0;2.222;2.566;0.307;62;;55;18;1.91;21;308;4.59;0;0.1;0.26;1.3
Beef, composite of trimmed retail cuts, separable lean only, trimmed to 1/8" fat, select, cooked;167;27.51;0;6.37;60;0;0;0;2.354;2.629;0.319;74;;51;11;2.17;22;294;5.5;0;0.1;0.25;1.3
Beef, composite of trimmed retail cuts, separable lean only, trimmed to 1/8" fat, select, raw;130;22.37;0;4.55;72.47;0;0;0;1.664;1.932;0.243;62;;58;17;1.81;22;328;4.67;0;0;0.22;1.2
Beef, corned beef hash, with potato, canned;164;8.73;9.27;10.24;70.32;0.34;1.1;0;4.32;5.26;0.3;32;;412;19;1;13;172;1.4;0.9;0;0.04;1.8
Beef, cured, breakfast strips, cooked;449;31.3;1.4;34.4;26.2;0;0;0;14.35;16.85;1.58;119;;2253;9;3.14;27;412;6.37;0;0.2;0.29;2.8
Beef, cured, breakfast strips, raw or unheated;406;12.5;0.7;38.8;45.2;;0;;15.95;18.68;2.19;82;;955;4;1.23;11;153;2.39;24;;;
Beef, cured, corned beef, brisket, cooked;251;18.17;0.47;18.98;59.79;0;0;0;6.34;9.22;0.67;98;;973;8;1.86;12;145;4.58;0;0.1;0.16;1.5
Beef, cured, corned beef, brisket, raw;198;14.68;0.14;14.9;66.56;;0;;4.73;7.18;0.53;54;;1217;7;1.69;14;297;2.85;27;;;
Beef, cured, corned beef, canned;250;27.1;0;14.93;57.72;0;0;0;6.18;5.96;0.63;86;;897;12;2.08;14;136;3.57;0;0.2;0.15;1.6
Beef, cured, dried;153;31.1;2.76;1.94;53.8;2.7;0;0;0.95;0.84;0.07;79;;2790;8;2.42;19;235;4.93;0;0;0.38;1.3
Beef, cured, luncheon meat, jellied;111;19;0;3.3;74.6;;0;;1.41;1.45;0.17;34;;1322;10;3.45;18;402;3.55;0;;;
Beef, cured, pastrami;147;21.8;0.36;5.82;69.53;0.1;0;0;2.681;2.118;0.145;68;;1078;10;2.22;17;210;4.98;0.3;0.1;0.12;0.7
Beef, flank, steak, separable lean and fat, trimmed to 0" fat, all grades, cooked, broiled;192;27.66;0;8.23;64.17;0;0;0;3.395;3.317;0.322;79;;56;20;1.74;23;339;4.9;0;;0.38;1.4
Beef, flank, steak, separable lean and fat, trimmed to 0" fat, all grades, raw;155;21.22;0;7.17;70.73;0;0;0;2.978;2.924;0.277;65;;54;25;1.55;22;328;3.7;0;;0.31;1.2
Beef, flank, steak, separable lean and fat, trimmed to 0" fat, choice, cooked, braised;263;26.98;0;16.44;54.95;0;0;0;6.92;6.94;0.53;72;;70;6;3.33;23;337;5.77;0;;0.69;2.5
Beef, flank, steak, separable lean and fat, trimmed to 0" fat, choice, cooked, broiled;202;27.55;0;9.31;63.33;0;0;0;3.84;3.751;0.364;81;;53;18;1.8;22;326;4.79;0;;0.39;1.4
Beef, flank, steak, separable lean and fat, trimmed to 0" fat, choice, raw;165;21.22;0;8.29;69.46;0;0;0;3.443;3.38;0.335;68;;54;27;1.55;22;330;3.81;0;0.1;0.33;1.3
Beef, flank, steak, separable lean and fat, trimmed to 0" fat, select, cooked, broiled;183;27.78;0;7.15;65.01;0;0;0;2.951;2.882;0.28;78;;58;22;1.68;24;351;5.01;0;;0.37;1.3
Beef, flank, steak, separable lean and fat, trimmed to 0" fat, select, raw;145;21.22;0;6.06;71.99;0;0;0;2.514;2.469;0.234;62;;54;24;1.54;22;326;3.6;0;;0.3;1.2
Beef, flank, steak, separable lean only, trimmed to 0" fat, all grades, cooked, broiled;186;27.89;0;7.4;64.79;0;0;0;3.07;2.917;0.292;78;;57;18;1.74;23;350;5.09;0;;0.38;1.3
Beef, flank, steak, separable lean only, trimmed to 0" fat, all grades, raw;141;21.57;0;5.47;72.08;0;0;0;2.058;1.951;0.193;62;;55;24;1.57;23;340;3.94;0;;0.3;1.2
Beef, flank, steak, separable lean only, trimmed to 0" fat, choice, cooked, braised;237;28.02;0;13;57.27;0;0;0;5.54;5.44;0.39;71;;72;6;3.47;24;351;6.05;0;0.2;0.14;1.6
Beef, flank, steak, separable lean only, trimmed to 0" fat, choice, cooked, broiled;194;27.82;0;8.32;64.06;0;0;0;3.452;3.279;0.329;80;;56;15;1.84;23;338;5.11;0;;0.38;1.4
Beef, flank, steak, separable lean only, trimmed to 0" fat, choice, raw;149;21.72;0;6.29;68.72;0;0;0;2.612;2.477;0.259;69;;57;28;1.62;23;340;4.12;0;0.1;0.31;1.2
Beef, flank, steak, separable lean only, trimmed to 0" fat, select, cooked, broiled;178;27.96;0;6.48;65.51;0;0;0;2.688;2.554;0.256;76;;59;20;1.71;24;365;5.09;0;;0.37;1.3
Beef, flank, steak, separable lean only, trimmed to 0" fat, select, raw;137;21.43;0;5;72.84;0;0;0;2.074;1.967;0.195;60;;53;21;1.54;22;341;3.83;0;;0.29;1.2
Beef, grass-fed, ground, raw;198;19.42;0;12.73;67.13;0;0;0;5.335;4.8;0.532;62;;68;12;1.99;19;289;4.55;0;;0.35;1.1
Beef, grass-fed, strip steaks, lean only, raw;117;23.07;0;2.69;73.42;0;0;0;1.032;0.995;0.108;55;;55;9;1.85;23;342;3.61;0;;0.22;0.9
Beef, ground, 70% lean meat / 30% fat, crumbles, cooked, pan-browned;270;25.56;0;17.86;55.78;0;0;0;6.942;8.37;0.466;89;;96;41;2.48;20;328;5.95;0;0;0.12;3
Beef, ground, 70% lean meat / 30% fat, loaf, cooked, baked;241;23.87;0;15.37;58.37;0;0;0;6.073;7.322;0.408;88;;73;33;2.27;17;241;5.84;0;0;0.12;2.9
Beef, ground, 70% lean meat / 30% fat, patty cooked, pan-broiled;238;22.86;0;15.54;59.36;0;0;0;6.075;7.325;0.408;84;;92;37;2.41;20;308;5.82;0;0;0.13;2.8
Beef, ground, 70% lean meat / 30% fat, patty, cooked, broiled;277;25.38;0;18.66;55.85;0;0;0;7.344;8.855;0.493;88;;81;35;2.25;19;275;6.14;0;0;0.12;3
Beef, ground, 70% lean meat / 30% fat, raw;332;14.35;0;30;54.3;0;0;0;11.754;14.171;0.697;78;;66;24;1.64;14;218;3.57;0;0.1;0.17;2.9
Beef, ground, 75% lean meat / 25% fat, crumbles, cooked, pan-browned;277;26.28;0;18.21;54.5;0;0;0;6.926;8.24;0.497;89;;93;34;2.63;22;354;6.17;0;0;0.12;2.2
Beef, ground, 75% lean meat / 25% fat, loaf, cooked, baked;254;24.56;0;16.5;57.5;0;0;0;6.356;7.562;0.456;88;;70;28;2.43;18;256;6.04;0;0;0.12;2.1
Beef, ground, 75% lean meat / 25% fat, patty, cooked, broiled;279;25.56;0;18.87;55.28;0;0;0;7.248;8.624;0.52;88;;78;30;2.37;20;289;6.19;0;0;0.12;2.2
Beef, ground, 75% lean meat / 25% fat, patty, cooked, pan-broiled;248;23.45;0;16.44;58.69;0;0;0;6.281;7.472;0.451;84;;87;32;2.5;20;322;5.95;0;0;0.13;2
Beef, ground, 75% lean meat / 25% fat, raw;293;15.76;0;25;58.09;0;0;0;9.568;11.383;0.609;75;;66;21;1.79;15;244;3.87;0;0.1;0.17;2.4
Beef, ground, 80% lean meat / 20% fat, crumbles, cooked, pan-browned;272;27;0;17.36;54.54;0;0;0;6.546;7.64;0.501;89;;91;28;2.78;23;380;6.4;0;0;0.12;1.6
Beef, ground, 80% lean meat / 20% fat, loaf, cooked, baked;254;25.25;0;16.17;57.7;0;0;0;6.159;7.189;0.471;88;;67;23;2.58;19;271;6.24;0;0;0.12;1.5
Beef, ground, 80% lean meat / 20% fat, patty, cooked, broiled;270;25.75;0;17.78;55.99;0;0;0;6.764;7.895;0.517;88;;75;24;2.48;20;304;6.25;0;0;0.12;1.6
Beef, ground, 80% lean meat / 20% fat, patty, cooked, pan-broiled;246;24.04;0;15.94;59.11;0;0;0;6.029;7.037;0.461;84;;83;26;2.59;21;335;6.07;0;0;0.13;1.5
Beef, ground, 80% lean meat / 20% fat, raw;254;17.17;0;20;61.87;0;0;0;7.581;8.848;0.521;71;;66;18;1.94;17;270;4.18;0;0.1;0.17;1.8
Beef, ground, 85% lean meat / 15% fat, crumbles, cooked, pan-browned;256;27.73;0;15.3;55.9;0;0;0;5.806;6.572;0.477;89;;89;22;2.93;25;407;6.62;0;0;0.12;1.7
Beef, ground, 85% lean meat / 15% fat, loaf, cooked, baked;240;25.93;0;14.36;58.98;0;0;0;5.497;6.222;0.452;88;;64;18;2.74;20;286;6.45;0;0;0.12;1.6
Beef, ground, 85% lean meat / 15% fat, patty, cooked, broiled;250;25.93;0;15.41;57.98;0;0;0;5.895;6.668;0.484;88;;72;18;2.6;21;318;6.31;0;0;0.12;1.2
Beef, ground, 85% lean meat / 15% fat, patty, cooked, pan-broiled;232;24.62;0;14.02;60.61;0;0;0;5.331;6.034;0.438;84;;79;20;2.68;22;349;6.2;0;0;0.13;1.5
Beef, ground, 85% lean meat / 15% fat, raw (Includes foods for USDA's Food Distribution Program);215;18.59;0;15;65.66;0;0;0;5.715;6.469;0.433;68;;66;15;2.09;18;295;4.48;0;0.1;0.17;1.3
Beef, ground, 90% lean meat / 10% fat, crumbles, cooked, pan-browned;230;28.45;0;12.04;58.58;0;0;0;4.712;5.033;0.428;89;;87;16;3.08;27;433;6.84;0;0;0.12;1.2
Beef, ground, 90% lean meat / 10% fat, loaf, cooked, baked;214;26.62;0;11.1;61.33;0;0;0;4.375;4.672;0.398;88;;61;13;2.89;21;300;6.65;0;0;0.12;1.1
Beef, ground, 90% lean meat / 10% fat, patty, cooked, broiled;217;26.11;0;11.75;61.24;0;0;0;4.628;4.943;0.421;88;;68;13;2.71;22;333;6.37;0;0;0.12;1.1
Beef, ground, 90% lean meat / 10% fat, patty, cooked, pan-broiled;204;25.21;0;10.68;63.21;0;0;0;4.189;4.473;0.381;84;;75;15;2.77;23;363;6.33;0;0;0.13;1.1
Beef, ground, 90% lean meat / 10% fat, raw;176;20;0;10;69.45;0;0;0;3.927;4.194;0.345;65;;66;12;2.24;20;321;4.79;0;0.1;0.17;0.8
Beef, ground, 93% lean meat / 7% fat, crumbles, cooked, pan-browned;209;28.88;0;9.51;60.82;0;0;0;3.897;3.881;0.389;89;;86;12;3.17;28;449;6.97;0;0;0.12;1.3
Beef, ground, 93% lean meat / 7% fat, loaf, cooked, baked;192;27.03;0;8.43;63.26;0;0;0;3.48;3.465;0.348;88;;59;10;2.99;21;309;6.78;0;0;0.12;1.2
Beef, ground, 93% lean meat / 7% fat, patty, cooked, broiled;193;26.22;0;8.94;63.81;0;0;0;3.684;3.669;0.368;88;;66;9;2.78;22;342;6.41;0;0;0.12;1.2
Beef, ground, 93% lean meat / 7% fat, raw;152;20.85;0;7;71.72;0;0;0;2.878;2.866;0.292;63;;66;10;2.33;21;336;4.97;0;0.1;0.17;0.5
Beef, ground, 93% lean meat /7% fat, patty, cooked, pan-broiled;182;25.56;0.06;8.01;65.29;0;0;0;3.286;3.273;0.328;84;;72;11;2.82;24;371;6.4;0;0;0.13;1.1
Beef, ground, 95% lean meat / 5% fat, crumbles, cooked, pan-browned;193;29.17;0;7.58;62.58;0;0;0;3.298;3.014;0.362;89;;85;9;3.23;28;459;7.06;0;0;0.12;1.4
Beef, ground, 95% lean meat / 5% fat, loaf, cooked, baked;174;27.31;0;6.37;64.76;0;0;0;2.788;2.547;0.306;88;;58;8;3.05;22;315;6.86;0;0;0.12;1.3
Beef, ground, 95% lean meat / 5% fat, patty, cooked, broiled;174;26.29;0;6.8;65.78;0;0;0;2.976;2.72;0.327;88;;65;7;2.83;22;347;6.43;0;0;0.12;1.3
Beef, ground, 95% lean meat / 5% fat, patty, cooked, pan-broiled;164;25.8;0;5.94;66.9;0;0;0;2.589;2.365;0.284;84;;71;9;2.85;24;376;6.45;0;0;0.13;1.2
Beef, ground, 95% lean meat / 5% fat, raw;137;21.41;0;5;73.24;0;0;0;2.182;1.994;0.257;62;;66;9;2.38;22;346;5.09;0;0.1;0.17;0.3
Beef, ground, 97% lean meat / 3% fat, crumbles, cooked, pan-browned;175;29.46;0;5.46;64.55;0;0;0;2.686;2.058;0.342;89;;84;7;3.29;29;470;7.15;0;0;0.12;1.6
Beef, ground, 97% lean meat / 3% fat, loaf, cooked, baked;154;27.58;0;4.06;66.43;0;0;0;2.011;1.541;0.256;88;;56;6;3.11;22;321;6.94;0;0;0.12;1.5
Beef, ground, 97% lean meat / 3% fat, patty, cooked, broiled;153;26.36;0;4.46;67.96;0;0;0;2.207;1.691;0.281;88;;64;5;2.88;23;353;6.45;0;0;0.12;1.4
Beef, ground, 97% lean meat / 3% fat, raw;121;21.98;0;3;74.75;0;0;0;1.48;1.134;0.222;60;;66;8;2.44;22;357;5.21;0;0.1;0.17;0.1
Beef, ground, 97% lean meat /3% fat, patty, cooked, pan-broiled;144;26.03;0;3.65;68.68;0;0;0;1.797;1.377;0.229;84;;69;7;2.89;24;382;6.5;0;0;0.13;1.4
Beef, ground, patties, frozen, cooked, broiled;295;23.05;0;21.83;53.91;0;0;0;8.805;9.358;0.656;84;;77;11;2.42;19;305;4.84;0;0.2;0;2.3
Beef, ground, unspecified fat content, cooked;240;25.07;0.62;14.53;58.69;0;0;0;5.6;6.398;0.486;84;;85;25;2.67;22;353;6.19;0;0.2;0.43;1.7
Beef, loin, bottom sirloin butt, tri-tip roast, separable lean only, trimmed to 0" fat, all grades, cooked, roasted;182;26.75;0;8.34;64.67;0;0;0;3.108;4.205;0.268;78;;55;17;1.69;23;340;4.93;0;;0.38;1.3
Beef, loin, bottom sirloin butt, tri-tip steak, separable lean and fat, trimmed to 0" fat, all grades, cooked, broiled;265;29.97;0;15.18;50.5;0;0;0;5.707;7.763;0.538;68;;72;12;3.64;26;437;7.05;0;;0.17;
Beef, loin, tenderloin roast, boneless, separable lean and fat, trimmed to 0" fat, all grades, cooked, roasted;183;27.31;0;8.14;64.35;0;0;0;3.245;3.55;0.59;84;;56;13;3.2;18;346;4.16;0;0.1;0.1;1.6
Beef, loin, tenderloin roast, boneless, separable lean and fat, trimmed to 0" fat, all grades, raw;149;21.67;0;6.93;71.5;0;0;0;2.479;2.695;0.463;61;;44;14;2.48;12;284;3.2;0;0.1;0.19;1.5
Beef, loin, tenderloin roast, boneless, separable lean and fat, trimmed to 0" fat, choice, cooked, roasted;188;27.26;0;8.82;63.7;0;0;0;3.533;3.937;0.617;82;;56;14;3.24;18;347;4.42;0;0.1;0.11;1.6
Beef, loin, tenderloin roast, boneless, separable lean and fat, trimmed to 0" fat, choice, raw;153;21.5;0;7.4;71.05;0;0;0;2.687;2.956;0.496;61;;44;14;2.52;12;279;3.21;0;0.1;0.19;1.5
Beef, loin, tenderloin roast, boneless, separable lean and fat, trimmed to 0" fat, select, cooked, roasted;174;27.38;0;7.12;65.33;0;0;0;2.812;2.969;0.55;85;;54;13;3.03;14;349;3.68;0;0.1;0.09;1.6
Beef, loin, tenderloin roast, boneless, separable lean and fat, trimmed to 0" fat, select, raw;144;21.91;0;6.21;72.17;0;0;0;2.166;2.302;0.414;62;;42;14;2.46;12;294;3.32;0;0.1;0.18;1.5
Beef, loin, tenderloin roast, boneless, separable lean only, trimmed to 0" fat, all grades, cooked, roasted;177;27.51;0;7.49;64.79;0;0;0;2.99;3.275;0.569;84;;56;13;3.22;18;350;4.19;0;0.1;0.28;1.6
Beef, loin, tenderloin roast, boneless, separable lean only, trimmed to 0" fat, all grades, raw;139;21.94;0;5.74;72.44;0;0;0;1.956;2.122;0.42;61;;44;13;2.5;12;289;3.26;0;0.1;0.23;1.5
Beef, loin, tenderloin roast, boneless, separable lean only, trimmed to 0" fat, choice, cooked, roasted;183;27.48;0;8.13;64.17;0;0;0;3.252;3.636;0.594;82;;56;14;3.25;18;350;4.46;0;0.1;0.3;1.6
Beef, loin, tenderloin roast, boneless, separable lean only, trimmed to 0" fat, choice, raw;143;21.78;0;6.16;72.04;0;0;0;2.123;2.338;0.45;60;;45;13;2.55;12;284;3.27;0;0.1;0.24;1.5
Beef, loin, tenderloin roast, boneless, separable lean only, trimmed to 0" fat, select, raw;135;22.16;0;5.1;73.04;0;0;0;1.706;1.799;0.375;62;;42;14;2.48;13;298;3.37;0;0.1;0.18;1.5
Beef, loin, tenderloin roast, separable lean only, boneless, trimmed to 0" fat, select, cooked, roasted;169;27.55;0;6.54;65.71;0;0;0;2.595;2.734;0.532;85;;54;13;3.04;14;352;3.7;0;0.1;0.25;1.6
Beef, loin, tenderloin steak, boneless, separable lean and fat, trimmed to 0" fat, all grades, cooked, grilled;211;30.5;0;8.91;60.38;0;0;0;3.525;3.98;0.613;93;;57;13;3.24;18;350;4.21;0;0.1;0.14;1.6
Beef, loin, tenderloin steak, boneless, separable lean and fat, trimmed to 0" fat, all grades, raw;147;21.72;0;6.67;71.7;0;0;0;2.363;2.578;0.454;61;;44;14;2.49;12;285;3.22;0;0.1;0.18;1.5
Beef, loin, tenderloin steak, boneless, separable lean and fat, trimmed to 0" fat, choice, cooked, grilled;217;30.21;0;9.71;59.78;0;0;0;3.85;4.415;0.662;93;;58;14;3.32;19;356;4.54;0;0.1;0.12;1.6
Beef, loin, tenderloin steak, boneless, separable lean and fat, trimmed to 0" fat, choice, raw;150;21.57;0;7.1;71.3;0;0;0;2.548;2.813;0.485;60;;44;14;2.53;12;280;3.22;0;0.1;0.18;1.5
Beef, loin, tenderloin steak, boneless, separable lean and fat, trimmed to 0" fat, select, cooked, grilled;202;30.93;0;7.7;61.29;0;0;0;3.036;3.327;0.539;93;;54;13;3.02;14;348;3.66;0;0.1;0.1;1.6
Beef, loin, tenderloin steak, boneless, separable lean and fat, trimmed to 0" fat, select, raw;142;21.95;0;6.02;72.31;0;0;0;2.087;2.224;0.407;62;;42;14;2.47;12;295;3.33;0;0;0.18;1.5
Beef, loin, tenderloin steak, boneless, separable lean only, trimmed to 0" fat, all grades, cooked, grilled;198;30.7;0;8.32;60.76;0;0;0;3.296;3.728;0.593;93;;59;15;3.59;20;390;4.68;0;0.1;0.28;1.4
Beef, loin, tenderloin steak, boneless, separable lean only, trimmed to 0" fat, all grades, raw;139;21.94;0;5.74;72.44;0;0;0;1.956;2.122;0.42;61;;44;13;2.5;12;289;3.26;0;0.1;0.23;1.5
Beef, loin, tenderloin steak, boneless, separable lean only, trimmed to 0" fat, choice, cooked, grilled;211;30.45;0;9.03;60.21;0;0;0;3.576;4.114;0.64;93;;71;17;4.12;23;443;5.65;0;0.1;0.28;1.6
Beef, loin, tenderloin steak, boneless, separable lean only, trimmed to 0" fat, choice, raw;143;21.78;0;6.16;72.04;0;0;0;2.123;2.338;0.45;60;;45;13;2.55;12;284;3.27;0;0.1;0.24;1.5
Beef, loin, tenderloin steak, boneless, separable lean only, trimmed to 0" fat, select, cooked, grilled;198;31.09;0;7.25;61.58;0;0;0;2.876;3.15;0.525;93;;55;13;3.11;14;359;3.78;0;0.1;0.25;1.6
Beef, loin, tenderloin steak, boneless, separable lean only, trimmed to 0" fat, select, raw;135;22.16;0;5.1;73.04;0;0;0;1.706;1.799;0.375;62;;42;14;2.48;13;298;3.37;0;0.1;0.22;1.5
Beef, loin, top loin steak, boneless, lip off, separable lean and fat, trimmed to 0" fat, all grades, cooked, grilled;223;28.57;0;11.15;59.98;0;0;0;4.534;5.081;0.578;81;;59;14;3.41;19;366;4.66;0;0.1;0.14;1.6
Beef, loin, top loin steak, boneless, lip off, separable lean and fat, trimmed to 0" fat, all grades, raw;163;22.43;0;8.17;68.75;0;0;0;3.478;3.941;0.48;61;;45;15;1.83;11;273;3.57;0;0.1;0.22;1.5
Beef, loin, top loin steak, boneless, lip off, separable lean and fat, trimmed to 0" fat, choice, cooked, grilled;233;28.19;0;12.51;58.83;0;0;0;5.111;5.8;0.629;88;;59;14;3.37;19;361;4.61;0;0.1;0.16;1.6
Beef, loin, top loin steak, boneless, lip off, separable lean and fat, trimmed to 0" fat, choice, raw;171;22.19;0;9.16;67.82;0;0;0;3.79;4.328;0.505;59;;45;15;1.91;11;271;3.62;0;0.1;0.24;1.5
Beef, loin, top loin steak, boneless, lip off, separable lean and fat, trimmed to 0" fat, select, cooked, grilled;207;29.16;0;9.12;61.71;0;0;0;3.667;4.002;0.502;85;;57;14;3.23;15;371;3.91;0;0.1;0.08;1.6
Beef, loin, top loin steak, boneless, lip off, separable lean and fat, trimmed to 0" fat, select, raw;151;22.79;0;6.67;70.15;0;0;0;2.91;3.25;0.42;63;;46;14;1.73;12;279;3.52;0;0.1;0.2;1.5
Beef, loin, top loin steak, boneless, lip off, separable lean only, trimmed to 0" fat, all grades, cooked, grilled;202;29.53;0;8.41;61.74;0;0;0;3.413;3.875;0.479;91;;61;14;3.47;20;376;4.52;0;0.1;0.33;1.6
Beef, loin, top loin steak, boneless, lip off, separable lean only, trimmed to 0" fat, all grades, raw;143;23.07;0;5.67;70.63;0;0;0;2.345;2.711;0.381;60;;46;15;1.84;12;284;3.72;0;0.1;0.22;1.5
Beef, loin, top loin steak, boneless, lip off, separable lean only, trimmed to 0" fat, choice, cooked, grilled;211;29.22;0;9.52;60.74;0;0;0;3.899;4.499;0.522;87;;59;14;3.38;19;367;4.41;0;0.1;0.29;1.6
Beef, loin, top loin steak, boneless, lip off, separable lean only, trimmed to 0" fat, choice, raw;149;22.93;0;6.34;69.94;0;0;0;2.515;2.948;0.393;58;;46;15;1.93;11;283;3.79;0;0.1;0.24;1.5
Beef, loin, top loin steak, boneless, lip off, separable lean only, trimmed to 0" fat, select, cooked, grilled;189;29.99;0;6.74;63.25;0;0;0;2.685;2.94;0.415;86;;58;14;3.25;15;375;3.95;0;0.1;0.22;1.6
Beef, loin, top loin steak, boneless, lip off, separable lean only, trimmed to 0" fat, select, raw;135;23.3;0;4.66;71.68;0;0;0;1.824;2.055;0.317;62;;47;14;1.73;12;288;3.64;0;0.1;0.2;1.5
Beef, loin, top loin steak, boneless, lip-on, separable lean and fat, trimmed to 1/8" fat, all grades, cooked, grilled;264;26.18;0;17.69;55.99;0;0;0;6.925;7.883;0.813;81;;52;14;2.48;20;265;4.16;0;0.1;0.23;1.6
Beef, loin, top loin steak, boneless, lip-on, separable lean and fat, trimmed to 1/8" fat, all grades, raw;199;21.29;0;12.68;65.33;0;0;0;5.491;6.204;0.657;62;;44;16;1.8;11;254;3.29;0;0.1;0.21;1.5
Beef, loin, top loin steak, boneless, lip-on, separable lean and fat, trimmed to 1/8" fat, choice, cooked, grilled;275;25.69;0;19.19;54.87;0;0;0;7.505;8.59;0.862;81;;54;14;2.47;20;259;4.1;0;0.1;0.24;1.6
Beef, loin, top loin steak, boneless, lip-on, separable lean and fat, trimmed to 1/8" fat, choice, raw;205;21.13;0;13.36;64.65;0;0;0;5.685;6.455;0.671;61;;44;16;1.88;10;253;3.35;0;0.1;0.23;1.5
Beef, loin, top loin steak, boneless, lip-on, separable lean and fat, trimmed to 1/8" fat, select, cooked, grilled;247;26.92;0;15.44;57.68;0;0;0;6.056;6.821;0.738;81;;50;14;2.51;21;282;4.31;0;0.1;0.2;
Beef, loin, top loin steak, boneless, lip-on, separable lean and fat, trimmed to 1/8" fat, select, raw;191;21.54;0;11.65;66.35;0;0;0;5.202;5.826;0.636;64;;45;15;1.71;11;258;3.24;0;0.1;0.19;1.5
Beef, loin, top loin steak, boneless, lip-on, separable lean only, trimmed to 1/8" fat, all grades, cooked, grilled;198;29.06;0;9.11;61.54;0;0;0;3.435;3.98;0.504;80;;54;13;2.59;23;299;4.71;0;0.1;0.22;1.6
Beef, loin, top loin steak, boneless, lip-on, separable lean only, trimmed to 1/8" fat, all grades, raw;143;23.07;0;5.67;70.63;0;0;0;2.345;2.711;0.381;60;;46;15;1.84;12;284;3.72;0;0.1;0.22;1.5
Beef, loin, top loin steak, boneless, lip-on, separable lean only, trimmed to 1/8" fat, choice, cooked, grilled;208;28.66;0;10.34;60.58;0;0;0;3.917;4.59;0.545;80;;56;13;2.58;22;293;4.66;0;0.1;0.24;1.6
Beef, loin, top loin steak, boneless, lip-on, separable lean only, trimmed to 1/8" fat, choice, raw;149;22.93;0;6.34;69.94;0;0;0;2.515;2.948;0.393;58;;46;15;1.93;11;283;3.79;0;0.1;0.24;1.5
Beef, loin, top loin steak, boneless, lip-on, separable lean only, trimmed to 1/8" fat, select, cooked, grilled;184;29.67;0;7.26;62.99;0;0;0;2.713;3.064;0.442;80;;51;13;2.61;24;315;4.83;0;0.1;0.19;1.6
Beef, loin, top loin steak, boneless, lip-on, separable lean only, trimmed to 1/8" fat, select, raw;135;23.3;0;4.66;71.68;0;0;0;2.09;2.355;0.363;62;;47;14;1.73;12;288;3.64;0;0.1;0.2;1.5
Beef, loin, top loin, separable lean and fat, trimmed to 1/8" fat, all grades, cooked, grilled;264;26.44;0;16.78;56.48;0;0;0;6.608;6.993;0.621;88;;54;19;1.69;22;328;4.75;0;0.3;0.46;1.6
Beef, loin, top loin, separable lean and fat, trimmed to 1/8" fat, choice, raw;237;19.32;0;17.1;61.49;0;0;0;6.91;7.41;0.61;82;;54;6;1.61;19;302;3.2;0;;;1.5
Beef, loin, top loin, separable lean and fat, trimmed to 1/8" fat, select, cooked, grilled;250;26.72;0;15.11;57.96;0;0;0;5.951;6.298;0.56;79;;57;22;1.63;23;340;4.85;0;;0.45;1.6
Beef, loin, top loin, separable lean and fat, trimmed to 1/8" fat, select, raw;224;20.59;0;15.04;63.95;0;0;0;6.067;6.438;0.572;80;;52;23;1.47;21;313;3.45;0;;0.38;1.6
Beef, loin, top sirloin cap steak, boneless, separable lean and fat, trimmed to 1/8" fat, all grades, cooked, grilled;242;26;0.8;15;57.1;0;0;0;5.35;7.497;0.553;84;;89;7;3.16;26;361;9.99;0;0.2;;1.6
Beef, loin, top sirloin cap steak, boneless, separable lean and fat, trimmed to 1/8" fat, all grades, raw;191;19.9;0;12.4;67.4;0;0;0;4.619;6.5;0.406;68;;80;6;2.41;22;326;7.12;0;0.1;;1.5
Beef, loin, top sirloin cap steak, boneless, separable lean and fat, trimmed to 1/8" fat, choice, cooked, grilled;238;26.3;1.1;14.3;57.2;0;0;0;5.092;7.085;0.523;83;;91;7;3.23;26;368;10.21;0;0.2;;1.6
Beef, loin, top sirloin cap steak, boneless, separable lean and fat, trimmed to 1/8" fat, choice, raw;199;19.7;0;13.4;66.5;0;0;0;5.079;7.083;0.433;68;;80;6;2.4;22;325;7.09;0;0.1;;1.5
Beef, loin, top sirloin cap steak, boneless, separable lean and fat, trimmed to 1/8" fat, select, cooked, grilled;249;25.5;0.4;16.1;56.9;0;0;0;5.737;8.115;0.598;85;;78;6;3.19;24;342;9.88;0;0.1;;1.6
Beef, loin, top sirloin cap steak, boneless, separable lean and fat, trimmed to 1/8" fat, select, raw;179;20.1;0;10.9;68.6;0;0;0;3.93;5.626;0.366;68;;78;7;2.74;24;339;7.82;0;0.1;;1.5
Beef, loin, top sirloin cap steak, boneless, separable lean only, trimmed to 1/8" fat, all grades, cooked, grilled;181;28.26;0.73;7.23;62.62;0;0;0;2.653;3.404;0.268;84;;62;17;2.02;25;371;5.61;0;0.1;;1.6
Beef, loin, top sirloin cap steak, boneless, separable lean only, trimmed to 1/8" fat, all grades, raw;134;21.38;0;5.36;72.93;0;0;0;1.875;2.354;0.189;67;;55;5;2;25;375;5.3;0;0.1;;1.5
Beef, loin, top sirloin cap steak, boneless, separable lean only, trimmed to 1/8" fat, choice, cooked, grilled;189;28.19;1.07;7.96;61.65;0;0;0;2.905;3.763;0.292;83;;62;17;2.04;25;374;5.65;0;0.1;;1.6
Beef, loin, top sirloin cap steak, boneless, separable lean only, trimmed to 1/8" fat, choice, raw;138;21.34;0;5.82;72.52;0;0;0;2.08;2.536;0.195;67;;60;5;2.08;24;367;4.82;0;0.1;;1.5
Beef, loin, top sirloin cap steak, boneless, separable lean only, trimmed to 1/8" fat, select, cooked, grilled;170;28.36;0.22;6.14;64.07;0;0;0;2.275;2.864;0.231;85;;63;21;1.82;26;389;5.41;0;0.1;;1.6
Beef, loin, top sirloin cap steak, boneless, separable lean only, trimmed to 1/8" fat, select, raw;128;21.44;0;4.68;73.56;0;0;0;1.568;2.083;0.18;67;;52;5;1.98;24;355;5.57;0;0.1;;1.5
Beef, loin, top sirloin filet, boneless, separable lean only, trimmed to 0" fat, all grades, cooked, grilled;171;30.58;0;5.37;62.92;0;0;0;1.803;2.498;0.166;79;;59;6;2.9;28;397;7.44;0;0.1;;1.6
Beef, loin, top sirloin filet, boneless, separable lean only, trimmed to 0" fat, choice, cooked, grilled;174;30.45;0;5.83;62.57;0;0;0;1.978;2.718;0.17;81;;59;6;2.89;28;395;7.41;0;0.1;;1.6
Beef, loin, top sirloin filet, boneless, separable lean only, trimmed to 0" fat, select, cooked, grilled;165;30.78;0;4.68;63.44;0;0;0;1.541;2.167;0.161;74;;56;6;3.19;28;390;8.62;0;0.1;;1.6
Beef, loin, top sirloin petite roast, boneless, separable lean only, trimmed to 0" fat, all grades, cooked, roasted;170;29.12;0;5.92;63.93;0;0;0;1.742;2.323;0.2;86;;57;5;2.75;27;377;7.07;0;0.1;;1.6
Beef, loin, top sirloin petite roast, boneless, separable lean only, trimmed to 0" fat, choice, cooked, roasted;173;28.97;0;6.37;63.64;0;0;0;1.994;2.693;0.235;88;;57;5;2.77;27;379;7.11;0;0.1;;1.6
Beef, loin, top sirloin petite roast, boneless, separable lean only, trimmed to 0" fat, select, cooked, roasted;165;29.35;0;5.25;64.36;0;0;0;1.364;1.767;0.149;84;;58;6;2.75;29;426;8.17;0;0.1;;1.6
Beef, loin, top sirloin petite roast/filet, boneless, separable lean only, trimmed to 0" fat, all grades, raw;128;23.04;0;3.98;72.67;0;0;0;1.285;1.704;0.125;69;;65;5;2.24;25;395;5.2;0;0.1;;1.5
Beef, loin, top sirloin petite roast/filet, boneless, separable lean only, trimmed to 0" fat, choice, raw;132;23.03;0;4.4;72.28;0;0;0;1.392;1.917;0.143;68;;65;5;2.23;25;395;5.19;0;0.1;;1.5
Beef, loin, top sirloin petite roast/filet, boneless, separable lean only, trimmed to 0" fat, select, raw;122;23.05;0;3.35;73.27;0;0;0;1.125;1.384;0.096;69;;58;5;2.39;25;388;5.78;0;0.1;;1.5
Beef, plate steak, boneless, inside skirt, separable lean and fat, trimmed to 0" fat, all grades, cooked, grilled;245;29.36;0;14.2;56.07;0;0;0;5.057;6.278;0.616;92;;63;7;2.44;23;298;8.06;0;0.1;0.1;1.6
Beef, plate steak, boneless, inside skirt, separable lean and fat, trimmed to 0" fat, all grades, raw;187;20.38;0;11.71;67.25;0;0;0;4.626;5.431;0.548;65;;64;6;1.71;20;262;5.99;0;0.1;0.15;1.5
Beef, plate steak, boneless, inside skirt, separable lean and fat, trimmed to 0" fat, choice, cooked, grilled;253;28.9;0;15.3;55.35;0;0;0;5.554;6.927;0.665;93;;63;7;2.48;23;293;7.95;0;;0.11;1.6
Beef, plate steak, boneless, inside skirt, separable lean and fat, trimmed to 0" fat, choice, raw;195;20.06;0;12.78;66.55;0;0;0;5.034;6.01;0.596;65;;65;6;1.7;20;254;5.97;0;0.1;0.17;1.5
Beef, plate steak, boneless, inside skirt, separable lean and fat, trimmed to 0" fat, select, cooked, grilled;233;30.06;0;12.54;57.16;0;0;0;4.311;5.304;0.543;91;;61;7;2.34;24;307;8.33;0;0.1;0.07;1.6
Beef, plate steak, boneless, inside skirt, separable lean and fat, trimmed to 0" fat, select, raw;174;20.87;0;10.11;68.31;0;0;0;4.014;4.561;0.475;65;;65;6;1.73;21;283;6.2;0;0.1;0.11;1.5
Beef, plate steak, boneless, inside skirt, separable lean only, trimmed to 0" fat, all grades, cooked, grilled;234;29.99;0;12.69;57;0;0;0;4.315;5.49;0.553;92;;63;7;2.47;24;303;8.24;0;0.1;0.09;1.6
Beef, plate steak, boneless, inside skirt, separable lean only, trimmed to 0" fat, all grades, raw;164;21.17;0;8.82;69.5;0;0;0;3.233;3.943;0.442;64;;66;6;1.75;21;272;6.26;0;0.1;0.14;1.5
Beef, plate steak, boneless, inside skirt, separable lean only, trimmed to 0" fat, choice, cooked, grilled;242;29.56;0;13.72;56.33;0;0;0;4.76;6.088;0.597;93;;64;7;2.51;23;298;8.14;0;0.1;0.11;1.6
Beef, plate steak, boneless, inside skirt, separable lean only, trimmed to 0" fat, choice, raw;171;20.89;0;9.76;68.91;0;0;0;3.546;4.43;0.483;64;;67;6;1.74;21;264;6.25;0;0.1;0.17;1.5
Beef, plate steak, boneless, inside skirt, separable lean only, trimmed to 0" fat, select, cooked, grilled;223;30.64;0;11.16;58.01;0;0;0;3.647;4.594;0.486;91;;62;7;2.36;24;312;8.49;0;0.1;0.07;1.6
Beef, plate steak, boneless, inside skirt, separable lean only, trimmed to 0" fat, select, raw;153;21.61;0;7.41;70.4;0;0;0;2.765;3.212;0.38;63;;66;6;1.76;22;292;6.44;0;0.1;0.1;1.5
Beef, plate steak, boneless, outside skirt, separable lean and fat, trimmed to 0" fat, all grades, cooked, grilled;292;27.06;0;20.47;51.41;0;0;0;7.405;8.235;1.128;102;;70;8;5.09;24;280;7.01;0;0.2;0.09;1.6
Beef, plate steak, boneless, outside skirt, separable lean and fat, trimmed to 0" fat, all grades, raw;232;17.98;0.35;17.59;63.17;0;0;0;7.138;7.73;0.869;71;;65;6;3.42;19;242;4.72;0;0.1;0.15;1.5
Beef, plate steak, boneless, outside skirt, separable lean and fat, trimmed to 0" fat, choice, cooked, grilled;300;26.46;0;21.62;50.82;0;0;0;7.733;8.732;1.176;104;;70;8;4.95;24;282;6.97;0;0.2;0.1;1.6
Beef, plate steak, boneless, outside skirt, separable lean and fat, trimmed to 0" fat, choice, raw;238;17.69;0.35;18.44;62.64;0;0;0;7.426;8.126;0.907;71;;65;6;3.35;19;240;4.51;0;0.1;0.17;1.5
Beef, plate steak, boneless, outside skirt, separable lean and fat, trimmed to 0" fat, select, cooked, grilled;281;27.95;0;18.75;52.3;0;0;0;6.911;7.49;1.057;98;;69;8;5.33;26;280;7.2;0;0.1;0.08;1.6
Beef, plate steak, boneless, outside skirt, separable lean and fat, trimmed to 0" fat, select, raw;222;18.43;0.36;16.31;63.96;0;0;0;6.705;7.137;0.813;70;;63;6;3.63;20;251;5.13;0;0.1;0.13;1.5
Beef, plate steak, boneless, outside skirt, separable lean only, trimmed to 0" fat, all grades, cooked, grilled;282;27.68;0;19.01;52.29;0;0;0;6.674;7.443;1.078;102;;71;7;5.21;25;284;7.17;0;0.2;0.09;1.6
Beef, plate steak, boneless, outside skirt, separable lean only, trimmed to 0" fat, all grades, raw;206;18.74;0.19;14.53;65.6;0;0;0;5.618;6.082;0.766;69;;67;5;3.6;20;253;4.95;0;0.2;0.14;1.5
Beef, plate steak, boneless, outside skirt, separable lean only, trimmed to 0" fat, choice, cooked, grilled;291;27.03;0;20.28;51.62;0;0;0;7.035;7.979;1.128;105;;71;7;5.06;24;286;7.12;0;0.2;0.09;1.6
Beef, plate steak, boneless, outside skirt, separable lean only, trimmed to 0" fat, choice, raw;212;18.47;0.17;15.26;65.19;0;0;0;5.798;6.363;0.797;70;;68;5;3.53;20;251;4.74;0;0.2;0.16;1.5
Beef, plate steak, boneless, outside skirt, separable lean only, trimmed to 0" fat, select, cooked, grilled;268;28.65;0;17.1;53.31;0;0;0;6.132;6.639;1.003;99;;70;8;5.46;26;284;7.38;0;0.2;0.07;1.6
Beef, plate steak, boneless, outside skirt, separable lean only, trimmed to 0" fat, select, raw;198;19.14;0.23;13.44;66.22;0;0;0;5.349;5.659;0.718;69;;65;6;3.8;21;260;5.36;0;0.2;0.12;1.5
Beef, plate, inside skirt steak, separable lean and fat, trimmed to 0" fat, all grades, cooked, broiled;220;26.13;0;12.05;60.34;0;0;0;4.666;6.055;0.436;60;;75;11;2.77;24;289;7.23;0;;0.1;
Beef, plate, inside skirt steak, separable lean only, trimmed to 0" fat, all grades, cooked, broiled;205;26.66;0;10.06;61.77;0;0;0;3.85;5.22;0.36;85;;76;11;2.83;24;295;7.43;0;;0.11;
Beef, plate, outside skirt steak, separable lean and fat, trimmed to 0" fat, all grades, cooked, broiled;255;23.51;0;17.13;57.16;0;0;0;7.083;8.52;0.702;59;;92;11;2.58;24;379;5.51;0;;0.11;
Beef, plate, outside skirt steak, separable lean only, trimmed to 0" fat, all grades, cooked, broiled;233;24.18;0;14.37;59.17;0;0;0;5.97;7.38;0.6;91;;94;10;2.66;25;393;5.72;0;;0.11;
Beef, retail cuts, separable fat, cooked;680;10.65;0;70.33;18.58;0;0;0;28.5;30.45;2.66;95;;23;19;1.08;6;99;1.24;0;0.4;0;3.1
Beef, retail cuts, separable fat, raw;674;8.21;0;70.89;20.21;0;0;0;29.45;30.94;2.56;99;;26;26;0.72;5;96;0.82;0;0.3;0;3.4
Beef, rib eye roast, bone-in, lip-on, separable lean and fat, trimmed to 1/8" fat, all grades, cooked, roasted;300;23.47;0;22.91;53.29;0;0;0;9.883;10.824;1.036;82;;63;13;2.14;21;263;5.35;0;0.2;0.1;1.6
Beef, rib eye roast, bone-in, lip-on, separable lean and fat, trimmed to 1/8" fat, choice, cooked, roasted;307;23.53;0;23.61;52.38;0;0;0;10.097;11.184;1.059;83;;62;13;2.15;21;264;5.33;0;0.2;0.12;1.6
Beef, rib eye roast, bone-in, lip-on, separable lean and fat, trimmed to 1/8" fat, select, cooked, roasted;290;23.36;0;21.85;54.66;0;0;0;9.562;10.284;1.003;79;;64;14;2.13;21;262;5.39;0;;0.07;1.6
Beef, rib eye roast, bone-in, lip-on, separable lean only, trimmed to 1/8" fat, all grades, cooked, roasted;231;27.12;0;13.64;58.66;0;0;0;5.258;6.085;0.619;80;;69;11;2.36;24;295;6.14;0;0.1;0.1;1.6
Beef, rib eye roast, bone-in, lip-on, separable lean only, trimmed to 1/8" fat, choice, cooked, roasted;240;27.18;0;14.55;57.57;0;0;0;5.606;6.622;0.658;83;;68;11;2.37;24;296;6.11;0;0.1;0.12;1.6
Beef, rib eye roast, bone-in, lip-on, separable lean only, trimmed to 1/8" fat, select, cooked, roasted;219;27.03;0;12.29;60.3;0;0;0;4.736;5.281;0.562;77;;70;11;2.35;24;295;6.2;0;0.1;0.07;1.6
Beef, rib eye roast, boneless, lip-on, separable lean and fat, trimmed to 1/8" fat, all grades, cooked, roasted;292;24.3;0;21.66;53.79;0;0;0;9.419;10.277;1.101;81;;52;11;1.95;21;286;6.09;0;0.2;0.1;1.6
Beef, rib eye roast, boneless, lip-on, separable lean and fat, trimmed to 1/8" fat, choice, cooked, roasted;303;23.92;0;22.98;52.62;0;0;0;10.044;11.039;1.173;82;;51;11;2;21;281;6.09;0;0.2;0.11;1.6
Beef, rib eye roast, boneless, lip-on, separable lean and fat, trimmed to 1/8" fat, select, cooked, roasted;277;24.85;0;19.68;55.56;0;0;0;8.482;9.135;0.992;80;;54;11;1.87;22;295;6.09;0;0.1;0.08;1.6
Beef, rib eye roast, boneless, lip-on, separable lean only, trimmed to 1/8" fat, all grades, cooked, roasted;218;28.21;0;11.68;59.55;0;0;0;4.535;5.269;0.696;80;;56;8;2.13;24;326;7.09;0;0.1;0.1;1.6
Beef, rib eye roast, boneless, lip-on, separable lean only, trimmed to 1/8" fat, choice, cooked, roasted;229;27.87;0;13.01;58.26;0;0;0;5.187;6.091;0.777;81;;54;8;2.2;24;319;7.12;0;0.1;0.12;1.6
Beef, rib eye roast, boneless, lip-on, separable lean only, trimmed to 1/8" fat, select, cooked, roasted;202;28.72;0;9.68;61.49;0;0;0;3.556;4.037;0.574;79;;59;8;2.02;25;335;7.05;0;0.1;0.08;1.6
Beef, rib eye steak, bone-in, lip-on, separable lean and fat, trimmed to 1/8" fat, all grades, cooked, grilled;309;22.9;0;24.2;52.62;0;0;0;10.629;11.616;1.104;82;;60;22;2.29;21;243;5.05;0;0.2;0.09;1.6
Beef, rib eye steak, bone-in, lip-on, separable lean and fat, trimmed to 1/8" fat, choice, cooked, grilled;313;22.71;0;24.7;52.36;0;0;0;10.566;11.62;1.103;83;;60;22;2.29;22;242;5.07;0;0.2;0.1;1.6
Beef, rib eye steak, bone-in, lip-on, separable lean and fat, trimmed to 1/8" fat, select, cooked, grilled;304;23.19;0;23.47;53.01;0;0;0;10.723;11.609;1.105;80;;59;22;2.29;21;246;5.03;0;0.2;0.07;1.6
Beef, rib eye steak, bone-in, lip-on, separable lean only, trimmed to 1/8" fat, all grades, cooked, grilled;221;27.4;0;12.43;59.69;0;0;0;4.794;5.628;0.594;80;;67;22;2.62;25;279;6;0;0.1;0.08;1.6
Beef, rib eye steak, bone-in, lip-on, separable lean only, trimmed to 1/8" fat, choice, cooked, grilled;229;27.03;0;13.44;59.13;0;0;0;4.897;5.828;0.607;82;;67;22;2.61;25;276;6;0;0.1;0.1;1.6
Beef, rib eye steak, bone-in, lip-on, separable lean only, trimmed to 1/8" fat, select, cooked, grilled;210;27.96;0;10.91;60.51;0;0;0;4.639;5.327;0.573;78;;67;22;2.63;25;284;6.01;0;0.1;0.06;1.6
Beef, rib eye steak, boneless, lip off, separable lean and fat, trimmed to 0" fat, all grades, cooked, grilled;271;24.85;0;19.02;55.59;0;0;0;8.443;9.171;0.896;78;;58;12;2.4;23;279;6.34;0;0.1;;1.6
Beef, rib eye steak, boneless, lip off, separable lean and fat, trimmed to 0" fat, all grades, raw;228;19.26;0.12;16.71;63.02;0;0;0;7.363;7.88;0.794;68;;52;8;1.81;20;246;4.96;0;0.1;;1.5
Beef, rib eye steak, boneless, lip off, separable lean and fat, trimmed to 0" fat, choice, cooked, grilled;285;23.89;0;21.1;54.37;0;0;0;9.244;10.087;0.949;80;;58;12;2.49;23;264;6.23;0;0.2;;1.6
Beef, rib eye steak, boneless, lip off, separable lean and fat, trimmed to 0" fat, choice, raw;241;18.69;0.2;18.43;61.82;0;0;0;8.074;8.611;0.861;66;;51;8;1.86;19;231;4.86;0;0.1;;1.5
Beef, rib eye steak, boneless, lip off, separable lean and fat, trimmed to 0" fat, select, cooked, grilled;248;26.29;0;15.9;57.42;0;0;0;7.226;7.786;0.81;77;;58;10;2.28;25;301;6.5;0;0.1;;1.6
Beef, rib eye steak, boneless, lip off, separable lean and fat, trimmed to 0" fat, select, raw;208;20.12;0;14.14;64.83;0;0;0;6.29;6.773;0.691;61;;52;7;1.72;21;268;5.13;0;0.1;;1.5
Beef, rib eye steak, boneless, lip off, separable lean only, trimmed to 0" fat, all grades, cooked, grilled;206;28.11;0;10.37;60.91;0;0;0;4.2;4.866;0.548;79;;59;7;2.53;25;296;7;0;0.1;0.1;1.6
Beef, rib eye steak, boneless, lip off, separable lean only, trimmed to 0" fat, all grades, raw;154;21.85;0;7.41;69.93;0;0;0;2.759;3.277;0.439;66;;56;6;1.94;23;276;5.67;0;0.1;0.15;1.5
Beef, rib eye steak, boneless, lip off, separable lean only, trimmed to 0" fat, choice, cooked, grilled;215;27.39;0;11.75;60.09;0;0;0;4.645;5.433;0.554;80;;60;8;2.65;25;282;6.97;0;0.1;0.12;1.6
Beef, rib eye steak, boneless, lip off, separable lean only, trimmed to 0" fat, choice, raw;162;21.44;0;8.5;69.22;0;0;0;3.057;3.576;0.467;63;;56;7;2.04;22;262;5.63;0;0.1;0.18;1.5
Beef, rib eye steak, boneless, lip off, separable lean only, trimmed to 0" fat, select, cooked, grilled;191;29.18;0;8.31;62.15;0;0;0;3.534;4.015;0.539;77;;59;6;2.34;26;318;7.05;0;0.1;0.07;1.6
Beef, rib eye steak, boneless, lip off, separable lean only, trimmed to 0" fat, select, raw;142;22.46;0;5.78;71;0;0;0;2.313;2.83;0.396;70;;55;5;1.8;23;297;5.72;0;0.1;0.1;1.5
Beef, rib eye steak, boneless, lip-on, separable lean and fat, trimmed to 1/8" fat, all grades, cooked, grilled;291;23.69;0;21.81;54.49;0;0;0;9.684;10.519;1.027;80;;54;11;2.24;22;260;5.91;0;0.2;0.1;1.6
Beef, rib eye steak, boneless, lip-on, separable lean and fat, trimmed to 1/8" fat, choice, cooked, grilled;303;22.92;0;23.52;53.5;0;0;0;10.307;11.247;1.059;81;;54;12;2.33;21;247;5.84;0;0.2;0.11;1.6
Beef, rib eye steak, boneless, lip-on, separable lean and fat, trimmed to 1/8" fat, select, cooked, grilled;273;24.83;0;19.25;55.98;0;0;0;8.749;9.426;0.981;79;;54;10;2.12;23;279;6.03;0;0.1;0.08;1.6
Beef, rib eye steak, boneless, lip-on, separable lean only, trimmed to 1/8" fat, all grades, cooked, grilled;207;27.97;0;10.57;61.36;0;0;0;4.2;4.866;0.548;79;;59;7;2.53;25;296;7;0;0.1;0.1;1.6
Beef, rib eye steak, boneless, lip-on, separable lean only, trimmed to 1/8" fat, choice, cooked, grilled;217;27.3;0;11.97;60.57;0;0;0;4.645;5.433;0.554;80;;60;8;2.65;25;282;6.97;0;0.1;0.12;1.6
Beef, rib eye steak, boneless, lip-on, separable lean only, trimmed to 1/8" fat, select, cooked, grilled;192;28.98;0;8.48;62.56;0;0;0;3.534;4.015;0.539;77;;59;6;2.34;26;318;7.05;0;0.1;0.07;1.6
Beef, rib eye steak/roast, bone-in, lip-on, separable lean and fat, trimmed to 1/8" fat, all grades, raw;255;18.13;0;20.31;60.8;0;0;0;9.097;9.717;0.907;69;;56;10;1.74;18;233;4.12;0;0.2;0.15;1.5
Beef, rib eye steak/roast, bone-in, lip-on, separable lean and fat, trimmed to 1/8" fat, choice, raw;260;17.92;0;20.96;60.35;0;0;0;9.265;9.929;0.921;70;;57;10;1.73;18;231;4.04;0;0.2;0.15;1.5
Beef, rib eye steak/roast, bone-in, lip-on, separable lean and fat, trimmed to 1/8" fat, select, raw;248;18.44;0;19.34;61.47;0;0;0;8.844;9.399;0.886;68;;55;11;1.76;18;237;4.24;0;0.1;0.14;1.5
Beef, rib eye steak/roast, bone-in, lip-on, separable lean only, trimmed to 1/8" fat, all grades, raw;166;21.22;0;9.04;69.24;0;0;0;3.544;4.13;0.436;64;;64;9;1.96;21;275;4.89;0;0.1;0.15;1.5
Beef, rib eye steak/roast, bone-in, lip-on, separable lean only, trimmed to 1/8" fat, choice, raw;173;20.93;0;9.97;68.58;0;0;0;3.88;4.531;0.464;65;;65;9;1.95;22;270;4.77;0;0.1;0.16;1.5
Beef, rib eye steak/roast, bone-in, lip-on, separable lean only, trimmed to 1/8" fat, select, raw;155;21.65;0;7.64;70.21;0;0;0;3.039;3.528;0.393;62;;63;10;1.99;21;281;5.07;0;0.1;0.14;1.5
Beef, rib eye steak/roast, boneless, lip-on, separable lean and fat, trimmed to 1/8" fat, all grades, raw;244;18.85;0;18.73;61.77;0;0;0;8.251;8.83;0.889;70;;50;8;1.74;19;236;4.78;0;0.1;0.14;1.5
Beef, rib eye steak/roast, boneless, lip-on, separable lean and fat, trimmed to 1/8" fat, choice, raw;253;18.39;0;19.95;60.9;0;0;0;8.741;9.322;0.932;68;;50;8;1.81;19;224;4.71;0;0.2;0.17;1.5
Beef, rib eye steak/roast, boneless, lip-on, separable lean and fat, trimmed to 1/8" fat, select, raw;230;19.55;0;16.9;63.08;0;0;0;7.515;8.092;0.825;74;;50;7;1.64;20;256;4.88;0;0.1;0.1;1.5
Beef, rib eye steak/roast, boneless, lip-on, separable lean only, trimmed to 1/8" fat, all grades, raw;156;21.99;0;7.54;70.14;0;0;0;2.759;3.277;0.439;66;;56;6;1.94;23;276;5.67;0;0.1;0.15;1.5
Beef, rib eye steak/roast, boneless, lip-on, separable lean only, trimmed to 1/8" fat, choice, raw;161;21.62;0;8.29;69.65;0;0;0;3.057;3.576;0.467;63;;56;7;2.04;22;262;5.63;0;0.1;0.18;1.5
Beef, rib eye steak/roast, boneless, lip-on, separable lean only, trimmed to 1/8" fat, select, raw;148;22.55;0;6.41;70.89;0;0;0;2.313;2.83;0.396;70;;55;5;1.8;23;297;5.72;0;0.1;0.1;1.5
Beef, rib eye, small end (ribs 10-12), separable lean and fat, trimmed to 0" fat, all grades, cooked, broiled;249;27.27;0;14.74;57.52;0;0;0;5.72;6.034;0.547;89;;56;20;1.75;23;340;4.93;0;;0.45;1.6
Beef, rib eye, small end (ribs 10-12), separable lean and fat, trimmed to 0" fat, select, cooked, broiled;234;27.95;0;12.71;59.16;0;0;0;4.934;5.205;0.472;92;;59;22;1.7;24;355;5.06;0;;0.44;1.5
Beef, rib eye, small end (ribs 10-12), separable lean only, trimmed to 0" fat, select, raw;149;21.17;0;6.57;71.33;0;0;0;2.65;2.771;0.189;60;;52;10;1.94;20;297;5.28;0;;;
Beef, rib, back ribs, bone-in, separable lean and fat, trimmed to 0" fat, all grades, cooked, braised;360;24.23;0;29.21;46.49;0;0;0;12.99;14.191;1.203;87;;63;23;2.4;22;255;5.3;0;0.2;;1.6
Beef, rib, back ribs, bone-in, separable lean and fat, trimmed to 0" fat, all grades, raw;324;16.15;0.78;28.42;53.91;0;0;0;12.643;13.811;1.171;75;;53;10;1.63;17;218;3.85;0;0.2;;1.5
Beef, rib, back ribs, bone-in, separable lean and fat, trimmed to 0" fat, choice, cooked, braised;372;23.34;0;30.95;45.56;0;0;0;13.77;15.072;1.263;88;;61;23;2.34;22;248;5.19;0;0.2;;1.6
Beef, rib, back ribs, bone-in, separable lean and fat, trimmed to 0" fat, choice, raw;336;15.75;0.9;29.89;52.74;0;0;0;13.296;14.553;1.219;76;;53;9;1.61;17;214;3.76;0;;;1.5
Beef, rib, back ribs, bone-in, separable lean and fat, trimmed to 0" fat, select, cooked, braised;341;25.56;0;26.59;47.88;0;0;0;11.822;12.872;1.115;85;;64;24;2.49;23;267;5.46;0;0.2;;1.6
Beef, rib, back ribs, bone-in, separable lean and fat, trimmed to 0" fat, select, raw;305;16.75;0.6;26.23;55.67;0;0;0;11.663;12.698;1.1;73;;52;10;1.66;17;224;4;0;0.2;;1.5
Beef, rib, back ribs, bone-in, separable lean only, trimmed to 0" fat, all grades, cooked, braised;299;28.36;0;20.57;51.12;0;0;0;8.103;9.271;0.805;90;;68;22;2.66;26;284;6.1;0;0.2;0.1;1.6
Beef, rib, back ribs, bone-in, separable lean only, trimmed to 0" fat, all grades, raw;239;19.11;0.46;17.91;61.7;0;0;0;7.055;8.072;0.701;70;;60;9;1.84;20;258;4.59;0;;0.08;
Beef, rib, back ribs, bone-in, separable lean only, trimmed to 0" fat, choice, cooked, braised;306;27.75;0;21.72;50.5;0;0;0;8.763;10.042;0.846;91;;68;22;2.64;26;280;6.08;0;0.2;;1.6
Beef, rib, back ribs, bone-in, separable lean only, trimmed to 0" fat, choice, raw;252;18.72;0.64;19.36;60.48;0;0;0;7.812;8.952;0.754;72;;61;8;1.83;20;254;4.48;0;0.2;;1.5
Beef, rib, back ribs, bone-in, separable lean only, trimmed to 0" fat, select, cooked, braised;287;29.28;0;18.84;52.05;0;0;0;7.091;8.088;0.745;89;;68;22;2.68;26;289;6.13;0;0.1;;1.6
Beef, rib, back ribs, bone-in, separable lean only, trimmed to 0" fat, select, raw;221;19.71;0.2;15.73;63.52;0;0;0;5.92;6.752;0.622;67;;59;9;1.86;20;264;4.75;0;0.1;;1.5
Beef, rib, eye, small end (ribs 10- 12) separable lean only, trimmed to 0" fat, select, cooked, broiled;182;29.93;0;6.05;63.87;0;0;0;2.305;2.416;0.223;95;;63;21;1.84;26;392;5.46;0;;0.38;1.4
Beef, rib, eye, small end (ribs 10-12), separable lean and fat, trimmed to 0" fat, choice, cooked, broiled;265;26.58;0;16.76;55.87;0;0;0;6.506;6.863;0.622;88;;53;18;1.8;22;326;4.79;0;;0.47;1.7
Beef, rib, eye, small end (ribs 10-12), separable lean and fat, trimmed to 0" fat, choice, raw;274;17.51;0;22.07;58.03;;0;;9;9.58;0.77;68;;56;10;1.87;18;305;3.85;0;;;
Beef, rib, eye, small end (ribs 10-12), separable lean only, trimmed to 0" fat, choice, cooked, broiled;205;28.88;0;9.01;61.3;0;0;0;3.43;3.595;0.332;90;;60;16;1.98;25;363;5.49;0;;0.41;1.5
Beef, rib, eye, small end (ribs 10-12), separable lean only, trimmed to 0" fat, choice, raw;161;20.13;0;8.3;68.7;;0;;3.23;3.56;0.27;59;;63;10;2.18;22;373;4.66;0;;;
Beef, rib, large end (ribs 6-9), separable lean and fat, trimmed to 0" fat, choice, cooked, roasted;372;22.8;0;30.49;46.1;;0;;12.29;13.04;1.05;85;;64;10;2.33;20;290;5.76;0;;;
Beef, rib, large end (ribs 6-9), separable lean and fat, trimmed to 0" fat, select, cooked, roasted;331;23.48;0;25.54;49.53;;0;;10.3;10.93;0.89;84;;65;9;2.4;20;300;6.01;0;;;
Beef, rib, large end (ribs 6-9), separable lean and fat, trimmed to 1/8" fat, all grades, cooked, broiled;338;21.55;0;27.22;48.74;;0;;11.06;11.51;1.03;80;;64;10;2.19;19;309;5.07;0;;;
Beef, rib, large end (ribs 6-9), separable lean and fat, trimmed to 1/8" fat, all grades, cooked, roasted;355;23.01;0;28.51;47.73;0;0;0;11.5;12.2;0.99;85;;64;10;2.35;20;293;5.84;0;0.5;0.23;2
Beef, rib, large end (ribs 6-9), separable lean and fat, trimmed to 1/8" fat, all grades, raw;316;16.26;0;27.29;54.51;;0;;11.29;11.69;1;71;;55;8;1.71;16;260;3.75;0;;;
Beef, rib, large end (ribs 6-9), separable lean and fat, trimmed to 1/8" fat, choice, cooked, broiled;370;20.86;0;31.18;45.96;;0;;12.67;13.21;1.18;81;;63;10;2.12;18;297;4.83;0;;;
Beef, rib, large end (ribs 6-9), separable lean and fat, trimmed to 1/8" fat, choice, cooked, roasted;378;22.5;0;31.28;45.9;;0;;12.62;13.39;1.09;85;;63;10;2.3;19;286;5.65;0;;;
Beef, rib, large end (ribs 6-9), separable lean and fat, trimmed to 1/8" fat, choice, raw;333;16.03;0;29.34;53;;0;;12.13;12.56;1.07;72;;54;8;1.68;15;254;3.67;0;;;
Beef, rib, large end (ribs 6-9), separable lean and fat, trimmed to 1/8" fat, prime, cooked, broiled;404;20.65;0;34.97;43.48;;0;;14.51;15.29;1.21;86;;62;10;2.08;19;298;4.87;0;;;
Beef, rib, large end (ribs 6-9), separable lean and fat, trimmed to 1/8" fat, prime, cooked, roasted;393;22.86;0;32.74;44.49;;0;;13.59;14.29;1.13;85;;64;10;2.33;20;291;5.78;0;;;
Beef, rib, large end (ribs 6-9), separable lean and fat, trimmed to 1/8" fat, prime, raw;367;15.77;0;33.26;50.4;;0;;13.96;14.37;1.23;73;;53;8;1.65;15;248;3.58;0;;;
Beef, rib, large end (ribs 6-9), separable lean and fat, trimmed to 1/8" fat, select, cooked, broiled;324;21.55;0;25.71;50.25;;0;;10.43;10.85;0.97;80;;64;10;2.19;19;309;5.07;0;;;
Beef, rib, large end (ribs 6-9), separable lean and fat, trimmed to 1/8" fat, select, cooked, roasted;333;23.4;0;25.84;49.4;;0;;10.42;11.06;0.9;84;;65;9;2.39;20;299;5.98;0;;;
Beef, rib, large end (ribs 6-9), separable lean and fat, trimmed to 1/8" fat, select, raw;295;16.52;0;24.85;56.35;;0;;10.28;10.65;0.91;70;;56;8;1.74;16;266;3.84;0;;;
Beef, rib, large end (ribs 6-9), separable lean only, trimmed to 0" fat, all grades, cooked, roasted;238;27.53;0;13.4;57.9;0;0;0;5.35;5.6;0.38;81;;73;8;2.82;25;357;7.46;0;0.2;0.14;1.6
Beef, rib, large end (ribs 6-9), separable lean only, trimmed to 0" fat, choice, cooked, roasted;253;27.53;0;15;56.8;;0;;5.99;6.27;0.43;81;;73;8;2.82;25;357;7.46;0;;;
Beef, rib, large end (ribs 6-9), separable lean only, trimmed to 0" fat, select, cooked, roasted;220;27.53;0;11.4;59.3;;0;;4.55;4.77;0.33;81;;73;8;2.82;25;357;7.46;0;;;
Beef, rib, shortribs, separable lean and fat, choice, cooked, braised;471;21.57;0;41.98;35.72;0;0;0;17.8;18.88;1.53;94;;50;12;2.31;15;224;4.88;0;0.7;0.29;2.4
Beef, rib, shortribs, separable lean and fat, choice, raw;390;14.4;0.4;36.23;48.29;;0;;15.76;16.39;1.32;76;;49;9;1.55;14;232;3.16;0;;;
Beef, rib, shortribs, separable lean only, choice, cooked, braised;295;30.76;0;18.13;50.15;0;0;0;7.74;7.98;0.55;93;;58;11;3.36;22;313;7.8;0;0.3;0.14;1.9
Beef, rib, shortribs, separable lean only, choice, raw;175;19.05;0.4;10.19;69.38;;0;;4.33;4.38;0.38;59;;65;8;2.16;22;357;4.78;0;;;
Beef, rib, small end (ribs 10-12), separable lean and fat, trimmed to 0" fat, all grades, cooked, broiled;249;27.27;0;14.74;57.52;0;0;0;5.72;6.034;0.547;89;;56;20;1.75;23;340;4.93;0;0.2;0.45;1.6
Beef, rib, small end (ribs 10-12), separable lean and fat, trimmed to 0" fat, choice, cooked, broiled;312;24.73;0;22.84;51.08;;0;;9.24;9.78;0.78;83;;64;13;2.28;23;342;5.93;0;;;
Beef, rib, small end (ribs 10-12), separable lean and fat, trimmed to 0" fat, select, cooked, broiled;285;24.91;0;19.79;52.79;;0;;8.01;8.49;0.68;83;;64;13;2.3;23;344;5.98;0;;;
Beef, rib, small end (ribs 10-12), separable lean and fat, trimmed to 1/8" fat, all grades, cooked, broiled;291;25.85;0;20.04;53.65;0;0;0;7.894;8.355;0.762;97;;53;19;1.66;22;323;4.67;0;0.3;0.49;1.8
Beef, rib, small end (ribs 10-12), separable lean and fat, trimmed to 1/8" fat, all grades, cooked, roasted;341;22.54;0;27.14;48.97;;0;;10.92;11.73;0.99;83;;63;13;2.42;20;324;4.93;0;;;
Beef, rib, small end (ribs 10-12), separable lean and fat, trimmed to 1/8" fat, all grades, raw;254;19.33;0;19.06;61.05;0;0;0;7.692;8.162;0.725;81;;49;23;1.39;20;295;3.33;0;;0.42;1.7
Beef, rib, small end (ribs 10-12), separable lean and fat, trimmed to 1/8" fat, choice, cooked, broiled;304;24.53;0;22.09;52.93;0;0;0;8.7;9.208;0.818;94;;49;16;1.64;20;298;4.37;0;;0.5;1.8
Beef, rib, small end (ribs 10-12), separable lean and fat, trimmed to 1/8" fat, choice, cooked, roasted;359;22.28;0;29.21;47.18;;0;;11.78;12.63;1.07;83;;63;13;2.39;20;319;4.86;0;;;
Beef, rib, small end (ribs 10-12), separable lean and fat, trimmed to 1/8" fat, choice, raw;263;19.09;0;20.13;60.11;0;0;0;8.121;8.617;0.766;80;;48;24;1.38;19;293;3.38;0;;0.43;1.7
Beef, rib, small end (ribs 10-12), separable lean and fat, trimmed to 1/8" fat, prime, cooked, broiled;354;24.13;0;27.86;47.36;;0;;11.51;12.12;0.96;83;;63;13;2.23;22;332;5.73;0;;;
Beef, rib, small end (ribs 10-12), separable lean and fat, trimmed to 1/8" fat, prime, cooked, roasted;411;22.15;0;35.12;41.82;;0;;14.51;15.28;1.22;84;;65;13;1.95;20;323;4.82;0;;;
Beef, rib, small end (ribs 10-12), separable lean and fat, trimmed to 1/8" fat, prime, raw;335;16.74;0.06;29.18;53.22;;0;;12.07;12.84;1.04;70;;53;10;1.77;17;286;3.62;0;;;
Beef, rib, small end (ribs 10-12), separable lean and fat, trimmed to 1/8" fat, select, cooked, broiled;278;27.17;0;18;54.36;0;0;0;7.088;7.502;0.667;103;;58;22;1.67;23;349;4.97;0;;0.49;1.7
Beef, rib, small end (ribs 10-12), separable lean and fat, trimmed to 1/8" fat, select, cooked, roasted;323;22.76;0;25.02;50.84;;0;;10.05;10.81;0.91;83;;64;13;2.44;20;328;5;0;;;
Beef, rib, small end (ribs 10-12), separable lean and fat, trimmed to 1/8" fat, select, raw;246;19.56;0;18;62;0;0;0;7.264;7.708;0.685;85;;49;22;1.4;20;297;3.28;0;;0.4;1.6
Beef, rib, small end (ribs 10-12), separable lean only, trimmed to 0" fat, all grades, cooked, broiled;193;29.41;0;7.53;62.59;0;0;0;2.868;3.005;0.277;91;;61;19;1.87;25;376;5.46;0;0.1;0.4;1.4
Beef, rib, small end (ribs 10-12), separable lean only, trimmed to 0" fat, choice, cooked, broiled;225;28.04;0;11.7;58.7;;0;;4.73;4.94;0.33;80;;69;13;2.57;27;394;6.99;0;;;
Beef, rib, small end (ribs 10-12), separable lean only, trimmed to 0" fat, select, cooked, broiled;198;28.04;0;8.7;60.3;;0;;3.51;3.67;0.25;80;;69;13;2.57;27;394;6.99;0;;;
Beef, rib, small end (ribs 10-12), separable lean only, trimmed to 1/8" fat, all grades, cooked, broiled;195;29.58;0;7.63;64.27;0;0;0;2.907;3.048;0.292;87;;62;19;1.88;25;378;5.49;0;0.1;0.38;1.4
Beef, rib, small end (ribs 10-12), separable lean only, trimmed to 1/8" fat, all grades, raw;141;22.33;0;5.04;69.95;0;0;0;1.864;2.029;0.218;75;;56;24;1.6;23;347;4.01;0;;0.32;1.3
Beef, rib, small end (ribs 10-12), separable lean only, trimmed to 1/8" fat, choice, raw;148;22.12;0;5.91;71.28;0;0;0;2.183;2.376;0.256;68;;57;28;1.63;23;341;4.13;0;;0.33;1.3
Beef, rib, small end (ribs 10-12), separable lean only, trimmed to 1/8" fat, select, cooked, broiled;188;30.87;0;6.22;62.45;0;0;0;2.369;2.484;0.222;98;;66;22;1.91;27;409;5.69;0;;0.4;1.4
Beef, rib, small end (ribs 10-12), separable lean only, trimmed to 1/8" fat, select, raw;134;22.53;0;4.2;72.9;0;0;0;1.553;1.69;0.182;73;;55;22;1.59;23;353;3.96;0;;0.29;1.2
Beef, rib, small end (ribs 10-12), separable lean only, trimmed to 1/8"fat, choice, cooked, broiled;202;28.29;0;9.05;62.22;0;0;0;3.445;3.612;0.342;88;;58;16;1.92;24;352;5.31;0;0.1;0.42;1.5
Beef, rib, whole (ribs 6-12), separable lean and fat, trimmed to 1/8" fat, all grades, cooked, broiled;337;22.42;0;26.75;48.47;;0;;10.85;11.38;0.98;82;;63;11;2.19;20;315;5.28;0;;;
Beef, rib, whole (ribs 6-12), separable lean and fat, trimmed to 1/8" fat, all grades, cooked, roasted;351;22.77;0;28.11;48.12;;0;;11.33;12.08;1;84;;64;11;2.37;20;305;5.45;0;;;
Beef, rib, whole (ribs 6-12), separable lean and fat, trimmed to 1/8" fat, all grades, raw;306;16.53;0;26.1;55.24;;0;;10.76;11.24;0.94;70;;55;9;1.74;16;272;3.73;0;;;
Beef, rib, whole (ribs 6-12), separable lean and fat, trimmed to 1/8" fat, choice, cooked, broiled;352;22.26;0;28.5;47.33;;0;;11.57;12.12;1.04;82;;63;11;2.18;20;313;5.23;0;;;
Beef, rib, whole (ribs 6-12), separable lean and fat, trimmed to 1/8" fat, choice, cooked, roasted;365;22.6;0;29.79;46.87;0;0;0;12.01;12.8;1.05;84;;64;11;2.35;20;302;5.4;0;0.5;0.24;2
Beef, rib, whole (ribs 6-12), separable lean and fat, trimmed to 1/8" fat, choice, raw;322;16.34;0;27.93;53.85;;0;;11.51;12.02;1.01;71;;54;9;1.72;16;267;3.66;0;;;
Beef, rib, whole (ribs 6-12), separable lean and fat, trimmed to 1/8" fat, prime, cooked, broiled;386;21.95;0;32.38;44.87;;0;;13.42;14.13;1.12;85;;62;11;2.13;20;310;5.19;0;;;
Beef, rib, whole (ribs 6-12), separable lean and fat, trimmed to 1/8" fat, prime, cooked, roasted;400;22.57;0;33.7;43.4;;0;;13.96;14.69;1.17;85;;65;11;2.17;20;304;5.39;0;;;
Beef, rib, whole (ribs 6-12), separable lean and fat, trimmed to 1/8" fat, prime, raw;355;16.15;0;31.66;51.51;;0;;13.22;13.77;1.15;72;;53;9;1.7;16;263;3.6;0;;;
Beef, rib, whole (ribs 6-12), separable lean and fat, trimmed to 1/8" fat, select, cooked, broiled;315;22.73;0;24.2;50.41;;0;;9.81;10.28;0.89;81;;64;11;2.22;20;321;5.38;0;;;
Beef, rib, whole (ribs 6-12), separable lean and fat, trimmed to 1/8" fat, select, cooked, roasted;330;23.1;0;25.63;49.9;;0;;10.32;11.01;0.91;84;;65;11;2.41;20;310;5.57;0;;;
Beef, rib, whole (ribs 6-12), separable lean and fat, trimmed to 1/8" fat, select, raw;288;16.75;0;23.95;57.48;;0;;9.88;10.32;0.86;70;;55;9;1.77;17;278;3.79;0;;;
Beef, ribeye  petite roast/filet, boneless, separable lean only, trimmed to 0" fat, all grades, raw;133;22.66;0.04;4.66;71.57;0;0;0;1.683;2.164;0.191;65;;66;5;2.28;26;402;5.29;0;0.1;;1.5
Beef, ribeye  petite roast/filet, boneless, separable lean only, trimmed to 0" fat, choice, raw;138;22.52;0.18;5.29;70.99;0;0;0;1.962;2.436;0.216;65;;66;5;2.27;26;401;5.28;0;0.1;;1.5
Beef, ribeye  petite roast/filet, boneless, separable lean only, trimmed to 0" fat, select, raw;125;22.89;0;3.72;72.46;0;0;0;1.265;1.757;0.152;65;;57;5;2.17;26;389;6.1;0;0.1;;1.5
Beef, ribeye cap steak, boneless, separable lean only, trimmed to 0" fat, all grades, cooked, grilled;246;24.66;1.53;15.7;57.18;0;0;0;5.566;6.828;0.586;76;;86;7;3.07;25;351;9.71;0;0.1;;1.6
Beef, ribeye cap steak, boneless, separable lean only, trimmed to 0" fat, all grades, raw;180;19.7;1.51;10.6;67.31;0;0;0;4.066;4.735;0.409;64;;88;6;2.64;24;357;7.79;0;0.1;;1.5
Beef, ribeye cap steak, boneless, separable lean only, trimmed to 0" fat, choice, cooked, grilled;259;24.24;1.81;17.21;55.8;0;0;0;5.961;7.348;0.635;78;;86;7;3.06;25;349;9.67;0;0.1;;1.6
Beef, ribeye cap steak, boneless, separable lean only, trimmed to 0" fat, choice, raw;187;19.46;1.75;11.4;66.5;0;0;0;4.359;5.171;0.453;64;;88;6;2.64;24;357;7.8;0;0.1;;1.5
Beef, ribeye cap steak, boneless, separable lean only, trimmed to 0" fat, select, cooked, grilled;226;25.28;1.1;13.43;59.26;0;0;0;4.974;6.05;0.513;73;;79;6;3.22;24;346;9.99;0;0.1;;1.6
Beef, ribeye cap steak, boneless, separable lean only, trimmed to 0" fat, select, raw;169;20.05;1.15;9.39;68.53;0;0;0;3.626;4.082;0.344;63;;84;7;2.95;25;365;8.42;0;0.1;;1.5
Beef, ribeye filet, boneless, separable lean only, trimmed to 0" fat, all grades, cooked, grilled;199;28.77;0.17;9.2;60.74;0;0;0;3.205;3.962;0.347;82;;56;6;2.77;28;410;7.21;0;0.1;;1.6
Beef, ribeye filet, boneless, separable lean only, trimmed to 0" fat, choice, cooked, grilled;208;28.35;0.51;10.26;59.75;0;0;0;3.616;4.463;0.407;82;;56;6;2.76;28;409;7.19;0;0.1;;1.6
Beef, ribeye filet, boneless, separable lean only, trimmed to 0" fat, select, cooked, grilled;186;29.39;0;7.61;62.22;0;0;0;2.588;3.209;0.255;82;;87;6;3.56;27;383;11.04;0;0.1;;1.6
Beef, ribeye petite roast, boneless, separable lean only, trimmed to 0" fat, all grades, cooked, roasted;178;28.15;0;7.31;63.52;0;0;0;2.587;3.133;0.255;85;;55;6;2.68;28;398;7;0;0.1;;1.6
Beef, ribeye petite roast, boneless, separable lean only, trimmed to 0" fat, choice, cooked, roasted;188;28;0;8.42;62.52;0;0;0;3.053;3.581;0.297;83;;54;5;2.65;26;363;6.81;0;0.1;;1.6
Beef, ribeye petite roast, boneless, separable lean only, trimmed to 0" fat, select, cooked, roasted;164;28.37;0;5.65;65.02;0;0;0;1.887;2.461;0.192;89;;84;6;3.46;26;372;10.73;0;0.1;;1.6
Beef, round, bottom round , roast, separable lean only, trimmed to 1/8" fat, select, cooked, roasted;164;28.45;0;4.67;66.61;0;0;0;1.608;1.951;0.207;74;;38;6;2.35;19;238;4.92;0;0.1;0.36;1.3
Beef, round, bottom round roast, separable lean only, trimmed to 0" fat, select, cooked, roasted;169;28.29;0;5.33;65.9;0;0;0;1.86;2.247;0.199;76;;38;6;2.35;19;238;4.92;0;;0.36;1.3
Beef, round, bottom round, roast, separable lean and fat, trimmed to 0" fat, all grades, cooked, roasted;187;27.42;0;7.72;64.46;0;0;0;2.773;3.266;0.291;79;;36;7;2.24;18;223;4.61;0;;0.38;1.3
Beef, round, bottom round, roast, separable lean and fat, trimmed to 0" fat, choice, cooked, roasted;199;26.76;0;9.37;63.54;0;0;0;3.366;3.966;0.353;81;;35;6;2.2;17;215;4.41;0;;0.39;1.4
Beef, round, bottom round, roast, separable lean and fat, trimmed to 0" fat, select, cooked, roasted;175;28.08;0;6.06;65.37;0;0;0;2.179;2.567;0.228;77;;37;7;2.28;19;232;4.81;0;;0.37;1.3
Beef, round, bottom round, roast, separable lean and fat, trimmed to 1/8" fat, all grades, cooked, roasted;218;26.41;0;11.64;61.6;0;0;0;4.418;4.964;0.449;85;;35;6;2.16;17;214;4.43;0;;0.41;1.5
Beef, round, bottom round, roast, separable lean and fat, trimmed to 1/8" fat, choice, cooked, roasted;223;26.05;0;12.44;61.09;0;0;0;4.721;5.304;0.479;86;;34;6;2.15;17;210;4.31;0;;0.41;1.5
Beef, round, bottom round, roast, separable lean and fat, trimmed to 1/8" fat, select, cooked, roasted;212;26.77;0;10.85;62.1;0;0;0;4.116;4.625;0.418;84;;35;7;2.16;18;219;4.56;0;;0.4;1.4
Beef, round, bottom round, roast, separable lean only, trimmed to 0" fat, all grades, cooked, roasted;177;27.76;0;6.48;65.37;0;0;0;2.26;2.73;0.242;77;;36;6;2.33;19;228;4.79;0;;0.37;1.5
Beef, round, bottom round, roast, separable lean only, trimmed to 0" fat, choice, cooked, roasted;185;27.23;0;7.63;64.83;0;0;0;2.661;3.214;0.285;78;;36;6;2.4;18;222;4.74;0;;0.37;1.3
Beef, round, bottom round, roast, separable lean only, trimmed to 1/8" fat, all grades, cooked;163;28;0;5.72;65.93;0;0;0;1.972;2.391;0.231;76;;37;6;2.35;19;230;4.82;0;;0.36;2
Beef, round, bottom round, roast, separable lean only, trimmed to 1/8" fat, all grades, raw;128;22.19;0;4.31;72.58;0;0;0;1.476;1.816;0.185;61;;59;20;1.92;24;350;4.22;0;;0.29;1.2
Beef, round, bottom round, roast, separable lean only, trimmed to 1/8" fat, choice, cooked, roasted;179;27.56;0;6.77;65.26;0;0;0;2.334;2.831;0.274;77;;36;6;2.43;19;225;4.82;0;;0.37;1.3
Beef, round, bottom round, roast, separable lean only, trimmed to 1/8" fat, choice, raw;140;22.22;0;4.96;71.99;0;0;0;1.699;2.09;0.213;62;;56;19;2.06;24;341;4.16;0;;0.3;1.2
Beef, round, bottom round, roast, separable lean only, trimmed to 1/8" fat, select, raw;128;22.18;0;3.66;73.17;0;0;0;1.253;1.542;0.157;59;;62;21;1.9;24;361;4.42;0;;0.29;1.1
Beef, round, bottom round, steak, separable lean and fat, trimmed to 0" fat, all grades, cooked, braised;223;33.56;0;8.86;57.33;0;0;0;3.184;3.751;0.334;95;;44;8;2.72;22;271;5.6;0;0.2;0.45;1.6
Beef, round, bottom round, steak, separable lean and fat, trimmed to 0" fat, choice, cooked, braised;230;32.73;0;10;56.74;0;0;0;3.593;4.233;0.377;96;;42;7;2.71;21;264;5.41;0;;0.46;1.6
Beef, round, bottom round, steak, separable lean and fat, trimmed to 0" fat, select, cooked, braised;217;34.39;0;7.72;57.92;0;0;0;2.775;3.269;0.291;93;;45;9;2.74;22;279;5.78;0;;0.45;1.6
Beef, round, bottom round, steak, separable lean and fat, trimmed to 1/8" fat, all grades, cooked, braised;247;32.76;0;11.87;54.97;0;0;0;4.506;5.064;0.478;100;;43;8;2.67;21;266;5.49;0;0.2;0.48;1.7
Beef, round, bottom round, steak, separable lean and fat, trimmed to 1/8" fat, all grades, raw;192;20.7;0;11.54;66.88;0;0;0;4.544;4.987;0.441;73;;56;20;1.74;22;327;3.82;0;;0.35;1.4
Beef, round, bottom round, steak, separable lean and fat, trimmed to 1/8" fat, choice, cooked, braised;254;32.85;0;12.56;54.27;0;0;0;4.766;5.355;0.484;101;;42;7;2.7;21;263;5.4;0;;0.49;1.7
Beef, round, bottom round, steak, separable lean and fat, trimmed to 1/8" fat, choice, raw;198;20.71;0;12.15;66.32;0;0;0;4.784;5.251;0.464;75;;53;16;1.84;22;319;3.8;0;;0.36;1.4
Beef, round, bottom round, steak, separable lean and fat, trimmed to 1/8" fat, select, cooked, braised;240;32.67;0;11.19;55.67;0;0;0;4.247;4.772;0.431;98;;43;8;2.64;22;269;5.58;0;;0.47;1.7
Beef, round, bottom round, steak, separable lean and fat, trimmed to 1/8" fat, select, raw;187;20.68;0;10.93;67.44;0;0;0;4.303;4.723;0.417;72;;60;23;1.63;22;335;3.85;0;;0.35;1.4
Beef, round, bottom round, steak, separable lean only, trimmed to 0" fat, all grades, cooked, braised;214;34;0;7.67;58.09;0;0;0;2.675;3.231;0.286;93;;44;7;2.83;23;278;5.82;0;0.1;0.45;1.6
Beef, round, bottom round, steak, separable lean only, trimmed to 0" fat, choice, cooked, braised;223;33.08;0;9.03;57.36;0;0;0;3.152;3.807;0.337;95;;43;7;2.93;22;271;5.79;0;;0.45;1.6
Beef, round, bottom round, steak, separable lean only, trimmed to 0" fat, select, cooked, braised;206;34.93;0;6.3;58.82;0;0;0;2.198;2.655;0.235;91;;46;7;2.85;23;289;5.97;0;;0.44;1.6
Beef, round, bottom round, steak, separable lean only, trimmed to 1/8" fat, all grades, cooked, braised;216;34.34;0;7.73;57.54;0;0;0;2.663;3.23;0.331;94;;45;7;2.87;23;282;5.9;0;0.1;0.45;1.6
Beef, round, bottom round, steak, separable lean only, trimmed to 1/8" fat, choice, cooked, braised;228;34.22;0;9.02;56.44;0;0;0;3.109;3.771;0.383;97;;45;7;3.01;23;278;5.95;0;0.1;0.46;1.7
Beef, round, bottom round, steak, separable lean only, trimmed to 1/8" fat, select, cooked, braised;205;34.46;0;6.43;58.64;0;0;0;2.216;2.688;0.26;92;;46;7;2.85;23;289;5.98;0;;0.44;1.6
Beef, round, eye of round roast, boneless, separable lean and fat, trimmed to 0" fat, all grades, cooked, roasted;167;29.66;0;4.46;65.05;0;0;0;1.615;1.876;0.317;76;;67;16;1.84;15;401;4.3;0;0;0.3;1.3
Beef, round, eye of round roast, boneless, separable lean and fat, trimmed to 0" fat, all grades, raw;124;23.27;0;3.44;73.09;0;0;0;1.276;1.482;0.25;60;;53;13;1.45;12;317;3.4;0;0;0.24;1.5
Beef, round, eye of round roast, boneless, separable lean and fat, trimmed to 0" fat, choice, cooked, roasted;171;29.79;0;4.83;64.5;0;0;0;1.656;1.959;0.333;74;;66;16;1.86;15;408;4.32;0;0;0.31;1.3
Beef, round, eye of round roast, boneless, separable lean and fat, trimmed to 0" fat, choice, raw;127;23.26;0;3.74;72.88;0;0;0;1.308;1.547;0.263;58;;52;13;1.47;12;323;3.41;0;0;0.25;1.5
Beef, round, eye of round roast, boneless, separable lean and fat, trimmed to 0" fat, select, cooked, roasted;162;29.45;0;3.97;65.92;0;0;0;1.555;1.751;0.292;79;;63;16;1.74;14;392;4.25;0;0;0.28;1.3
Beef, round, eye of round roast, boneless, separable lean and fat, trimmed to 0" fat, select, raw;120;23.28;0;3;73.4;0;0;0;1.229;1.383;0.231;62;;50;13;1.37;11;309;3.36;0;0;0.22;1.5
Beef, round, eye of round roast, boneless, separable lean only, trimmed to 0" fat, all grades, cooked, roasted;163;29.85;0;3.9;65.35;0;0;0;1.375;1.602;0.295;76;;67;16;1.84;15;404;4.33;0;0;0.3;1.3
Beef, round, eye of round roast, boneless, separable lean only, trimmed to 0" fat, all grades, raw;121;23.37;0;3.04;73.43;0;0;0;1.086;1.266;0.233;60;;53;13;1.45;12;319;3.42;0;0;0.24;1.5
Beef, round, eye of round roast, boneless, separable lean only, trimmed to 0" fat, choice, cooked, roasted;166;29.94;0;4.26;64.83;0;0;0;1.439;1.713;0.314;74;;66;16;1.86;15;411;4.35;0;0;0.34;1.3
Beef, round, eye of round roast, boneless, separable lean only, trimmed to 0" fat, choice, raw;124;23.35;0;3.38;73.18;0;0;0;1.137;1.353;0.248;58;;52;13;1.47;12;324;3.43;0;0;0.27;1.5
Beef, round, eye of round roast, boneless, separable lean only, trimmed to 0" fat, select, cooked, roasted;157;29.52;0;3.43;66.2;0;0;0;1.28;1.438;0.266;79;;63;16;1.74;14;394;4.28;0;0;0.28;1.3
Beef, round, eye of round roast, boneless, separable lean only, trimmed to 0" fat, select, raw;116;23.41;0;2.52;73.81;0;0;0;1.011;1.136;0.211;62;;50;13;1.37;11;312;3.38;0;0;0.22;1.6
Beef, round, eye of round steak, boneless separable lean and fat, trimmed to 0" fat, choice, raw;127;23.24;0;3.83;72.81;0;0;0;1.343;1.585;0.266;58;;52;13;1.47;12;322;3.41;0;0;0.25;1.5
Beef, round, eye of round steak, boneless, separable lean and fat, trimmed to 0" fat, all grades, cooked, grilled;159;29.66;0;4.47;65.06;0;0;0;1.669;1.935;0.326;78;;68;17;1.88;15;411;4.41;0;0;0.31;1.6
Beef, round, eye of round steak, boneless, separable lean and fat, trimmed to 0" fat, all grades, raw;124;23.26;0;3.48;73.07;0;0;0;1.285;1.49;0.251;60;;53;13;1.45;12;317;3.39;0;0;0.24;1.5
Beef, round, eye of round steak, boneless, separable lean and fat, trimmed to 0" fat, choice, cooked, grilled;163;29.79;0;4.83;64.5;0;0;0;1.744;2.059;0.346;76;;67;17;1.91;16;419;4.43;0;0;0.33;1.6
Beef, round, eye of round steak, boneless, separable lean and fat, trimmed to 0" fat, select, cooked, grilled;154;29.47;0;3.98;65.92;0;0;0;1.557;1.748;0.296;81;;65;16;1.78;15;402;4.36;0;0;0.28;1.6
Beef, round, eye of round steak, boneless, separable lean and fat, trimmed to 0" fat, select, raw;120;23.3;0;2.95;73.46;0;0;0;1.199;1.346;0.228;62;;50;13;1.37;11;310;3.36;0;0;0.22;1.5
Beef, round, eye of round steak, boneless, separable lean only, trimmed to 0" fat, all grades, cooked, grilled;155;29.85;0;3.9;65.35;0;0;0;1.41;1.644;0.302;78;;68;17;1.88;15;414;4.44;0;0;0.31;1.5
Beef, round, eye of round steak, boneless, separable lean only, trimmed to 0" fat, all grades, raw;121;23.37;0;3.04;73.43;0;0;0;1.086;1.266;0.233;60;;53;13;1.45;12;319;3.42;0;0;0.24;1.5
Beef, round, eye of round steak, boneless, separable lean only, trimmed to 0" fat, choice, cooked, grilled;158;29.94;0;4.26;64.83;0;0;0;1.476;1.757;0.322;76;;68;17;1.91;16;421;4.46;0;0;0.33;1.6
Beef, round, eye of round steak, boneless, separable lean only, trimmed to 0" fat, choice, raw;124;23.35;0;3.38;73.18;0;0;0;1.137;1.353;0.248;58;;52;13;1.47;12;324;3.43;0;0;0.25;1.5
Beef, round, eye of round steak, boneless, separable lean only, trimmed to 0" fat, select, cooked, grilled;149;29.52;0;3.43;66.2;0;0;0;1.313;1.476;0.273;81;;65;16;1.78;15;405;4.39;0;0;0.28;1.6
Beef, round, eye of round steak, boneless, separable lean only, trimmed to 0" fat, select, raw;116;23.41;0;2.52;73.81;0;0;0;1.011;1.136;0.211;62;;50;13;1.37;11;312;3.38;0;0;0.22;1.5
Beef, round, eye of round, roast, separable lean and fat, trimmed to 1/8" fat, all grades, cooked, roasted;208;28.31;0;9.65;61.97;0;0;0;3.664;4.117;0.392;84;;37;7;2.29;18;227;4.7;0;0.2;0.41;1.4
Beef, round, eye of round, roast, separable lean and fat, trimmed to 1/8" fat, all grades, raw;166;21.49;0;8.24;69.31;0;0;0;3.245;3.561;0.315;68;;58;20;1.81;23;340;3.98;0;;0.33;1.3
Beef, round, eye of round, roast, separable lean and fat, trimmed to 1/8" fat, choice, cooked, roasted;212;28.48;0;10.05;61.36;0;0;0;3.813;4.285;0.387;86;;37;6;2.33;18;227;4.65;0;;0.41;1.5
Beef, round, eye of round, roast, separable lean and fat, trimmed to 1/8" fat, choice, raw;173;21.68;0;8.91;68.57;0;0;0;3.509;3.851;0.34;70;;55;16;1.92;23;334;3.97;0;;0.33;1.3
Beef, round, eye of round, roast, separable lean and fat, trimmed to 1/8" fat, select, cooked, roasted;204;28.13;0;9.26;62.58;0;0;0;3.515;3.949;0.357;83;;37;7;2.24;18;228;4.74;0;;0.4;1.4
Beef, round, eye of round, roast, separable lean and fat, trimmed to 1/8" fat, select, raw;160;21.3;0.08;7.57;70.06;0;0;0;2.98;3.271;0.289;66;;62;24;1.69;23;346;3.98;0;;0.32;1.3
Beef, round, eye of round, roast, separable lean only, trimmed to 1/8" fat, all grades, cooked, roasted;169;29.73;0;4.71;65.52;0;0;0;1.624;1.97;0.209;76;;38;6;2.46;20;241;5.06;0;0.1;0.37;1.9
Beef, round, eye of round, roast, separable lean only, trimmed to 1/8" fat, all grades, raw;124;22.6;0;3;73.43;0;0;0;1.027;1.263;0.129;59;;60;20;1.96;25;357;4.3;0;;0.28;1.1
Beef, round, eye of round, roast, separable lean only, trimmed to 1/8" fat, choice, cooked, roasted;175;29.87;0;5.3;64.73;0;0;0;1.828;2.217;0.214;78;;39;6;2.61;20;241;5.16;0;;0.38;1.3
Beef, round, eye of round, roast, separable lean only, trimmed to 1/8" fat, choice, raw;128;22.88;0;3.38;72.89;0;0;0;1.158;1.425;0.159;60;;57;20;2.12;25;351;4.28;0;0;0.29;1.2
Beef, round, eye of round, roast, separable lean only, trimmed to 1/8" fat, select, cooked, roasted;163;29.59;0;4.11;66.31;0;0;0;1.416;1.718;0.166;75;;39;6;2.42;20;245;5.06;0;;0.36;1.3
Beef, round, eye of round, roast, separable lean only, trimmed to 1/8" fat, select, raw;119;22.31;0;2.62;73.97;0;0;0;0.898;1.105;0.113;58;;62;22;1.92;25;364;4.46;0;;0.28;1.1
Beef, round, full cut, separable lean and fat, trimmed to 1/8" fat, choice, cooked, broiled;235;27.54;0;12.98;56.73;0;0;0;4.9;5.56;0.52;79;;62;6;2.55;26;395;4.35;0;0.2;0.16;1.6
Beef, round, full cut, separable lean and fat, trimmed to 1/8" fat, choice, raw;195;20.56;0;11.92;65.44;0;0;0;4.63;5.14;0.46;62;;54;4;1.99;22;342;3.24;0;0.2;0.18;1.5
Beef, round, full cut, separable lean and fat, trimmed to 1/8" fat, select, cooked, broiled;218;27.58;0;11.08;58.49;0;0;0;4.23;4.76;0.44;79;;62;6;2.56;26;395;4.36;0;;;
Beef, round, full cut, separable lean and fat, trimmed to 1/8" fat, select, raw;184;20.56;0;10.68;66.62;0;0;0;4.2;4.62;0.41;62;;54;4;2;22;342;3.24;0;;;
Beef, round, full cut, separable lean only, trimmed to 1/4" fat, choice, cooked, broiled;191;29.21;0;7.31;60.5;0;0;0;2.56;3.1;0.31;78;;64;5;2.7;28;422;4.64;0;0.1;0.14;1.5
Beef, round, full cut, separable lean only, trimmed to 1/4" fat, select, cooked, broiled;172;29.25;0;5.22;62.44;;0;;1.83;2.22;0.22;78;;64;5;2.71;28;423;4.66;0;;;
Beef, round, knuckle, tip center, steak, separable lean and fat, trimmed to 0" fat, all grades, cooked, grilled;177;27.12;0;6.78;65.46;0;0;0;2.527;2.712;0.358;77;;52;5;2.51;26;377;6.84;0;;0.2;0.2
Beef, round, knuckle, tip center, steak, separable lean and fat, trimmed to 0" fat, all grades, raw;143;20.93;0;5.89;72.45;0;0;0;2.163;2.336;0.312;59;;54;5;1.96;24;363;5.32;0;;0.21;0
Beef, round, knuckle, tip center, steak, separable lean and fat, trimmed to 0" fat, choice, cooked, grilled;188;26.88;0;8.13;64.53;0;0;0;2.759;2.983;0.367;75;;51;5;2.51;26;373;6.56;0;;0.2;0.2
Beef, round, knuckle, tip center, steak, separable lean and fat, trimmed to 0" fat, choice, raw;150;20.74;0;6.85;72.05;0;0;0;2.3;2.497;0.321;58;;54;5;1.94;24;365;5.15;0;;0.21;0
Beef, round, knuckle, tip center, steak, separable lean and fat, trimmed to 0" fat, select, cooked, grilled;162;26.61;0;5.32;67.13;0;0;0;2.063;2.172;0.341;74;;53;5;2.49;26;386;7.41;0;;0.19;0.2
Beef, round, knuckle, tip center, steak, separable lean and fat, trimmed to 0" fat, select, raw;137;20.98;0;5.21;72.72;0;0;0;1.89;2.014;0.295;59;;53;5;2.01;24;360;5.65;0;;0.2;0
Beef, round, knuckle, tip side, steak, separable lean and fat , trimmed to 0" fat, select, raw;123;21.96;0;3.24;73.52;0;0;0;1.225;1.338;0.269;61;;57;5;2.38;25;386;5.74;0;;0.17;0.2
Beef, round, knuckle, tip side, steak, separable lean and fat, trimmed to 0" fat, all grades, cooked, grilled;168;29.08;0;4.84;65.68;0;0;0;1.901;2.239;0.301;80;;54;5;2.77;26;365;7.25;0;;0.2;0
Beef, round, knuckle, tip side, steak, separable lean and fat, trimmed to 0" fat, all grades, raw;129;21.69;0;4;73.25;0;0;0;1.578;1.881;0.275;61;;61;5;2.22;24;381;5.23;0;;0.17;0.2
Beef, round, knuckle, tip side, steak, separable lean and fat, trimmed to 0" fat, choice, cooked, grilled;174;28.79;0;5.71;65.1;0;0;0;2.218;2.666;0.325;82;;55;5;2.67;26;365;6.84;0;;0.2;0
Beef, round, knuckle, tip side, steak, separable lean and fat, trimmed to 0" fat, choice, raw;133;21.41;0;4.66;73;0;0;0;1.755;2.152;0.277;61;;62;5;2.14;24;378;4.97;0;;0.17;0.2
Beef, round, knuckle, tip side, steak, separable lean and fat, trimmed to 0" fat, select, cooked, grilled;160;29.24;0;3.91;66.28;0;0;0;1.267;1.385;0.255;78;;52;5;2.98;27;365;8.06;0;;0.19;0
Beef, round, outside round, bottom round, steak, separable lean and fat, trimmed to 0" fat, all grades, cooked, grilled;182;27.52;0;7.1;64.28;0;0;0;2.541;3.174;0.321;77;;58;5;2.99;25;363;5.1;0;;0.1;0
Beef, round, outside round, bottom round, steak, separable lean and fat, trimmed to 0" fat, all grades, raw;142;21.59;0;5.53;72.19;0;0;0;2;2.503;0.309;61;;62;5;2.53;24;345;3.94;0;;0.08;0
Beef, round, outside round, bottom round, steak, separable lean and fat, trimmed to 0" fat, choice, cooked, grilled;191;27.22;0;8.3;63.35;0;0;0;2.954;3.759;0.338;78;;57;5;2.92;25;361;4.81;0;;0.1;0
Beef, round, outside round, bottom round, steak, separable lean and fat, trimmed to 0" fat, choice, raw;150;21.24;0;6.59;71.51;0;0;0;2.301;2.94;0.309;61;;63;5;2.34;24;338;3.76;0;;0.08;0
Beef, round, outside round, bottom round, steak, separable lean and fat, trimmed to 0" fat, select, cooked, grilled;166;28.01;0;5.17;65.76;0;0;0;1.716;2.006;0.286;75;;60;5;3.12;26;368;5.68;0;;0.1;0
Beef, round, outside round, bottom round, steak, separable lean and fat, trimmed to 0" fat, select, raw;129;22.15;0;3.83;73.28;0;0;0;1.4;1.63;0.309;61;;62;5;2.91;24;360;4.31;0;;0.07;0
Beef, round, tip round, roast, separable lean and fat, trimmed to 0" fat, all grades, cooked, roasted;188;26.79;0;8.21;64.67;0;0;0;3.007;3.405;0.305;78;;35;6;2.18;17;217;4.49;0;0.2;0.38;1.3
Beef, round, tip round, roast, separable lean and fat, trimmed to 0" fat, all grades, raw;151;20.48;0;7.01;72.01;0;0;0;2.778;3.011;0.276;62;;55;19;1.69;22;318;3.72;0;;0.3;1.2
Beef, round, tip round, roast, separable lean and fat, trimmed to 0" fat, choice, cooked, roasted;196;27.01;0;8.9;63.8;0;0;0;3.257;3.689;0.33;80;;35;6;2.22;17;216;4.44;0;;0.39;1.4
Beef, round, tip round, roast, separable lean and fat, trimmed to 0" fat, choice, raw;156;20.16;0;7.73;71.4;0;0;0;3.066;3.324;0.305;63;;51;15;1.78;21;309;3.68;0;;0.3;1.2
Beef, round, tip round, roast, separable lean and fat, trimmed to 0" fat, select, cooked, roasted;181;26.57;0;7.53;65.54;0;0;0;2.756;3.121;0.28;76;;35;7;2.15;18;218;4.53;0;;0.37;1.3
Beef, round, tip round, roast, separable lean and fat, trimmed to 0" fat, select, raw;145;20.8;0;6.28;72.62;0;0;0;2.489;2.699;0.247;61;;58;23;1.59;22;327;3.75;0;;0.29;1.2
Beef, round, tip round, roast, separable lean and fat, trimmed to 1/8" fat, all grades, cooked, roasted;219;27.45;0;11.34;61.56;0;0;0;4.24;4.68;0.44;82;;63;6;2.81;26;367;6.67;0;0.2;0.17;1.5
Beef, round, tip round, roast, separable lean and fat, trimmed to 1/8" fat, choice, cooked, roasted;228;27.27;0;12.34;60.92;0;0;0;4.63;5.11;0.48;82;;63;6;2.79;25;365;6.62;0;0.2;0.18;1.5
Beef, round, tip round, roast, separable lean and fat, trimmed to 1/8" fat, select, cooked, roasted;210;27.63;0;10.24;62.31;0;0;0;3.81;4.22;0.4;82;;64;6;2.83;26;370;6.73;0;0.2;0.14;1.4
Beef, round, tip round, roast, separable lean only, trimmed to 0" fat, all grades, cooked, roasted;174;27.53;0;6.2;66.75;0;0;0;2.209;2.537;0.247;74;;36;6;2.3;18;226;4.73;0;0.1;0.35;1.3
Beef, round, tip round, roast, separable lean only, trimmed to 0" fat, all grades, raw;126;21.07;0;3.95;74.48;0;0;0;1.376;1.641;0.201;57;;54;18;1.77;22;323;3.89;0;;0.27;1.1
Beef, round, tip round, roast, separable lean only, trimmed to 0" fat, choice, cooked, roasted;176;27.68;0;6.42;65.62;0;0;0;2.288;2.626;0.236;76;;36;6;2.43;19;225;4.81;0;;0.37;1.3
Beef, round, tip round, roast, separable lean only, trimmed to 0" fat, choice, raw;130;20.76;0;4.55;73.98;0;0;0;1.556;1.855;0.227;58;;52;18;1.92;23;318;3.87;0;;0.28;1.1
Beef, round, tip round, roast, separable lean only, trimmed to 0" fat, select, cooked, roasted;149;27.37;0;4.38;67.88;0;0;0;1.563;1.794;0.161;71;;36;6;2.26;18;230;4.75;0;;0.34;1.2
Beef, round, tip round, roast, separable lean only, trimmed to 0" fat, select, raw;122;21.38;0;3.35;74.99;0;0;0;1.147;1.367;0.168;55;;58;20;1.78;23;337;4.13;0;;0.27;1.1
Beef, round, tip round, separable lean and fat, trimmed to 1/8" fat, all grades, raw;189;19.6;0;11.67;66.1;;0;0;4.6;5;0.46;65;;58;5;2;22;329;4.41;0;;;
Beef, round, tip round, separable lean and fat, trimmed to 1/8" fat, choice, raw;199;19.48;0;12.83;65.43;0;0;0;5.04;5.49;0.51;65;;58;5;1.99;21;326;4.37;0;;;
Beef, round, tip round, separable lean and fat, trimmed to 1/8" fat, select, raw;178;19.74;0;10.39;66.86;0;0;0;4.1;4.45;0.41;64;;58;5;2.02;22;332;4.45;0;;;
Beef, round, top round roast, boneless, separable lean and fat, trimmed to 0" fat, all grades, cooked, roasted;160;29.9;0;4.49;64.56;0;0;0;1.671;1.918;0.301;77;;67;16;2.88;15;384;4.54;0;0;0.28;1.9
Beef, round, top round roast, boneless, separable lean and fat, trimmed to 0" fat, all grades, raw;125;23.45;0;3.5;72.51;0;0;0;1.353;1.554;0.244;62;;54;13;2.33;12;311;3.67;0;0;0.23;1.5
Beef, round, top round roast, boneless, separable lean and fat, trimmed to 0" fat, choice, cooked, roasted;163;30.08;0;4.79;63.99;0;0;0;1.837;2.158;0.312;76;;69;16;2.9;15;378;4.63;0;0;0.3;1.6
Beef, round, top round roast, boneless, separable lean and fat, trimmed to 0" fat, choice, raw;128;23.46;0;3.81;72.24;0;0;0;1.488;1.748;0.253;62;;56;13;2.35;12;306;3.75;0;0;0.24;1.5
Beef, round, top round roast, boneless, separable lean and fat, trimmed to 0" fat, select, cooked, roasted;157;30.97;0;3.72;65.14;0;0;0;1.421;1.558;0.285;78;;67;17;2.88;15;387;4.34;0;0;0.26;1.9
Beef, round, top round roast, boneless, separable lean and fat, trimmed to 0" fat, select, raw;121;23.44;0;3.04;72.93;0;0;0;1.151;1.262;0.231;63;;54;13;2.34;12;313;3.52;0;0;0.21;1.5
Beef, round, top round roast, boneless, separable lean only, trimmed to 0" fat, all grades, cooked, roasted;162;30.09;0;3.77;64.96;0;0;0;1.383;1.594;0.275;77;;67;16;2.89;15;387;4.57;0;0;0.28;1.9
Beef, round, top round roast, boneless, separable lean only, trimmed to 0" fat, all grades, raw;121;23.59;0;2.94;72.96;0;0;0;1.12;1.292;0.223;62;;54;13;2.34;12;313;3.7;0;0;0.23;1.5
Beef, round, top round roast, boneless, separable lean only, trimmed to 0" fat, choice, cooked, roasted;158;30.24;0.06;4.11;64.37;0;0;0;1.547;1.832;0.286;76;;69;16;2.91;15;381;4.67;0;0;0.3;1.9
Beef, round, top round roast, boneless, separable lean only, trimmed to 0" fat, choice, raw;124;23.59;0;3.26;72.66;0;0;0;1.253;1.484;0.232;61;;56;13;2.35;12;309;3.78;0;0;0.24;1.6
Beef, round, top round roast, boneless, separable lean only, trimmed to 0" fat, select, cooked, roasted;150;29.81;0;3.37;65.87;0;0;0;1.136;1.238;0.26;78;;67;17;2.89;15;390;4.37;0;0;0.26;1.9
Beef, round, top round roast, boneless, separable lean only, trimmed to 0" fat, select, raw;116;23.59;0;2.45;73.4;0;0;0;0.92;1.003;0.21;63;;55;13;2.34;12;316;3.54;0;0;0.21;1.5
Beef, round, top round steak, boneless, separable lean and fat, trimmed to 0" fat, all grades, cooked, grilled;167;29.96;0;4.28;64.68;0;0;0;1.788;2.056;0.331;86;;75;18;3.24;17;433;5.12;0;0;0.32;1.4
Beef, round, top round steak, boneless, separable lean and fat, trimmed to 0" fat, all grades, raw;124;23.49;0;3.34;72.64;0;0;0;1.287;1.481;0.238;62;;54;13;2.33;12;312;3.68;0;0;0.23;1.5
Beef, round, top round steak, boneless, separable lean and fat, trimmed to 0" fat, choice, cooked, grilled;170;30.12;0;4.62;64.09;0;0;0;1.769;2.084;0.307;86;;78;18;3.26;17;426;5.22;0;0;0.34;1.5
Beef, round, top round steak, boneless, separable lean and fat, trimmed to 0" fat, choice, raw;127;23.49;0;3.66;72.35;0;0;0;1.424;1.678;0.247;62;;56;13;2.35;12;307;3.76;0;0;0.24;1.5
Beef, round, top round steak, boneless, separable lean and fat, trimmed to 0" fat, select, cooked, grilled;162;29.7;0;3.85;65.58;0;0;0;1.502;1.646;0.312;88;;76;19;3.25;16;436;4.89;0;0;0.29;1.4
Beef, round, top round steak, boneless, separable lean and fat, trimmed to 0" fat, select, raw;120;23.49;0;2.85;73.08;0;0;0;1.082;1.185;0.225;63;;54;13;2.34;12;314;3.52;0;0;0.21;1.5
Beef, round, top round steak, boneless, separable lean only, trimmed to 0" fat, all grades, cooked, grilled;162;30.09;0;3.77;64.28;0;0;0;1.556;1.794;0.31;86;;75;18;3.25;17;435;5.15;0;0;0.32;1.5
Beef, round, top round steak, boneless, separable lean only, trimmed to 0" fat, all grades, raw;121;23.59;0;2.94;72.96;0;0;0;1.12;1.292;0.223;62;;54;13;2.34;12;313;3.7;0;0;0.23;1.5
Beef, round, top round steak, boneless, separable lean only, trimmed to 0" fat, choice, cooked, grilled;166;30.24;0;4.11;64.37;0;0;0;1.562;1.85;0.289;85;;78;18;3.27;17;429;5.25;0;0;0.34;2.1
Beef, round, top round steak, boneless, separable lean only, trimmed to 0" fat, choice, raw;124;23.59;0;3.26;72.66;0;0;0;1.253;1.484;0.232;61;;56;13;2.35;12;309;3.78;0;0;0.24;1.5
Beef, round, top round steak, boneless, separable lean only, trimmed to 0" fat, select, cooked, grilled;158;29.81;0;3.37;65.87;0;0;0;1.278;1.393;0.292;88;;76;19;3.26;17;438;4.92;0;0;0.3;1.4
Beef, round, top round steak, boneless, separable lean only, trimmed to 0" fat, select, raw;116;23.59;0;2.45;73.4;0;0;0;0.92;1.003;0.21;63;;55;13;2.34;12;316;3.54;0;0;0.21;1.5
Beef, round, top round steak, separable lean and fat, trimmed to 1/8" fat, all grades, cooked, broiled;204;30.67;0;9;59.59;0;0;0;3.415;3.837;0.367;90;;41;7;2.53;20;252;5.2;0;0.1;0.43;1.5
Beef, round, top round, separable lean and fat, trimmed to 0" fat, all grades, cooked, braised;209;35.62;0;6.31;57.9;0;0;0;2.25;2.51;0.27;90;;45;4;3.27;25;330;4.5;0;0.1;0.15;1.6
Beef, round, top round, separable lean and fat, trimmed to 0" fat, choice, cooked, braised;216;35.62;0;7.09;57.31;0;0;0;2.52;2.82;0.31;90;;45;4;3.27;25;330;4.5;0;;;
Beef, round, top round, separable lean and fat, trimmed to 0" fat, select, cooked, braised;200;35.62;0;5.33;58.49;0;0;0;1.92;2.13;0.23;90;;45;4;3.27;25;330;4.5;0;;;
Beef, round, top round, separable lean and fat, trimmed to 1/8" fat, all grades, cooked, braised;238;34.34;0;10.13;54.68;0;0;0;3.78;4.15;0.42;90;;45;5;3.16;24;319;4.34;0;0.2;0.17;1.7
Beef, round, top round, separable lean and fat, trimmed to 1/8" fat, choice, cooked, braised;250;34.09;0;11.61;53.83;0;0;0;4.33;4.76;0.48;90;;45;5;3.14;24;317;4.31;0;;;
Beef, round, top round, separable lean and fat, trimmed to 1/8" fat, choice, cooked, pan-fried;266;32.99;0;13.83;52.36;0;0;0;4.64;5.18;1.72;97;;68;6;2.97;33;480;4.35;0;0.2;0.18;1.8
Beef, round, top round, separable lean and fat, trimmed to 1/8" fat, prime, raw;173;22.24;0;8.67;68.73;0;0;0;3.3;3.59;0.38;59;;51;3;2.04;24;371;2.8;0;;;
Beef, round, top round, separable lean and fat, trimmed to 1/8" fat, select, cooked, braised;225;34.6;0;8.54;55.63;0;0;0;3.2;3.51;0.35;90;;45;4;3.18;25;321;4.37;0;;;
Beef, round, top round, separable lean only, trimmed to 0" fat, choice, cooked, braised;207;36.12;0;5.8;58.1;0;0;0;1.99;2.25;0.26;90;;45;4;3.32;26;334;4.56;0;;;
Beef, round, top round, separable lean only, trimmed to 0" fat, select, cooked, braised;190;36.12;0;4;59.3;0;0;0;1.37;1.55;0.18;90;;45;4;3.32;26;334;4.56;0;;;
Beef, round, top round, separable lean only, trimmed to 1/8" fat, choice, cooked, pan-fried;228;33.93;2.03;8.33;54.18;0;0;0;2.399;3.031;1.523;102;;65;6;3.4;35;484;4.58;0;0.1;0.17;1.7
Beef, round, top round, steak, separable lean and fat, trimmed to 1/8" fat, all grades, raw;166;22.06;0;7.93;69.04;0;0;0;3.123;3.428;0.303;69;;60;21;1.85;24;349;4.08;0;;0.33;1.3
Beef, round, top round, steak, separable lean and fat, trimmed to 1/8" fat, choice, cooked, broiled;224;30.7;0;10.27;58.46;0;0;0;3.898;4.379;0.396;92;;40;7;2.54;20;248;5.09;0;;0.44;1.6
Beef, round, top round, steak, separable lean and fat, trimmed to 1/8" fat, choice, raw;168;21.94;0;8.19;68.8;0;0;0;3.224;3.538;0.313;69;;57;17;1.97;24;341;4.06;0;;0.33;1.3
Beef, round, top round, steak, separable lean and fat, trimmed to 1/8" fat, prime, cooked, broiled;225;31.27;0;10.1;59.51;0;0;0;3.61;4.01;0.46;84;;61;6;2.84;30;436;5.49;0;;;
Beef, round, top round, steak, separable lean and fat, trimmed to 1/8" fat, select, cooked, broiled;201;30.63;0;7.73;60.72;0;0;0;2.933;3.296;0.298;87;;41;8;2.52;21;256;5.31;0;;0.42;1.5
Beef, round, top round, steak, separable lean and fat, trimmed to 1/8" fat, select, raw;164;22.18;0;7.68;69.29;0;0;0;3.023;3.317;0.293;68;;63;25;1.74;24;357;4.1;0;;0.3;1.2
Beef, round, top round, steak, separable lean only, trimmed to 1/8" fat, all grades, cooked, broiled;185;31.82;0;5.45;61.96;0;0;0;1.878;2.278;0.239;84;;42;7;2.7;21;264;5.54;0;0.1;0.49;17.5
Beef, round, top round, steak, separable lean only, trimmed to 1/8" fat, all grades, raw;135;22.91;0;4.09;75.02;0;0;0;1.399;1.721;0.175;55;;61;20;1.99;25;362;4.36;0;;0.27;1.1
Beef, round, top round, steak, separable lean only, trimmed to 1/8" fat, choice, cooked, broiled;193;32.04;0;6.25;61.13;0;0;0;2.154;2.613;0.252;86;;42;7;2.84;22;263;5.62;0;;0.41;1.5
Beef, round, top round, steak, separable lean only, trimmed to 1/8" fat, choice, raw;140;22.69;0;4.78;71.44;0;0;0;1.637;2.014;0.219;63;;57;20;2.12;25;352;4.29;0;0.1;0.3;1.2
Beef, round, top round, steak, separable lean only, trimmed to 1/8" fat, select, cooked, broiled;177;31.61;0;4.65;62.79;0;0;0;1.602;1.944;0.188;82;;43;7;2.66;22;270;5.57;0;;0.34;1.2
Beef, round, top round, steak, separable lean only, trimmed to 1/8" fat, select, raw;129;23.13;0;3.37;72.63;0;0;0;1.154;1.42;0.145;61;;64;22;1.97;25;373;4.57;0;;0.29;1.2
Beef, sandwich steaks, flaked, chopped, formed and thinly sliced, raw;309;16.5;0;27;56;0;0;0;11.538;11.038;0.488;71;;68;12;1.86;16;233;3.63;0;0.4;0.21;1.7
Beef, shank crosscuts, separable lean only, trimmed to 1/4" fat, choice, cooked, simmered;201;33.68;0;6.36;58.21;;0;;2.29;2.86;0.21;78;;64;32;3.86;30;447;10.49;0;;;
Beef, shank crosscuts, separable lean only, trimmed to 1/4" fat, choice, raw;128;21.75;0;3.85;73.03;;0;;1.28;1.76;0.15;39;;63;20;2.32;14;387;6.94;0;;;
Beef, short loin, porterhouse steak, separable lean and fat, trimmed to 0" fat, USDA choice, cooked, broiled;283;23.61;0;20.15;53.95;0;0;0;7.43;9.275;0.676;69;;65;7;2.96;22;278;4.59;0;;0.18;
Beef, short loin, porterhouse steak, separable lean and fat, trimmed to 0" fat, USDA select, cooked, broiled;267;24.47;0;17.98;55.69;0;0;0;7.04;7.739;0.711;64;;65;7;2.91;22;330;4.51;0;;0.19;
Beef, short loin, porterhouse steak, separable lean and fat, trimmed to 0" fat, all grades, cooked, broiled;276;23.96;0;19.27;54.66;0;0;0;7.271;8.65;0.69;67;;65;7;2.94;22;299;4.56;0;;0.18;
Beef, short loin, porterhouse steak, separable lean and fat, trimmed to 1/8" fat, all grades, cooked, grilled;276;25.4;0;18.57;55.6;0;0;0;7.481;8.287;0.822;83;;64;19;3;20;257;4.13;0;0.1;0.24;1.6
Beef, short loin, porterhouse steak, separable lean and fat, trimmed to 1/8" fat, all grades, raw;214;20.49;0;14.06;64.67;0;0;0;5.981;6.549;0.659;61;;48;19;1.98;10;243;3.15;0;0.1;0.24;1.5
Beef, short loin, porterhouse steak, separable lean and fat, trimmed to 1/8" fat, choice, cooked, grilled;284;24.85;0;19.78;54.76;0;0;0;7.905;8.832;0.878;85;;63;19;2.95;20;255;4.09;0;0.1;0.34;1.9
Beef, short loin, porterhouse steak, separable lean and fat, trimmed to 1/8" fat, choice, raw;218;20.36;0;14.58;64.12;0;0;0;6.171;6.836;0.689;61;;52;19;1.91;10;246;3.19;0;0.1;0.23;1.5
Beef, short loin, porterhouse steak, separable lean and fat, trimmed to 1/8" fat, select, cooked, grilled;263;26.21;0;16.75;56.87;0;0;0;6.843;7.469;0.737;79;;63;20;3.2;20;259;4.26;0;0.1;0.21;1.6
Beef, short loin, porterhouse steak, separable lean and fat, trimmed to 1/8" fat, select, raw;208;20.69;0;13.27;65.49;0;0;0;5.696;6.119;0.613;60;;42;19;2.13;10;235;3.09;0;0.1;0.2;1.5
Beef, short loin, porterhouse steak, separable lean only,  trimmed to 1/8" fat, all grades, cooked, grilled;213;28.16;0;10.32;61.05;0;0;0;4.026;4.516;0.513;82;;68;19;3.22;23;291;4.67;0;0.1;0.24;1.5
Beef, short loin, porterhouse steak, separable lean only, trimmed to 0" fat, all grades, cooked, broiled;212;26.07;0;11.18;60.38;0;0;0;3.912;5.192;0.379;62;;69;6;3.24;25;328;5.06;0;;0.14;
Beef, short loin, porterhouse steak, separable lean only, trimmed to 0" fat, choice, cooked, broiled;224;25.51;0;12.8;59.13;0;0;0;4.345;6.175;0.385;91;;69;6;3.24;25;301;5.06;0;;0.14;
Beef, short loin, porterhouse steak, separable lean only, trimmed to 0" fat, select, cooked, broiled;194;26.89;0;8.81;62.19;0;0;0;3.28;3.76;0.37;84;;69;6;3.24;25;367;5.06;0;;0.14;
Beef, short loin, porterhouse steak, separable lean only, trimmed to 1/8" fat, all grades, raw;155;22.32;0;6.6;70.32;0;0;0;2.557;2.84;0.353;58;;51;18;2.07;11;274;3.58;0;0.1;0.26;1.3
Beef, short loin, porterhouse steak, separable lean only, trimmed to 1/8" fat, choice, cooked, grilled;221;27.65;0;11.36;60.31;0;0;0;4.407;5.034;0.569;85;;67;19;3.16;23;290;4.65;0;0.1;0.14;1.5
Beef, short loin, porterhouse steak, separable lean only, trimmed to 1/8" fat, choice, raw;161;22.13;0;7.39;69.56;0;0;0;2.894;3.3;0.399;59;;56;18;1.98;11;276;3.61;0;0.1;0.13;1.3
Beef, short loin, porterhouse steak, separable lean only, trimmed to 1/8" fat, select, cooked, grilled;203;28.92;0;8.76;62.16;0;0;0;3.454;3.738;0.429;78;;67;20;3.44;23;292;4.8;0;0.1;0.14;
Beef, short loin, porterhouse steak, separable lean only, trimmed to 1/8" fat, select, raw;145;22.61;0;5.41;71.46;0;0;0;2.051;2.15;0.285;57;;43;19;2.26;11;266;3.52;0;0;0.13;1.2
Beef, short loin, t-bone steak, bone-in, separable lean only, trimmed to 1/8" fat, all grades, cooked, grilled;212;27.86;0;10.37;61.15;0;0;0;4.219;4.609;0.542;82;;67;18;3.57;21;290;4.61;0;0.1;0.23;1.5
Beef, short loin, t-bone steak, bone-in, separable lean only, trimmed to 1/8" fat, all grades, raw;153;22.22;0;6.5;70.73;0;0;0;2.53;2.767;0.344;59;;42;21;1.66;11;267;3.88;0;0.1;0.26;1.2
Beef, short loin, t-bone steak, bone-in, separable lean only, trimmed to 1/8" fat, choice, cooked, grilled;217;27.48;0;11.05;60.6;0;0;0;4.6;5.159;0.583;81;;68;19;3.57;20;280;4.69;0;0.1;0.14;1.5
Beef, short loin, t-bone steak, bone-in, separable lean only, trimmed to 1/8" fat, choice, raw;160;22.1;0;7.27;69.97;0;0;0;2.782;3.091;0.374;59;;35;21;1.65;11;263;3.86;0;0.1;0.28;1.3
Beef, short loin, t-bone steak, bone-in, separable lean only, trimmed to 1/8" fat, select, cooked, grilled;206;28.45;0;9.35;61.98;0;0;0;3.648;3.785;0.48;83;;66;18;3.65;24;304;4.47;0;0.1;0.24;1.5
Beef, short loin, t-bone steak, bone-in, separable lean only, trimmed to 1/8" fat, select, raw;144;22.41;0;5.34;71.86;0;0;0;2.152;2.282;0.298;59;;57;23;1.77;12;284;4.01;0;0;0.23;1.2
Beef, short loin, t-bone steak, separable lean and fat, trimmed to 0" fat, USDA choice, cooked, broiled;258;24.05;0;17.26;56.97;0;0;0;6.449;7.896;0.615;61;;67;5;3.33;24;300;4.64;0;;0.18;
Beef, short loin, t-bone steak, separable lean and fat, trimmed to 0" fat, USDA select, cooked, broiled;230;24.38;0;14;58.97;0;0;0;5.527;6.197;0.62;59;;68;5;3.38;24;305;4.72;0;;0.17;
Beef, short loin, t-bone steak, separable lean and fat, trimmed to 0" fat, all grades, cooked, broiled;247;24.18;0;15.93;57.78;0;0;0;6.074;7.205;0.617;60;;67;5;3.35;24;302;4.67;0;;0.18;
Beef, short loin, t-bone steak, separable lean and fat, trimmed to 1/8" fat, all grades, cooked, grilled;289;24.6;0;20.36;54.5;0;0;0;8.356;9.174;0.91;83;;62;19;3.24;18;248;3.96;0;0.1;0.23;
Beef, short loin, t-bone steak, separable lean and fat, trimmed to 1/8" fat, all grades, raw;223;20.11;0;15.18;64.06;0;0;0;6.495;7.07;0.698;62;;40;21;1.64;10;232;3.32;0;0.1;0.22;1.6
Beef, short loin, t-bone steak, separable lean and fat, trimmed to 1/8" fat, choice, cooked, grilled;294;24.21;0;21.13;53.91;0;0;0;8.722;9.674;0.948;82;;63;19;3.24;17;240;4.02;0;0.1;0.25;1.6
Beef, short loin, t-bone steak, separable lean and fat, trimmed to 1/8" fat, choice, raw;228;20;0;15.83;63.43;0;0;0;6.684;7.312;0.72;62;;35;21;1.64;10;229;3.31;0;0.1;0.27;1.6
Beef, short loin, t-bone steak, separable lean and fat, trimmed to 1/8" fat, select, cooked, grilled;281;25.18;0;19.22;55.38;0;0;0;7.806;8.425;0.853;84;;62;18;3.32;21;261;3.86;0;0.1;0.21;1.6
Beef, short loin, t-bone steak, separable lean and fat, trimmed to 1/8" fat, select, raw;215;20.28;0;14.19;65;0;0;0;6.211;6.707;0.663;62;;52;23;1.73;10;246;3.43;0;0.1;0.2;1.3
Beef, short loin, t-bone steak, separable lean only, trimmed to 0" fat, choice, cooked, broiled;198;25.98;0;9.61;62.5;0;0;0;3.27;4.645;0.32;83;;71;4;3.66;26;327;5.11;0;;0.14;
Beef, short loin, t-bone steak, separable lean only, trimmed to 0" fat, select, cooked, broiled;177;26;0;7.36;63.73;0;0;0;2.82;3.34;0.38;80;;71;4;3.66;26;327;5.11;0;;0.14;
Beef, short loin, top loin steak, separable lean only, trimmed to 1/8" fat, all grades, raw;138;22.93;0;5.15;71.49;0;0;0;1.905;2.073;0.223;53;;57;25;1.64;24;354;4.1;0;;0.3;1.2
Beef, short loin, top loin, separable lean and fat, trimmed to 1/8" fat, prime, cooked, broiled;310;25.92;0;22.12;51.34;0;0;0;8.91;9.39;0.8;79;;64;9;2.26;24;354;4.65;0;;;
Beef, short loin, top loin, steak, separable lean and fat, trimmed to 1/8" fat, all grades, raw;228;20.61;0;15.49;63.43;0;0;0;6.251;6.633;0.589;81;;52;24;1.47;21;313;3.53;0;;0.39;1.5
Beef, short loin, top loin, steak, separable lean and fat, trimmed to 1/8" fat, choice, cooked, grilled;278;26.16;0;18.45;54.99;0;0;0;7.264;7.688;0.683;97;;52;17;1.75;21;316;4.65;0;0.3;0.48;1.6
Beef, short loin, top loin, steak, separable lean and fat, trimmed to 1/8" fat, prime, raw;281;19;0;22.17;58.42;0;0;0;9.08;9.78;0.8;67;;53;6;1.58;18;295;3.14;0;;;
Beef, short loin, top loin, steak, separable lean only, trimmed to 1/8" fat, all grades, cooked, broiled;189;29.3;0;7.09;63.32;0;0;0;2.7;2.831;0.272;81;;61;19;1.85;25;372;5.41;0;0.1;0.39;1.4
Beef, short loin, top loin, steak, separable lean only, trimmed to 1/8" fat, choice, cooked, broiled;201;29.16;0;8.45;61.99;0;0;0;3.217;3.373;0.302;84;;60;16;1.97;25;362;5.47;0;;0.41;1.4
Beef, short loin, top loin, steak, separable lean only, trimmed to 1/8" fat, choice, raw;155;22.78;0;6.43;70.3;0;0;0;2.378;2.588;0.278;66;;58;29;1.66;24;348;4.22;0;;0.41;1.6
Beef, short loin, top loin, steak, separable lean only, trimmed to 1/8" fat, select, cooked, grilled;177;29.44;0;5.73;64.65;0;0;0;2.183;2.288;0.205;78;;62;21;1.81;25;386;5.38;0;;0.38;1.3
Beef, short loin, top loin, steak, separable lean only, trimmed to 1/8" fat, select, raw;133;23.07;0;3.88;72.68;0;0;0;1.432;1.559;0.168;40;;57;23;1.63;24;361;4.05;0;;0.29;1.2
Beef, shoulder pot roast or steak, boneless, separable lean and fat, trimmed to 0" fat, all grades, raw;130;21.39;0;4.97;72.58;0;0;0;2.033;2.497;0.326;66;;72;12;2.62;25;395;6.78;0;0;0.18;1.5
Beef, shoulder pot roast or steak, boneless, separable lean and fat, trimmed to 0" fat, choice, raw;133;21.17;0.07;5.33;72.3;0;0;0;2.124;2.648;0.329;64;;74;12;2.66;24;403;6.72;0;0;0.19;1.5
Beef, shoulder pot roast or steak, boneless, separable lean and fat, trimmed to 0" fat, select, raw;127;21.72;0;4.44;73.01;0;0;0;1.897;2.271;0.32;68;;70;12;2.56;26;383;6.88;0;0;0.16;1.5
Beef, shoulder pot roast or steak, boneless, separable lean only, trimmed to 0" fat, all grades, raw;123;21.64;0;4.09;73.17;0;0;0;1.653;2.086;0.296;65;;73;12;2.64;25;399;6.86;0;0;0.18;1.5
Beef, shoulder pot roast or steak, boneless, separable lean only, trimmed to 0" fat, choice, raw;125;21.45;0.11;4.35;72.95;0;0;0;1.709;2.199;0.297;64;;74;12;2.69;25;408;6.81;0;0;0.2;1.5
Beef, shoulder pot roast or steak, boneless, separable lean only, trimmed to 0" fat, select, raw;121;21.93;0;3.7;73.51;0;0;0;1.53;1.85;0.28;68;;71;12;2.57;26;386;6.95;0;0;0.16;1.5
Beef, shoulder pot roast, boneless, separable lean and fat, trimmed to 0" fat, all grades, cooked, braised;204;31.03;0;8.92;59.76;0;0;0;3.112;3.887;0.513;98;;61;13;3.53;25;352;9.24;0;0.1;0.11;1.6
Beef, shoulder pot roast, boneless, separable lean and fat, trimmed to 0" fat, choice, cooked, braised;207;30.93;0;9.25;59.49;0;0;0;3.264;4.203;0.502;98;;60;13;3.7;24;353;9.22;0;0.1;0.13;1.6
Beef, shoulder pot roast, boneless, separable lean and fat, trimmed to 0" fat, select, cooked, braised;200;31.18;0;8.41;60.15;0;0;0;2.884;3.414;0.528;98;;62;13;3.29;26;352;9.28;0;0.1;0.08;1.6
Beef, shoulder pot roast, boneless, separable lean only, trimmed to 0" fat, all grades, cooked, braised;196;31.48;0;7.78;60.41;0;0;0;2.596;3.346;0.474;98;;61;13;3.6;25;359;9.44;0;0.1;0.11;1.6
Beef, shoulder pot roast, boneless, separable lean only, trimmed to 0" fat, choice, cooked, braised;200;31.32;0;8.3;60.05;0;0;0;2.835;3.757;0.47;97;;60;13;3.76;25;358;9.39;0;0.1;0.13;1.6
Beef, shoulder pot roast, boneless, separable lean only, trimmed to 0" fat, select, cooked, braised;190;31.71;0;7.02;60.96;0;0;0;2.239;2.731;0.48;99;;63;13;3.36;27;360;9.53;0;0.1;0.08;1.6
Beef, shoulder steak, boneless, separable lean and fat, trimmed to 0" fat, all grades, cooked, grilled;182;28.29;0;6.8;64.02;0;0;0;2.911;3.503;0.409;81;;67;12;2.9;25;366;8.04;0;0.1;0.1;1.6
Beef, shoulder steak, boneless, separable lean and fat, trimmed to 0" fat, choice, cooked, grilled;186;28.22;0;7.25;63.61;0;0;0;3.09;3.785;0.453;81;;67;12;2.9;26;367;7.89;0;0.1;0.11;1.6
Beef, shoulder steak, boneless, separable lean and fat, trimmed to 0" fat, select, cooked, grilled;177;28.41;0;6.14;64.65;0;0;0;2.642;3.081;0.343;83;;67;12;2.89;24;366;8.27;0;0.1;0.07;1.6
Beef, shoulder steak, boneless, separable lean only, trimmed to 0" fat, all grades, cooked, grilled;175;28.6;0;5.82;64.62;0;0;0;2.43;2.98;0.36;82;;68;12;2.94;26;372;8.19;0;0.1;0.1;1.6
Beef, shoulder steak, boneless, separable lean only, trimmed to 0" fat, choice, cooked, grilled;178;28.54;0;6.25;64.21;0;0;0;2.596;3.249;0.407;81;;68;12;2.95;26;372;8.03;0;0.1;0.12;1.6
Beef, shoulder steak, boneless, separable lean only, trimmed to 0" fat, select, cooked, grilled;169;28.71;0;5.17;65.24;0;0;0;2.192;2.603;0.306;83;;68;12;2.94;25;371;8.43;0;0.1;0.07;1.6
Beef, shoulder top blade steak, boneless, separable lean and fat, trimmed to 0" fat, all grades, cooked, grilled;210;27.59;0;11.07;61.04;0;0;0;4.528;5.298;0.58;95;;85;14;3.04;23;379;9.48;0;0.1;0.13;1.6
Beef, shoulder top blade steak, boneless, separable lean and fat, trimmed to 0" fat, all grades, raw;146;20.16;0;7.25;71.89;0;0;0;3.153;3.771;0.415;69;;82;12;2.49;19;335;7.55;0;0.1;0.17;1.5
Beef, shoulder top blade steak, boneless, separable lean and fat, trimmed to 0" fat, choice, cooked, grilled;220;27.51;0;12.26;60.31;0;0;0;4.968;6.036;1.001;92;;84;14;3.11;22;374;9.4;0;0.1;0.14;1.6
Beef, shoulder top blade steak, boneless, separable lean and fat, trimmed to 0" fat, choice, raw;152;20.07;0;7.94;71.12;0;0;0;3.462;4.207;0.43;68;;81;12;2.5;19;336;7.53;0;0.1;0.16;1.5
Beef, shoulder top blade steak, boneless, separable lean and fat, trimmed to 0" fat, select, cooked, grilled;194;27.7;0;9.29;62.15;0;0;0;3.868;4.191;0.604;98;;88;14;3.02;24;388;9.71;0;0.1;0.12;1.6
Beef, shoulder top blade steak, boneless, separable lean and fat, trimmed to 0" fat, select, raw;137;20.28;0;6.21;73.04;0;0;0;2.69;3.118;0.391;71;;86;12;2.49;20;344;7.84;0;0.1;0.2;1.5
Beef, shoulder top blade steak, boneless, separable lean only, trimmed to 0" fat, all grades, cooked, grilled;196;28.15;0;9.23;62.11;0;0;0;3.771;4.509;0.52;95;;87;14;3.14;23;390;9.82;0;0.1;0.14;1.6
Beef, shoulder top blade steak, boneless, separable lean only, trimmed to 0" fat, all grades, raw;139;20.36;0;6.42;72.42;0;0;0;2.73;3.29;0.36;69;;83;12;2.51;20;338;7.63;0;0.1;0.18;1.5
Beef, shoulder top blade steak, boneless, separable lean only, trimmed to 0" fat, choice, cooked, grilled;202;28.28;0;9.83;61.73;0;0;0;3.984;5.018;0.484;93;;85;14;3.23;23;389;9.85;0;0.1;0.14;1.6
Beef, shoulder top blade steak, boneless, separable lean only, trimmed to 0" fat, choice, raw;143;20.35;0;6.88;71.79;0;0;0;2.9;3.57;0.37;68;;82;12;2.52;19;340;7.65;0;0.1;0.17;1.5
Beef, shoulder top blade steak, boneless, separable lean only, trimmed to 0" fat, select, cooked, grilled;187;27.96;0;8.34;62.67;0;0;0;3.451;3.746;0.573;98;;89;14;3.07;24;394;9.88;0;0.1;0.12;1.6
Beef, shoulder top blade steak, boneless, separable lean only, trimmed to 0" fat, select, raw;133;20.39;0;5.73;73.35;0;0;0;2.472;2.88;0.375;71;;87;12;2.51;20;346;7.9;0;0.1;0.2;1.5
Beef, tenderloin, roast, separable lean and fat, trimmed to 1/8" fat, all grades, cooked, roasted;324;23.9;0;24.6;48.37;0;0;0;9.72;10.27;1;85;;57;9;3.11;22;331;4.03;0;;;
Beef, tenderloin, roast, separable lean and fat, trimmed to 1/8" fat, choice, cooked, roasted;331;23.9;0;25.39;47.99;0;0;0;10.02;10.5;0.96;85;;65;9;3.11;26;407;4.03;0;;;
Beef, tenderloin, roast, separable lean and fat, trimmed to 1/8" fat, prime, cooked, roasted;343;24.04;0;26.67;48.28;0;0;0;10.63;11.01;1.03;88;;55;8;3.12;23;336;4.39;0;0.4;0.55;2
Beef, tenderloin, roast, separable lean and fat, trimmed to 1/8" fat, select, cooked, roasted;316;23.9;0;23.7;48.86;0;0;0;9.38;9.92;0.96;85;;57;9;3.11;22;331;4.03;0;;;
Beef, tenderloin, separable lean and fat, trimmed to 1/8" fat, prime, raw;274;18.15;0;21.83;59.52;0;0;0;8.96;9.26;0.87;70;;49;7;2.35;20;304;3.05;0;;;
Beef, tenderloin, steak, separable lean and fat, trimmed to 1/8" fat, all grades, cooked, broiled;267;26.46;0;17.12;56.04;0;0;0;6.743;7.136;0.654;97;;54;19;1.69;22;329;4.76;0;0.3;0.47;1.7
Beef, tenderloin, steak, separable lean and fat, trimmed to 1/8" fat, all grades, raw;247;19.61;0;18.16;61.52;0;0;0;8.41;8.93;0.79;85;;50;23;1.42;20;302;3.41;0;;0.41;1.6
Beef, tenderloin, steak, separable lean and fat, trimmed to 1/8" fat, choice, cooked, broiled;273;26.43;0;17.78;55.53;0;0;0;7.001;7.409;0.658;99;;52;17;1.76;21;318;4.67;0;;0.47;1.7
Beef, tenderloin, steak, separable lean and fat, trimmed to 1/8" fat, choice, raw;246;19.82;0;17.88;61.69;0;0;0;7.214;7.655;0.68;85;;50;25;1.43;20;303;3.5;0;;0.41;1.6
Beef, tenderloin, steak, separable lean and fat, trimmed to 1/8" fat, prime, cooked, broiled;308;25.26;0;22.21;51.84;0;0;0;8.85;9.17;0.86;86;;59;8;3.15;26;368;4.88;0;;;
Beef, tenderloin, steak, separable lean and fat, trimmed to 1/8" fat, select, cooked, broiled;262;26.48;0;16.53;56.5;0;0;0;6.511;6.89;0.612;96;;57;22;1.63;23;340;4.85;0;;0.46;1.7
Beef, tenderloin, steak, separable lean and fat, trimmed to 1/8" fat, select, raw;249;19.37;0;18.46;61.33;0;0;0;7.451;7.906;0.702;86;;50;22;1.42;20;300;3.32;0;;0.41;1.6
Beef, tenderloin, steak, separable lean only, trimmed to 1/8" fat, all grades, cooked, broiled;200;29.04;0;8.39;62.93;0;0;0;3.195;3.35;0.319;82;;60;19;1.84;25;370;5.38;0;0.1;0.4;1.4
Beef, tenderloin, steak, separable lean only, trimmed to 1/8" fat, all grades, raw;153;22.12;0;6.52;70.62;0;0;0;2.412;2.624;0.282;65;;56;24;1.6;23;347;4.01;0;;0.32;1.3
Beef, tenderloin, steak, separable lean only, trimmed to 1/8" fat, choice, cooked, broiled;206;29.01;0;9.1;61.68;0;0;0;3.465;3.633;0.325;85;;59;16;1.95;24;358;5.4;0;;0.41;1.5
Beef, tenderloin, steak, separable lean only, trimmed to 1/8" fat, choice, raw;158;22.17;0;7.07;70.17;0;0;0;2.612;2.842;0.306;66;;57;28;1.63;23;340;4.13;0;;0.33;1.3
Beef, tenderloin, steak, separable lean only, trimmed to 1/8" fat, select, cooked, broiled;194;29.07;0;7.76;62.67;0;0;0;2.953;3.096;0.277;83;;62;21;1.81;25;386;5.37;0;;0.4;1.4
Beef, tenderloin, steak, separable lean only, trimmed to 1/8" fat, select, raw;148;22.06;0;5.93;71.11;0;0;0;2.191;2.384;0.256;64;;55;22;1.6;23;354;3.97;0;;0.31;1.2
Beef, top loin filet, boneless, separable lean and fat, trimmed to 1/8" fat, all grades, cooked, grilled;239;27.4;0.6;14.1;56.8;0;0;0;4.817;6.354;0.476;86;;93;7;3.3;27;376;10.42;0;0.2;;1.6
Beef, top loin filet, boneless, separable lean and fat, trimmed to 1/8" fat, choice, cooked, grilled;253;26.8;0.6;15.9;55.6;0;0;0;5.454;7.142;0.527;85;;91;7;3.23;26;368;10.21;0;0.2;;1.6
Beef, top loin filet, boneless, separable lean and fat, trimmed to 1/8" fat, select, cooked, grilled;219;28.3;0.4;11.6;58.6;0;0;0;3.862;5.171;0.399;87;;86;6;3.52;27;378;10.9;0;0.1;;1.6
Beef, top loin filet, boneless, separable lean only, trimmed to 1/8" fat, all grades, cooked, grilled;195;29.33;0.3;8.54;60.67;0;0;0;2.987;3.628;0.293;86;;63;17;2.06;26;377;5.69;0;0.1;;1.6
Beef, top loin filet, boneless, separable lean only, trimmed to 1/8" fat, choice, cooked, grilled;203;28.99;0.36;9.48;60;0;0;0;3.361;4.011;0.317;85;;62;17;2.04;25;374;5.64;0;0.1;;1.6
Beef, top loin filet, boneless, separable lean only, trimmed to 1/8" fat, select, cooked, grilled;184;29.85;0.2;7.12;61.68;0;0;0;2.425;3.054;0.257;87;;65;22;1.91;27;407;5.67;0;0.1;;1.6
Beef, top loin petite roast, boneless, separable lean and fat, trimmed to 1/8" fat, all grades, cooked, roasted;228;27;1;12.9;58;0;0;0;4.361;5.848;0.486;82;;93;7;3.3;27;376;10.42;0;0.2;;1.6
Beef, top loin petite roast, boneless, separable lean and fat, trimmed to 1/8" fat, choice, cooked, roasted;239;26.8;1.1;14.1;56.9;0;0;0;4.824;6.388;0.506;80;;92;7;3.29;27;375;10.39;0;0.2;;1.6
Beef, top loin petite roast, boneless, separable lean and fat, trimmed to 1/8" fat, select, cooked, roasted;213;27.1;0.9;11.2;59.7;0;0;0;3.666;5.038;0.457;85;;84;6;3.43;26;369;10.65;0;0.1;;1.6
Beef, top loin petite roast, boneless, separable lean only, trimmed to 1/8" fat, all grades, cooked, roasted;195;28.33;0.82;8.76;60.91;0;0;0;3.014;3.862;0.355;81;;62;17;2.02;25;371;5.61;0;0.1;;1.6
Beef, top loin petite roast, boneless, separable lean only, trimmed to 1/8" fat, choice, cooked, roasted;206;28.24;0.88;9.97;59.74;0;0;0;3.498;4.421;0.375;79;;62;17;2.02;25;371;5.6;0;0.1;;1.6
Beef, top loin petite roast, boneless, separable lean only, trimmed to 1/8" fat, select, cooked, roasted;179;28.48;0.74;6.95;62.67;0;0;0;2.29;3.024;0.326;85;;64;22;1.85;26;396;5.52;0;0.1;;1.6
Beef, top loin petite roast/filet, boneless, separable lean and fat, trimmed to 1/8" fat, all grades, raw;187;21.1;0.3;11.3;66.4;0;0;0;3.547;4.801;0.358;69;;89;6;2.66;24;360;7.87;0;0.1;;1.5
Beef, top loin petite roast/filet, boneless, separable lean and fat, trimmed to 1/8" fat, choice, raw;199;20.8;0.6;12.6;65.1;0;0;0;4.043;5.414;0.425;65;;89;6;2.66;24;360;7.87;0;0.1;;1.5
Beef, top loin petite roast/filet, boneless, separable lean and fat, trimmed to 1/8" fat, select, raw;170;21.6;0;9.3;68.4;0;0;0;2.803;3.882;0.259;76;;85;7;2.98;26;369;8.5;0;0.1;;1.5
Beef, top loin petite roast/filet, boneless, separable lean only, trimmed to 1/8" fat, all grades, raw;143;22.61;0;5.84;70.59;0;0;0;2.1;2.545;0.208;69;;60;5;2.17;27;407;5.76;0;0.1;;1.5
Beef, top loin petite roast/filet, boneless, separable lean only, trimmed to 1/8" fat, choice, raw;149;22.5;0.23;6.48;69.79;0;0;0;2.419;2.866;0.257;65;;66;5;2.27;26;402;5.28;0;0.1;;1.5
Beef, top loin petite roast/filet, boneless, separable lean only, trimmed to 1/8" fat, select, raw;135;22.77;0;4.88;71.8;0;0;0;1.621;2.062;0.134;76;;57;5;2.39;25;387;5.76;0;0.1;;1.5
Beef, top sirloin, steak, separable lean and fat, trimmed to 0" fat, all grades, cooked, broiled;212;29.33;0;9.67;60.33;0;0;0;3.754;3.959;0.359;88;;61;22;1.89;25;368;5.33;0;0.2;0.42;1.5
Beef, top sirloin, steak, separable lean and fat, trimmed to 0" fat, choice, cooked, broiled;219;29.02;0;10.54;59.68;0;0;0;4.09;4.314;0.391;89;;58;19;1.96;24;355;5.21;0;;0.43;1.5
Beef, top sirloin, steak, separable lean and fat, trimmed to 0" fat, select, cooked, broiled;206;29.65;0;8.8;60.97;0;0;0;3.417;3.604;0.327;87;;63;24;1.83;26;381;5.44;0;;0.42;1.5
Beef, top sirloin, steak, separable lean and fat, trimmed to 1/8" fat, all grades, cooked, broiled;243;26.96;0;14.23;58.36;0;0;0;5.603;5.93;0.547;92;;56;20;1.73;22;336;4.87;0;0.2;0.44;1.6
Beef, top sirloin, steak, separable lean and fat, trimmed to 1/8" fat, all grades, raw;201;20.3;0;12.71;66.09;0;0;0;5.127;5.44;0.483;75;;52;24;1.48;21;315;3.55;0;;0.36;1.4
Beef, top sirloin, steak, separable lean and fat, trimmed to 1/8" fat, choice, cooked, broiled;257;26.8;0;15.75;56.81;0;0;0;6.202;6.564;0.583;96;;54;18;1.81;22;327;4.81;0;;0.46;1.6
Beef, top sirloin, steak, separable lean and fat, trimmed to 1/8" fat, choice, cooked, pan-fried;313;28.77;0;21.06;49.56;0;0;0;8.18;8.86;1.71;98;;71;12;3.42;28;406;5.55;0;0.3;0.54;1.9
Beef, top sirloin, steak, separable lean and fat, trimmed to 1/8" fat, choice, raw;214;19.92;0;14.28;64.87;0;0;0;5.763;6.115;0.543;78;;51;25;1.46;20;309;3.57;0;;0.37;1.5
Beef, top sirloin, steak, separable lean and fat, trimmed to 1/8" fat, select, cooked, broiled;230;27.12;0;12.71;59.92;0;0;0;5.004;5.296;0.471;89;;57;22;1.66;23;345;4.93;0;;0.43;1.5
Beef, top sirloin, steak, separable lean and fat, trimmed to 1/8" fat, select, raw;189;20.68;0;11.13;67.32;0;0;0;4.491;4.765;0.423;72;;53;24;1.51;21;321;3.54;0;;0.35;1.4
Beef, top sirloin, steak, separable lean only, trimmed to 0" fat, all grades, cooked, broiled;183;30.55;0;5.79;62.98;0;0;0;2.205;2.31;0.213;82;;64;20;1.96;26;393;5.71;0;0.1;0.39;1.4
Beef, top sirloin, steak, separable lean only, trimmed to 0" fat, choice, cooked, broiled;188;30.29;0;6.55;62.38;0;0;0;2.495;2.615;0.241;83;;63;17;2.07;26;380;5.75;0;;0.4;1.4
Beef, top sirloin, steak, separable lean only, trimmed to 0" fat, select, cooked, broiled;177;30.8;0;5.03;63.58;0;0;0;1.915;2.006;0.185;81;;66;22;1.92;27;410;5.7;0;;0.39;1.4
Beef, top sirloin, steak, separable lean only, trimmed to 1/8" fat, all grades, cooked, broiled;178;29.42;0;5.84;64.29;0;0;0;2.224;2.331;0.227;79;;61;19;1.87;25;376;5.46;0;0.1;0.38;1.4
Beef, top sirloin, steak, separable lean only, trimmed to 1/8" fat, all grades, raw;131;22.09;0;4.08;72.91;0;0;0;1.508;1.641;0.19;60;;56;25;1.61;23;349;4.04;0;0.1;0.32;1.3
Beef, top sirloin, steak, separable lean only, trimmed to 1/8" fat, choice, cooked, broiled;187;29.51;0;6.72;63.27;0;0;0;2.56;2.684;0.259;81;;61;17;2.01;25;369;5.58;0;0.1;0.39;1.4
Beef, top sirloin, steak, separable lean only, trimmed to 1/8" fat, choice, raw;135;21.91;0;4.62;72.51;0;0;0;1.709;1.86;0.214;61;;57;28;1.63;23;342;4.14;0;0.1;0.33;1.3
Beef, top sirloin, steak, separable lean only, trimmed to 1/8" fat, select, cooked, broiled;170;29.34;0;4.96;65.47;0;0;0;1.889;1.98;0.196;77;;62;21;1.81;25;386;5.37;0;0.1;0.37;1.3
Beef, top sirloin, steak, separable lean only, trimmed to 1/8" fat, select, raw;127;22.27;0;3.54;73.31;0;0;0;1.307;1.422;0.167;59;;56;22;1.61;23;357;4;0;0;0.28;1.1
Beef, variety meats and by-products, brain, cooked, pan-fried;196;12.57;0;15.83;70.75;;0;;3.74;3.98;2.31;1995;;158;9;2.22;15;354;1.35;3.3;;;
Beef, variety meats and by-products, brain, cooked, simmered;151;11.67;1.48;10.53;74.86;0;0;0;2.394;1.882;1.632;3100;;108;9;2.3;12;244;1.09;10.5;0;1.67;0.1
Beef, variety meats and by-products, brain, raw;143;10.86;1.05;10.3;76.29;0;0;0;2.3;1.89;1.586;3010;;126;43;2.55;13;274;1.02;10.7;;0.99;0
Beef, variety meats and by-products, heart, cooked, simmered;165;28.48;0.15;4.73;65.67;0;0;0;1.404;1.011;0.985;212;;59;5;6.38;21;219;2.87;0;0.1;0.29;0.5
Beef, variety meats and by-products, heart, raw;112;17.72;0.14;3.94;77.11;0;0;0;1.383;1.137;0.546;124;;98;7;4.31;21;287;1.7;2;;0.22;0
Beef, variety meats and by-products, kidneys, cooked, simmered;158;27.27;0;4.65;66.88;0;0;0;1.439;0.96;1.138;716;;94;19;5.8;12;135;2.84;0;1.1;0.08;0
Beef, variety meats and by-products, kidneys, raw;99;17.4;0.29;3.09;77.89;0;0;0;0.868;0.586;0.545;411;;182;13;4.6;17;262;1.92;9.4;1.1;0.22;0
Beef, variety meats and by-products, liver, cooked, braised;191;29.08;5.13;5.26;58.81;0;0;0;2.947;1.124;1.109;396;;79;6;6.54;21;352;5.3;1.9;1.2;0.51;3.3
Beef, variety meats and by-products, liver, cooked, pan-fried;175;26.52;5.16;4.68;62.01;0;0;0;2.53;1.106;1.021;381;;77;6;6.17;22;351;5.23;0.7;1.2;0.46;3.9
Beef, variety meats and by-products, liver, raw;135;20.36;3.89;3.63;70.81;0;0;0;1.233;0.479;0.465;275;;69;5;4.9;18;313;4;1.3;1.2;0.38;3.1
Beef, variety meats and by-products, lungs, cooked, braised;120;20.4;0;3.7;76.4;;0;;1.27;0.95;0.51;277;;101;11;5.4;10;173;1.64;32.7;;;
Beef, variety meats and by-products, lungs, raw;92;16.2;0;2.5;79.38;;0;;0.86;0.64;0.34;242;;198;10;7.95;14;340;1.61;38.5;;;
Beef, variety meats and by-products, mechanically separated beef, raw;276;14.97;0;23.52;59.39;;0;;11.78;8.44;0.76;209;;57;485;5.67;17;277;3.58;0;;;
Beef, variety meats and by-products, pancreas, cooked, braised;271;27.1;0;17.2;55.6;;0;;5.9;5.93;3.2;262;;60;16;2.61;21;246;4.6;20.3;;;
Beef, variety meats and by-products, pancreas, raw;235;15.7;0;18.6;65.2;;0;;6.41;6.44;3.47;205;;67;9;2.22;18;276;2.58;13.7;;;
Beef, variety meats and by-products, spleen, cooked, braised;145;25.1;0;4.2;69.98;;0;;1.39;1.12;0.31;347;;57;12;39.36;19;284;2.79;50.3;;;
Beef, variety meats and by-products, spleen, raw;105;18.3;0;3;77.2;;0;;1;0.78;0.22;263;;85;9;44.55;22;429;2.11;45.5;;;
Beef, variety meats and by-products, suet, raw;854;1.5;0;94;4;0;0;0;52.3;31.52;3.17;68;;7;2;0.17;1;16;0.22;0;;1.5;3.6
Beef, variety meats and by-products, thymus, cooked, braised;319;21.85;0;24.98;52.83;;0;;8.61;8.64;4.66;294;;116;10;1.49;10;433;2.2;30.2;;;
Beef, variety meats and by-products, thymus, raw;236;12.18;0;20.35;67.8;;0;0;7.01;7.05;3.8;223;;96;7;2.1;14;360;2.06;34;;;
Beef, variety meats and by-products, tongue, cooked, simmered;284;19.29;0;22.3;57.87;0;0;0;8.125;10.102;0.746;132;;65;5;2.61;15;184;4.09;1.3;0.4;0.3;1.2
Beef, variety meats and by-products, tongue, raw;224;14.9;3.68;16.09;64.53;;0;0;7;7.24;0.9;87;;69;6;2.95;16;315;2.87;3.1;;;
Beef, variety meats and by-products, tripe, cooked, simmered;94;11.71;1.99;4.05;81.65;0;0;0;1.357;1.604;0.208;157;;68;81;0.66;15;42;1.71;0;;0.14;0
Beef, variety meats and by-products, tripe, raw;85;12.07;0;3.69;84.16;0;0;0;1.291;1.533;0.18;122;;97;69;0.59;13;67;1.42;0;0;0.09;0
Beerwurst, beer salami, pork;238;14.24;2.06;18.8;61.46;;0;;6.28;8.98;2.36;59;;1240;8;0.76;13;253;1.72;0;0.9;;
Beerwurst, beer salami, pork and beef;277;14;3.76;22.53;56.71;0;0.9;0;8.438;10.105;2.08;62;;881;27;1.73;19;244;2.21;0.6;0.9;0.19;1.3
Beerwurst, pork and beef;276;14;4.27;22.53;56.71;0;0.9;0;8.438;10.105;2.08;62;;732;27;1.73;19;244;2.21;0.6;;;1.6
Beet greens, cooked, boiled, drained, with salt;27;2.57;5.46;0.2;89.13;0.6;2.9;;0.031;0.038;0.07;0;;477;114;1.9;68;909;0.5;24.9;0;1.81;484
Beet greens, cooked, boiled, drained, without salt;27;2.57;5.46;0.2;89.13;0.6;2.9;0;0.031;0.038;0.07;0;;241;114;1.9;68;909;0.5;24.9;0;1.81;484
Beet greens, raw;22;2.2;4.33;0.13;91.02;0.5;3.7;0;0.02;0.026;0.046;0;;226;117;2.57;70;762;0.38;30;0;1.5;400
Beets, canned, drained solids;31;0.91;7.21;0.14;90.96;5.51;1.8;0;0.022;0.027;0.049;0;;194;15;1.82;17;148;0.21;4.1;0;0.03;0.2
Beets, canned, no salt added, solids and liquids;28;0.8;6.57;0.07;91.62;5.38;1.2;0;0.011;0.013;0.025;0;;21;13;0.63;16;142;0.23;2.8;0;0.03;0.1
Beets, canned, regular pack, solids and liquids;30;0.73;7.14;0.09;91.3;6.53;1.2;0;0.011;0.013;0.025;0;;143;18;0.73;18;159;0.34;2.8;0;0.03;0.2
Beets, cooked, boiled, drained;44;1.68;9.96;0.18;87.06;7.96;2;0;0.028;0.035;0.064;0;;77;16;0.79;23;305;0.35;3.6;0;0.04;0.2
Beets, cooked, boiled. drained, with salt;44;1.68;9.96;0.18;87.06;7.96;2;;0.028;0.035;0.064;0;;285;16;0.79;23;305;0.35;3.6;0;0.04;0.2
Beets, harvard, canned, solids and liquids;73;0.84;18.18;0.06;80.16;;2.5;;0.009;0.011;0.019;0;;162;11;0.36;19;164;0.23;2.4;0;;
Beets, pickled, canned, solids and liquids;65;0.8;16.28;0.08;81.88;11.05;0.8;0;0.013;0.016;0.029;0;;149;11;0.41;15;115;0.26;2.3;0;0.06;0.3
Beets, raw;43;1.61;9.56;0.17;87.58;6.76;2.8;0;0.027;0.032;0.06;0;;78;16;0.8;23;325;0.35;4.9;0;0.04;0.2
Beverage, instant breakfast powder, chocolate, not reconstituted;353;19.9;66.2;1.4;7.4;65.8;0.4;0;0.56;0.314;0.278;12;;385;285;12.82;228;947;8.55;76.9;0;9.37;90
Beverage, instant breakfast powder, chocolate, sugar-free, not reconstituted;358;35.8;41;5.1;7.4;39;2;0;2.162;1.189;1.027;44;;717;500;2.3;410;1705;15.4;138;0;16.88;120
Beverages,  Energy drink, Citrus;45;0;11.27;0;88.45;10.42;0;0;0;0;0;0;;10;8;0;0;4;0;25;0;0;0
Beverages, ABBOTT, EAS soy protein powder;405;47.62;43.94;3.57;2.83;40.48;0;0;0;0.644;1.956;0;;452;95;6.43;22;714;2.29;0;0;0.12;2.7
Beverages, ABBOTT, EAS whey protein powder;385;66.67;17.95;5.13;6.61;5.13;0;0;2.564;0.281;0.926;205;;385;256;0.92;181;564;7.14;0.8;0;0.38;0.5
Beverages, ABBOTT, ENSURE PLUS, ready-to-drink;141;5.16;19.88;4.52;69.84;8.33;0;0;0.574;1.095;2.655;2;;95;79;1.79;40;175;1.51;11.9;1;1.34;7.9
Beverages, ABBOTT, ENSURE, Nutritional Shake, Ready-to-Drink;105;3.8;16.88;2.53;76.2;9.7;0;0;0.422;0.844;1.266;2;;84;127;1.9;42;156;1.58;12.7;1.1;1.42;8.4
Beverages, AMBER, hard cider;56;0;5.92;0;89;5.92;0;4;0;0;0;0;;4;4;0.06;3;54;0.02;2.3;0;0.09;1.1
Beverages, ARIZONA, tea, ready-to-drink, lemon;39;0;9.77;0;90.15;9.63;0;;0;;;0;;4;3;0;1;10;0.01;0;;;
Beverages, Acai berry drink, fortified;62;0.83;12.83;0.83;84.88;11.1;1.2;0;0;0;0;0;;13;19;0.16;11;130;0.11;42.1;0;11.11;16.7
Beverages, Apple juice drink, light, fortified with vitamin C;22;0;5.1;0.1;94.84;4.8;0;0;0;0;0;0;;13;3;0.2;5;51;0.04;24;0;0.01;0
Beverages, COCA-COLA, POWERADE, lemon-lime flavored, ready-to-drink;32;0;7.84;0.05;91.91;6.11;0;0;0.008;0.011;0.028;0;;42;1;0.09;0;18;0.01;0;0;0;0
Beverages, CYTOSPORT, Muscle Milk, ready-to-drink;52;5.87;2.28;2.17;89;0.78;0.2;0;0.362;1.449;0.362;2;;95;69;1.3;20;198;1.05;27.6;0.7;0.83;0
Beverages, Carob-flavor beverage mix, powder;372;1.8;93.3;0.2;2.9;;8;;0.03;0.06;0.068;0;;103;32;4.6;5;104;0.08;0;;;
Beverages, Carob-flavor beverage mix, powder, prepared with whole milk;75;3.16;8.68;3.11;84.32;;0.4;;1.779;0.777;0.189;10;;46;98;0.25;10;131;0.37;0;;;
Beverages, Chocolate-flavored drink, whey and milk based;49;0.64;10.68;0.4;87.63;8.68;0.6;0;0.31;0.049;0.009;0;;91;100;0.33;11;79;0.16;2;1.3;0.01;0.1
Beverages, Clam and tomato juice, canned;48;0.6;10.95;0.2;87.4;3.31;0.4;0;0;0;0;0;;362;8;0.15;5;89;0.08;5;;0.11;
Beverages, Cocktail mix, non-alcoholic, concentrated, frozen;287;0.08;71.6;0.01;28.24;24.53;0;0;0.003;0.001;0.009;0;;0;2;0.04;1;23;0.02;4.2;0;0.02;0
Beverages, Cocoa mix, NESTLE, Hot Cocoa Mix Rich Chocolate With Marshmallows;400;2.8;75;15;4.18;65;3.7;;15;;;0;;800;80;1.8;;;;0;;;
Beverages, Cocoa mix, low calorie, powder, with added calcium, phosphorus, aspartame, without added sodium or vitamin A;359;25.1;58;3;3.4;55.58;1.1;0;1.777;0.979;0.088;11;;653;1440;4.96;208;2702;3.44;0;0;0.21;4.2
Beverages, Cocoa mix, no sugar added, powder;377;15.49;71.93;3;3.4;37.65;7.5;0;1.777;0.979;0.088;0;;876;576;4.96;208;2702;3.44;0;0;0.04;0.7
Beverages, Cocoa mix, powder;398;6.67;83.73;4;1.5;65.55;3.7;0;2.377;1.325;0.114;0;;504;133;1.19;83;712;1.46;0.2;0;0.19;0.9
Beverages, Cocoa mix, powder, prepared with water;55;0.92;11.54;0.55;86.34;9.03;0.5;0;0.328;0.183;0.016;0;;73;21;0.17;12;99;0.21;0;;0.03;0.1
Beverages, Coconut water, ready-to-drink, unsweetened;18;0.22;4.24;0;95.03;3.92;0;0;0;0;0;0;;26;7;0.03;6;165;0.02;9.9;0;0;0
Beverages, Cranberry juice cocktail;52;0;12.25;0.34;87.39;11.41;;;;;;;;2;3;0.04;1;19;0.02;33.5;;;
Beverages, DANNON, water, bottled, non-carbonated, with Fluoride;0;0;0.03;0;99.97;;;;;;;;;1;3;0.01;1;0;0;;;;
Beverages, Dairy drink mix, chocolate, reduced calorie, with low-calorie sweeteners, powder;329;25;51.4;2.6;12.8;32.94;9.4;0;1.871;0.496;0.061;24;;659;1412;7.7;210;2240;3.6;5.6;4.7;0.04;0.8
Beverages, Eggnog-flavor mix, powder, prepared with whole milk;95;2.93;14.2;3.02;79.16;12.66;0;0;1.701;0.767;0.186;11;;55;92;0.12;10;121;0.35;0;;0.06;0.2
Beverages, Energy Drink with carbonated water and high fructose corn syrup;62;0.42;15;0;84.52;13.75;0;0;0;0;0;0;;48;0;0;0;10;0.63;25;0;0;0
Beverages, Energy Drink, Monster, fortified with vitamins C, B2, B3, B6, B12;47;0.47;11.28;0;88.05;10.93;0;0;0;0;0;0;;77;0;0.04;0;2;0.01;0;0;0;0
Beverages, Energy Drink, sugar free;4;0.42;0.42;0;99.11;0;0;0;0;0;0;0;;42;0;0;0;0;0;25;0;0;0
Beverages, Energy drink, AMP;46;0.25;12.08;0.08;87.3;12.08;0;0;0;0;0;0;;27;13;0.02;3;3;0;0;0;0;0
Beverages, Energy drink, AMP, sugar free;2;0;1.03;0;98.35;0;0;0;0;0;0;0;;31;0;0;3;2;0;0;0;0;0
Beverages, Energy drink, FULL THROTTLE;46;0.25;12.08;0.08;87.3;12.08;0;0;0;0;0;0;;35;13;0.02;3;3;0;0;0;0;0
Beverages, Energy drink, RED BULL;43;0.46;10.23;0;89.22;10.22;0;0;0;0;0;0;;39;6;0.06;19;3;0.01;0;0;0;0
Beverages, Energy drink, RED BULL, sugar free, with added caffeine, niacin, pantothenic acid, vitamins B6 and B12;5;0.25;0.7;0.08;98.35;0;0;0;0;0;0;0;;83;13;0.02;3;3;0;0;0;0;0
Beverages, Energy drink, ROCKSTAR;58;0.34;12.7;0.22;87.08;12.26;0;0;0;0;0;0;;16;1;0.05;0;6;0.05;0;0;0;0
Beverages, Energy drink, ROCKSTAR, sugar free;4;0.25;0.7;0.08;98.35;0;0;0;0;0;0;0;;52;13;0.02;3;3;0;0;0;0;0
Beverages, Energy drink, VAULT Zero, sugar-free, citrus flavor;1;0.25;0.7;0.08;98.35;0;0;0;0;0;0;0;;14;2;0.02;3;3;0;0;0;0;0
Beverages, Energy drink, VAULT, citrus flavor;49;0;12.99;0;86.73;12.99;0;0;0;0;0;0;;12;2;0.02;3;3;0;0;0;0;0
Beverages, FUZE, orange mango, fortified with vitamins A, C, E, B6;38;0.68;9.2;0.06;87.97;9;0.2;0;0.007;0.011;0.012;0;;10;9;0.1;10;192;0.05;24;0;1.08;0.1
Beverages, Fruit flavored drink containing less than 3% fruit juice, with high vitamin C;27;0;6.67;0;93.2;5;0;0;0;0;0;0;;36;3;0;1;31;0;25;0;0;0
Beverages, Fruit flavored drink, less than 3% juice, not fortified with vitamin C;64;0;16.03;0;83.87;15.85;0;0;0;0;0;0;;36;3;0;1;31;0;0;0;0;0
Beverages, Fruit flavored drink, reduced sugar, greater than 3% fruit juice, high vitamin C, added calcium;29;0;6.67;0.37;93;5;0;0;0;0;0;0;;25;42;0;1;31;0.04;25;0.3;0;0
Beverages, Fruit punch drink, frozen concentrate;162;0.2;41.4;0;58.2;;0.4;;0.003;0.003;0.006;0;;8;8;0.3;6;44;0.07;155.6;;;
Beverages, Fruit punch drink, frozen concentrate, prepared with water;46;0.06;11.66;0;88.15;0;0.1;0;0.001;0.001;0.002;0;;5;4;0.09;2;13;0.02;43.8;;0;0
Beverages, Fruit punch drink, with added nutrients, canned;47;0;11.94;0;87.97;11.29;0.2;0;0;0.002;0.003;0;;38;8;0.09;3;31;0.01;29.6;0;0.01;0
Beverages, GEROLSTEINER BRUNNEN GmbH & Co. KG (Gerolsteiner), naturally sparkling, mineral bottled water;0;0;0;0;99.95;0;0;0;0;0;0;0;;13;33;0;11;2;0;0;0;0;0
Beverages, GEROLSTEINER BRUNNEN GmbH & Co. KG,Gerolsteiner naturally sparkling mineral water,;0;0;0;0;99.95;0;0;0;0;0;0;0;;13;33;0;11;2;0;0;0;0;0
Beverages, Horchata, as served in restaurant;54;0.48;11.52;0.71;87.1;9.36;0;;;;;;;14;18;0.01;3;34;0.06;;;0.24;0
Beverages, KRAFT, coffee, instant, French Vanilla Cafe;481;2.5;74.6;19.2;1.5;54.3;1.4;;4.6;;;0;;399;12;0.33;;546;;0;;;
Beverages, Kiwi Strawberry Juice Drink;47;0;12.26;0;87.74;11.63;0;0;0;0;0;0;;11;0;0.15;0;14;0;24.7;0;0;0
Beverages, LIPTON BRISK, tea, black, ready-to-drink, lemon;35;0;8.81;0;91.06;8.69;0;;0;0;;0;;21;1;0;0;19;0.01;;;;
Beverages, Lemonade fruit juice drink light, fortified with vitamin E and C;21;0;5;0;94.98;5;0;0;0;0;0;0;;5;2;0;2;10;0.01;25;0;0.56;0
Beverages, Lemonade, powder;376;0;97.57;1.05;1.43;94.7;0.4;0;0.151;0.111;0.457;0;;51;20;0.19;247;147;0.1;39.9;0;0.14;0
Beverages, MINUTE MAID, Lemonada, Limeade;50;0;13.75;0;86.08;12.92;0;0;0;0;0;0;;6;2;0;2;10;0.01;3.1;0;0;0
Beverages, MONSTER energy drink, low carb;5;0;1.38;0;98.35;1.38;0;0;0;0;0;0;;75;0;0;0;0;0;0;0;0;0
Beverages, MOTTS, Apple juice light, fortified with vitamin C;22;0;5.1;0.1;94.8;4.8;0;;0;;;0;;13;3;0.2;;51;;24;;;
Beverages, Malt liquor beverage;40;0.35;0;0;94.5;0;0;5.5;0;0;0;0;;3;3;0.03;5;33;0.08;0;0;0;0
Beverages, Malted drink mix, chocolate, powder, prepared with whole milk;85;3.37;11.2;3.29;81.34;6.68;0.5;0;1.883;0.827;0.208;10;;60;98;0.21;15;172;0.41;0.1;;0.06;0.3
Beverages, Malted drink mix, chocolate, with added nutrients, powder, prepared with whole milk;87;3.29;11.19;3.26;81.26;10.49;0.4;0;1.873;0.823;0.205;10;;87;139;1.42;17;217;0.43;12;3.1;0.07;0.3
Beverages, Malted drink mix, natural, powder, dairy based.;428;14.29;71.21;9.52;2;47.62;0.1;0;4.762;2.157;1.429;24;;405;298;0.7;93;758;0.99;2.9;0;0.36;5.4
Beverages, Malted drink mix, natural, powder, prepared with whole milk;88;3.86;10.23;3.62;81.4;9.56;0.1;0;2.039;0.903;0.276;12;;79;117;0.09;17;183;0.43;0.2;;;0.5
Beverages, Malted drink mix, natural, with added nutrients, powder, prepared with whole milk;86;3.67;10.67;3.21;81.49;8.37;0;0;1.83;0.802;0.213;11;;72;123;1.36;15;200;0.41;10.4;;;0.4
Beverages, Meal supplement drink, canned, peanut flavor;101;3.5;14.74;3.07;77.79;;;;0.571;1.922;0.178;;;54;110;2.2;16;160;0.42;0.7;;0.09;
Beverages, Mixed vegetable and fruit juice drink, with added nutrients;29;0.04;7.47;0.01;92.34;2.1;0;0;0;0;0;0;;21;3;0.04;1;19;0.01;32.5;0;1.63;0.5
Beverages, NESTEA, tea, black, ready-to-drink, lemon;36;0;9.09;0;91.18;9.09;0;;;;;;;21;3;0;1;19;0.06;;;;
Beverages, NESTLE, Boost plus, nutritional drink, ready-to-drink;138;5.38;17.29;5.38;71.1;8.46;1.2;0;0.42;2.551;0.122;4;;77;135;1.73;38;138;1.73;23.1;2.3;5.19;12.3
Beverages, OCEAN SPRAY, Cran Cherry;46;0.19;12.76;0;87;12.2;0.6;0;0.001;0.001;0.001;0;;7;3;0.08;1;24;0.03;24.4;0;0;0.1
Beverages, OCEAN SPRAY, Cran Grape;54;0.21;13.16;0;86.5;12.6;0.6;0;0.001;0.001;0.001;1;;19;3;0.04;1;11;0.03;28.1;0;0;0.1
Beverages, OCEAN SPRAY, Cran Lemonade;45;0.07;11.12;0;88.7;10.4;0.6;0;0.001;0.001;0.001;0;;52;2;0.03;1;10;0.01;32.6;0;0;0.1
Beverages, OCEAN SPRAY, Cran Pomegranate;47;0.07;12.56;0.01;87;12;0.6;0;0.001;0.001;0.001;0;;12;2;0.12;1;11;0.02;27.1;0;0;0.1
Beverages, OCEAN SPRAY, Cran Raspberry Juice Drink;49;0.28;11.96;0;87.5;11.4;0.6;;0.001;0.001;0.001;0;;14;2;0.04;1;18;0.02;27.2;0;0;0.1
Beverages, OCEAN SPRAY, Cran-Energy, Cranberry Energy Juice Drink;15;0;3.75;0;96.18;3.75;0;0;0;0;0;0;;21;0;0;2;0;0.01;25;0;0;0.1
Beverages, OCEAN SPRAY, Cranberry-Apple Juice Drink, bottled;56;0.29;13.68;0;86;13.12;0.6;;0.001;0.001;0.001;0;;19;2;0.04;1;14;0.02;29.6;0;0.27;1.1
Beverages, OCEAN SPRAY, Diet Cran Cherry;4;0.21;0.7;0;99.1;0.22;0.6;;0.001;0.001;0.001;0;;8;1;0.04;1;12;0.01;32.8;0;0;0.1
Beverages, OCEAN SPRAY, Diet Cranberry Juice;4;0.07;0.8;0;99.2;0.25;0.6;0;0.001;0.001;0.001;0;;7;3;0.04;1;8;0.03;39.1;0;0;0
Beverages, OCEAN SPRAY, Light Cranberry;19;0.22;4.72;0.01;95.3;3.97;0.7;0;0.004;0.004;0.003;0;;15;3;0.07;1;38;0.02;0.8;0;0;0.1
Beverages, OCEAN SPRAY, Light Cranberry and Raspberry Flavored Juice;26;0.73;5.77;0;93.8;5.02;0.7;0;0.001;0.001;0.001;0;;2;4;0.04;3;47;0.02;32.9;0;0;0.1
Beverages, OCEAN SPRAY, Light Cranberry, Concord Grape;23;0.36;5.78;0.02;93.4;5.02;0.7;0;0.006;0.007;0.006;0;;8;4;0.06;1;34;0.02;34.1;0;0;0.1
Beverages, OCEAN SPRAY, Ruby Red cranberry;45;0.07;11.58;0.01;88.26;11.02;0.6;0;0.003;0.003;0.004;0;;11;5;0.04;2;39;0.02;27.1;0;0;0.1
Beverages, OCEAN SPRAY, White Cranberry Peach;45;0.13;11.88;0.01;87.8;11.32;0.6;0;0.002;0.003;0.002;0;;11;3;0.05;2;22;0.03;27.1;0;0;0.1
Beverages, OCEAN SPRAY, White Cranberry Strawberry Flavored Juice Drink;49;0.22;11.98;0.01;88;11.42;0.6;0;0.001;0.002;0.001;0;;3;4;0.04;2;14;0.04;26.7;0;0;0
Beverages, OVALTINE, Classic Malt powder;372;0;93.33;0;1.43;63.64;0;0;0;0;0;0;;636;909;16.36;218;0;13.64;54.5;9.1;12.27;0
Beverages, OVALTINE, chocolate malt powder;372;0;92.96;0;1.28;72.73;0;0;0;0;0;0;;530;909;16.36;218;0;13.64;54.5;9.1;12.27;0
Beverages, Orange drink, breakfast type, with juice and pulp, frozen concentrate;153;0.4;39;0;59.2;38.05;0.1;0;0.002;0.003;0.004;0;;26;399;0.26;34;465;0.12;189.7;0;0.09;0.1
Beverages, Orange drink, breakfast type, with juice and pulp, frozen concentrate, prepared with water;45;0.12;11.32;0;88.08;11.05;0;0;0.001;0.001;0.001;0;;10;118;0.08;11;167;0.04;55.1;;0.02;0
Beverages, Orange juice drink;54;0.2;13.41;0;86.2;9.36;0.2;0;0;0.01;0.01;0;;2;2;0.11;3;42;0.02;15;;0.02;0
Beverages, Orange juice, light, No pulp;21;0.21;5.42;0;94.19;4.17;0;0;0;0;0;0;;4;0;0;10;188;0.02;30;0;1.25;0
Beverages, Orange-flavor drink, breakfast type, low calorie, powder;217;3.6;85.9;0;1.8;2.6;3.8;0;0;0;0;0;;81;1378;0.07;275;3132;0;2400;;;
Beverages, Orange-flavor drink, breakfast type, with pulp, frozen concentrate, prepared with water;49;0.03;12.21;0.14;87.18;11.91;0;0;0.022;0.064;0.056;0;;10;39;0.08;1;124;0.02;69.2;;;
Beverages, Orange-flavor drink, breakfast type, with pulp, frozen concentrate.;172;0.1;42.9;0.5;55.2;11.7;0.2;0;0.078;0.226;0.197;0;;24;130;0.26;2;435;0.06;243.1;0;0.3;0.2
Beverages, PEPSICO QUAKER, Gatorade G2, low calorie;8;0.05;1.94;0.01;97.94;1.3;0;0;0;0;0;0;;45;0;0;0;13;0;0;0;0;0.2
Beverages, PEPSICO QUAKER, Gatorade, G performance O 2, ready-to-drink.;26;0;6.43;0;93.38;5.24;0;0;0;0;0;0;;39;1;0.05;0;15;0.01;0.4;0;0;0.2
Beverages, POWERADE, Zero, Mixed Berry;0;0;0.14;0;99.35;0;0;0;0;0;0;0;;42;0;0;0;10;0;0;0;0;0
Beverages, Powerade Zero Ion4, calorie-free, assorted flavors;0;0;0;0;99.89;0;0;0;0;0;0;0;;42;2;0.05;1;10;0.01;2.5;0;0.57;0.2
Beverages, Propel Zero, fruit-flavored, non-carbonated;5;0;1.14;0;98.78;0;0;0;0;0;0;0;;33;1;0.03;0;16;0;8.8;0;1.67;0
Beverages, Protein powder soy based;388;55.56;28.89;5.56;4.13;22.22;6.7;0;1.111;1.057;2.701;0;;733;178;12;64;933;6.6;0;0;0;0
Beverages, Protein powder whey based;352;78.13;6.25;1.56;3.44;0;3.1;0;0.781;0.158;0.299;16;;156;469;1.13;195;500;6.18;0;0;0;0
Beverages, SLIMFAST, Meal replacement,  High Protein Shake, Ready-To-Drink, 3-2-1 plan;61;6.59;0.85;3.38;88.57;0.6;0.4;0;0.508;2.1;0.767;4;;72;130;0.96;44;179;0.85;19.4;1.1;4.58;6.5
Beverages, SNAPPLE, tea, black and green, ready to drink, lemon, diet;2;0.1;0.1;0;99.8;0;0;;0;;;0;;3;0;0;;20;;0;;;
Beverages, SNAPPLE, tea, black and green, ready to drink, peach, diet;2;0.1;0.1;0;99.8;0;0;;0;;;0;;3;0;0;;19;;0;;;
Beverages, Strawberry-flavor beverage mix, powder, prepared with whole milk;88;3;12.3;3.1;80.9;;0;;1.91;0.886;0.114;12;;48;110;0.08;12;139;0.35;0.9;;;
Beverages, THE COCA-COLA COMPANY, NOS Zero, energy drink, sugar-free with guarana, fortified with vitamins B6 and B12;4;0;1.03;0;98.35;0;0;0;0;0;0;0;;85;0;0;0;0;0;0;0;0;0
Beverages, THE COCA-COLA COMPANY, NOS energy drink, Original, grape, loaded cherry, charged citrus, fortified with vitamins B6 and B12;44;0;11.25;0;88.45;11.25;0;0;0;0;0;0;;85;0;0;0;0;0;0;0;0;0
Beverages, The COCA-COLA company, DASANI, water, bottled, non-carbonated;0;0;0;0;99.96;;;;;;;;;0;0;0;0;0;0;;;;
Beverages, The COCA-COLA company, Glaceau Vitamin Water, Revive Fruit Punch, fortified;0;0;0;0;99.17;0;0;0;0;0;0;0;;0;0;0;0;148;0;10.2;0;0;0
Beverages, The COCA-COLA company, Hi-C Flashin' Fruit Punch;45;0;12.5;0;87.49;12.5;0;0;0;0;0;0;;8;0;0;0;0;0;30;0;0;0
Beverages, The COCA-COLA company, Minute Maid, Lemonade;46;0;12.08;0;87.9;11.67;0;0;0;0;0;0;;6;2;0;2;10;0.01;3.1;0;0;0
Beverages, Tropical Punch, ready-to-drink;10;0;2.5;0;97.49;2.5;0;0;0;0;0;0;;13;0;0;0;0;0;0;0;0;0
Beverages, UNILEVER, SLIMFAST Shake Mix, high protein, whey powder, 3-2-1 Plan,;433;27.87;50;13.46;5.4;20.59;18.2;0;1.333;8.93;1.049;6;;495;1039;24.84;473;752;17.29;103.8;9.6;51.92;0.1
Beverages, UNILEVER, SLIMFAST Shake Mix, powder, 3-2-1 Plan;448;8.13;73.92;13.34;1.99;38.02;18.1;0;1.45;10.51;1.19;5;;472;364;0.68;385;247;17.31;1.3;9.6;51.92;96.2
Beverages, UNILEVER, SLIMFAST, meal replacement, regular, ready-to-drink,  3-2-1 Plan;57;3.32;7.74;1.93;85.69;5.95;1.6;0;0.54;0.97;0.32;3;;68;161;0.87;45;193;0.72;19.4;1.1;4.58;6.5
Beverages, V8 SPLASH Juice Drinks, Berry Blend;29;0;7.41;0;92.2;7.41;;;;;;;;21;;;;14;;24.7;;1.11;
Beverages, V8 SPLASH Juice Drinks, Diet Berry Blend;4;0;1.23;0;98.7;0.41;;;;;;;;14;;;;33;;24.7;;1.11;
Beverages, V8 SPLASH Juice Drinks, Diet Fruit Medley;4;0;1.26;0;98.8;0.84;;;;;;;;13;;;;15;;25.2;;1.13;
Beverages, V8 SPLASH Juice Drinks, Diet Strawberry Kiwi;4;0;1.26;0;98.8;0.84;;;;;;;;13;8;0.3;;15;;25.2;;1.13;
Beverages, V8 SPLASH Juice Drinks, Diet Tropical Blend;4;0;1.26;0;98.8;0.42;;;;;;;;15;;;;34;;25.2;;1.13;
Beverages, V8 SPLASH Juice Drinks, Fruit Medley;33;0;7.82;0;91.8;7.82;;;;;;;;21;;;;10;;24.7;;1.11;
Beverages, V8 SPLASH Juice Drinks, Guava Passion Fruit;33;0;7.82;0;91.9;7.82;;;;;;;;14;;;;12;;24.7;;1.11;
Beverages, V8 SPLASH Juice Drinks, Mango Peach;33;0;8.23;0;91.6;8.23;;;;;;;;16;;;;12;;24.7;;1.11;
Beverages, V8 SPLASH Juice Drinks, Orange Pineapple;29;0;7.41;0;91.9;7.41;;;;;;;;21;;;;10;;24.7;;1.11;
Beverages, V8 SPLASH Juice Drinks, Orchard Blend;33;0;7.82;0;92.2;7.82;;;;;;;;21;;;;10;;24.7;;1.11;
Beverages, V8 SPLASH Juice Drinks, Strawberry Banana;29;0;7.41;0;92.2;7.41;;;;;;;;21;;;;8;;24.7;;1.11;
Beverages, V8 SPLASH Juice Drinks, Strawberry Kiwi;29;0;7.41;0;92.4;7.41;;;;;;;;21;;;;14;;24.7;;1.11;
Beverages, V8 SPLASH Juice Drinks, Tropical Blend;29;0;7.41;0;92.4;7.41;;;;;;;;21;;;;12;;24.7;;1.11;
Beverages, V8 SPLASH Smoothies, Peach Mango;37;1.22;7.76;0;90.69;7.35;0;;0;;;0;;29;41;0.15;;24;;24.5;;;
Beverages, V8 SPLASH Smoothies, Strawberry Banana;37;1.22;8.16;0;90.28;7.35;0;;0;;;0;;29;41;0.15;;24;;24.5;;;
Beverages, V8 SPLASH Smoothies, Tropical Colada;41;1.22;8.54;0;90.28;7.32;0.4;;0;;;0;;20;41;0.15;;24;;24.4;;;
Beverages, V8 V- FUSION Juices, Acai Berry;45;0;10.98;0;88.4;10.57;0;;0;0;0;0;;28;1;0.81;;98;;40.7;;1.83;
Beverages, V8 V-FUSION Juices, Peach Mango;49;0.41;11.38;0;87.8;10.57;0;;;;;;;28;8;0.15;7;85;;24.4;;0.55;
Beverages, V8 V-FUSION Juices, Strawberry Banana;49;0.41;11.79;0;87.9;10.16;0;;;;;;;28;8;0.15;7;102;;24.4;;0.55;
Beverages, V8 V-FUSION Juices, Tropical;49;0.41;11.38;0;88;10.16;0;;;;;;;33;8;0.15;7;118;;24.4;;0.55;
Beverages, Vegetable and fruit juice drink, reduced calorie, with low-calorie sweetener, added vitamin C;4;0;1.1;0;98.78;0.63;0;0;0;0;0;0;;14;8;0.3;1;24;0.01;25.1;0;1.13;0.1
Beverages, WENDY'S, tea, ready-to-drink, unsweetened;1;0.22;0;0;99.79;;;;0;0;0;;;3;2;0;1;14;0.01;;;;
Beverages, Water with added vitamins and minerals, bottles, sweetened, assorted fruit flavors;22;0;5.49;0;94.44;5.49;0;0;0;0;0;0;;0;17;0;3;0;0.32;12.7;0;1.9;0
Beverages, Whey protein powder isolate;359;58.14;29.07;1.16;0.86;1.16;0;0;0.581;0.149;0.021;12;;372;698;1.26;233;872;8.72;34.9;0;7.85;46.5
Beverages, Whiskey sour mix, bottled;87;0.1;21.4;0.1;78.2;21.4;0;0;0.008;0.002;0.02;0;;102;2;0.11;1;28;0.07;2.7;0;0;0
Beverages, Whiskey sour mix, powder;383;0.6;97.3;0.1;0.6;97.3;0;0;0.019;0.006;0.037;0;;274;272;0.39;19;19;0.14;2.7;;;
Beverages, Wine, non-alcoholic;6;0.5;1.1;0;98.2;1.1;0;0;0;0;0;0;;7;9;0.4;10;88;0.08;0;0;0;0
Beverages, ZEVIA, cola;0;0;1.13;0;98.36;0;0;0;0;0;0;0;;6;0;0;0;0;0;0;0;0;0
Beverages, ZEVIA, cola, caffeine free;0;0;1.13;0;98.87;0;0;0;0;0;0;0;;6;0;0;0;0;0;0;0;0;0
Beverages, almond milk, chocolate, ready-to-drink;50;0.63;9.38;1.25;88.43;8.75;0.4;0;0;0.625;0.208;0;;71;188;0.53;12;75;0.63;4.4;1;2.81;0
Beverages, almond milk, sweetened, vanilla flavor, ready-to-drink;38;0.42;6.59;1.04;91.8;6.25;0.4;0;0;0.625;0.208;0;;63;188;0.3;7;50;0.63;0;1;2.81;0
Beverages, almond milk, unsweetened, shelf stable;15;0.4;1.31;0.96;96.54;0.81;0.2;0;0.08;0.59;0.24;0;;72;184;0.28;6;67;0.06;0;1;6.33;0
Beverages, aloe vera juice drink, fortified with Vitamin C;15;0;3.75;0;96.23;3.75;0;0;0;0;0;0;;8;8;0.15;0;0;0;3.8;0;0;0
Beverages, carbonated, SPRITE, lemon-lime, without caffeine;40;0.05;10.14;0.02;89.78;8.98;0;0;0;0;0;0;;9;2;0.11;1;1;0.04;0;0;0;0
Beverages, carbonated, club soda;0;0;0;0;99.9;0;0;0;0;0;0;0;;21;5;0.01;1;2;0.1;0;0;0;0
Beverages, carbonated, cola, fast-food cola;37;0.07;9.56;0.02;90.31;8.97;0;0;0;0;0;0;;4;2;0.11;0;2;0.02;0;0;0;0
Beverages, carbonated, cola, regular;42;0;10.36;0.25;89.36;9.94;0;0;0;0;0;0;;3;1;0.02;0;5;0.09;0;0;0;0
Beverages, carbonated, cola, without caffeine;41;0;10.58;0;89.62;10.58;0;0;0;0;0;0;;4;2;0.02;0;3;0.01;0;0;0;0
Beverages, carbonated, ginger ale;34;0;8.76;0;91.23;8.9;0;0;0;0;0;0;;7;3;0.18;1;1;0.05;0;0;0;0
Beverages, carbonated, grape soda;43;0;11.2;0;88.8;;0;0;0;0;0;0;;15;3;0.08;1;1;0.07;0;;;
Beverages, carbonated, lemon-lime soda, no caffeine;41;0.09;10.42;0;89.49;10.38;0;0;0;0;0;0;;10;2;0.02;1;1;0.01;0;0;0;0
Beverages, carbonated, limeade, high caffeine;17;0;4.11;0.11;95.68;3.97;0;0;0;0;0;0;;40;2;0.03;0;19;0.01;0;0;0;0
Beverages, carbonated, low calorie, cola or pepper-type, with aspartame, contains caffeine;2;0.11;0.29;0.03;99.54;0;0;0;0;0;0;0;;8;3;0.11;1;8;0.01;0;0;0;0
Beverages, carbonated, low calorie, cola or pepper-type, with aspartame, without caffeine;1;0.12;0.12;0;99.74;0;0;0;0;0;0;0;;4;3;0.02;0;7;0.01;0;0;0;0
Beverages, carbonated, low calorie, cola or pepper-types, with sodium saccharin, contains caffeine;0;0;0.1;0;99.8;0;0;0;0;0;0;0;;16;4;0.02;1;4;0.03;0;;0;0
Beverages, carbonated, low calorie, other than cola or pepper,  without caffeine;0;0.1;0;0;99.8;0;0;0;0;0;0;0;;6;4;0.04;1;2;0;0;0;0;0
Beverages, carbonated, low calorie, other than cola or pepper, with aspartame, contains caffeine;0;0.1;0;0;99.8;0;0;0;0;0;0;0;;6;4;0.04;1;2;0;0;0;0;0
Beverages, carbonated, orange;48;0;12.3;0;87.6;;0;0;0;0;0;0;;12;5;0.06;1;2;0.1;0;;;
Beverages, carbonated, pepper-type, contains caffeine;41;0;10.4;0.1;89.4;;0;;0.07;0;0;0;;10;3;0.04;0;1;0.04;0;;;
Beverages, carbonated, reduced sugar, cola, contains caffeine and sweeteners;20;0;5.16;0;94.78;5.16;0;0;0;0;0;0;;4;2;0.02;0;3;0.01;0;0;0;0
Beverages, carbonated, root beer;41;0;10.6;0;89.3;10.6;0;0;0;0;0;0;;13;5;0.05;1;1;0.07;0;0;0;0
Beverages, carbonated, tonic water;34;0;8.8;0;91.1;8.8;0;0;0;0;0;0;;12;1;0.01;0;0;0.1;0;0;0;0
Beverages, chocolate almond milk, unsweetened, shelf-stable, fortified with vitamin D2 and E;21;0.83;1.25;1.46;95.78;0;0.4;0;0;0.729;0.243;0;;75;188;0.45;10;96;0.07;0;1;4.19;0
Beverages, chocolate drink, milk and soy based, ready to drink, fortified;101;4.22;17.3;1.69;75.82;8.44;1.3;0;0.422;1.154;0.057;4;;63;127;1.9;42;245;1.9;25.3;2.5;5.7;16.9
Beverages, chocolate malt powder, prepared with 1% milk, fortified;57;3.32;8.81;0.97;85.95;7.81;0;0;0.63;0.276;0.035;5;;60;160;1.14;24;191;1.22;3;2.5;13.79;0.1
Beverages, chocolate malt, powder, prepared with fat free milk;49;3.25;8.64;0.17;86.95;7.77;0;0;0.112;0.045;0.007;2;;77;234;0.74;20;158;0.97;3.3;1.5;0.54;0
Beverages, chocolate powder, no sugar added;350;9.09;68.31;4.5;7.4;27.27;9.1;0;0;2.119;1.831;0;;500;909;3.27;410;1705;13.64;54.5;0;0;0
Beverages, chocolate syrup;279;2.1;65.1;1.13;31;49.65;2.6;0;0.519;0.286;0.026;0;;72;14;2.11;65;224;0.73;0.2;0;0.02;0.5
Beverages, chocolate syrup, prepared with whole milk;90;3.07;12.78;2.96;80.51;11.31;0.3;0;1.681;0.74;0.172;9;;47;89;0.32;18;145;0.43;0;;0.05;0.2
Beverages, chocolate-flavor beverage mix for milk, powder, with added nutrients;400;4.55;90.28;2.27;1.1;81.82;4.5;0;2.273;0;0;0;;136;455;0;53;280;6.82;27.3;0;0.04;0.9
Beverages, chocolate-flavor beverage mix for milk, powder, with added nutrients, prepared with whole milk;89;3.27;11.87;3.17;80.93;11.59;0.4;0;1.899;0.745;0.178;10;;50;141;0.03;14;144;0.91;2.3;1.2;0.07;0.3
Beverages, chocolate-flavor beverage mix, powder, prepared with whole milk;85;3.23;11.96;3.24;80.79;;0.4;0;1.86;0.829;0.186;9;;58;95;0.3;18;172;0.48;0.1;;0.06;0.3
Beverages, citrus fruit juice drink, frozen concentrate;162;1.2;40.2;0.1;57.4;28.63;0.2;0;0.007;0.007;0.015;0;;3;25;3.94;20;393;0.12;95.3;0;0.22;0.2
Beverages, citrus fruit juice drink, frozen concentrate, prepared with water;46;0.34;11.42;0.03;87.83;8.13;0.1;0;0.002;0.002;0.004;0;;4;9;1.12;6;112;0.04;27.1;;0.06;0.1
Beverages, cocoa mix, with aspartame, powder, prepared with water;29;1.21;5.61;0.23;92.38;2.93;0.6;0;0.139;0.076;0.007;0;;72;48;0.39;17;211;0.27;0;;0;0.1
Beverages, coconut milk, sweetened, fortified with calcium, vitamins A, B12, D2;31;0.21;2.92;2.08;94.57;2.5;0;0;2.083;0;0;0;;19;188;0.3;0;19;0;0;1;0;0
Beverages, coffee and cocoa, instant, decaffeinated, with whitener and low calorie sweetener;440;9;71.4;13.21;3.1;34.98;4.8;0;11.376;0.954;0.349;0;;500;60;3.06;122;1856;1.01;0;0;0.09;1.7
Beverages, coffee substitute, cereal grain beverage, powder;360;6.01;78.42;2.52;7.99;4.63;23.3;0;0.603;0.356;1.225;0;;83;58;4.6;244;2443;0.51;0;0;0.98;1.6
Beverages, coffee substitute, cereal grain beverage, powder, prepared with whole milk;65;3.3;5.6;3.3;87;;0.1;;2.061;0.958;0.144;13;;49;119;0.11;16;172;0.38;0.9;;;
Beverages, coffee substitute, cereal grain beverage, prepared with water;6;0.1;1.3;0.04;98.37;0.08;0.4;0;0.01;0.006;0.02;0;;5;4;0.08;5;41;0.01;0;0;0.02;0
Beverages, coffee, brewed, breakfast blend;2;0.3;0.17;0;99.47;0;0;0;0;0;0;0;;1;2;0.02;4;50;0.02;0;0;0;0
Beverages, coffee, brewed, espresso, restaurant-prepared;9;0.12;1.67;0.18;97.8;0;0;0;0.092;0;0.092;0;;14;2;0.13;80;115;0.05;0.2;0;0.01;0.1
Beverages, coffee, brewed, espresso, restaurant-prepared, decaffeinated;9;0.1;1.69;0.18;97.8;0;0;0;0.092;0;0.092;0;;14;2;0.13;80;115;0.05;0.2;0;0;0.1
Beverages, coffee, brewed, prepared with tap water;1;0.12;0;0.02;99.39;0;0;0;0.002;0.015;0.001;0;;2;2;0.01;3;49;0.02;0;0;0.01;0.1
Beverages, coffee, brewed, prepared with tap water, decaffeinated;0;0.1;0;0;99.3;0;0;0;0.002;0;0.002;0;;2;2;0.05;5;54;0.02;0;0;0;0.1
Beverages, coffee, instant, chicory;3;0.09;0.75;0;98.94;0;0;0;0.001;0;0.001;0;;7;4;0.05;3;35;0.01;0;;0;0
Beverages, coffee, instant, decaffeinated, powder;351;11.6;76;0.2;3.2;0;0;0;0.101;0.021;0.101;0;;23;140;3.8;311;3501;0.11;0;0;0;1.9
Beverages, coffee, instant, decaffeinated, prepared with water;2;0.12;0.43;0;98.93;0;0;0;0.001;0;0.001;0;;4;4;0.04;4;36;0.01;0;;0;0
Beverages, coffee, instant, mocha, sweetened;460;5.29;74.04;15.87;1.7;58.2;1.9;0;4.934;8.934;1.053;0;;317;271;0;68;1033;0.96;0.6;0;0;1.5
Beverages, coffee, instant, regular, half the caffeine;352;14.42;73.18;0.5;3.1;0;0;0;0.197;0.041;0.196;0;;37;141;4.41;327;3535;0.35;0;0;0;1.9
Beverages, coffee, instant, regular, powder;353;12.2;75.4;0.5;3.1;0;0;0;0.197;0.041;0.196;0;;37;141;4.41;327;3535;0.35;0;0;0;1.9
Beverages, coffee, instant, regular, prepared with water;2;0.1;0.34;0;99.09;0;0;0;0.002;0;0.002;0;;4;4;0.04;4;30;0.01;0;;0;0
Beverages, coffee, instant, vanilla, sweetened, decaffeinated, with non dairy creamer;465;0;86.28;13.33;0.16;66.67;0;0;13.333;0;0;0;;333;0;0;0;57;0;0;0;0;0
Beverages, coffee, instant, with chicory;355;9.3;78.9;0.2;4.1;;0.5;;0.071;0.015;0.07;0;;277;103;4.76;213;3395;0.37;0;;;
Beverages, coffee, instant, with whitener, reduced calorie;509;1.96;59.94;29.1;6.16;59;0.5;0;25.128;1.705;0.576;0;;0;18;0.06;2;909;0.02;0;0;0.26;3.8
Beverages, coffee, ready to drink, iced, mocha, milk based;60;1.48;11.42;0.98;85.68;9.23;0;0;0;0;0;0;;31;52;0.09;9;136;0.15;0;0;0;0.1
Beverages, coffee, ready to drink, milk based, sweetened;71;1.98;12.6;1.38;83.56;10.67;0;0;0;0.293;0.038;5;;26;74;0.04;9;175;0.26;0;0;0.01;0.1
Beverages, coffee, ready to drink, vanilla, light, milk based, sweetened;36;2.14;4.27;1.07;92.06;3.91;0;0;0;0.293;0.038;5;;34;71;0;9;175;0.26;0;0;0.01;0.1
Beverages, cranberry-apple juice drink, bottled;63;0;15.85;0.11;83.78;14.5;0;0;0.013;0.014;0.052;0;;2;3;0.07;1;17;0.02;39.5;0;0.12;0.5
Beverages, cranberry-apple juice drink, low calorie, with vitamin C added;19;0.1;4.7;0;95.2;4.6;0.1;0;0;0;0;0;;5;10;0.06;3;45;0.02;32;0;0.27;1.1
Beverages, cranberry-apricot juice drink, bottled;64;0.2;16.2;0;83.5;;0.1;;0;0;0;0;;2;9;0.15;3;61;0.04;0;;;
Beverages, cranberry-grape juice drink, bottled;56;0.2;14;0.1;85.6;;0.1;;0.033;0.004;0.023;0;;3;8;0.01;3;24;0.04;32;;;
Beverages, dairy drink mix, chocolate, reduced calorie, with aspartame, powder, prepared with water and ice;29;2.19;4.51;0.23;92.26;2.89;0.8;0;0.164;0.043;0.005;2;;61;127;0.68;19;197;0.32;0.5;;0;0.1
Beverages, drink mix, QUAKER OATS, GATORADE, orange flavor, powder;388;0;94.11;1.23;2.51;80.5;0;;0;0;0;0;;63;40;0.34;1;30;0.06;0.4;;;
Beverages, fruit juice drink, greater than 3% fruit juice, high vitamin C and added thiamin;54;0.13;13.16;0;86.39;12.11;0.1;0;0;0;0;0;;61;3;0.25;5;122;0.04;25.4;0;0.05;0
Beverages, fruit juice drink, greater than 3% juice, high vitamin C;46;0.13;11.35;0.11;88.1;10.69;0.1;0;0.017;0.002;0.03;0;;8;3;0.25;5;122;0.04;25;0;0.05;0
Beverages, fruit juice drink, reduced sugar, with vitamin E added;39;0;10;0.07;87.58;9;0;0;0.008;0.012;0.014;0;;2;5;0.04;2;11;0.02;0;0;0.68;0
Beverages, fruit punch drink, without added nutrients, canned;48;0;11.97;0;87.97;11.29;0;0;0;0;0;0;;10;8;0.09;3;25;0.01;0.4;0;0.02;0
Beverages, fruit punch juice drink, frozen concentrate;175;0.3;43.1;0.7;55.5;;0.2;;0.087;0.086;0.173;0;;10;20;0.8;11;270;0.7;19.7;;;
Beverages, fruit punch juice drink, frozen concentrate, prepared with water;42;0.07;11.4;0.17;88.16;11.4;0;0;0.021;0.021;0.042;0;;5;7;0.2;3;66;0.17;4.8;;0;0
Beverages, fruit punch-flavor drink, powder, without added sodium, prepared with water;37;0;9.47;0.01;90.35;9.23;0;0;0.006;0.001;0.001;0;;7;17;0.05;1;1;0.02;11.8;;0;0
Beverages, fruit-flavored drink, dry powdered mix, low calorie, with aspartame;218;0.45;87.38;0.04;1.84;0;0.1;0;0;0;0;0;;404;1047;0.08;3;498;0;560;0;0;0
Beverages, fruit-flavored drink, powder, with high vitamin C with other added vitamins, low calorie;227;0.25;91;0.16;1.32;0;2.2;0;0.01;0.038;0.034;0;;14;800;0.08;245;2518;0.01;2400;0;0.02;0
Beverages, grape drink, canned;61;0;15.72;0;84.2;13.06;0;0;0;0;0;0;;16;52;0.07;1;12;0.12;31.4;0;0;0
Beverages, grape juice drink, canned;57;0;14.55;0;85.3;14.11;0.1;0;0;0;0;0;;9;7;0.13;6;33;0.03;26.5;0;0;0.2
Beverages, lemonade, frozen concentrate, pink, prepared with water;43;0.05;10.81;0.15;88.88;10.28;0.1;0;0.006;0.002;0.013;0;;4;4;0.02;2;17;0.01;3.1;0;0.02;0
Beverages, lemonade-flavor drink, powder;380;0;97.9;1.01;0.52;97.15;0;0;0.183;0.129;0.531;0;;130;11;0.17;165;39;0.03;40.6;0;0.08;1.9
Beverages, lemonade-flavor drink, powder, prepared with water;27;0;6.9;0.07;92.87;6.87;0;0;0;0;0;0;;13;4;0.01;13;3;0.01;2.9;0;0;0
Beverages, malted drink mix, chocolate, powder;411;5.1;86.94;4.76;1.3;66.67;4.8;0;2.381;1.167;0.669;1;;190;60;2.28;70;618;0.8;1.5;0;0.17;2.5
Beverages, milk beverage, reduced fat, flavored and sweetened, Ready-to-drink,  added calcium, vitamin A and vitamin D;77;3.05;12.08;1.83;82.32;11.4;0.4;0;1.124;0.47;0.075;8;;49;164;0.03;10;130;0.45;0.2;1.1;0.03;0.2
Beverages, nutritional shake mix, high protein, powder;392;53.57;20.38;10.71;8.3;3.57;0;0;0;2.907;7.268;0;;1214;714;22.5;500;1000;18.75;75;12.5;16.88;125
Beverages, orange and apricot juice drink, canned;51;0.3;12.7;0.1;86.7;12.06;0.1;0;0.01;0.031;0.022;0;;2;5;0.1;5;80;0.04;20;0;0.11;0.1
Beverages, orange breakfast drink, ready-to-drink, with added nutrients;53;0;13.2;0;85.4;8.02;0.1;0;0;0;0;0;;54;100;0.05;5;83;0.05;24;0;0.04;0
Beverages, orange drink, canned, with added vitamin C;49;0;12.34;0.07;87.47;11.03;0;0;0.002;0.002;0.003;0;;3;5;0.04;2;18;0.02;57.3;0;0.02;0
Beverages, orange-flavor drink, breakfast type, powder;386;0;98.94;0;0.14;92.31;0.4;0;0;0;0;0;;17;385;0.02;0;190;0.01;230.8;0;0;0
Beverages, orange-flavor drink, breakfast type, powder, prepared with water;49;0;12.65;0;87.15;11.8;0.1;0;0;0;0;0;;5;52;0;1;25;0.01;29.5;;0;0
Beverages, pineapple and grapefruit juice drink, canned;47;0.2;11.6;0.1;87.9;11.52;0.1;0;0.006;0.01;0.028;0;;14;7;0.31;6;61;0.06;46;0;0.01;0.1
Beverages, pineapple and orange juice drink, canned;50;1.3;11.8;0;86.9;11.59;0.1;0;0;0;0;0;;3;5;0.27;6;46;0.06;22.5;0;0.03;0.1
Beverages, rice milk, unsweetened;47;0.28;9.17;0.97;89.28;5.28;0.3;0;0;0.625;0.313;0;;39;118;0.2;11;27;0.13;0;1;0.47;0.2
Beverages, rich chocolate, powder;372;0;92.96;0;1.28;81.82;0;0;0;0;0;0;;636;909;16.36;218;0;13.64;54.5;9.1;12.27;0
Beverages, shake, fast food, strawberry;113;3.4;18.9;2.8;74.1;;0.4;;1.734;;;11;;83;113;0.11;13;182;0.36;0.8;0;;
Beverages, tea, Oolong, brewed;1;0;0.15;0;99.84;0;0;0;0;0;0;0;;3;1;0;1;12;0.01;0;0;0;0
Beverages, tea, black, brewed, prepared with distilled water;1;0;0.3;0;99.7;;0;;0.002;0.001;0.004;0;;0;0;0.01;1;21;0.01;0;;;
Beverages, tea, black, brewed, prepared with tap water;1;0;0.3;0;99.7;0;0;0;0.002;0.001;0.004;0;;3;0;0.02;3;37;0.02;0;0;0;0
Beverages, tea, black, brewed, prepared with tap water, decaffeinated;1;0;0.3;0;99.7;0;0;0;0.002;0.001;0.004;0;;3;0;0.02;3;37;0.02;0;0;0;0
Beverages, tea, black, ready to drink;0;0;0;0;97.89;0;0;0;0;0;0;0;;2;0;0;0;0;0;0;0;0;0
Beverages, tea, black, ready to drink, decaffeinated;38;0;8.75;0;91.22;7.92;0;0;0;0;0;0;;8;11;0;2;27;0.01;0;0;0;0
Beverages, tea, black, ready to drink, decaffeinated, diet;0;0;0.83;0;99.14;0;0;0;0;0;0;0;;4;11;0;2;27;0.01;0;0;0;0
Beverages, tea, black, ready-to-drink, lemon, diet;1;0;0.22;0;99.72;0;0;0;0;0;0;0;;17;0;0;0;14;0;0;0;0;0
Beverages, tea, black, ready-to-drink, lemon, sweetened;45;0;10.8;0.22;88.95;9.49;0;0;0;0;0;0;;3;4;0;1;14;0.01;0;0;0;0
Beverages, tea, black, ready-to-drink, peach, diet;1;0;0.25;0;99.68;0;0;0;0;0;0;0;;5;1;0;1;12;0;5.2;0;0;0
Beverages, tea, green, brewed, decaffeinated;0;0;0;0;99.93;0;0;0;0;0;0;0;;0;0;0;1;15;0.01;0;0;0;0
Beverages, tea, green, brewed, regular;1;0.22;0;0;99.93;0;0;0;0;0;0;0;;1;0;0.02;1;8;0.01;0;0;0;0
Beverages, tea, green, instant, decaffeinated, lemon, unsweetened, fortified with vitamin C;378;0;94.45;0;5.09;0;0;0;0;0;0;0;;0;2;0.21;3;169;0.03;1342.3;0;0;0
Beverages, tea, green, ready to drink, ginseng and honey, sweetened;30;0;7.16;0.18;92.65;6.87;0;0;0;0;0;0;;2;3;0.02;1;5;0.01;7.7;0;0;0
Beverages, tea, green, ready to drink, unsweetened;0;0;0;0;99.88;0;0;0;0;0;0;0;;7;1;0;0;19;0.01;0;0;0;0
Beverages, tea, green, ready-to-drink, citrus, diet, fortified with vitamin C;1;0;0.31;0;99.62;0;0;0;0;0;0;0;;26;1;0;0;13;0;39.3;0;0;0
Beverages, tea, green, ready-to-drink, diet;4;0;0.93;0;98.71;0.93;0;0;0;0;0;0;;6;1;0;1;5;0.01;9.5;0;0;0
Beverages, tea, green, ready-to-drink, sweetened;27;0;6.2;0.22;93.54;5.32;0;0;0;0;0;0;;21;1;0;0;12;0.01;0;0;0;0
Beverages, tea, herb, brewed, chamomile;1;0;0.2;0;99.7;0;0;0;0.002;0.001;0.005;0;;1;2;0.08;1;9;0.04;0;0;0;0
Beverages, tea, herb, other than chamomile, brewed;1;0;0.2;0;99.7;0;0;0;0.002;0.001;0.005;0;;1;2;0.08;1;9;0.04;0;0;0;0
Beverages, tea, hibiscus, brewed;0;0;0;0;99.58;0;0;0;0;0;0;0;;4;8;0.08;3;20;0.04;0;0;0;0
Beverages, tea, instant, decaffeinated, lemon, diet;338;3.3;85.4;0.6;3.5;1.88;0;0;0;0;0;0;;412;21;8.87;125;2568;0.89;0;0;0;0
Beverages, tea, instant, decaffeinated, lemon, sweetened;401;0.12;98.55;0.73;0.13;95.29;0;0;0.091;0.027;0.209;0;;5;2;0.21;3;169;0.03;0;;0;0
Beverages, tea, instant, decaffeinated, unsweetened;315;20.21;58.66;0;5.09;5.53;8.5;0;0;0;0;0;;72;118;2.26;272;6040;1.69;0;0;0;0
Beverages, tea, instant, lemon, diet;2;0.02;0.44;0;99.41;0.01;0;0;0;0;0;0;;6;3;0.05;2;14;0.01;0;0;0;0
Beverages, tea, instant, lemon, sweetened, powder;401;0.12;98.55;0.73;0.13;95.29;0.7;0;0.097;0.033;0.218;0;;5;2;0.21;3;169;0.03;0;0;0;0
Beverages, tea, instant, lemon, sweetened, prepared with water;35;0.01;8.61;0.06;91.18;8.33;0.1;0;0.008;0.002;0.018;0;;2;2;0.02;1;15;0.01;0;;0;0
Beverages, tea, instant, lemon, unsweetened;345;7.4;78.52;0.18;4.3;4.52;5;0;0.047;0.012;0.117;0;;55;28;0.75;139;3453;0.98;0;0;0.09;0
Beverages, tea, instant, lemon, with added ascorbic acid;385;0.6;97.6;0.3;0.3;;0;;0.037;0.011;0.091;0;;5;3;0.16;11;217;0.1;100;;;
Beverages, tea, instant, sweetened with sodium saccharin, lemon-flavored, powder;338;3.3;85.4;0.6;3.5;1.88;0;0;0;0;0;0;;412;21;8.87;125;2568;0.89;0;;0;0
Beverages, tea, instant, unsweetened, powder;315;20.21;58.66;0;5.09;5.53;8.5;0;0;0;0;0;;72;118;2.26;272;6040;1.69;0;0;0;0
Beverages, tea, instant, unsweetened, prepared with water;1;0.06;0.17;0;99.62;0.02;0;0;0;0;0;0;;4;3;0.01;2;18;0.01;0;0;0;0
Beverages, tea, ready-to-drink, lemon, diet;2;0;0.41;0;99.55;0;0;0;0;0;0;0;;1;0;0;0;37;0.01;0;0;0;0
Beverages, vegetable and fruit juice blend, 100% juice, with added vitamins A, C, E;46;0.3;11.15;0.01;88.4;10.37;0;0;0;0;0;0;;29;8;0.31;7;101;0.01;28.5;0;0.87;0.1
Beverages, water, bottled, PERRIER;0;0;0;0;99.9;;0;;0;0;0;0;;1;14;0;0;0;0;0;;;
Beverages, water, bottled, POLAND SPRING;0;0;0;0;100;;0;;0;0;0;0;;1;1;0.01;1;0;0;0;;;
Beverages, water, bottled, non-carbonated, CALISTOGA;0;0;0;0;100;;;;;;;;;0;0;;0;0;;;;;
Beverages, water, bottled, non-carbonated, CRYSTAL GEYSER;0;0;0;0;100;;;;;;;;;1;3;;0;0;;;;;
Beverages, water, bottled, non-carbonated, DANNON;0;0;0;0;99.98;;;;;;;;;0;3;0;1;0;0;;;;
Beverages, water, bottled, non-carbonated, EVIAN;0;0;0;0;99.97;;;;;;;;;0;8;0;2;0;0;;;;
Beverages, water, bottled, non-carbonated, PEPSI, AQUAFINA;0;0;0;0;99.97;;;;;;;;;0;0;0;0;0;0;;;;
Beverages, water, bottled, yumberry, pomegranate with anti-oxidants, zero calories;5;0;1.25;0;98.75;0;0;0;0;0;0;0;;10;0;0;0;8;0;25;0;0.56;0
Beverages, water, tap, drinking;0;0;0;0;99.9;0;0;0;0;0;0;0;;4;3;0;1;0;0.01;0;0;0;0
Beverages, water, tap, municipal;0;0;0;0;99.9;0;0;0;0;0;0;0;;3;3;0;1;1;0;0;0;0;0
Beverages, water, tap, well;0;0;0;0;99.9;;0;;;;;;;5;3;0;1;0;0.01;;;;
Beverages, yellow green colored citrus soft drink with caffeine;49;0;12.83;0;86.89;12.9;0;0;0;0;0;0;;18;13;0.02;3;2;0;0;0;0;0
Biscuits, mixed grain, refrigerated dough;263;6.1;47.4;5.6;37.8;;;;1.366;2.932;0.88;0;;670;17;2.75;30;456;0.6;0;;;
Biscuits, plain or buttermilk, dry mix;428;8;63.4;15.4;9.2;11.65;2.1;0;3.965;8.584;2.011;2;;1276;179;2.77;25;163;0.6;0.3;0;0.13;6.5
Biscuits, plain or buttermilk, dry mix, prepared;335;7.3;48.4;12.1;28.9;;1.8;;2.789;4.206;4.305;4;;955;185;2.05;25;188;0.61;0.4;;;
Biscuits, plain or buttermilk, frozen, baked;338;6.2;53.87;11.03;26.7;3.48;1.3;0;1.676;4.647;4.178;1;;942;49;3.3;17;224;0.48;0;0;1.32;4.1
Biscuits, plain or buttermilk, prepared from recipe;353;7;44.6;16.3;28.9;2.18;1.5;0;4.324;6.93;4.163;3;;580;235;2.9;18;121;0.54;0.2;;;
Biscuits, plain or buttermilk, refrigerated dough, higher fat;307;6.66;46.32;10.58;33.15;7.4;0.7;0;2.806;6.559;0.681;1;;977;51;2.48;17;162;0.5;0.1;;0.69;6.2
Biscuits, plain or buttermilk, refrigerated dough, higher fat, baked;324;6.79;49.05;11.22;29.69;8.19;2.8;0;5.514;2.309;2.688;0;;1002;27;2.57;18;152;0.41;0;0;0.67;9.5
Biscuits, plain or buttermilk, refrigerated dough, lower fat;270;6.7;43.7;7.83;37.76;7.18;2;0;3.14;2.405;0.671;0;;828;26;2.13;15;159;0.39;0.1;0;0.06;1.9
Biscuits, plain or buttermilk, refrigerated dough, lower fat, baked;319;7.8;51.6;9.1;27.7;8.14;2.3;0;3.648;2.797;0.78;0;;962;19;3.09;17;185;0.46;0;0;0.07;2.2
Bison, ground, grass-fed, cooked;179;25.45;0;8.62;65.09;0;0;0;3.489;3.293;0.402;71;;76;14;3.19;23;353;5.34;0;0;0.2;1.3
Bison, ground, grass-fed, raw;146;20.23;0.05;7.21;71.59;0;0;0;2.917;2.753;0.336;55;;70;11;2.78;21;328;4.59;0;0;0.19;1.2
Blackberries, canned, heavy syrup, solids and liquids;92;1.31;23.1;0.14;75.06;19.7;3.4;0;0.005;0.014;0.08;0;;3;21;0.65;17;99;0.18;2.8;0;0.78;13.3
Blackberries, frozen, unsweetened;64;1.18;15.67;0.43;82.21;10.67;5;0;0.015;0.041;0.245;0;;1;29;0.8;22;140;0.25;3.1;0;1.17;19.8
Blackberries, raw;43;1.39;9.61;0.49;88.15;4.88;5.3;0;0.014;0.047;0.28;0;;1;29;0.62;20;162;0.53;21;0;1.17;19.8
Blackberries, wild, raw (Alaska Native);52;0.84;9.84;1.07;88.05;3.65;3.2;0;;;;;;6;5;0.21;4;75;0.15;4.7;;0.91;5.9
Blackberry juice, canned;38;0.3;7.8;0.6;90.9;7.7;0.1;0;0.018;0.058;0.344;0;;1;12;0.48;21;135;0.41;11.3;0;0.9;15.2
Blood sausage;379;14.6;1.29;34.5;47.3;1.29;0;0;13.4;15.9;3.46;120;;680;6;6.4;8;38;1.3;0;1.3;0.13;0
Blueberries, canned, heavy syrup, solids and liquids;88;0.65;22.06;0.33;76.78;20.46;1.6;0;0.027;0.047;0.144;0;;3;5;0.33;4;40;0.07;1.1;0;0.38;6.4
Blueberries, canned, light syrup, drained;88;1.04;22.66;0.4;75.72;17.45;2.6;0;0.028;0.062;0.19;0;;3;6;0.43;4;54;0.09;0.5;0;1.38;19.9
Blueberries, dried, sweetened;317;2.5;80;2.5;14.8;67.5;7.5;0;0.2;0.405;1.3;0;;3;19;0.9;18;214;0.49;23.8;0;2.35;59.4
Blueberries, frozen, sweetened;85;0.4;21.95;0.13;77.4;19.72;2.2;0;0.011;0.018;0.057;0;;1;6;0.39;2;60;0.06;1;0;0.52;17.7
Blueberries, frozen, unsweetened (Includes foods for USDA's Food Distribution Program);51;0.42;12.17;0.64;86.59;8.45;2.7;0;0.053;0.091;0.279;0;;1;8;0.18;5;54;0.07;2.5;0;0.48;16.4
Blueberries, raw;57;0.74;14.49;0.33;84.21;9.96;2.4;0;0.028;0.047;0.146;0;;1;6;0.28;6;77;0.16;9.7;0;0.57;19.3
Blueberries, wild, canned, heavy syrup, drained;107;0.56;28.32;0.34;70.63;19.28;4.9;;;;;;;1;19;2.2;6;46;0.12;0.3;;;14.8
Blueberries, wild, frozen (Alaska Native);44;0.7;10.4;0;88.7;;;;;;;;;;15;1.1;;;;2.2;;;
Blueberries, wild, frozen (Includes foods for USDA's Food Distribution Program);57;0;13.85;0.16;85.8;;4.4;;0.03;0.02;0.09;0;;3;17;0.58;7;68;0.67;1.7;0;0.26;
Blueberries, wild, raw (Alaska Native);61;1.22;12.31;0.76;85.48;6.46;2.6;0;;;;;;6;13;0.37;7;75;0.2;18.3;0;1.69;17.2
Bockwurst, pork, veal, raw;301;14.03;2.95;25.87;54.47;1.33;1;0;10.256;13.138;2.328;93;;756;41;1.15;26;270;2.07;3.2;0;0.38;70.2
Bologna, beef;299;10.91;4.29;26.13;55.31;2.05;0;0;10.487;12.198;1.182;57;;1013;21;1.29;13;351;1.93;15.2;0.7;0.56;2.4
Bologna, beef and pork;308;15.2;5.49;24.59;51.87;4.42;0;0;9.301;10.526;1.12;60;;960;85;1.21;17;315;2.3;0.8;0.8;0;0.3
Bologna, beef and pork, low fat;230;11.5;2.6;19.3;63.4;0;0;0;7.308;9.145;1.639;39;;1108;11;0.66;12;156;1.5;0;0.5;0.22;0.3
Bologna, beef, low fat;204;11.8;5.2;14.8;65;0;0;0;5.464;6.455;0.51;44;;821;9;1;12;147;1.83;1;0.4;0.19;0.3
Bologna, chicken, pork;336;10.31;4.19;30.61;50.85;0;0;0;9.863;13.172;4.348;87;;1240;196;1.12;16;162;1.04;13.2;;0.64;0.6
Bologna, chicken, pork, beef;272;11.33;5.61;22.73;56.42;0;0;0;6.997;9.698;3.475;83;;1120;92;1.25;15;313;1.22;15.8;;0.25;0.1
Bologna, chicken, turkey, pork;298;9.88;5.65;26.18;55.25;0;0;0;7.99;10.555;4.672;80;;922;82;1.16;15;152;1.28;19.7;;0.41;0
Bologna, meat and poultry;281;10.34;6.31;23.77;55.93;1.97;0;0;7.389;10.269;4.59;92;;1379;125;1.24;15;320;1.06;0;0.8;0.59;1.7
Bologna, pork;247;15.3;0.73;19.87;60.6;0;0;0;6.839;9.732;2.107;59;;907;11;0.77;14;281;2.03;0;1.4;0.26;0.3
Bologna, pork and turkey, lite;211;13.06;3.45;16.06;64.87;0;0;0;5.46;7.548;3.051;79;;716;48;1.15;17;138;0.73;0;;;
Bologna, pork, turkey and beef;336;11.56;6.66;29.25;45.37;1.35;0;0;11.7;12.789;2.512;75;;1055;31;1.2;14;222;2.22;11;;0;
Bologna, turkey;209;11.42;4.68;16.05;64.55;2.9;0.5;0;4.355;6.836;3.854;75;;1071;123;3;16;135;1.3;13.3;0.6;0.45;0.3
Borage, cooked, boiled, drained, with salt;25;2.09;3.55;0.81;91.88;;;;0.197;0.245;0.127;0;;324;102;3.64;57;491;0.22;32.5;0;;
Borage, cooked, boiled, drained, without salt;25;2.09;3.55;0.81;91.88;;;;0.197;0.245;0.127;0;;88;102;3.64;57;491;0.22;32.5;0;;
Borage, raw;21;1.8;3.06;0.7;93;;;;0.17;0.211;0.109;0;;80;93;3.3;52;470;0.2;35;0;;
Boysenberries, canned, heavy syrup;88;0.99;22.31;0.12;76.26;;2.6;0;0.004;0.012;0.068;0;;3;18;0.43;11;90;0.19;6.2;0;;
Boysenberries, frozen, unsweetened;50;1.1;12.19;0.26;85.9;6.89;5.3;0;0.009;0.025;0.148;0;;1;27;0.85;16;139;0.22;3.1;0;0.87;7.8
Bratwurst, beef and pork, smoked;297;12.2;2;26.34;56.65;0;0;0;6.08;8;1.58;78;;848;7;1;15;283;2.47;0;;;
Bratwurst, chicken, cooked;176;19.44;0;10.35;70.28;0;0;0;;;;71;;72;11;0.87;23;211;1.43;2;;;
Bratwurst, pork, beef and turkey, lite, smoked;186;14.45;1.62;13.53;65.89;1.57;0;0;;7.165;0.846;56;;982;14;0.94;14;246;2.68;0;;;
Bratwurst, pork, beef, link;323;14.3;2.98;27.8;51.3;2.98;0;0;9.93;13.34;2.83;63;;1112;48;1.03;16;281;2.1;0;0.3;0.27;0
Bratwurst, pork, cooked;333;13.72;2.85;29.18;51.45;0;0;0;9.998;14.692;2.632;74;;846;28;0.53;21;348;3.25;0;1.1;0.26;3.4
Bratwurst, veal, cooked;341;13.99;0;31.7;53.51;0;0;0;14.94;13;1.614;79;;60;11;0.74;16;231;2.05;0;;;
Braunschweiger (a liver sausage), pork;327;14.5;3.1;28.5;50.6;0;0;0;9.307;12.731;3.193;180;;977;9;11.2;11;199;2.81;0;1.2;0.35;1.6
Bread, Italian;259;9.49;48.11;2.73;37.54;4.69;2.1;0;0.544;0.493;1.312;0;;618;105;3.45;26;124;0.79;0;0;0.29;3
Bread, banana, prepared from recipe, made with margarine;326;4.3;54.6;10.5;29.2;;1.1;0;2.237;4.48;3.13;43;;302;21;1.4;14;134;0.35;1.7;;;
Bread, blue corn, somiviki (Hopi);186;3.1;39.84;1.53;55.01;12.94;3.6;;0.289;0.347;0.779;;;9;34;1.58;43;114;0.82;;;0.34;
Bread, boston brown, canned;195;5.2;43.3;1.5;47.2;2.42;4.7;0;0.282;0.207;0.564;1;;631;70;2.1;63;318;0.5;0;0;0.32;2.5
Bread, chapati or roti, plain, commercially prepared;297;11.25;46.36;7.45;33;2.72;4.9;;1.953;1.893;1.147;;;409;93;3.01;62;266;1.57;;;0.88;
Bread, chapati or roti, whole wheat, commercially prepared, frozen;299;7.85;46.13;9.2;35.43;2.93;9.7;0;3.311;2.091;0.761;0;;298;36;2.2;56;196;1.54;0;0;0.55;3.3
Bread, cheese;408;10.42;44.83;20.83;21.13;2.08;2.1;0;6.25;4.339;9.203;10;;750;90;2.49;17;84;0.96;0;0.1;1.49;32.4
Bread, cinnamon;253;7.05;44.38;5.29;41.93;14.11;3.5;0;0;0;3.527;0;;388;71;2.54;11;74;0.49;0;0;0.5;9.5
Bread, cornbread, dry mix, enriched (includes corn muffin mix);418;7;69.5;12.2;7.8;20.34;6.5;0;3.091;6.719;1.682;2;;817;57;2.5;24;113;0.57;0.1;0;0.16;5
Bread, cornbread, dry mix, prepared with 2% milk, 80% margarine, and eggs;330;6.59;54.46;9.58;27.11;16.05;2.3;0;3.732;3.494;1.963;57;;599;135;1.85;17;133;0.67;0.1;0;0.51;3.7
Bread, cornbread, dry mix, unenriched (includes corn muffin mix);418;7;69.5;12.2;7.8;;6.5;;3.091;6.719;1.682;2;;1111;57;0.59;24;113;0.57;0.1;;;
Bread, cornbread, prepared from recipe, made with low fat (2%) milk;266;6.7;43.5;7.1;39.1;;;;1.555;1.83;3.206;40;;658;249;2.5;25;147;0.6;0.3;;;
Bread, cracked-wheat;260;8.7;49.5;3.9;35.8;;5.5;0;0.916;1.902;0.682;0;;538;43;2.81;52;177;1.24;0;;;
Bread, crumbs, dry, grated, plain;395;13.35;71.98;5.3;6.51;6.2;4.5;0;1.203;1.023;2.06;0;;732;183;4.83;43;196;1.45;0;0;0.08;6.6
Bread, crumbs, dry, grated, seasoned;383;14.13;68.49;5.48;6.35;5.74;4.9;0;1.391;1.168;2.3;1;;2100;182;4.92;46;231;1.43;2.7;0;0.26;46
Bread, egg;287;9.5;47.8;6;34.7;1.78;2.3;0;1.593;2.302;1.106;51;;380;93;3.04;19;115;0.79;0;0.4;0.26;0.9
Bread, egg, toasted;315;10.5;52.6;6.6;28.3;1.94;2.5;0;1.616;2.989;1.149;56;;417;102;3.34;21;126;0.86;0;0.5;0.29;1
Bread, french or vienna (includes sourdough);272;10.75;51.88;2.42;33;4.62;2.2;0;0.529;0.362;0.855;0;;602;52;3.91;32;117;1.04;0;0;0.21;0.7
Bread, french or vienna, toasted (includes sourdough);319;13;61.93;2.14;20.61;3.59;3.1;0;0.502;0.386;0.83;0;;720;47;3.87;31;140;1.05;0.2;0;0.19;0.5
Bread, french or vienna, whole wheat;239;8.33;49.1;1.04;39.81;0;4.2;0;0;0.18;0.576;0;;375;42;0.75;52;163;1.16;0;0;0.3;0.7
Bread, gluten-free, white, made with potato extract, rice starch, and rice flour;320;3.13;52.83;10.7;31.67;8.36;3.5;;0.339;7.363;2.218;;;528;24;0.76;11;92;0.26;;;;
Bread, gluten-free, white, made with rice flour, corn starch, and/or tapioca;248;4.31;45.78;5.24;42.99;3.53;4.3;0;0.977;2.009;0.516;0;;447;138;2.63;12;75;0.48;0;0;0.6;0.3
Bread, gluten-free, white, made with tapioca starch and brown rice flour;298;5.4;51.15;8.02;33.69;11.3;5.5;;0.629;4.721;1.957;;;515;59;0.53;25;107;0.51;;;1.61;
Bread, gluten-free, whole grain, made with tapioca starch and brown rice flour;309;7.25;49.09;9.34;32.36;9.81;4.9;;0.266;5.438;2.415;;;510;60;0.76;31;123;0.58;;;;
Bread, irish soda, prepared from recipe;290;6.6;56;5;30.1;;2.6;0;1.111;1.999;1.478;18;;398;81;2.69;23;266;0.57;0.8;;;
Bread, kneel down (Navajo);195;4.29;39.47;2.21;52.96;3.74;;;0.353;0.603;0.847;;;126;5;1.11;55;320;1.46;;;0;0.3
Bread, multi-grain (includes whole-grain);265;13.36;43.34;4.23;36.94;6.39;7.4;0;0.872;0.76;1.872;0;;381;103;2.5;78;230;1.7;0.1;0;0.37;1.4
Bread, multi-grain, toasted (includes whole-grain);288;14.52;47.11;4.6;31.46;6.94;8.1;0;0.948;0.826;2.035;0;;414;111;2.72;85;250;1.85;0.1;0;0.4;1.5
Bread, naan, plain, commercially prepared, refrigerated;291;9.62;50.43;5.65;32.6;3.55;2.2;;1.393;1.801;2.098;;;465;84;3.25;27;125;0.81;;;0.79;
Bread, naan, whole wheat, commercially prepared, refrigerated;286;10.2;46.21;6.7;34.9;3.4;4.8;0;2.907;1.946;1.258;1;;467;59;1.73;68;185;1.24;0;0;1.32;3.3
Bread, oat bran;236;10.4;39.8;4.4;44;7.7;4.5;0;0.697;1.59;1.694;0;;353;65;3.12;35;147;0.89;0;0;0.44;1.2
Bread, oat bran, toasted;259;11.4;43.7;4.8;38.5;8.46;4.9;0;0.766;1.748;1.861;0;;387;71;3.43;34;123;1.05;0;0;0.48;1.3
Bread, oatmeal;269;8.4;48.5;4.4;36.7;8.14;4;0;0.703;1.578;1.702;0;;447;66;2.7;37;142;1.02;0;0;0.48;1.5
Bread, oatmeal, toasted;292;9.2;52.7;4.8;31.2;8.84;4.3;0;0.764;1.715;1.85;0;;486;72;2.94;41;154;1.11;0.3;0;0.53;1.7
Bread, pan dulce, sweet yeast bread;367;9.42;56.38;11.58;21.54;12.5;2.3;0;2.183;3.499;1.53;30;;228;86;2.87;24;103;0.84;1.2;0;0.29;1.6
Bread, paratha, whole wheat, commercially prepared, frozen;326;6.36;45.35;13.2;33.5;4.15;9.6;0;5.826;3.837;2.484;1;;452;25;1.61;37;139;0.82;0;0;1.35;3.4
Bread, pita, white, enriched;275;9.1;55.7;1.2;32.1;1.3;2.2;0;0.166;0.105;0.535;0;;536;86;2.62;26;120;0.84;0;0;0.3;0.2
Bread, pita, white, unenriched;275;9.1;55.7;1.2;32.1;;2.2;;0.166;0.105;0.535;0;;536;86;1.4;26;120;0.84;0;;;
Bread, pita, whole-wheat;262;9.8;55.89;1.71;30.6;2.87;6.1;0;0.208;0.349;1.055;0;;421;15;3.06;69;170;1.52;0;0;0.61;1.4
Bread, potato;266;12.5;47.07;3.13;33.55;9.38;6.3;0;0;0;0;0;;375;188;2.25;28;718;1.44;0;0.1;0.47;6.8
Bread, pound cake type, pan de torta salvadoran;390;7.06;51.29;17.45;22.38;18.1;1.7;;3.042;4.411;9.424;;;390;46;2.2;19;210;0.62;;;1.42;
Bread, protein (includes gluten);245;12.1;43.8;2.2;40;1.44;3;0;0.332;0.183;1.009;0;;404;124;4.15;65;322;1.82;0;0;0.36;1.3
Bread, protein, (includes gluten), toasted;270;13.2;48.1;2.4;34;1.44;3.3;0;0.364;0.201;1.109;0;;444;136;4.56;56;346;1.17;0;0;0.36;1.3
Bread, pumpernickel;250;8.7;47.5;3.1;37.9;0.53;6.5;0;0.437;0.932;1.237;0;;596;68;2.87;54;208;1.48;0;0;0.42;0.8
"""#
}
