import 'package:isar/isar.dart';

abstract class BaseRepository<T> {
  final Isar isar;
  
  BaseRepository(this.isar);

  IsarCollection<T> get collection;

  Future<int> create(T item) async {
    return await isar.writeTxn(() async {
      return await collection.put(item);
    });
  }

  Future<int> update(T item) async {
    return await isar.writeTxn(() async {
      return await collection.put(item);
    });
  }

  Future<bool> delete(int id) async {
    return await isar.writeTxn(() async {
      return await collection.delete(id);
    });
  }

  Future<List<T>> getAll() async {
    return await collection.where().findAll();
  }

  Stream<List<T>> watchAll() {
    return collection.where().watch(fireImmediately: true);
  }
}