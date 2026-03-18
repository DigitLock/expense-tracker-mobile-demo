import 'package:flutter/material.dart';
import '../services/grpc_service.dart';
import '../services/grpc_debug.dart';
import '../generated/transactions.pb.dart';
import 'grpc_debug_sheet.dart';

class TransactionsScreen extends StatefulWidget {
  final GrpcService grpcService;

  const TransactionsScreen({super.key, required this.grpcService});

  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen> {
  List<Transaction> _transactions = [];
  bool _loading = true;
  String? _error;

  String _typeFilter = ''; // '' = all, 'income', 'expense'
  int _page = 1;
  int _totalPages = 1;
  int _total = 0;
  final int _perPage = 10;

  @override
  void initState() {
    super.initState();
    _loadTransactions();
  }

  Future<void> _loadTransactions() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final response = await widget.grpcService.listTransactions(
        type: _typeFilter,
        page: _page,
        perPage: _perPage,
      );
      setState(() {
        _transactions = response.transactions.toList();
        _totalPages = response.totalPages;
        _total = response.total;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  void _setFilter(String type) {
    if (_typeFilter == type) return;
    _typeFilter = type;
    _page = 1;
    _loadTransactions();
  }

  void _goToPage(int page) {
    if (page < 1 || page > _totalPages || page == _page) return;
    _page = page;
    _loadTransactions();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Transactions',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: Theme.of(context).textTheme.bodyLarge?.color,
      ),
      body: Column(
        children: [
          // Filter pills
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                _filterPill('All', ''),
                const SizedBox(width: 8),
                _filterPill('Income', 'income'),
                const SizedBox(width: 8),
                _filterPill('Expense', 'expense'),
                const Spacer(),
                if (!_loading)
                  Text(
                    '$_total total',
                    style: TextStyle(fontSize: 12, color: Colors.grey[500]),
                  ),
              ],
            ),
          ),

          // Content
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _error != null
                    ? _buildError()
                    : _buildList(),
          ),

          // Pagination
          if (!_loading && _totalPages > 1) _buildPagination(),
        ],
      ),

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

  Widget _filterPill(String label, String type) {
    final isActive = _typeFilter == type;
    return GestureDetector(
      onTap: () => _setFilter(type),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: isActive ? const Color(0xFF534AB7) : Colors.grey[100],
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: isActive ? Colors.white : Colors.grey[600],
          ),
        ),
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
            Text(_error!, textAlign: TextAlign.center,
                style: TextStyle(color: Colors.red[600])),
            const SizedBox(height: 16),
            TextButton(
                onPressed: _loadTransactions, child: const Text('Retry')),
          ],
        ),
      ),
    );
  }

  Widget _buildList() {
    if (_transactions.isEmpty) {
      return Center(
        child: Text('No transactions found',
            style: TextStyle(color: Colors.grey[500])),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: _transactions.length,
      separatorBuilder: (_, __) =>
          Divider(height: 1, color: Colors.grey[200]),
      itemBuilder: (context, index) =>
          _buildTransactionRow(_transactions[index]),
    );
  }

  Widget _buildTransactionRow(Transaction tx) {
    final isIncome = tx.type == 'income';
    final sign = isIncome ? '+' : '-';
    final color = isIncome ? const Color(0xFF0F6E56) : const Color(0xFFA32D2D);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          // Icon
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: isIncome
                  ? const Color(0xFFE1F5EE)
                  : const Color(0xFFFCEBEB),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              isIncome ? Icons.arrow_downward : Icons.arrow_upward,
              size: 18,
              color: color,
            ),
          ),
          const SizedBox(width: 12),

          // Description + date
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tx.description.isEmpty ? 'No description' : tx.description,
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  '${tx.date}${tx.categoryName.isNotEmpty ? ' · ${tx.categoryName}' : ''}',
                  style: TextStyle(fontSize: 12, color: Colors.grey[500]),
                ),
              ],
            ),
          ),

          // Amount
          Text(
            '$sign${tx.amount.toStringAsFixed(2)}',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPagination() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          IconButton(
            icon: const Icon(Icons.chevron_left, size: 20),
            onPressed: _page > 1 ? () => _goToPage(_page - 1) : null,
            color: Colors.grey[600],
          ),
          ...List.generate(
            _totalPages > 5 ? 5 : _totalPages,
            (i) {
              final pageNum = i + 1;
              final isCurrent = pageNum == _page;
              return GestureDetector(
                onTap: () => _goToPage(pageNum),
                child: Container(
                  width: 32,
                  height: 32,
                  margin: const EdgeInsets.symmetric(horizontal: 2),
                  decoration: BoxDecoration(
                    color: isCurrent
                        ? const Color(0xFF534AB7)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Center(
                    child: Text(
                      '$pageNum',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight:
                            isCurrent ? FontWeight.w600 : FontWeight.w400,
                        color: isCurrent ? Colors.white : Colors.grey[600],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.chevron_right, size: 20),
            onPressed:
                _page < _totalPages ? () => _goToPage(_page + 1) : null,
            color: Colors.grey[600],
          ),
        ],
      ),
    );
  }
}
