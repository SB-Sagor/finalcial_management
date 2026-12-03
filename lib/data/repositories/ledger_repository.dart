import '../models/transaction_model.dart';
import '../services/database_service.dart';

abstract class LedgerRepository {
  List<TransactionModel> getAllTransactions();
  Future<void> addTransaction(TransactionModel transaction);
  Future<void> deleteTransaction(String id);
  double getTotalCashIn();
  double getTotalCashOut();
}

class LedgerRepositoryImpl implements LedgerRepository {
  final DatabaseService dbService;

  LedgerRepositoryImpl({DatabaseService? db})
      : dbService = db ?? DatabaseService.instance;

  @override
  List<TransactionModel> getAllTransactions() {
    return dbService.getAllTransactions();
  }

  @override
  Future<void> addTransaction(TransactionModel transaction) async {
    await dbService.insertTransaction(transaction);
  }

  @override
  Future<void> deleteTransaction(String id) async {
    await dbService.deleteTransaction(id);
  }

  @override
  double getTotalCashIn() {
    return dbService.getTotalCashIn();
  }

  @override
  double getTotalCashOut() {
    return dbService.getTotalCashOut();
  }
}
