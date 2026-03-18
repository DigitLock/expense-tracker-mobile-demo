import 'package:flutter/material.dart';
import '../services/grpc_service.dart';
import '../services/auth_service.dart';
import '../services/grpc_debug.dart';
import '../generated/accounts.pb.dart';
import 'grpc_debug_sheet.dart';

class AccountsScreen extends StatefulWidget {
  final GrpcService grpcService;
  final AuthService authService;

  const AccountsScreen({
    super.key,
    required this.grpcService,
    required this.authService,
  });

  @override
  State<AccountsScreen> createState() => _AccountsScreenState();
}

class _AccountsScreenState extends State<AccountsScreen> {
  List<Account> _accounts = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadAccounts();
  }

  Future<void> _loadAccounts() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final response = await widget.grpcService.listAccounts();
      setState(() {
        _accounts = response.accounts.toList();
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Accounts',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600)),
            Text(
              widget.authService.email ?? '',
              style: TextStyle(fontSize: 12, color: Colors.grey[500]),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, size: 20),
            onPressed: () {
              widget.authService.logout();
              Navigator.pushReplacementNamed(context, '/');
            },
          ),
        ],
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: Theme.of(context).textTheme.bodyLarge?.color,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? _buildError()
              : _buildContent(),

      // Debug panel FAB
      floatingActionButton: ValueListenableBuilder<GrpcDebugInfo?>(
        valueListenable: widget.grpcService.debugNotifier,
        builder: (context, debug, _) {
          if (debug == null) return const SizedBox.shrink();
          return FloatingActionButton.small(
            onPressed: () => showGrpcDebugSheet(context, debug),
            backgroundColor: const Color(0xFFFAEEDA),
            foregroundColor: const Color(0xFFBA7517),
            elevation: 2,
            child: const Icon(Icons.bug_report, size: 20),
          );
        },
      ),
    );
  }

  Widget _buildError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 48, color: Colors.red[300]),
            const SizedBox(height: 16),
            Text(
              _error!,
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.red[600]),
            ),
            const SizedBox(height: 16),
            TextButton(onPressed: _loadAccounts, child: const Text('Retry')),
          ],
        ),
      ),
    );
  }

  Widget _buildContent() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            '${_accounts.length} accounts loaded via gRPC',
            style: TextStyle(fontSize: 13, color: Colors.grey[500]),
          ),
        ),
        const SizedBox(height: 8),

        // Account cards
        Expanded(
          child: RefreshIndicator(
            onRefresh: _loadAccounts,
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _accounts.length + 1, // +1 for bottom button
              itemBuilder: (context, index) {
                if (index == _accounts.length) {
                  return _buildViewTransactionsButton();
                }
                return _buildAccountCard(_accounts[index]);
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAccountCard(Account account) {
    return Card(
      elevation: 0,
      color: Colors.grey[50],
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  account.name,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE1F5EE),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    account.currency,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF085041),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              _formatBalance(account.balance),
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              account.type,
              style: TextStyle(fontSize: 13, color: Colors.grey[500]),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildViewTransactionsButton() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: OutlinedButton(
        onPressed: () => Navigator.pushNamed(context, '/transactions'),
        style: OutlinedButton.styleFrom(
          foregroundColor: const Color(0xFF185FA5),
          side: const BorderSide(color: Color(0xFF85B7EB)),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          padding: const EdgeInsets.symmetric(vertical: 14),
        ),
        child: const Text('View all transactions', style: TextStyle(fontSize: 14)),
      ),
    );
  }

  String _formatBalance(double balance) {
    // Simple number formatting with commas
    final parts = balance.toStringAsFixed(2).split('.');
    final intPart = parts[0];
    final decPart = parts[1];

    final buffer = StringBuffer();
    for (int i = 0; i < intPart.length; i++) {
      if (i > 0 && (intPart.length - i) % 3 == 0) {
        buffer.write(',');
      }
      buffer.write(intPart[i]);
    }
    return '$buffer.$decPart';
  }
}
