import 'package:flutter/material.dart';

import 'menu.dart';

const orange = Color(0xFFFF7417);       // Primary orange #FF7417
const paper = Color(0xFFF8F5EF);        // Background #F8F5EF
const ink = Color(0xFF171717);          // Primary text #171717
const muted = Color(0xFF777777);        // Secondary text #777777
const line = Color(0xFFE8E3DA);         // Borders #E8E3DA

void main() => runApp(const FoodDeliveryApp());

class FoodDeliveryApp extends StatelessWidget {
  const FoodDeliveryApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Food Delivery',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: paper,
      colorScheme: ColorScheme.fromSeed(seedColor: orange),
      textTheme: ThemeData.light().textTheme.apply(
        bodyColor: ink,
        displayColor: ink,
      ),
      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: paper,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        iconTheme: IconThemeData(color: ink),
        titleTextStyle: TextStyle(
          color: ink,
          fontSize: 18,
          fontWeight: FontWeight.w700,
        ),
      ),
    ),
    home: const MenuFlow(),
  );
}

// The root owns the cart. Every change happens through setState.
class MenuFlow extends StatefulWidget {
  const MenuFlow({super.key});
  @override
  State<MenuFlow> createState() => _MenuFlowState();
}

class _MenuFlowState extends State<MenuFlow> {
  final Map<String, CartLine> cart = {};
  String category = 'All';
  String query = '';
  bool showCart = false;
  Food? selected;
  final search = TextEditingController();
  int get itemCount => cart.values.fold(0, (sum, row) => sum + row.quantity);

  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  void editFood(Food food) {
    FocusScope.of(context).unfocus();
    ScaffoldMessenger.of(context).removeCurrentSnackBar();
    setState(() => selected = food);
  }

