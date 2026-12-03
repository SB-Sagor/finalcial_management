import '../models/person_model.dart';
import '../services/database_service.dart';

abstract class PeopleRepository {
  List<PersonModel> getAllPeople();
  Future<void> addPerson(PersonModel person);
  Future<void> updatePerson(PersonModel person);
  Future<void> deletePerson(String id);
  Future<void> updateDue(String id, double newDue);
}

class PeopleRepositoryImpl implements PeopleRepository {
  final DatabaseService dbService;

  PeopleRepositoryImpl({DatabaseService? db})
      : dbService = db ?? DatabaseService.instance;

  @override
  List<PersonModel> getAllPeople() {
    return dbService.getAllPeople();
  }

  @override
  Future<void> addPerson(PersonModel person) async {
    await dbService.insertPerson(person);
  }

  @override
  Future<void> updatePerson(PersonModel person) async {
    await dbService.updatePerson(person);
  }

  @override
  Future<void> deletePerson(String id) async {
    await dbService.deletePerson(id);
  }

  @override
  Future<void> updateDue(String id, double newDue) async {
    await dbService.updatePersonDue(id, newDue);
  }
}
