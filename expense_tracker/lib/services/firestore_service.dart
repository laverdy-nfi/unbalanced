import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/account.dart';
import '../models/transaction_record.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final String uid;

  FirestoreService(this.uid);

  // --- Accounts ---

  CollectionReference get _accountsRef =>
      _db.collection('users').doc(uid).collection('accounts');

  Stream<List<Account>> getAccounts() {
    return _accountsRef.snapshots().map((snapshot) {
      return snapshot.docs
          .map((doc) => Account.fromMap(doc.id, doc.data() as Map<String, dynamic>))
          .toList();
    });
  }

  Future<void> addAccount(String name, AccountType type) async {
    await _accountsRef.add({
      'name': name,
      'type': type.name,
      'balance': 0.0,
    });
  }

  // --- Transactions ---

  CollectionReference get _transactionsRef =>
      _db.collection('users').doc(uid).collection('transactions');

  Stream<List<TransactionRecord>> getRecentTransactions() {
    return _transactionsRef
        .orderBy('date', descending: true)
        .limit(20)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => TransactionRecord.fromMap(doc.id, doc.data() as Map<String, dynamic>))
          .toList();
    });
  }

  Future<void> addTransaction({
    required String description,
    required double amount,
    required DateTime date,
    required String debitAccountId,
    required String creditAccountId,
  }) async {
    final transactionDocRef = _transactionsRef.doc();
    final debitAccountRef = _accountsRef.doc(debitAccountId);
    final creditAccountRef = _accountsRef.doc(creditAccountId);

    await _db.runTransaction((transaction) async {
      final debitSnapshot = await transaction.get(debitAccountRef);
      final creditSnapshot = await transaction.get(creditAccountRef);

      if (!debitSnapshot.exists || !creditSnapshot.exists) {
        throw Exception("One of the accounts does not exist!");
      }

      final debitAccount = Account.fromMap(debitSnapshot.id, debitSnapshot.data() as Map<String, dynamic>);
      final creditAccount = Account.fromMap(creditSnapshot.id, creditSnapshot.data() as Map<String, dynamic>);

      // Calculate new balances
      // Debit Effect
      double debitBalanceChange = amount;
      if (debitAccount.type == AccountType.liability || debitAccount.type == AccountType.income) {
        debitBalanceChange = -amount;
      }

      // Credit Effect
      double creditBalanceChange = -amount;
      if (creditAccount.type == AccountType.liability || creditAccount.type == AccountType.income) {
        creditBalanceChange = amount;
      }

      transaction.update(debitAccountRef, {'balance': debitAccount.balance + debitBalanceChange});
      transaction.update(creditAccountRef, {'balance': creditAccount.balance + creditBalanceChange});

      transaction.set(transactionDocRef, {
        'description': description,
        'amount': amount,
        'date': Timestamp.fromDate(date),
        'debitAccountId': debitAccountId,
        'creditAccountId': creditAccountId,
      });
    });
  }
}
