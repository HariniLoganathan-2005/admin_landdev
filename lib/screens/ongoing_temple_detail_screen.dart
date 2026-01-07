import 'package:flutter/material.dart';
import 'project_chat_section.dart';

class OngoingTempleDetailScreen extends StatefulWidget {
  final Map<String, dynamic> temple;
  final void Function(Map<String, dynamic>?) onUpdated;

  const OngoingTempleDetailScreen({
    Key? key,
    required this.temple,
    required this.onUpdated,
  }) : super(key: key);

  @override
  State<OngoingTempleDetailScreen> createState() =>
      _OngoingTempleDetailScreenState();
}

class _OngoingTempleDetailScreenState
    extends State<OngoingTempleDetailScreen> {
  // Theme colors
  static const Color primaryMaroon = Color(0xFF6D1B1B);
  static const Color primaryGold = Color(0xFFD4AF37);
  static const Color backgroundCream = Color(0xFFFFF7E8);
  static const Color darkMaroonText = Color(0xFF4A1010);

  late Map<String, dynamic> temple;
  int selectedTab = 0;

  final List<Map<String, dynamic>> _transactions = [];

  // Transaction dialog controllers
  final TextEditingController _txIdController = TextEditingController();
  final TextEditingController _txAmountController = TextEditingController();
  DateTime? _txDate;
  String _paymentMode = 'Cash';

  @override
  void initState() {
    super.initState();
    temple = Map<String, dynamic>.from(widget.temple);
    _normalizeTransactions();
  }

  void _normalizeTransactions() {
    final existing = temple['transactions'];
    if (existing is List) {
      for (final t in existing) {
        if (t is Map) {
          _transactions.add({
            'id': t['id'] ?? '',
            'amount': t['amount'] ?? 0,
            'date': t['date'] ?? '',
            'mode': t['mode'] ?? '',
          });
        }
      }
    }
  }

  void _handleBackNavigation() {
    temple['transactions'] = _transactions;
    widget.onUpdated(temple);
    Navigator.pop(context);
  }

  @override
  void dispose() {
    _txIdController.dispose();
    _txAmountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundCream,
      appBar: AppBar(
        backgroundColor: primaryMaroon,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: _handleBackNavigation,
        ),
        title: Text(
          temple['name'] ?? 'Temple Project',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: Column(
        children: [
          _buildTabs(),
          Expanded(
            child: selectedTab == 1
                ? ListView(
                    padding: const EdgeInsets.all(20),
                    children: _buildTransactionsTab(),
                  )
                : selectedTab == 2
                    ? ProjectChatSection(
                        projectId: temple['id'],
                        currentRole: 'admin',
                      )
                    : const Center(child: Text('Activities Tab')),
          ),
        ],
      ),
    );
  }

  // ---------------- TABS ----------------

  Widget _buildTabs() {
    return Row(
      children: [
        _tab('Activities', 0),
        _tab('Transactions', 1),
        _tab('Feedback', 2),
      ],
    );
  }

  Widget _tab(String label, int index) {
    final active = selectedTab == index;
    return Expanded(
      child: InkWell(
        onTap: () => setState(() => selectedTab = index),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: active ? primaryGold : Colors.transparent,
                width: 3,
              ),
            ),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontWeight: active ? FontWeight.bold : FontWeight.normal,
              color: active ? primaryMaroon : Colors.grey,
            ),
          ),
        ),
      ),
    );
  }

  // ---------------- TRANSACTIONS TAB ----------------

  List<Widget> _buildTransactionsTab() {
    return [
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text(
            'Finances',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: darkMaroonText,
            ),
          ),
          TextButton.icon(
            onPressed: _showAddTransactionDialog,
            icon: const Icon(Icons.add, color: primaryMaroon),
            label: const Text('Add', style: TextStyle(color: primaryMaroon)),
          ),
        ],
      ),
      const SizedBox(height: 20),
      if (_transactions.isEmpty)
        const Center(child: Text('No transactions yet')),
      ..._transactions.map(
        (tx) => Card(
          margin: const EdgeInsets.only(bottom: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(color: Colors.grey.shade300),
          ),
          child: ListTile(
            title: Text(
              '₹${tx['amount']}',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Text(
              'Mode: ${tx['mode']}\n'
              'ID: ${tx['id']}\n'
              '${tx['date']}',
            ),
          ),
        ),
      ),
    ];
  }

  // ---------------- ADD TRANSACTION DIALOG ----------------

  void _showAddTransactionDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          // separate state for dialog UI [web:345]
          builder: (context, setDialogState) {
            Future<void> pickDate() async {
              final picked = await showDatePicker(
                context: context,
                firstDate: DateTime(2020),
                lastDate: DateTime.now(), // no future dates [web:359][web:356]
                initialDate: DateTime.now(),
              );
              if (picked != null) {
                setDialogState(() => _txDate = picked);
              }
            }

            return AlertDialog(
              title: const Text('Add Transaction'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Amount is always required
                    TextField(
                      controller: _txAmountController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Amount (₹)'),
                    ),
                    const SizedBox(height: 12),

                    // Date (always required, but no future)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        _txDate == null
                            ? 'Select Date'
                            : _txDate!.toLocal().toString().split(' ')[0],
                      ),
                      trailing: const Icon(Icons.calendar_today),
                      onTap: pickDate,
                    ),
                    const SizedBox(height: 10),

                    const Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Payment Mode',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),

                    // CASH
                    RadioListTile<String>(
                      title: const Text('Cash'),
                      value: 'Cash',
                      groupValue: _paymentMode,
                      onChanged: (v) =>
                          setDialogState(() => _paymentMode = v!),
                    ),

                    // UPI
                    RadioListTile<String>(
                      title: const Text('UPI'),
                      value: 'UPI',
                      groupValue: _paymentMode,
                      onChanged: (v) =>
                          setDialogState(() => _paymentMode = v!),
                    ),

                    // BANK
                    RadioListTile<String>(
                      title: const Text('Bank Transfer'),
                      value: 'Bank',
                      groupValue: _paymentMode,
                      onChanged: (v) =>
                          setDialogState(() => _paymentMode = v!),
                    ),

                    // Transaction ID – ONLY for non‑cash modes
                    if (_paymentMode != 'Cash') ...[
                      const SizedBox(height: 12),
                      TextField(
                        controller: _txIdController,
                        decoration: const InputDecoration(
                          labelText: 'Transaction ID',
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () {
                    // Validation:
                    if (_txAmountController.text.isEmpty || _txDate == null) {
                      return;
                    }
                    if (_paymentMode != 'Cash' &&
                        _txIdController.text.trim().isEmpty) {
                      return;
                    }

                    setState(() {
                      _transactions.add({
                        'id': _paymentMode == 'Cash'
                            ? '' // no ID for cash
                            : _txIdController.text.trim(),
                        'amount':
                            double.parse(_txAmountController.text.trim()),
                        'date': _txDate!
                            .toLocal()
                            .toString()
                            .split(' ')[0],
                        'mode': _paymentMode,
                      });
                    });

                    // Reset dialog state
                    _txIdController.clear();
                    _txAmountController.clear();
                    _txDate = null;
                    _paymentMode = 'Cash';

                    Navigator.pop(context);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryMaroon,
                  ),
                  child: const Text('Add'),
                ),
              ],
            );
          },
        );
      },
    );
  }
}
