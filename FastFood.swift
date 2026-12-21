import Foundation

/// Base fast-food intégrée : produits phares des chaînes en France,
/// valeurs nutritionnelles officielles par portion (recherche du 15/12/2026,
/// sources dans fastfood-recherche.md). Subway écarté : données trop anciennes.
enum FastFood {
    static let rows: [OFFResult] = [
        // Aliments simples, en premier dans la recherche.
        OFFResult(name: "Pomme", brand: "", per100: Macros(kcal: 52, p: 0.3, l: 0.2, g: 14), source: "Simple", portionGrams: 150),
        OFFResult(name: "Banane", brand: "", per100: Macros(kcal: 89, p: 1.1, l: 0.3, g: 23), source: "Simple", portionGrams: 120),
        OFFResult(name: "Orange", brand: "", per100: Macros(kcal: 47, p: 0.9, l: 0.1, g: 12), source: "Simple", portionGrams: 150),
        OFFResult(name: "Œuf", brand: "", per100: Macros(kcal: 143, p: 13, l: 10, g: 1), source: "Simple", portionGrams: 60),
        OFFResult(name: "Yaourt nature", brand: "", per100: Macros(kcal: 61, p: 3.5, l: 3.3, g: 4.7), source: "Simple", portionGrams: 125),
        // Sauce tomate maison générique : absente de CIQUAL en
        // nature, valeurs de la « Sauce tomate cuisinée pour
        // pizza » CIQUAL 2025 (41,5 kcal, P 2,04, L 0,75, G 4,71),
        // la fiche générique la plus proche. Sans portionGrams :
        // défaut famille sauce = 1 c. à soupe (15 g), grammes
        // toujours proposés. Pas de coche : ce n'est pas un
        // emballage vérifié. Capture Yazio 20/12.
        OFFResult(name: "Sauce tomate, faite maison", brand: "", per100: Macros(kcal: 41.5, p: 2.04, l: 0.75, g: 4.71), source: "Simple", categories: ["Sauces"]),
        // Soupe de légumes maison générique : introuvable en
        // recherche (capture 21/12, seules les marques et une
        // fiche aberrante à 990 kcal le bol ressortaient).
        // Valeurs CIQUAL 2025 « Soupe aux légumes variés,
        // préemballée à réchauffer » (36,8 kcal, P 0,84, L 1,45,
        // G 4,5), portion 1 bol 250 g. Sans coche : pas un
        // emballage vérifié (garde isVerified « faite maison »).
        OFFResult(name: "Soupe de légumes, faite maison", brand: "", per100: Macros(kcal: 36.8, p: 0.84, l: 1.45, g: 4.5), source: "Simple", portionGrams: 250, categories: ["Soupes"]),
        OFFResult(name: "Big Mac", brand: "McDonald's", per100: Macros(kcal: 228.4, p: 11.64, l: 11.64, g: 18.10), source: "Fast-food", portionGrams: 232),
        OFFResult(name: "McChicken", brand: "McDonald's", per100: Macros(kcal: 230.9, p: 10.11, l: 10.11, g: 23.94), source: "Fast-food", portionGrams: 188),
        OFFResult(name: "Cheeseburger", brand: "McDonald's", per100: Macros(kcal: 252.1, p: 13.45, l: 10.92, g: 25.21), source: "Fast-food", portionGrams: 119),
        OFFResult(name: "Hamburger", brand: "McDonald's", per100: Macros(kcal: 241.0, p: 12.38, l: 8.48, g: 27.62), source: "Fast-food", portionGrams: 105),
        OFFResult(name: "Chicken McNuggets 4 pièces", brand: "McDonald's", per100: Macros(kcal: 245.1, p: 14.08, l: 12.68, g: 18.31), source: "Fast-food", portionGrams: 71),
        OFFResult(name: "Veggie McPlant Nuggets 4 pièces", brand: "McDonald's", per100: Macros(kcal: 286.4, p: 13.33, l: 15.15, g: 21.21), source: "Fast-food", portionGrams: 66),
        OFFResult(name: "Frites moyenne portion", brand: "McDonald's", per100: Macros(kcal: 290.3, p: 3.45, l: 14.16, g: 36.28), source: "Fast-food", portionGrams: 113),
        OFFResult(name: "Deluxe Potatoes moyenne portion", brand: "McDonald's", per100: Macros(kcal: 206.4, p: 2.55, l: 10.91, g: 23.64), source: "Fast-food", portionGrams: 110),
        OFFResult(name: "Whopper", brand: "Burger King", per100: Macros(kcal: 226.3, p: 10.07, l: 12.59, g: 17.63), source: "Fast-food", portionGrams: 278),
        OFFResult(name: "Veggie Whopper", brand: "Burger King", per100: Macros(kcal: 205.9, p: 9.34, l: 10.03, g: 19.72), source: "Fast-food", portionGrams: 289),
        OFFResult(name: "Big King", brand: "Burger King", per100: Macros(kcal: 269.3, p: 15.08, l: 15.64, g: 16.76), source: "Fast-food", portionGrams: 179),
        OFFResult(name: "Cheeseburger", brand: "Burger King", per100: Macros(kcal: 258.5, p: 13.56, l: 11.02, g: 24.58), source: "Fast-food", portionGrams: 118),
        OFFResult(name: "Steakhouse", brand: "Burger King", per100: Macros(kcal: 294.0, p: 13.12, l: 18.09, g: 19.15), source: "Fast-food", portionGrams: 282),
        OFFResult(name: "Tortilla Whopper Cheese", brand: "Burger King", per100: Macros(kcal: 289.2, p: 13.85, l: 16.92, g: 7.31), source: "Fast-food", portionGrams: 260),
        OFFResult(name: "Korean Whopper", brand: "Burger King", per100: Macros(kcal: 221.6, p: 10.61, l: 10.98, g: 20.45), source: "Fast-food", portionGrams: 264),
        OFFResult(name: "King Sundae Chocolat", brand: "Burger King", per100: Macros(kcal: 148.5, p: 2.88, l: 3.41, g: 25.00), source: "Fast-food", portionGrams: 132),
        OFFResult(name: "Colonel Original Bacon", brand: "KFC", per100: Macros(kcal: 282.7, p: 13.60, l: 11.09, g: 31.21), source: "Fast-food", portionGrams: 247),
        OFFResult(name: "Méga Giant", brand: "Quick", per100: Macros(kcal: 295.2, p: 15.67, l: 19.90, g: 13.06), source: "Fast-food", portionGrams: 291),
        OFFResult(name: "Suprême bacon - bacon de poulet", brand: "Quick", per100: Macros(kcal: 306.2, p: 15.66, l: 19.86, g: 19.10), source: "Fast-food", portionGrams: 288),
        OFFResult(name: "Suprême Spicy Chicken", brand: "Quick", per100: Macros(kcal: 255.2, p: 10.37, l: 12.69, g: 23.91), source: "Fast-food", portionGrams: 297),
        OFFResult(name: "Suprême classiQ", brand: "Quick", per100: Macros(kcal: 267.5, p: 14.27, l: 17.25, g: 15.89), source: "Fast-food", portionGrams: 302),
        OFFResult(name: "Giant Max", brand: "Quick", per100: Macros(kcal: 305.6, p: 13.12, l: 20.14, g: 17.67), source: "Fast-food", portionGrams: 215),
        OFFResult(name: "Long chicken", brand: "Quick", per100: Macros(kcal: 258.8, p: 10.74, l: 12.65, g: 24.51), source: "Fast-food", portionGrams: 204),
        OFFResult(name: "Long fish", brand: "Quick", per100: Macros(kcal: 246.6, p: 12.40, l: 11.72, g: 22.06), source: "Fast-food", portionGrams: 204),
        OFFResult(name: "Giant Original", brand: "Quick", per100: Macros(kcal: 296.2, p: 14.73, l: 19.67, g: 14.67), source: "Fast-food", portionGrams: 184),
        OFFResult(name: "Cheeseburger", brand: "Quick", per100: Macros(kcal: 251.4, p: 13.69, l: 10.27, g: 25.23), source: "Fast-food", portionGrams: 111),
        OFFResult(name: "Junior Giant", brand: "Quick", per100: Macros(kcal: 288.5, p: 13.20, l: 16.23, g: 21.31), source: "Fast-food", portionGrams: 122),
        OFFResult(name: "Hamburger", brand: "Quick", per100: Macros(kcal: 244.1, p: 13.96, l: 9.46, g: 25.23), source: "Fast-food", portionGrams: 111),
        OFFResult(name: "Wrap Giant Veggie", brand: "Quick", per100: Macros(kcal: 312.2, p: 8.65, l: 18.24, g: 27.03), source: "Fast-food", portionGrams: 148),
        OFFResult(name: "Moyenne Frite", brand: "Quick", per100: Macros(kcal: 266.7, p: 3.33, l: 11.89, g: 35.14), source: "Fast-food", portionGrams: 111),
        OFFResult(name: "Chicken dips (par 4)", brand: "Quick", per100: Macros(kcal: 234.2, p: 13.95, l: 10.79, g: 19.74), source: "Fast-food", portionGrams: 76),
        OFFResult(name: "Pizza Reine Classique Medium (pour 100 g)", brand: "Domino's", per100: Macros(kcal: 227.0, p: 9.80, l: 7.00, g: 30.00), source: "Fast-food", portionGrams: 100),
        OFFResult(name: "Pizza Orientale Classique Medium (pour 100 g)", brand: "Domino's", per100: Macros(kcal: 221.0, p: 8.40, l: 7.60, g: 29.00), source: "Fast-food", portionGrams: 100),
        OFFResult(name: "Pizza Campagnarde Classique Medium (pour 100 g)", brand: "Domino's", per100: Macros(kcal: 269.0, p: 13.00, l: 11.00, g: 28.00), source: "Fast-food", portionGrams: 100),
        OFFResult(name: "Pizza Savoyarde Classique Medium (pour 100 g)", brand: "Domino's", per100: Macros(kcal: 274.0, p: 10.00, l: 12.00, g: 30.00), source: "Fast-food", portionGrams: 100),
        OFFResult(name: "Pizza Originale Pepperoni Classique Medium (pour 100 g)", brand: "Domino's", per100: Macros(kcal: 272.0, p: 11.00, l: 10.00, g: 34.00), source: "Fast-food", portionGrams: 100),
        OFFResult(name: "Pizza Classique Jambon Cheesy Medium (pour 100 g)", brand: "Domino's", per100: Macros(kcal: 245.0, p: 13.00, l: 10.00, g: 25.00), source: "Fast-food", portionGrams: 100),
        OFFResult(name: "Pizza Cannibale Medium Pan (pour 100 g ; entière 725 g)", brand: "Domino's", per100: Macros(kcal: 263.0, p: 10.84, l: 9.80, g: 32.03), source: "Fast-food", portionGrams: 100),
        OFFResult(name: "Tacos M (1 viande)", brand: "O'Tacos", per100: Macros(kcal: 267.0, p: 8.60, l: 15.16, g: 23.30), source: "Fast-food", portionGrams: 442),
        OFFResult(name: "Tacos L (2 viandes)", brand: "O'Tacos", per100: Macros(kcal: 267.0, p: 8.59, l: 15.20, g: 23.35), source: "Fast-food", portionGrams: 454),
        OFFResult(name: "Tacos XL (3 viandes)", brand: "O'Tacos", per100: Macros(kcal: 267.0, p: 8.55, l: 15.05, g: 23.34), source: "Fast-food", portionGrams: 784),
        OFFResult(name: "Royal Cheese", brand: "McDonald's", per100: Macros(kcal: 525, p: 31, l: 27, g: 39), source: "Fast-food", portionGrams: 100),
        OFFResult(name: "CBO", brand: "McDonald's", per100: Macros(kcal: 659, p: 27, l: 35, g: 57), source: "Fast-food", portionGrams: 100),
        OFFResult(name: "280 Original", brand: "McDonald's", per100: Macros(kcal: 772, p: 44, l: 41, g: 55), source: "Fast-food", portionGrams: 100),
        OFFResult(name: "Filet-O-Fish", brand: "McDonald's", per100: Macros(kcal: 329, p: 15, l: 14, g: 36), source: "Fast-food", portionGrams: 100),
        OFFResult(name: "Double Cheeseburger", brand: "McDonald's", per100: Macros(kcal: 442, p: 27, l: 23, g: 31), source: "Fast-food", portionGrams: 100),
        OFFResult(name: "Croque McDo", brand: "McDonald's", per100: Macros(kcal: 255, p: 13, l: 9.7, g: 28), source: "Fast-food", portionGrams: 100),
        OFFResult(name: "Chicken McNuggets 6 pièces", brand: "McDonald's", per100: Macros(kcal: 262, p: 15, l: 13, g: 19), source: "Fast-food", portionGrams: 100),
        OFFResult(name: "Frites grande portion", brand: "McDonald's", per100: Macros(kcal: 434, p: 5.1, l: 21, g: 54), source: "Fast-food", portionGrams: 100),
        OFFResult(name: "CBK", brand: "Burger King", per100: Macros(kcal: 795, p: 30, l: 46, g: 62), source: "Fast-food", portionGrams: 100),
        OFFResult(name: "Double Whopper Cheese", brand: "Burger King", per100: Macros(kcal: 934, p: 52, l: 58, g: 49), source: "Fast-food", portionGrams: 100),
        OFFResult(name: "King Nuggets 7 pièces", brand: "Burger King", per100: Macros(kcal: 260, p: 15, l: 11, g: 25), source: "Fast-food", portionGrams: 100),
        OFFResult(name: "Onion Rings 6 pièces", brand: "Burger King", per100: Macros(kcal: 251, p: 4.3, l: 11, g: 35), source: "Fast-food", portionGrams: 100),
        OFFResult(name: "Colonel Original", brand: "KFC", per100: Macros(kcal: 607.2, p: 29.5, l: 30, g: 56.4), source: "Fast-food", portionGrams: 100),
        OFFResult(name: "Tower Cheese & Bacon", brand: "KFC", per100: Macros(kcal: 706.3, p: 29.5, l: 29.3, g: 78.5), source: "Fast-food", portionGrams: 100),
        OFFResult(name: "Crispy Burger", brand: "KFC", per100: Macros(kcal: 384.6, p: 19.2, l: 15.9, g: 39.6), source: "Fast-food", portionGrams: 100),
        OFFResult(name: "Krunchy", brand: "KFC", per100: Macros(kcal: 334.1, p: 16.9, l: 13.9, g: 34.3), source: "Fast-food", portionGrams: 100),
        OFFResult(name: "Boxmaster Original", brand: "KFC", per100: Macros(kcal: 685.6, p: 30.1, l: 35.7, g: 59.2), source: "Fast-food", portionGrams: 100),
        OFFResult(name: "2 Tenders", brand: "KFC", per100: Macros(kcal: 292.1, p: 20.2, l: 17, g: 14), source: "Fast-food", portionGrams: 100),
        OFFResult(name: "3 Hot Wings", brand: "KFC", per100: Macros(kcal: 485.8, p: 22.7, l: 36.2, g: 17.4), source: "Fast-food", portionGrams: 100),
        OFFResult(name: "Coca-Cola moyen 40 cl", brand: "McDonald's", per100: Macros(kcal: 40.5, p: 0, l: 0, g: 10.6), source: "Fast-food", portionGrams: 400),
        OFFResult(name: "Coca-Cola Cherry moyen 40 cl", brand: "McDonald's", per100: Macros(kcal: 42, p: 0, l: 0, g: 10.6), source: "Fast-food", portionGrams: 400),
        OFFResult(name: "Coca-Cola sans sucres moyen 40 cl", brand: "McDonald's", per100: Macros(kcal: 0.5, p: 0, l: 0, g: 0), source: "Fast-food", portionGrams: 400),
        OFFResult(name: "Sundae vanille nappage chocolat", brand: "McDonald's", per100: Macros(kcal: 209, p: 4.77, l: 7.68, g: 29.7), source: "Fast-food", portionGrams: 155),
        OFFResult(name: "Sundae vanille nappage caramel", brand: "McDonald's", per100: Macros(kcal: 210, p: 4.8, l: 6.1, g: 34.8), source: "Fast-food", portionGrams: 155),
        // Boulangerie : valeurs moyennes par pièce (base CIQUAL quand elle existe).
        OFFResult(name: "Pain au chocolat", brand: "Boulangerie", per100: Macros(kcal: 425, p: 7.5, l: 21, g: 51), source: "Boulangerie", portionGrams: 80),
        OFFResult(name: "Croissant pur beurre", brand: "Boulangerie", per100: Macros(kcal: 420, p: 6.61, l: 22.6, g: 45.7), source: "Boulangerie", portionGrams: 60),
        OFFResult(name: "Pain aux raisins", brand: "Boulangerie", per100: Macros(kcal: 345, p: 5.81, l: 11.5, g: 53.4), source: "Boulangerie", portionGrams: 100),
        OFFResult(name: "Chausson aux pommes", brand: "Boulangerie", per100: Macros(kcal: 360, p: 4.17, l: 18.7, g: 42.2), source: "Boulangerie", portionGrams: 100),
        OFFResult(name: "Brioche nature", brand: "Boulangerie", per100: Macros(kcal: 420, p: 11.3, l: 19.1, g: 50.7), source: "Boulangerie", portionGrams: 60),
        OFFResult(name: "Flan pâtissier", brand: "Boulangerie", per100: Macros(kcal: 211, p: 3.97, l: 6.85, g: 33.2), source: "Boulangerie", portionGrams: 120),
        OFFResult(name: "Sandwich baguette jambon beurre", brand: "Boulangerie", per100: Macros(kcal: 254, p: 10.4, l: 6, g: 38.8), source: "Boulangerie", portionGrams: 200),
        OFFResult(name: "Quiche lorraine", brand: "Boulangerie", per100: Macros(kcal: 269, p: 8.39, l: 16.4, g: 21.5), source: "Boulangerie", portionGrams: 150),
        // Glaces et desserts de restaurant : 1 portion moyenne.
        OFFResult(name: "Boule de glace", brand: "Dessert", per100: Macros(kcal: 191, p: 2.55, l: 8.4, g: 26.1), source: "Dessert", portionGrams: 60),
        OFFResult(name: "Coupe de glace 2 boules chantilly", brand: "Dessert", per100: Macros(kcal: 210, p: 2.8, l: 10, g: 27), source: "Dessert", portionGrams: 150),
        OFFResult(name: "Sorbet", brand: "Dessert", per100: Macros(kcal: 133, p: 0.14, l: 1.77, g: 29.1), source: "Dessert", portionGrams: 60),
        OFFResult(name: "Glace en cône", brand: "Dessert", per100: Macros(kcal: 290, p: 3.51, l: 13.5, g: 36.8), source: "Dessert", portionGrams: 90),
        OFFResult(name: "Tiramisu", brand: "Dessert", per100: Macros(kcal: 280, p: 5, l: 16, g: 27), source: "Dessert", portionGrams: 100),
        OFFResult(name: "Crème brûlée", brand: "Dessert", per100: Macros(kcal: 269, p: 4.44, l: 20.1, g: 17.5), source: "Dessert", portionGrams: 100),
        OFFResult(name: "Mousse au chocolat", brand: "Dessert", per100: Macros(kcal: 319, p: 7.38, l: 21.1, g: 23.8), source: "Dessert", portionGrams: 80),
        OFFResult(name: "Fondant au chocolat", brand: "Dessert", per100: Macros(kcal: 380, p: 6, l: 22, g: 38), source: "Dessert", portionGrams: 90),
        OFFResult(name: "Tarte au citron", brand: "Dessert", per100: Macros(kcal: 320, p: 5, l: 16, g: 39), source: "Dessert", portionGrams: 110),
        OFFResult(name: "Profiteroles", brand: "Dessert", per100: Macros(kcal: 300, p: 6, l: 17, g: 31), source: "Dessert", portionGrams: 120),
        OFFResult(name: "Cheesecake", brand: "Dessert", per100: Macros(kcal: 337, p: 5.44, l: 19.7, g: 34.1), source: "Dessert", portionGrams: 110),
        OFFResult(name: "Brownie", brand: "Dessert", per100: Macros(kcal: 458, p: 5.94, l: 25.4, g: 50.6), source: "Dessert", portionGrams: 60),
        OFFResult(name: "Crêpe au sucre", brand: "Dessert", per100: Macros(kcal: 406, p: 6.62, l: 15.8, g: 58.7), source: "Dessert", portionGrams: 80),
        OFFResult(name: "Gaufre", brand: "Dessert", per100: Macros(kcal: 301, p: 8, l: 13.4, g: 36.1), source: "Dessert", portionGrams: 100),
        OFFResult(name: "Crêpe au Nutella", brand: "Dessert", per100: Macros(kcal: 388, p: 7.76, l: 15.1, g: 54.3), source: "Dessert", portionGrams: 100),
        OFFResult(name: "Cookie", brand: "Dessert", per100: Macros(kcal: 480, p: 6, l: 24, g: 60), source: "Dessert", portionGrams: 50),
        OFFResult(name: "Donut", brand: "Dessert", per100: Macros(kcal: 450, p: 6, l: 25, g: 50), source: "Dessert", portionGrams: 60),
        OFFResult(name: "Chocolat viennois", brand: "Boisson", per100: Macros(kcal: 110, p: 3, l: 6, g: 12), source: "Boisson", portionGrams: 250),
        OFFResult(name: "Bubble tea", brand: "Boisson", per100: Macros(kcal: 90, p: 1, l: 2, g: 18), source: "Boisson", portionGrams: 500),
        OFFResult(name: "Pinte de bière", brand: "Boisson", per100: Macros(kcal: 43, p: 0.5, l: 0, g: 3.6), source: "Boisson", portionGrams: 500),
        OFFResult(name: "Demi de bière", brand: "Boisson", per100: Macros(kcal: 43, p: 0.5, l: 0, g: 3.6), source: "Boisson", portionGrams: 250),
        OFFResult(name: "Jus de fruits pressé", brand: "Boisson", per100: Macros(kcal: 45, p: 0.7, l: 0.2, g: 10), source: "Boisson", portionGrams: 250),
        OFFResult(name: "Cappuccino", brand: "Boisson", per100: Macros(kcal: 40, p: 2, l: 2, g: 3.5), source: "Boisson", portionGrams: 200),
        OFFResult(name: "Latte", brand: "Boisson", per100: Macros(kcal: 55, p: 2.8, l: 2.8, g: 4.5), source: "Boisson", portionGrams: 300),
        OFFResult(name: "Verre de vin rouge", brand: "Boisson", per100: Macros(kcal: 85, p: 0.1, l: 0, g: 2.6), source: "Boisson", portionGrams: 150),
        OFFResult(name: "Verre de vin blanc", brand: "Boisson", per100: Macros(kcal: 82, p: 0.1, l: 0, g: 2.5), source: "Boisson", portionGrams: 150),
        OFFResult(name: "Mojito", brand: "Boisson", per100: Macros(kcal: 80, p: 0, l: 0, g: 12), source: "Boisson", portionGrams: 250),
        OFFResult(name: "Milkshake", brand: "Boisson", per100: Macros(kcal: 110, p: 3, l: 4, g: 16), source: "Boisson", portionGrams: 400),
        OFFResult(name: "Steak frites", brand: "Restaurant", per100: Macros(kcal: 243, p: 12.9, l: 12.9, g: 17.1), source: "Restaurant", portionGrams: 350),
        OFFResult(name: "Moules frites", brand: "Restaurant", per100: Macros(kcal: 125, p: 6.7, l: 5.0, g: 11.7), source: "Restaurant", portionGrams: 600),
        OFFResult(name: "Entrecôte frites", brand: "Restaurant", per100: Macros(kcal: 262, p: 12.5, l: 16.2, g: 15.0), source: "Restaurant", portionGrams: 400),
        OFFResult(name: "Tartare de bœuf frites", brand: "Restaurant", per100: Macros(kcal: 229, p: 11.4, l: 12.9, g: 15.7), source: "Restaurant", portionGrams: 350),
        OFFResult(name: "Burger de restaurant frites", brand: "Restaurant", per100: Macros(kcal: 244, p: 10.0, l: 13.3, g: 18.9), source: "Restaurant", portionGrams: 450),
        OFFResult(name: "Poulet rôti frites", brand: "Restaurant", per100: Macros(kcal: 211, p: 12.2, l: 11.1, g: 14.4), source: "Restaurant", portionGrams: 450),
        OFFResult(name: "Magret de canard", brand: "Restaurant", per100: Macros(kcal: 250, p: 13.3, l: 18.3, g: 8.3), source: "Restaurant", portionGrams: 300),
        OFFResult(name: "Blanquette de veau riz", brand: "Restaurant", per100: Macros(kcal: 167, p: 8.9, l: 7.8, g: 14.4), source: "Restaurant", portionGrams: 450),
        OFFResult(name: "Bœuf bourguignon", brand: "Restaurant", per100: Macros(kcal: 178, p: 10.0, l: 8.9, g: 12.2), source: "Restaurant", portionGrams: 450),
        OFFResult(name: "Couscous royal", brand: "Restaurant", per100: Macros(kcal: 158, p: 8.3, l: 5.8, g: 18.3), source: "Restaurant", portionGrams: 600),
        OFFResult(name: "Paella", brand: "Restaurant", per100: Macros(kcal: 170, p: 8.0, l: 6.0, g: 20.0), source: "Restaurant", portionGrams: 500),
        OFFResult(name: "Raclette", brand: "Restaurant", per100: Macros(kcal: 240, p: 11.0, l: 17.0, g: 12.0), source: "Restaurant", portionGrams: 500),
        OFFResult(name: "Fondue savoyarde", brand: "Restaurant", per100: Macros(kcal: 275, p: 12.5, l: 18.8, g: 12.5), source: "Restaurant", portionGrams: 400),
        OFFResult(name: "Tartiflette", brand: "Restaurant", per100: Macros(kcal: 238, p: 8.8, l: 15.0, g: 16.2), source: "Restaurant", portionGrams: 400),
        OFFResult(name: "Choucroute garnie", brand: "Restaurant", per100: Macros(kcal: 150, p: 7.5, l: 10.0, g: 7.5), source: "Restaurant", portionGrams: 600),
        OFFResult(name: "Kebab frites", brand: "Restaurant", per100: Macros(kcal: 220, p: 9.0, l: 11.0, g: 20.0), source: "Restaurant", portionGrams: 500),
        OFFResult(name: "Pâtes carbonara", brand: "Restaurant", per100: Macros(kcal: 238, p: 8.8, l: 12.5, g: 22.5), source: "Restaurant", portionGrams: 400),
        OFFResult(name: "Pâtes bolognaise", brand: "Restaurant", per100: Macros(kcal: 200, p: 8.8, l: 7.5, g: 23.8), source: "Restaurant", portionGrams: 400),
        OFFResult(name: "Pizza de restaurant", brand: "Restaurant", per100: Macros(kcal: 244, p: 10.0, l: 8.9, g: 31.1), source: "Restaurant", portionGrams: 450),
        OFFResult(name: "Salade César", brand: "Restaurant", per100: Macros(kcal: 186, p: 11.4, l: 11.4, g: 8.6), source: "Restaurant", portionGrams: 350),
        OFFResult(name: "Salade de chèvre chaud", brand: "Restaurant", per100: Macros(kcal: 200, p: 7.1, l: 12.9, g: 12.9), source: "Restaurant", portionGrams: 350),
        OFFResult(name: "Soupe à l'oignon gratinée", brand: "Restaurant", per100: Macros(kcal: 129, p: 4.3, l: 5.7, g: 12.9), source: "Restaurant", portionGrams: 350),
        OFFResult(name: "Escargots de Bourgogne x6", brand: "Restaurant", per100: Macros(kcal: 208, p: 12.5, l: 15.0, g: 6.7), source: "Restaurant", portionGrams: 120),
        OFFResult(name: "Foie gras toast", brand: "Restaurant", per100: Macros(kcal: 375, p: 8.3, l: 33.3, g: 10.0), source: "Restaurant", portionGrams: 120),
        OFFResult(name: "Huîtres x6", brand: "Restaurant", per100: Macros(kcal: 78, p: 8.9, l: 2.2, g: 4.4), source: "Restaurant", portionGrams: 90),
        OFFResult(name: "Assiette de sushis 12 pièces", brand: "Restaurant", per100: Macros(kcal: 150, p: 6.7, l: 2.7, g: 23.3), source: "Restaurant", portionGrams: 300),
        OFFResult(name: "Makis x8", brand: "Restaurant", per100: Macros(kcal: 150, p: 5.0, l: 2.5, g: 27.5), source: "Restaurant", portionGrams: 200),
        OFFResult(name: "Poke bowl", brand: "Restaurant", per100: Macros(kcal: 144, p: 7.8, l: 4.4, g: 17.8), source: "Restaurant", portionGrams: 450),
        OFFResult(name: "Pad thaï", brand: "Restaurant", per100: Macros(kcal: 189, p: 7.8, l: 7.8, g: 21.1), source: "Restaurant", portionGrams: 450),
        OFFResult(name: "Nems x4", brand: "Restaurant", per100: Macros(kcal: 219, p: 7.5, l: 11.2, g: 21.9), source: "Restaurant", portionGrams: 160),
        OFFResult(name: "Samoussas x4", brand: "Restaurant", per100: Macros(kcal: 238, p: 6.2, l: 12.5, g: 25.0), source: "Restaurant", portionGrams: 160),
        OFFResult(name: "Ramen", brand: "Restaurant", per100: Macros(kcal: 117, p: 5.8, l: 4.2, g: 13.3), source: "Restaurant", portionGrams: 600),
        OFFResult(name: "Fish and chips", brand: "Restaurant", per100: Macros(kcal: 211, p: 8.9, l: 11.1, g: 17.8), source: "Restaurant", portionGrams: 450),
        OFFResult(name: "Croque-monsieur frites", brand: "Restaurant", per100: Macros(kcal: 243, p: 10.0, l: 12.9, g: 20.0), source: "Restaurant", portionGrams: 350),
        OFFResult(name: "Omelette frites", brand: "Restaurant", per100: Macros(kcal: 214, p: 8.6, l: 12.9, g: 17.1), source: "Restaurant", portionGrams: 350),
        OFFResult(name: "Assiette de fromages", brand: "Restaurant", per100: Macros(kcal: 375, p: 20.8, l: 29.2, g: 1.7), source: "Restaurant", portionGrams: 120),
        OFFResult(name: "Plateau de charcuterie", brand: "Restaurant", per100: Macros(kcal: 367, p: 20.0, l: 30.0, g: 2.0), source: "Restaurant", portionGrams: 150),
        OFFResult(name: "Apéritif chips et cacahuètes", brand: "Restaurant", per100: Macros(kcal: 562, p: 12.5, l: 37.5, g: 43.8), source: "Restaurant", portionGrams: 80),
        // Bonbons Haribo classiques, valeurs étiquette contrôlées
        // le 18/12/2026 (site Haribo et fiches produit) : la
        // recherche « Haribo » ne ramenait aucun résultat quand
        // l'index en ligne ne répondait pas, alors que ce sont
        // des classiques. Embarqués et vérifiés, portion 25 g
        // (portion de référence des emballages), grammes et
        // pièce toujours proposés. Provenance jamais affichée.
        OFFResult(name: "Dragibus", brand: "Haribo", per100: Macros(kcal: 380, p: 0.5, l: 0.5, g: 95, sugars: 62, saturatedFat: 0.1, salt: 0.12), source: "Classiques", portionGrams: 25, categories: ["Bonbons"], verified: true),
        OFFResult(name: "Tagada", brand: "Haribo", per100: Macros(kcal: 363, p: 2.6, l: 0.5, g: 88, sugars: 74, saturatedFat: 0.1, salt: 0.01), source: "Classiques", portionGrams: 25, categories: ["Bonbons"], verified: true),
        OFFResult(name: "Schtroumpfs", brand: "Haribo", per100: Macros(kcal: 332, p: 6.6, l: 0.5, g: 75, sugars: 43, saturatedFat: 0.1, salt: 0.03), source: "Classiques", portionGrams: 25, categories: ["Bonbons"], verified: true),
        OFFResult(name: "Croco", brand: "Haribo", per100: Macros(kcal: 345, p: 5.7, l: 0.5, g: 79, sugars: 51, saturatedFat: 0.1, salt: 0.03), source: "Classiques", portionGrams: 25, categories: ["Bonbons"], verified: true),
        OFFResult(name: "L'Ours d'Or", brand: "Haribo", per100: Macros(kcal: 343, p: 6.9, l: 0.5, g: 77, sugars: 46, saturatedFat: 0.1, salt: 0.07), source: "Classiques", portionGrams: 25, categories: ["Bonbons"], verified: true),
        OFFResult(name: "Happy Cola", brand: "Haribo", per100: Macros(kcal: 335, p: 6.3, l: 0.5, g: 76, sugars: 45, saturatedFat: 0.1, salt: 0.18), source: "Classiques", portionGrams: 25, categories: ["Bonbons"], verified: true),
        OFFResult(name: "Chamallows", brand: "Haribo", per100: Macros(kcal: 333, p: 3.5, l: 0.5, g: 80, sugars: 68, saturatedFat: 0.1, salt: 0.02), source: "Classiques", portionGrams: 25, categories: ["Bonbons"], verified: true),
        // Skyr nature Danone, valeurs relevées sur l'emballage de
        // Mickaël le 19/12/2026 (215 kJ / 51 kcal pour 100 g) : la
        // fiche en ligne du même code-barres affichait 41 kcal,
        // incohérents avec ses propres macros (50,5 recalculées),
        // et portait pourtant la coche. Embarqué et vérifié,
        // portion pot de 100 g ; au scan de ce code exact, cette
        // fiche prime sur celle en ligne. Provenance jamais affichée.
        OFFResult(name: "Skyr nature", brand: "Danone", per100: Macros(kcal: 51, p: 9.0, l: 0.1, g: 3.4, sugars: 3.4, saturatedFat: 0.1, salt: 0.09), source: "Classiques", portionGrams: 100, categories: ["Yaourts", "Skyr"], verified: true, barcode: "3033492056641"),
    ]

