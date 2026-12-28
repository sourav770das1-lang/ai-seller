import 'package:flutter/material.dart';

void main() => runApp(const AiSellerApp());

class AiSellerApp extends StatelessWidget {
  const AiSellerApp({super.key});

  @override
  Widget build(BuildContext context) {
    const seed = Color(0xFF2563EB);
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'AI Seller',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: seed),
        scaffoldBackgroundColor: const Color(0xFFF6F8FC),
        cardTheme: CardThemeData(
          elevation: 0,
          color: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: const BorderSide(color: Color(0xFFE7EAF0)),
          ),
        ),
      ),
      home: const DashboardPage(),
    );
  }
}

class ListingDraft {
  ListingDraft({
    required this.product,
    required this.index,
    required this.title,
    required this.description,
  });

  final String product;
  final int index;
  final String title;
  final String description;
  String status = 'Needs review';
}

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  final commandController = TextEditingController();
  final productController = TextEditingController();
  final quantityController = TextEditingController(text: '5');
  final List<ListingDraft> drafts = [];
  String message = 'Try: Create 10 Money Plant listings and 5 Aloe Vera listings';

  @override
  void dispose() {
    commandController.dispose();
    productController.dispose();
    quantityController.dispose();
    super.dispose();
  }

  void createDemoDrafts() {
    final raw = commandController.text.trim();
    if (raw.isEmpty) {
      setState(() => message = 'Enter a command first.');
      return;
    }

    // Simple demo parser: extracts number + product name from phrases like
    // "10 Money Plant" and "5 Aloe Vera". This is not an AI model.
    final regex = RegExp(
      r'(\d+)\s+([A-Za-z][A-Za-z0-9 -]*?)(?=\s+(?:and|,|&)\s+\d+\s+|$)',
      caseSensitive: false,
    );
    final matches = regex.allMatches(raw).toList();

    if (matches.isEmpty) {
      setState(() => message =
          'Could not read quantities. Try: 10 Money Plant and 5 Aloe Vera');
      return;
    }

    final added = <String>[];
    for (final match in matches) {
      final qty = int.tryParse(match.group(1) ?? '') ?? 0;
      final product = (match.group(2) ?? '').trim();
      if (qty < 1 || qty > 100 || product.isEmpty) continue;

      for (var i = 1; i <= qty; i++) {
        drafts.add(ListingDraft(
          product: product,
          index: i,
          title: '$product — Product Listing Draft $i',
          description:
              'Draft description for $product. Add accurate product details, '
              'materials/variety, dimensions, care instructions, package contents, '
              'and other category-required attributes before submission.',
        ));
      }
      added.add('$qty $product');
    }

    setState(() {
      message = added.isEmpty
          ? 'No valid products found. Try a simpler command.'
          : 'Created ${added.join(' + ')} draft(s). Review each one before publishing.';
      commandController.clear();
    });
  }

  void addSingleDraft() {
    final product = productController.text.trim();
    final qty = int.tryParse(quantityController.text.trim()) ?? 0;
    if (product.isEmpty || qty < 1 || qty > 100) {
      setState(() => message = 'Enter a product name and quantity from 1 to 100.');
      return;
    }
    setState(() {
      for (var i = 1; i <= qty; i++) {
        drafts.add(ListingDraft(
          product: product,
          index: i,
          title: '$product — Product Listing Draft $i',
          description:
              'Draft only. Enter verified product facts and required marketplace attributes.',
        ));
      }
      message = 'Added $qty draft(s) for $product.';
      productController.clear();
    });
  }

  void approveDraft(ListingDraft draft) {
    setState(() => draft.status = 'Approved locally');
  }

  @override
  Widget build(BuildContext context) {
    final pending = drafts.where((d) => d.status == 'Needs review').length;
    final approved = drafts.where((d) => d.status == 'Approved locally').length;

    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.auto_awesome, color: Color(0xFF2563EB)),
            SizedBox(width: 9),
            Text('AI Seller', style: TextStyle(fontWeight: FontWeight.w800)),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Account connection (coming later)',
            onPressed: () => _showInfo(context),
            icon: const Icon(Icons.account_circle_outlined),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF1D4ED8), Color(0xFF6366F1)],
                ),
                borderRadius: BorderRadius.circular(24),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Your AI Listing Assistant',
                      style: TextStyle(color: Colors.white70, fontSize: 13)),
                  SizedBox(height: 8),
                  Text('Turn commands into\nlisting drafts.',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 25,
                        height: 1.15,
                        fontWeight: FontWeight.w800,
                      )),
                  SizedBox(height: 10),
                  Text('Create • Review • Prepare',
                      style: TextStyle(color: Colors.white, fontSize: 13)),
                ],
              ),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(child: _statCard('Total drafts', '${drafts.length}', Icons.inventory_2_outlined)),
                const SizedBox(width: 10),
                Expanded(child: _statCard('Needs review', '$pending', Icons.rate_review_outlined)),
                const SizedBox(width: 10),
                Expanded(child: _statCard('Approved', '$approved', Icons.check_circle_outline)),
              ],
            ),
            const SizedBox(height: 22),
            const Text('Give your command',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  children: [
                    TextField(
                      controller: commandController,
                      minLines: 3,
                      maxLines: 5,
                      decoration: const InputDecoration(
                        hintText: 'Example: Create 10 Money Plant listings and 5 Aloe Vera listings',
                        border: InputBorder.none,
                        prefixIcon: Icon(Icons.chat_bubble_outline),
                      ),
                    ),
                    const Divider(),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: createDemoDrafts,
                        icon: const Icon(Icons.auto_awesome),
                        label: const Text('Generate listing drafts'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFEFF6FF),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.info_outline, color: Color(0xFF1D4ED8), size: 19),
                  const SizedBox(width: 8),
                  Expanded(child: Text(message,
                      style: const TextStyle(fontSize: 12, color: Color(0xFF1E3A8A)))),
                ],
              ),
            ),
            const SizedBox(height: 22),
            const Text('Quick add',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  children: [
                    TextField(
                      controller: productController,
                      decoration: const InputDecoration(
                        labelText: 'Product name',
                        hintText: 'e.g. Agarwood Plant',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: quantityController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Number of drafts',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: addSingleDraft,
                        icon: const Icon(Icons.add),
                        label: const Text('Add drafts'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 22),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Listing drafts',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                Text('${drafts.length} total',
                    style: const TextStyle(color: Colors.black54, fontSize: 12)),
              ],
            ),
            const SizedBox(height: 8),
            if (drafts.isEmpty)
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(22),
                  child: Center(
                    child: Column(
                      children: [
                        Icon(Icons.inventory_2_outlined, size: 34, color: Colors.black38),
                        SizedBox(height: 8),
                        Text('Your generated drafts will appear here.',
                            style: TextStyle(color: Colors.black54)),
                      ],
                    ),
                  ),
                ),
              )
            else
              ...drafts.asMap().entries.map((entry) {
                final draft = entry.value;
                return Card(
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
                    leading: CircleAvatar(
                      backgroundColor: const Color(0xFFEFF6FF),
                      child: Text('${entry.key + 1}',
                          style: const TextStyle(color: Color(0xFF1D4ED8), fontWeight: FontWeight.bold)),
                    ),
                    title: Text(draft.title,
                        maxLines: 2, overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                    subtitle: Text(draft.status,
                        style: TextStyle(
                          color: draft.status == 'Approved locally'
                              ? Colors.green
                              : Colors.orange.shade800,
                          fontSize: 12,
                        )),
                    trailing: IconButton(
                      icon: const Icon(Icons.visibility_outlined),
                      onPressed: () => _showDraft(context, draft, () => approveDraft(draft)),
                    ),
                  ),
                );
              }),
            const SizedBox(height: 18),
            Card(
              child: const Padding(
                padding: EdgeInsets.all(14),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.lock_outline, color: Color(0xFF2563EB)),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Demo mode: drafts stay on this screen only. Amazon is not connected and nothing is published. Real publishing requires a secure backend, Amazon authorization, accurate product data, and your final approval.',
                        style: TextStyle(fontSize: 12, height: 1.4),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _statCard(String label, String value, IconData icon) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 8),
        child: Column(
          children: [
            Icon(icon, color: const Color(0xFF2563EB), size: 20),
            const SizedBox(height: 7),
            Text(value, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800)),
            const SizedBox(height: 2),
            Text(label, textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 10, color: Colors.black54)),
          ],
        ),
      ),
    );
  }

  void _showDraft(BuildContext context, ListingDraft draft, VoidCallback onApprove) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Listing preview',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
            const SizedBox(height: 12),
            Text(draft.title, style: const TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(draft.description),
            const SizedBox(height: 12),
            Text('Status: ${draft.status}',
                style: const TextStyle(color: Colors.deepOrange)),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: draft.status == 'Needs review'
                    ? () {
                        onApprove();
                        Navigator.pop(context);
                      }
                    : null,
                child: const Text('Approve draft locally'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showInfo(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Amazon connection'),
        content: const Text(
          'Amazon connection is not enabled in this prototype. The production version will use Amazon SP-API authorization through a secure backend. Do not enter your Amazon password here.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('OK')),
        ],
      ),
    );
  }
}
