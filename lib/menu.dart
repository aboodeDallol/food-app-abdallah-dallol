class AddOn {
  const AddOn(this.name, this.cents);
  final String name;
  final int cents;
}

class Food {
  const Food(
    this.id,
    this.title,
    this.name,
    this.category,
    this.cents,
    this.rating,
    this.reviews,
    this.minutes,
    this.description, {
    this.addOns = const [],
  });
  final String id, title, name, category, rating, minutes, description;
  final int cents, reviews;
  final List<AddOn> addOns;
}

const menu = <Food>[
  Food(
    'burger',
    'Truffle Burger',
    'Truffle Smash Burger',
    'Burgers',
    1450,
    '4.8',
    120,
    '15–20 min',
    'Double smashed beef patties, melted cheddar, sautéed wild truffles, and house truffle aioli on a toasted brioche bun.',
    addOns: [
      AddOn('Extra Cheddar', 150),
      AddOn('Crispy Bacon', 200),
      AddOn('Truffle Fries', 350),
    ],
  ),
  Food(
    'pizza',
    'Margherita Pizza',
    'Margherita Pizza',
    'Pizza',
    1600,
    '4.9',
    98,
    '20–25 min',
    'Tomato sauce, fresh mozzarella, and basil on a crisp stone-baked crust.',
    addOns: [
      AddOn('Extra Cheddar', 150),
      AddOn('Crispy Bacon', 200),
      AddOn('Truffle Fries', 350),
    ],
  ),
  Food(
    'pasta',
    'Pesto Pasta',
    'Pesto Pasta',
    'Pasta',
    1500,
    '4.7',
    82,
    '15–20 min',
    'Pasta tossed in basil pesto with parmesan and toasted pine nuts.',
    addOns: [
      AddOn('Extra Cheddar', 150),
      AddOn('Crispy Bacon', 200),
      AddOn('Truffle Fries', 350),
    ],
  ),
  Food(
    'bowl',
    'Crispy Bowl',
    'Crispy Bowl',
    'Salads',
    1350,
    '4.8',
    74,
    '10–15 min',
    'Crunchy chickpeas, greens, egg, and roasted vegetables with lemon dressing.',
    addOns: [
      AddOn('Extra Cheddar', 150),
      AddOn('Crispy Bacon', 200),
      AddOn('Truffle Fries', 350),
    ],
  ),
  Food(
    'fries',
    'Garlic Fries',
    'Garlic Fries',
    'Sides',
    700,
    '4.8',
    43,
    '10–15 min',
    'Golden fries with garlic, parsley, and a pinch of sea salt.',
    addOns: [
      AddOn('Extra Cheddar', 150),
      AddOn('Crispy Bacon', 200),
      AddOn('Truffle Fries', 350),
    ],
  ),
];

const categories = ['All', 'Burgers', 'Pizza', 'Pasta', 'Salads', 'Sides'];

class CartLine {
  const CartLine(this.food, this.quantity, this.addOns);
  final Food food;
  final int quantity;
  final Set<AddOn> addOns;
  int get unitPrice =>
      food.cents + addOns.fold(0, (sum, item) => sum + item.cents);
  int get total => unitPrice * quantity;
  CartLine withQuantity(int value) => CartLine(food, value, addOns);
}

String money(int cents) =>
    '\$${cents ~/ 100}.${(cents % 100).toString().padLeft(2, '0')}';