  void addFood(Food food, int quantity, Set<AddOn> addOns) {
    setState(() {
      cart[food.id] = CartLine(
        food,
        (cart[food.id]?.quantity ?? 0) + quantity,
        Set.unmodifiable(addOns),
      );
      selected = null;
    });
    final messenger = ScaffoldMessenger.of(context);
    messenger.removeCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text('${food.title} added to cart'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void quickAdd(Food food) => addFood(food, 1, cart[food.id]?.addOns ?? {});

  void goHome() => setState(() {
    selected = null;
    showCart = false;
  });

  void openCart() {
    FocusScope.of(context).unfocus();
    ScaffoldMessenger.of(context).removeCurrentSnackBar();
    setState(() => showCart = true);
  }

  Future<void> placeOrder() async {
    final accepted = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Place demo order?'),
        content: const Text(
          'This is a training app. No payment or delivery will take place.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Place demo order'),
          ),
        ],
      ),
    );
    if (accepted != true || !mounted) return;
    setState(cart.clear);
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Demo order placed.')));
  }

  @override
  Widget build(BuildContext context) {
    final food = selected;
    final visible = menu.where((food) {
      final match = food.name.toLowerCase().contains(query);
      return match && (category == 'All' || food.category == category);
    }).toList();
    return PopScope(
      canPop: !showCart && food == null,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) goHome();
      },
      child: Scaffold(
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: showCart
                  ? CartPage(
                      lines: cart.values.toList(),
                      onBack: goHome,
                      onOrder: placeOrder,
                      onQuantity: (item, quantity) {
                        if (quantity >= 1) {
                          setState(
                            () => cart[item.food.id] = item.withQuantity(
                              quantity,
                            ),
                          );
                        }
                      },
                      onRemove: (item) =>
                          setState(() => cart.remove(item.food.id)),
                    )
                  : food != null
                  ? ItemPage(
                      key: ValueKey(food.id),
                      food: food,
                      existing: cart[food.id],
                      onBack: goHome,
                      onAdd: (quantity, addOns) =>
                          addFood(food, quantity, addOns),
                    )
                  : HomePage(
                      items: visible,
                      category: category,
                      count: itemCount,
                      search: search,
                      onSearch: (value) =>
                          setState(() => query = value.trim().toLowerCase()),
                      onCategory: (value) => setState(() => category = value),
                      onDetails: editFood,
                      onQuickAdd: quickAdd,
                      onCart: openCart,
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

class HomePage extends StatelessWidget {
  const HomePage({
    super.key,
    required this.items,
    required this.category,
    required this.count,
    required this.search,
    required this.onSearch,
    required this.onCategory,
    required this.onDetails,
    required this.onQuickAdd,
    required this.onCart,
  });
  final List<Food> items;
  final String category;
  final int count;
  final TextEditingController search;
  final ValueChanged<String> onSearch, onCategory;
  final ValueChanged<Food> onDetails, onQuickAdd;
  final VoidCallback onCart;

  void showInfo(BuildContext context, String message) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Good Morning',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -.65,
                    ),
                  ),
                  SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(Icons.location_on_outlined, size: 16, color: orange),
                      SizedBox(width: 3),
                      Flexible(
                        child: Text(
                          '42 Maple Ave',
                          style: TextStyle(color: muted, fontSize: 13),
                        ),
                      ),
                      Icon(Icons.keyboard_arrow_down, size: 15, color: muted),
                    ],
                  ),
                ],
              ),
            ),
            Stack(
              clipBehavior: Clip.none,
              children: [
                CircleAction(
                  icon: Icons.shopping_cart_outlined,
                  label: 'Cart ($count)',
                  onTap: onCart,
                ),
                Positioned(
                  right: -2,
                  top: -3,
                  child: IgnorePointer(
                    child: Container(
                      key: const Key('cart-badge'),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 5,
                        vertical: 1,
                      ),
                      decoration: BoxDecoration(
                        color: orange,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.white, width: 1.5),
                      ),
                      child: Text(
                        count > 99 ? '99+' : '$count',
                        style: const TextStyle(
                          fontSize: 10,
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(width: 7),
            CircleAction(
              icon: Icons.notifications_none,
              label: 'Notifications',
              onTap: () => showInfo(context, 'No demo notifications.'),
            ),
          ],
        ),
      ),
      Expanded(
        child: ListView(
          key: const PageStorageKey('menu-scroll'),
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 18),
          children: [
            TextField(
              controller: search,
              onChanged: onSearch,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                isDense: true,
                prefixIcon: const Icon(Icons.search, color: muted, size: 21),
                hintText: 'Search dishes...',
                hintStyle: const TextStyle(color: muted, fontSize: 14),
                suffixIcon: search.text.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Clear search',
                        icon: const Icon(Icons.close),
                        onPressed: () {
                          search.clear();
                          onSearch('');
                        },
                      ),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(13),
                  borderSide: const BorderSide(color: line),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(13),
                  borderSide: const BorderSide(color: line),
                ),
              ),
            ),
            const SizedBox(height: 12),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final name in categories)
                    Padding(
                      padding: const EdgeInsets.only(right: 7),
                      child: ChoiceChip(
                        label: Text(name),
                        selected: name == category,
                        onSelected: (_) => onCategory(name),
                        showCheckmark: false,
                        shape: const StadiumBorder(),
                        selectedColor: orange,
                        backgroundColor: paper,
                        labelStyle: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: name == category ? Colors.white : ink,
                        ),
                        side: BorderSide(
                          color: name == category ? orange : line,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            const PromoCard(),
            const SizedBox(height: 16),
            if (items.isEmpty)
              const Padding(
                padding: EdgeInsets.all(20),
                child: Center(child: Text('No dishes match your search.')),
              )
            else
              LayoutBuilder(
                builder: (context, frame) {
                  final scale = MediaQuery.textScalerOf(context).scale(14) / 14;
                  final crossCount = frame.maxWidth < 250 || scale > 1.45
                      ? 1
                      : 2;
                  final tile =
                      (frame.maxWidth - (crossCount - 1) * 12) / crossCount;
                  return GridView.builder(
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: crossCount,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      mainAxisExtent:
                          (tile * .64).clamp(92.0, 146.0) + 58 + 44 * scale,
                    ),
                    physics: const NeverScrollableScrollPhysics(),
                    padding: EdgeInsets.zero,
                    shrinkWrap: true,
                    itemCount: items.length,
                    itemBuilder: (context, index) {
                      final food = items[index];
                      return FoodCard(
                        food: food,
                        onOpen: () => onDetails(food),
                        onAdd: () => onQuickAdd(food),
                      );
                    },
                  );
                },
              ),
          ],
        ),
      ),
      if (MediaQuery.viewInsetsOf(context).bottom == 0)
        Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            border: Border(top: BorderSide(color: line)),
          ),
          child: Row(
            children: [
              NavSlot(
                Icons.home_outlined,
                'Home',
                () => onCategory('All'),
                active: true,
              ),
              NavSlot(
                Icons.explore_outlined,
                'Explore',
                () => showInfo(
                  context,
                  'Explore the menu using the category filters.',
                ),
              ),
              NavSlot(
                Icons.receipt_long_outlined,
                'Orders',
                () => showInfo(
                  context,
                  'No real orders are stored in this demo.',
                ),
              ),
              NavSlot(
                Icons.person_outline,
                'Profile',
                () => showInfo(context, 'No account is needed for this demo.'),
              ),
            ],
          ),
        ),
    ],
  );
}

