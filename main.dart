import 'package:flutter/cupertino.dart';

void main() => runApp(const QuickMedApp());

class QuickMedApp extends StatelessWidget {
  const QuickMedApp({super.key});
  @override
  Widget build(BuildContext context) {
    return const CupertinoApp(
      debugShowCheckedModeBanner: false,
      home: QuickMedHome(),
    );
  }
}

class QuickMedHome extends StatefulWidget {
  const QuickMedHome({super.key});
  @override
  State<QuickMedHome> createState() => _QuickMedHomeState();
}

class _QuickMedHomeState extends State<QuickMedHome> {
  int currentIndex = 0;
  final medNameController = TextEditingController();
  final medDosageController = TextEditingController();
  final medPillsController = TextEditingController();
  final List<Map<String, dynamic>> medicines = [];

  void addMedicine() {
    final name = medNameController.text.trim();
    final dosage = int.tryParse(medDosageController.text) ?? 0;
    final pills = int.tryParse(medPillsController.text) ?? 0;
    if (name.isEmpty || dosage <= 0 || pills <= 0) return;
    setState(() => medicines.add({'name': name, 'dosage': dosage, 'total': pills, 'taken': 0}));
    medNameController.clear();
    medDosageController.clear();
    medPillsController.clear();
  }

  void markTaken(int i) {
    setState(() {
      if (medicines[i]['taken'] < medicines[i]['total']) medicines[i]['taken']++;
    });
  }

  void removeMedicine(int i) {
    showCupertinoDialog(
      context: context,
      builder: (_) => CupertinoAlertDialog(
        title: const Text("Remove Medicine?"),
        content: const Text("Are you sure?"),
        actions: [
          CupertinoDialogAction(child: const Text("Cancel"), onPressed: () => Navigator.pop(context)),
          CupertinoDialogAction(
            isDestructiveAction: true,
            child: const Text("Remove"),
            onPressed: () {
              setState(() => medicines.removeAt(i));
              Navigator.pop(context);
            },
          ),
        ],
      ),
    );
  }

  int get totalRemaining => medicines.fold(0, (sum, m) => sum + ((m['total'] as int) - (m['taken'] as int)));

  double get completionRate {
    int taken = 0, total = 0;
    for (var m in medicines) {
      taken += m['taken'] as int;
      total += m['total'] as int;
    }
    return total == 0 ? 0 : taken / total;
  }

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      navigationBar: const CupertinoNavigationBar(middle: Text("QuickMed")),
      child: SafeArea(
        child: Column(
          children: [
            Expanded(child: _getPage()),
            CupertinoTabBar(
              currentIndex: currentIndex,
              onTap: (i) => setState(() => currentIndex = i),
              items: const [
                BottomNavigationBarItem(icon: Icon(CupertinoIcons.add_circled), label: "Add"),
                BottomNavigationBarItem(icon: Icon(CupertinoIcons.list_bullet), label: "Today"),
                BottomNavigationBarItem(icon: Icon(CupertinoIcons.lightbulb), label: "Tips"),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _getPage() {
    switch (currentIndex) {
      case 0:
        return _addMedicinePage();
      case 1:
        return _todayPage();
      default:
        return _tipsPage();
    }
  }

  Widget _addMedicinePage() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: _card(
        Column(
          children: [
            CupertinoTextField(controller: medNameController, placeholder: "Medicine Name"),
            const SizedBox(height: 12),
            CupertinoTextField(
                controller: medDosageController, placeholder: "Dosage (mg)", keyboardType: TextInputType.number),
            const SizedBox(height: 12),
            CupertinoTextField(
                controller: medPillsController, placeholder: "Total Pills Today", keyboardType: TextInputType.number),
            const SizedBox(height: 12),
            CupertinoButton.filled(child: const Text("Add Medicine"), onPressed: addMedicine),
          ],
        ),
      ),
    );
  }
    
  Widget _todayPage() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          _card(Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text("Daily Summary", style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
              const SizedBox(height: 12),
              CupertinoProgressBar(progress: completionRate),
              const SizedBox(height: 8),
              Text("Total Remaining Pills: $totalRemaining", style: const TextStyle(fontWeight: FontWeight.bold)),
            ],
          )),
          const SizedBox(height: 12),
          ...medicines.asMap().entries.map((e) {
            final i = e.key;
            final m = e.value;
            final color = m['taken'] == m['total']
                ? CupertinoColors.systemGreen
                : m['taken'] > 0
                ? CupertinoColors.systemOrange
                : CupertinoColors.systemRed;
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: CupertinoColors.systemGrey6, borderRadius: BorderRadius.circular(16)),
              child: Row(
                children: [
                  Container(width: 14, height: 14, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
                  const SizedBox(width: 12),
                  Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(m['name'], style: const TextStyle(fontWeight: FontWeight.bold)),
                        Text("Dosage: ${m['dosage']}mg | ${m['taken']}/${m['total']}"),
                      ])),
                  CupertinoButton(
                      padding: EdgeInsets.zero,
                      child: const Icon(CupertinoIcons.check_mark_circled_solid, color: CupertinoColors.activeGreen),
                      onPressed: () => markTaken(i)),
                  CupertinoButton(
                      padding: EdgeInsets.zero,
                      child: const Icon(CupertinoIcons.delete, color: CupertinoColors.destructiveRed),
                      onPressed: () => removeMedicine(i)),
                ],
              ),
            );
          }).toList(),
          if (totalRemaining == 0 && medicines.isNotEmpty)
            _card(Row(
              children: const [
                Icon(CupertinoIcons.check_mark_circled, color: CupertinoColors.activeGreen),
                SizedBox(width: 8),
                Expanded(
                    child: Text("All medicines taken today! 🎉",
                        style: TextStyle(color: CupertinoColors.activeGreen, fontWeight: FontWeight.w500))),
              ],
            )),
        ],
      ),
    );
  }

  Widget _tipsPage() => const Center(
      child: Text("💡 Stay consistent and take medicines on time!", style: TextStyle(fontSize: 16)));

  Widget _card(Widget child) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: CupertinoColors.white,
      borderRadius: BorderRadius.circular(20),
      boxShadow: [BoxShadow(color: CupertinoColors.systemGrey.withOpacity(0.2), blurRadius: 8)],
    ),
    child: child,
  );
}

class CupertinoProgressBar extends StatelessWidget {
  final double progress;
  const CupertinoProgressBar({super.key, required this.progress});
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 12,
      decoration: BoxDecoration(color: CupertinoColors.systemGrey4, borderRadius: BorderRadius.circular(6)),
      child: FractionallySizedBox(
        alignment: Alignment.centerLeft,
        widthFactor: progress.clamp(0.0, 1.0),
        child: Container(decoration: BoxDecoration(color: CupertinoColors.activeGreen, borderRadius: BorderRadius.circular(6))),
      ),
    );
  }
}
