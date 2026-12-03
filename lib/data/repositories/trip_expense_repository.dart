import '../models/trip_expense_model.dart';
import '../services/database_service.dart';

abstract class TripExpenseRepository {
  List<TripExpenseModel> getAllTripExpenses();
  List<TripExpenseModel> getAllExpenses(); // Alias for backward compatibility
  Future<void> addTripExpense(TripExpenseModel expense);
  Future<void> deleteTripExpense(String id);
}

class TripExpenseRepositoryImpl implements TripExpenseRepository {
  final DatabaseService dbService;

  TripExpenseRepositoryImpl({DatabaseService? db})
      : dbService = db ?? DatabaseService.instance;

  @override
  List<TripExpenseModel> getAllTripExpenses() {
    return dbService.getAllTripExpenses();
  }

  @override
  List<TripExpenseModel> getAllExpenses() {
    return getAllTripExpenses();
  }

  @override
  Future<void> addTripExpense(TripExpenseModel expense) async {
    await dbService.insertTripExpense(expense);
  }

  @override
  Future<void> deleteTripExpense(String id) async {
    await dbService.deleteTripExpense(id);
  }
}
