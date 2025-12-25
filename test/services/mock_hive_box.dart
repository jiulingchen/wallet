import 'package:hive/hive.dart';

/// 模拟Hive Box，用于单元测试
class MockHiveBox<T> implements Box<T> {
  final Map<dynamic, T> _storage = {};
  final String _name;

  MockHiveBox(this._name);

  @override
  String get name => _name;

  @override
  Iterable<T> get values => _storage.values;

  @override
  Iterable<dynamic> get keys => _storage.keys;

  @override
  int get length => _storage.length;

  @override
  bool get isEmpty => _storage.isEmpty;

  @override
  bool get isNotEmpty => _storage.isNotEmpty;

  @override
  bool containsKey(key) => _storage.containsKey(key);

  @override
  Future<void> put(key, T value) async {
    _storage[key] = value;
  }

  @override
  Future<void> putAll(Map<dynamic, T> entries) async {
    _storage.addAll(entries);
  }

  @override
  T? get(key, {T? defaultValue}) {
    return _storage[key] ?? defaultValue;
  }

  @override
  Future<void> delete(key) async {
    _storage.remove(key);
  }

  @override
  Future<void> deleteAll(Iterable keys) async {
    for (final key in keys) {
      _storage.remove(key);
    }
  }

  @override
  Future<int> clear() async {
    final count = _storage.length;
    _storage.clear();
    return count;
  }

  @override
  Future<int> add(T value) async {
    // 简单实现，使用当前长度作为键
    final key = _storage.length;
    _storage[key] = value;
    return key;
  }

  @override
  Future<Iterable<int>> addAll(Iterable<T> values) async {
    final List<int> keys = [];
    for (final value in values) {
      final key = await add(value);
      keys.add(key);
    }
    return keys;
  }

  Map<dynamic, T> toMap() {
    return Map.from(_storage);
  }

  Iterable<MapEntry<dynamic, T>> get entries => _storage.entries;

  // 实现keyAt方法
  @override
  dynamic keyAt(int index) {
    if (index < 0 || index >= keys.length) {
      throw RangeError('索引超出范围');
    }
    return keys.elementAt(index);
  }

  // 以下为其他方法实现
  @override
  bool get isOpen => true;

  @override
  get lazy {
    throw UnimplementedError('lazy属性尚未在MockHiveBox中实现');
  }

  @override
  Future<void> flush() async {}

  @override
  Future<void> compact() async {}

  @override
  Future<void> close() async {}

  @override
  Future<void> deleteFromDisk() async {}

  @override
  String? get path => _name;

  @override
  Future<void> putAt(int index, T value) async {
    final key = keyAt(index);
    await put(key, value);
  }

  @override
  T? getAt(int index) {
    final key = keyAt(index);
    return get(key);
  }

  @override
  Future<void> deleteAt(int index) async {
    final key = keyAt(index);
    await delete(key);
  }

  @override
  Iterable<T> valuesBetween({dynamic startKey, dynamic endKey}) {
    throw UnimplementedError('valuesBetween方法尚未在MockHiveBox中实现');
  }

  @override
  Stream<BoxEvent> watch({dynamic key}) {
    throw UnimplementedError('watch方法尚未在MockHiveBox中实现');
  }

  void registerAdapter<A>({required TypeAdapter<A> adapter, bool internal = false, bool override = false}) {
    // 不需要实现
  }
} 