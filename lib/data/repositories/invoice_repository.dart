import '../models/invoice_model.dart';
import '../services/database_service.dart';

abstract class InvoiceRepository {
  List<InvoiceModel> getAllInvoices();
  Future<void> saveInvoice(InvoiceModel invoice);
  Future<void> deleteInvoice(String id);
}

class InvoiceRepositoryImpl implements InvoiceRepository {
  final DatabaseService dbService;

  InvoiceRepositoryImpl({DatabaseService? db})
      : dbService = db ?? DatabaseService.instance;

  @override
  List<InvoiceModel> getAllInvoices() {
    return dbService.getAllInvoices();
  }

  @override
  Future<void> saveInvoice(InvoiceModel invoice) async {
    await dbService.insertInvoice(invoice);
  }

  @override
  Future<void> deleteInvoice(String id) async {
    await dbService.deleteInvoice(id);
  }
}