class PromoCard extends StatelessWidget {
  const PromoCard({super.key});
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(14, 11, 10, 11),
    decoration: BoxDecoration(
      color: orange,
      borderRadius: BorderRadius.circular(16),
    ),
    child: Row(
      children: [
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "20% OFF\nToday's Special",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  height: 1.05,
                ),
              ),
              SizedBox(height: 6),
              Text(
                'Truffle Burger & Fries • Limited Time',
                style: TextStyle(color: Colors.white, fontSize: 11),
              ),
            ],
          ),
        ),
        const SizedBox(width: 10),
        SizedBox(
          width: (MediaQuery.sizeOf(context).width * .27).clamp(65.0, 135.0),
          height: 80,
          child: const Photo('burger', radius: 11),
        ),
      ],
    ),
  );
}

class FoodCard extends StatelessWidget {
  const FoodCard({
    super.key,
    required this.food,
    required this.onOpen,
    required this.onAdd,
  });
  final Food food;
  final VoidCallback onOpen, onAdd;

  @override
  Widget build(BuildContext context) => Surface(
    padding: EdgeInsets.zero,
    child: InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onOpen,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(9, 9, 9, 3),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: SizedBox(
                width: double.infinity,
                child: Photo(food.id, radius: 10),
              ),
            ),
            const SizedBox(height: 5),
            Text(
              food.title,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            Row(
              children: [
                const Icon(Icons.star, size: 14, color: Color(0xFFFFAA27)),
                const SizedBox(width: 3),
                Text(
                  food.rating,
                  style: const TextStyle(fontSize: 11, color: muted),
                ),
              ],
            ),
            Row(
              children: [
                Expanded(
                  child: Text(
                    money(food.cents),
                    style: const TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 17,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Quick add ${food.title}',
                  onPressed: onAdd,
                  icon: const Icon(Icons.add_circle, color: orange, size: 25),
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}

class ItemPage extends StatefulWidget {
  const ItemPage({
    super.key,
    required this.food,
    required this.existing,
    required this.onBack,
    required this.onAdd,
  });
  final Food food;
  final CartLine? existing;
  final VoidCallback onBack;
  final void Function(int, Set<AddOn>) onAdd;
  @override
  State<ItemPage> createState() => _ItemPageState();
}

class _ItemPageState extends State<ItemPage> {
  int quantity = 1;
  bool favorite = false;
  late final Set<AddOn> chosen;

  @override
  void initState() {
    super.initState();
    // Initialize with existing add-ons from cart, or default to the first add-on
    if (widget.existing != null) {
      chosen = Set<AddOn>.from(widget.existing!.addOns);
    } else if (widget.food.addOns.isNotEmpty) {
      // Default: first add-on (Extra Cheddar) selected, like the Figma design
      chosen = {widget.food.addOns.first};
    } else {
      chosen = <AddOn>{};
    }
  }

  int get addOnsTotal => chosen.fold(0, (sum, a) => sum + a.cents);
  int get unitPrice => widget.food.cents + addOnsTotal;
  int get totalPrice => unitPrice * quantity;

  void _toggleAddOn(AddOn addOn) {
    setState(() {
      if (chosen.contains(addOn)) {
        chosen.remove(addOn);
      } else {
        chosen.add(addOn);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final food = widget.food;

    return Scaffold(
      backgroundColor: paper,
      body: SafeArea(
        child: Column(
          children: [
            // Custom App Bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  // Back button
                  IconButton(
                    onPressed: widget.onBack,
                    icon: const Icon(Icons.chevron_left, size: 28, color: ink),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
                  ),
                  // Title
                  Expanded(
                    child: Text(
                      'Item Details',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: ink,
                      ),
                    ),
                  ),
                  // Favorite button
                  IconButton(
                    onPressed: () => setState(() => favorite = !favorite),
                    icon: Icon(
                      favorite ? Icons.favorite : Icons.favorite_border,
                      color: favorite ? orange : ink,
                      size: 24,
                    ),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
                  ),
                ],
              ),
            ),
            // Content
            Expanded(
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  // Product Image - full width
                  AspectRatio(
                    aspectRatio: 1.55,
                    child: Photo(food.id, radius: 0),
                  ),
                  // Product Info
                  Padding(
                    padding: const EdgeInsets.fromLTRB(22, 18, 22, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Name
                        Text(
                          food.name,
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 24,
                            color: ink,
                            height: 1.15,
                            letterSpacing: -.5,
                          ),
                        ),
                        const SizedBox(height: 12),
                        // Rating & Prep Time pills
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            _InfoPill(
                              icon: Icons.star,
                              iconColor: const Color(0xFFF5A623),
                              label: '${food.rating} (${food.reviews})',
                            ),
                            _InfoPill(
                              icon: Icons.access_time,
                              iconColor: ink,
                              label: food.minutes,
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        // Price
                        Text(
                          money(food.cents),
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 24,
                            color: ink,
                            letterSpacing: -.5,
                          ),
                        ),
                        const SizedBox(height: 10),
                        // Description
                        Text(
                          food.description,
                          style: const TextStyle(
                            color: muted,
                            fontSize: 14,
                            height: 1.5,
                          ),
                        ),
                        const SizedBox(height: 20),
                        // Quantity Selector (left aligned, no label)
                        QuantityPicker(
                          quantity: quantity,
                          label: 'detail',
                          onChanged: (value) => setState(() => quantity = value),
                        ),
                        const SizedBox(height: 22),
                        // Add-ons Section
                        if (food.addOns.isNotEmpty) ...[
                          const Text(
                            'Add-ons',
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                              color: ink,
                            ),
                          ),
                          const SizedBox(height: 8),
                          ...food.addOns.map((addOn) {
                            final isSelected = chosen.contains(addOn);
                            return _AddOnRow(
                              addOn: addOn,
                              isSelected: isSelected,
                              onTap: () => _toggleAddOn(addOn),
                            );
                          }),
                          const SizedBox(height: 20),
                        ],
                      ],
                    ),
                  ),
                  // Bottom padding for button
                  const SizedBox(height: 100),
                ],
              ),
            ),
          ],
        ),
      ),
      // Fixed Add to Cart Button at bottom
      bottomNavigationBar: Container(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        decoration: BoxDecoration(
          color: paper,
          border: Border(top: BorderSide(color: line, width: 1)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: SafeArea(
          top: false,
          child: FilledButton(
            onPressed: () => widget.onAdd(quantity, chosen),
            style: FilledButton.styleFrom(
              backgroundColor: orange,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              elevation: 0,
            ),
            child: Text(
              'Add to Cart • ${money(totalPrice)}',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _InfoPill extends StatelessWidget {
  const _InfoPill({
    required this.icon,
    required this.iconColor,
    required this.label,
  });
  final IconData icon;
  final Color iconColor;
  final String label;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
    decoration: BoxDecoration(
      color: const Color(0xFFEDE8DF),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 15, color: iconColor),
        const SizedBox(width: 5),
        Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: ink,
          ),
        ),
      ],
    ),
  );
}

class _AddOnRow extends StatelessWidget {
  const _AddOnRow({
    required this.addOn,
    required this.isSelected,
    required this.onTap,
  });
  final AddOn addOn;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 11),
        child: Row(
          children: [
            // Square checkbox
            AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                color: isSelected ? orange : Colors.white,
                borderRadius: BorderRadius.circular(5),
                border: Border.all(
                  color: isSelected ? orange : const Color(0xFFCFC7BA),
                  width: 1.6,
                ),
              ),
              child: isSelected
                  ? const Icon(Icons.check, size: 15, color: Colors.white)
                  : null,
            ),
            const SizedBox(width: 14),
            // Add-on Name
            Expanded(
              child: Text(
                addOn.name,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  color: ink,
                ),
              ),
            ),
            // Add-on Price
            Text(
              '+${money(addOn.cents)}',
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: ink,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class CartPage extends StatelessWidget {
  const CartPage({
    super.key,
    required this.lines,
    required this.onBack,
    required this.onOrder,
    required this.onQuantity,
    required this.onRemove,
  });
  final List<CartLine> lines;
  final VoidCallback onBack, onOrder;
  final void Function(CartLine, int) onQuantity;
  final ValueChanged<CartLine> onRemove;

  @override
  Widget build(BuildContext context) {
    final subtotal = lines.fold<int>(0, (sum, row) => sum + row.total);
    final fee = lines.isEmpty ? 0 : 250;
    return Column(
      children: [
        ScreenHeader('My Cart', onBack),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 19, 20, 24),
            children: [
              if (lines.isEmpty)
                Surface(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    child: Column(
                      children: [
                        const Icon(
                          Icons.shopping_basket_outlined,
                          size: 40,
                          color: orange,
                        ),
                        const SizedBox(height: 9),
                        const Text(
                          'Your cart is empty',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Add something from the menu.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: muted),
                        ),
                        const SizedBox(height: 5),
                        TextButton(
                          onPressed: onBack,
                          child: const Text('Back to menu'),
                        ),
                      ],
                    ),
                  ),
                ),
              for (final row in lines)
                Padding(
                  key: ValueKey('cart-${row.food.id}'),
                  padding: const EdgeInsets.only(bottom: 11),
                  child: Surface(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          width: (MediaQuery.sizeOf(context).width * .18).clamp(
                            43.0,
                            90.0,
                          ),
                          height: 77,
                          child: Photo(row.food.id, radius: 9),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                row.food.name,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 15,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                money(row.total),
                                style: const TextStyle(
                                  fontWeight: FontWeight.w900,
                                  fontSize: 17,
                                ),
                              ),
                              if (row.addOns.isNotEmpty)
                                Padding(
                                  padding: const EdgeInsets.only(top: 2),
                                  child: Text(
                                    row.addOns
                                        .map((item) => item.name)
                                        .join(', '),
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: muted,
                                    ),
                                  ),
                                ),
                              const SizedBox(height: 6),
                              Row(
                                children: [
                                  Expanded(
                                    child: Align(
                                      alignment: Alignment.centerLeft,
                                      child: QuantityPicker(
                                        quantity: row.quantity,
                                        label: row.food.id,
                                        onChanged: (value) =>
                                            onQuantity(row, value),
                                      ),
                                    ),
                                  ),
                                  IconButton(
                                    tooltip: 'Remove ${row.food.name}',
                                    icon: const Icon(
                                      Icons.delete_outline,
                                      size: 18,
                                      color: muted,
                                    ),
                                    constraints: const BoxConstraints(
                                      minHeight: 36,
                                      minWidth: 34,
                                    ),
                                    padding: EdgeInsets.zero,
                                    onPressed: () => onRemove(row),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              if (lines.isNotEmpty) ...[
                const SizedBox(height: 9),
                Surface(
                  child: Column(
                    children: [
                      PriceRow('Subtotal', subtotal),
                      const SizedBox(height: 8),
                      PriceRow('Delivery Fee', fee),
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 8),
                        child: Divider(color: line),
                      ),
                      PriceRow('Total', subtotal + fee, total: true),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
        ActionBar(onTap: lines.isEmpty ? null : onOrder, title: 'Place Order'),
      ],
    );
  }
}

class PriceRow extends StatelessWidget {
  const PriceRow(this.label, this.cents, {super.key, this.total = false});
  final String label;
  final int cents;
  final bool total;
  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Text(
          label,
          style: TextStyle(
            color: total ? ink : muted,
            fontSize: total ? 18 : 14,
            fontWeight: total ? FontWeight.w900 : FontWeight.w400,
          ),
        ),
      ),
      const SizedBox(width: 8),
      Expanded(
        child: Text(
          money(cents),
          textAlign: TextAlign.right,
          key: ValueKey(label),
          style: TextStyle(
            fontSize: total ? 18 : 14,
            fontWeight: FontWeight.w900,
          ),
        ),
      ),
    ],
  );
}

class QuantityPicker extends StatelessWidget {
  const QuantityPicker({
    super.key,
    required this.quantity,
    required this.label,
    required this.onChanged,
  });
  final int quantity;
  final String label;
  final ValueChanged<int> onChanged;
  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(9),
      border: Border.all(color: line),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        step(
          'Decrease',
          Icons.remove,
          quantity > 1 ? () => onChanged(quantity - 1) : null,
        ),
        Flexible(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Text(
              '$quantity',
              key: ValueKey('quantity-$label'),
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
            ),
          ),
        ),
        step('Increase', Icons.add, () => onChanged(quantity + 1)),
      ],
    ),
  );
  Widget step(String operation, IconData icon, VoidCallback? call) =>
      IconButton(
        tooltip: '$operation quantity ($label)',
        onPressed: call,
        icon: Icon(icon, size: 17),
        padding: EdgeInsets.zero,
        constraints: const BoxConstraints(minWidth: 31, minHeight: 34),
        visualDensity: VisualDensity.standard,
      );
}

