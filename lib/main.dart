import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

void main() {
  runApp(const ShoppingApp());
}

class ShoppingApp extends StatelessWidget {
  const ShoppingApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: "Daftar Belanja",
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.pink),
        useMaterial3: true,
      ),
      home: const ShoppingPage(),
    );
  }
}

// =======================================================
// MODEL ITEM
// =======================================================
class Item {
  String name;
  int quantity;
  String category;
  bool isBought;

  Item({
    required this.name,
    required this.quantity,
    required this.category,
    this.isBought = false,
  });

  Map<String, dynamic> toJson() => {
    "name": name,
    "quantity": quantity,
    "category": category,
    "isBought": isBought,
  };

  static Item fromJson(Map<String, dynamic> json) => Item(
    name: json["name"],
    quantity: json["quantity"],
    category: json["category"],
    isBought: json["isBought"],
  );
}

// =======================================================
// HALAMAN UTAMA
// =======================================================
class ShoppingPage extends StatefulWidget {
  const ShoppingPage({super.key});

  @override
  State<ShoppingPage> createState() => _ShoppingPageState();
}

class _ShoppingPageState extends State<ShoppingPage> {
  List<Item> items = [];
  final categories = ["Makanan", "Minuman", "Elektronik", "Kebutuhan Rumah", "Lainnya"];

  @override
  void initState() {
    super.initState();
    loadData();
  }

  // Load from SharedPreferences
  Future<void> loadData() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString("shopping_list");

    if (data != null) {
      final decoded = jsonDecode(data) as List;
      items = decoded.map((e) => Item.fromJson(e)).toList();
      setState(() {});
    }
  }

  // Save to SharedPreferences
  Future<void> saveData() async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(items.map((e) => e.toJson()).toList());
    prefs.setString("shopping_list", encoded);
  }

  // Dialog Tambah Item
  void addItemDialog() {
    TextEditingController nameCtrl = TextEditingController();
    TextEditingController qtyCtrl = TextEditingController();
    String selectedCategory = categories.first;

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: Colors.pink.shade50,
        title: const Text("Tambah Item", style: TextStyle(color: Colors.pink)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtrl,
              decoration: InputDecoration(
                labelText: "Nama Item",
                prefixIcon: Icon(Icons.shopping_bag, color: Colors.pink.shade300),
                focusedBorder: const UnderlineInputBorder(
                    borderSide: BorderSide(color: Colors.pink)),
              ),
            ),
            TextField(
              controller: qtyCtrl,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: "Jumlah",
                prefixIcon: Icon(Icons.numbers, color: Colors.pink.shade300),
                focusedBorder: const UnderlineInputBorder(
                    borderSide: BorderSide(color: Colors.pink)),
              ),
            ),
            DropdownButtonFormField(
              value: selectedCategory,
              decoration: const InputDecoration(labelText: "Kategori"),
              items: categories
                  .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                  .toList(),
              onChanged: (value) => selectedCategory = value.toString(),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Batal")),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.pink),
            child: const Text("Simpan", style: TextStyle(color: Colors.white)),
            onPressed: () {
              if (nameCtrl.text.isNotEmpty && qtyCtrl.text.isNotEmpty) {
                items.add(Item(
                  name: nameCtrl.text,
                  quantity: int.parse(qtyCtrl.text),
                  category: selectedCategory,
                ));
                saveData();
                setState(() {});
                Navigator.pop(context);
              }
            },
          ),
        ],
      ),
    );
  }

  // Dialog Edit Item
  void editItemDialog(int index) {
    Item item = items[index];
    TextEditingController nameCtrl = TextEditingController(text: item.name);
    TextEditingController qtyCtrl = TextEditingController(text: item.quantity.toString());
    String selectedCategory = item.category;

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: Colors.pink.shade50,
        title: const Text("Edit Item", style: TextStyle(color: Colors.pink)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtrl,
              decoration: InputDecoration(
                labelText: "Nama Item",
                prefixIcon: Icon(Icons.edit, color: Colors.pink.shade300),
              ),
            ),
            TextField(
              controller: qtyCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: "Jumlah"),
            ),
            DropdownButtonFormField(
              value: selectedCategory,
              decoration: const InputDecoration(labelText: "Kategori"),
              items: categories
                  .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                  .toList(),
              onChanged: (v) => selectedCategory = v.toString(),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Batal")),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.pink),
            child: const Text("Update", style: TextStyle(color: Colors.white)),
            onPressed: () {
              item.name = nameCtrl.text;
              item.quantity = int.parse(qtyCtrl.text);
              item.category = selectedCategory;
              saveData();
              setState(() {});
              Navigator.pop(context);
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    int totalBought = items.where((i) => i.isBought).length;
    int totalNotBought = items.length - totalBought;

    return Scaffold(
      backgroundColor: Colors.pink.shade50,

      // ------------------- APPBAR -------------------
      appBar: AppBar(
        backgroundColor: Colors.pink,
        title: const Text("Daftar Belanja", style: TextStyle(color: Colors.white)),
      ),

      // ------------------- BODY -------------------
      body: Column(
        children: [
          // Summary Box
          Container(
            padding: const EdgeInsets.all(16),
            margin: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.pink.shade200,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Column(
                  children: [
                    const Text("Sudah Dibeli", style: TextStyle(color: Colors.white)),
                    Text("$totalBought",
                        style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white)),
                  ],
                ),
                Column(
                  children: [
                    const Text("Belum Dibeli", style: TextStyle(color: Colors.white)),
                    Text("$totalNotBought",
                        style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white)),
                  ],
                ),
              ],
            ),
          ),

          Expanded(
            child: items.isEmpty
                ? Center(
              child: Text("Belum ada item",
                  style: TextStyle(fontSize: 18, color: Colors.pink.shade300)),
            )
                : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: items.length,
              itemBuilder: (_, index) {
                final item = items[index];
                return Card(
                  color: Colors.white,
                  shadowColor: Colors.pink.shade300,
                  elevation: 4,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  child: ListTile(
                    leading: Checkbox(
                      value: item.isBought,
                      activeColor: Colors.pink,
                      onChanged: (v) {
                        item.isBought = v!;
                        saveData();
                        setState(() {});
                      },
                    ),
                    title: Text(
                      "${item.name} (${item.quantity})",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        decoration: item.isBought
                            ? TextDecoration.lineThrough
                            : TextDecoration.none,
                      ),
                    ),
                    subtitle: Text(item.category),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit, color: Colors.pink),
                          onPressed: () => editItemDialog(index),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () {
                            items.removeAt(index);
                            saveData();
                            setState(() {});
                          },
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),

      // ------------------- FAB -------------------
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.pink,
        child: const Icon(Icons.add, color: Colors.white),
        onPressed: addItemDialog,
      ),
    );
  }
}