    /// Même classement que la base générique : exact/simple d'abord,
    /// préparations ensuite (score partagé, frontière de mot quand
    /// c'est possible, sous-chaîne admise pour les noms composés).
    static func search(_ q: String) -> [OFFResult] {
        let needle = normalizeFoodName(q).trimmingCharacters(in: .whitespaces)
        guard !needle.isEmpty else { return [] }
        let matched = rows.enumerated().filter { (_, r) in
            foodNameRank(name: r.name, query: q) < 4
                || foodNameRank(name: r.brand, query: q) < 3
                || normalizeFoodName(r.name + " " + r.brand)
                    .replacingOccurrences(of: " ", with: "")
                    .contains(needle.replacingOccurrences(of: " ", with: ""))
        }
        return matched
            .map { (foodRelevanceScore(name: $0.element.name, query: q), $0.offset, $0.element) }
            .sorted { ($0.0, $0.1) < ($1.0, $1.1) }
            .map { item in
                // Catégorie interne déduite du nom et du rayon
                // (Boulangerie, Dessert, Boisson, Restaurant,
                // fast-food) : unités logiques comme partout,
                // provenance jamais affichée.
                var r = item.2
                r.categories = mergedFoodCategories(
                    r.categories, name: r.name, brand: r.brand,
                    sourceHint: r.source)
                return r
            }
    }
}



