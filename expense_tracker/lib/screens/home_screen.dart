import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import '../models/account.dart';
import '../models/transaction_record.dart';
import 'add_account_screen.dart';
import 'add_transaction_screen.dart';
import 'package:intl/intl.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final firestoreService = Provider.of<FirestoreService>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => context.read<AuthService>().signOut(),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildAccountsSection(firestoreService),
            const Divider(),
            _buildTransactionsSection(firestoreService),
          ],
        ),
      ),
      floatingActionButton: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          FloatingActionButton(
            heroTag: 'add_account',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AddAccountScreen()),
            ),
            mini: true,
            child: const Icon(Icons.account_balance),
          ),
          const SizedBox(height: 10),
          FloatingActionButton(
            heroTag: 'add_transaction',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AddTransactionScreen()),
            ),
            child: const Icon(Icons.add),
          ),
        ],
      ),
    );
  }

  Widget _buildAccountsSection(FirestoreService service) {
    return StreamBuilder<List<Account>>(
      stream: service.getAccounts(),
      builder: (context, snapshot) {
        if (snapshot.hasError) return Text('Error: ${snapshot.error}');
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

        final accounts = snapshot.data!;
        if (accounts.isEmpty) return const Padding(
          padding: EdgeInsets.all(16.0),
          child: Text("No accounts yet. Add one!"),
        );

        return SizedBox(
          height: 140,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.all(8),
            itemCount: accounts.length,
            itemBuilder: (context, index) {
              final account = accounts[index];
              return Card(
                color: _getAccountColor(account.type),
                child: Container(
                  width: 150,
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        account.name,
                        style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        account.type.name.toUpperCase(),
                        style: const TextStyle(fontSize: 10, color: Colors.white70),
                      ),
                      Text(
                        '\$${account.balance.toStringAsFixed(2)}',
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildTransactionsSection(FirestoreService service) {
    return StreamBuilder<List<TransactionRecord>>(
      stream: service.getRecentTransactions(),
      builder: (context, snapshot) {
        if (snapshot.hasError) return Text('Error: ${snapshot.error}');
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

        final transactions = snapshot.data!;
        if (transactions.isEmpty) return const Padding(
          padding: EdgeInsets.all(16.0),
          child: Text("No transactions yet."),
        );

        return ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: transactions.length,
          itemBuilder: (context, index) {
            final tx = transactions[index];
            return ListTile(
              leading: const Icon(Icons.swap_horiz),
              title: Text(tx.description),
              subtitle: Text(DateFormat.yMMMd().format(tx.date)),
              trailing: Text(
                '\$${tx.amount.toStringAsFixed(2)}',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            );
          },
        );
      },
    );
  }

  Color _getAccountColor(AccountType type) {
    switch (type) {
      case AccountType.asset: return Colors.green;
      case AccountType.liability: return Colors.red;
      case AccountType.income: return Colors.blue;
      case AccountType.expense: return Colors.orange;
    }
  }
}