class ScreenHeader extends StatelessWidget {
  const ScreenHeader(this.title, this.onBack, {super.key, this.trailing});
  final String title;
  final VoidCallback onBack;
  final Widget? trailing;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(9, 2, 9, 2),
    decoration: const BoxDecoration(
      border: Border(bottom: BorderSide(color: line)),
    ),
    child: Row(
      children: [
        IconButton(
          tooltip: 'Back',
          onPressed: onBack,
          icon: const Icon(Icons.chevron_left),
        ),
        Expanded(
          child: Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
          ),
        ),
        SizedBox(width: 48, child: trailing),
      ],
    ),
  );
}

class Surface extends StatelessWidget {
  const Surface({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(14),
  });
  final Widget child;
  final EdgeInsets padding;
  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(16),
      boxShadow: const [
        BoxShadow(
          color: Color(0x0E4D3626),
          blurRadius: 7,
          offset: Offset(0, 3),
        ),
      ],
    ),
    child: Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: line),
      ),
      child: Padding(padding: padding, child: child),
    ),
  );
}

class Photo extends StatelessWidget {
  const Photo(this.id, {super.key, this.radius = 0});
  final String id;
  final double radius;
  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(radius),
    child: Image.asset(
      'assets/food/$id.png',
      fit: BoxFit.cover,
      filterQuality: FilterQuality.medium,
      excludeFromSemantics: true,
    ),
  );
}

