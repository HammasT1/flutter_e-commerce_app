import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/entities/product.dart';

/// IDs of the products the user opened most recently, newest first.
///
/// Remembered between launches. Only IDs are stored, so the screens look
/// the products up in the loaded catalog and skip any that are gone.
class RecentlyViewedCubit extends Cubit<List<int>> {
  static const storageKey = 'recently_viewed';
  static const maxItems = 10;

  final SharedPreferences _prefs;

  RecentlyViewedCubit(this._prefs) : super(_read(_prefs));

  static List<int> _read(SharedPreferences prefs) =>
      (prefs.getStringList(storageKey) ?? const [])
          .map(int.tryParse)
          .whereType<int>()
          .take(maxItems)
          .toList(growable: false);

  /// Moves [product] to the front, adding it if it is new.
  void add(Product product) {
    final ids = [
      product.id,
      ...state.where((id) => id != product.id),
    ].take(maxItems).toList(growable: false);
    if (listEquals(ids, state)) return;
    emit(ids);
    _prefs.setStringList(storageKey, [for (final id in ids) '$id']);
  }

  void clear() {
    if (state.isEmpty) return;
    emit(const []);
    _prefs.remove(storageKey);
  }

  /// The products for the stored IDs, in order, from [catalog].
  static List<Product> resolve(List<int> ids, List<Product> catalog) {
    final byId = {for (final p in catalog) p.id: p};
    return [
      for (final id in ids)
        if (byId[id] != null) byId[id]!,
    ];
  }
}
