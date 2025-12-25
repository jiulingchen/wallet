import 'dart:collection';

/// 缓存管理器
/// 
/// 提供通用的内存缓存功能，使用LRU（最近最少使用）策略管理缓存
class CacheManager<K, V> {
  final int _capacity;
  final LinkedHashMap<K, V> _cache;
  
  /// 创建一个缓存管理器
  /// 
  /// [capacity] 缓存的最大容量
  CacheManager({int capacity = 100}) 
      : _capacity = capacity,
        _cache = LinkedHashMap<K, V>();
  
  /// 获取缓存的大小
  int get size => _cache.length;
  
  /// 获取缓存的容量
  int get capacity => _capacity;
  
  /// 判断缓存是否包含指定的键
  bool containsKey(K key) => _cache.containsKey(key);
  
  /// 获取缓存中的值
  /// 
  /// 如果缓存中不存在该键，则返回null
  V? get(K key) {
    if (!_cache.containsKey(key)) {
      return null;
    }
    
    // 将访问的项移到链表末尾（最近使用）
    final value = _cache.remove(key);
    _cache[key] = value as V;
    return value;
  }
  
  /// 将值存入缓存
  /// 
  /// 如果缓存已满，则移除最久未使用的项
  void put(K key, V value) {
    // 如果键已存在，先移除
    _cache.remove(key);
    
    // 如果缓存已满，移除第一项（最久未使用）
    if (_cache.length >= _capacity) {
      _cache.remove(_cache.keys.first);
    }
    
    // 添加新项到末尾（最近使用）
    _cache[key] = value;
  }
  
  /// 从缓存中移除指定的键
  V? remove(K key) {
    return _cache.remove(key);
  }
  
  /// 清空缓存
  void clear() {
    _cache.clear();
  }
  
  /// 获取所有缓存的键
  Iterable<K> get keys => _cache.keys;
  
  /// 获取所有缓存的值
  Iterable<V> get values => _cache.values;
}

/// 格式化器缓存
/// 
/// 用于缓存常用的格式化器，避免重复创建
class FormatterCache {
  static final CacheManager<String, dynamic> _cache = CacheManager<String, dynamic>();
  
  /// 获取缓存的格式化器
  static T? get<T>(String key) {
    return _cache.get(key) as T?;
  }
  
  /// 将格式化器存入缓存
  static void put<T>(String key, T formatter) {
    _cache.put(key, formatter);
  }
  
  /// 从缓存中移除格式化器
  static T? remove<T>(String key) {
    return _cache.remove(key) as T?;
  }
  
  /// 清空缓存
  static void clear() {
    _cache.clear();
  }
}

/// 图片缓存
/// 
/// 用于缓存图片，避免重复加载
class ImageCache {
  static final CacheManager<String, dynamic> _cache = CacheManager<String, dynamic>(capacity: 50);
  
  /// 获取缓存的图片
  static T? get<T>(String key) {
    return _cache.get(key) as T?;
  }
  
  /// 将图片存入缓存
  static void put<T>(String key, T image) {
    _cache.put(key, image);
  }
  
  /// 从缓存中移除图片
  static T? remove<T>(String key) {
    return _cache.remove(key) as T?;
  }
  
  /// 清空缓存
  static void clear() {
    _cache.clear();
  }
} 