class CircleAction extends StatelessWidget {
  const CircleAction({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
  });
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: label,
    onPressed: onTap,
    icon: Icon(icon, size: 21),
    style: IconButton.styleFrom(
      backgroundColor: Colors.white,
      foregroundColor: ink,
      side: const BorderSide(color: line),
    ),
  );
}

class MetaPill extends StatelessWidget {
  const MetaPill(this.icon, this.label, {super.key, this.iconColor = muted});
  final IconData icon;
  final String label;
  final Color iconColor;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(7, 4, 8, 4),
    decoration: BoxDecoration(
      color: const Color(0xFFEDE7DF),
      borderRadius: BorderRadius.circular(8),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: iconColor, size: 14),
        const SizedBox(width: 4),
        Text(label, style: const TextStyle(fontSize: 12, color: muted)),
      ],
    ),
  );
}

class NavSlot extends StatelessWidget {
  const NavSlot(
    this.icon,
    this.label,
    this.onTap, {
    super.key,
    this.active = false,
  });
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool active;
  @override
  Widget build(BuildContext context) => Expanded(
    child: InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 7),
        child: Column(
          children: [
            Icon(icon, color: active ? orange : muted, size: 22),
            const SizedBox(height: 2),
            Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 11,
                color: active ? const Color(0xFFAA4100) : muted,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class ActionBar extends StatelessWidget {
  const ActionBar({super.key, required this.onTap, required this.title});
  final VoidCallback? onTap;
  final String title;
  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.fromLTRB(20, 9, 20, 13),
    decoration: const BoxDecoration(
      border: Border(top: BorderSide(color: line)),
    ),
    child: FilledButton(
      onPressed: onTap,
      style: FilledButton.styleFrom(
        backgroundColor: orange,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      child: Text(
        title,
        textAlign: TextAlign.center,
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
      ),
    ),
  );
}
