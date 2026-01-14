import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../domain/entities/product.dart';

// Favorites Events
abstract class FavoritesEvent extends Equatable {
  @override
  List<Object> get props => [];
}

class ToggleFavorite extends FavoritesEvent {
  final Product product;
  ToggleFavorite(this.product);

  @override
  List<Object> get props => [product];
}

class RemoveFavorite extends FavoritesEvent {
  final Product product;
  RemoveFavorite(this.product);

  @override
  List<Object> get props => [product];
}

class ClearFavorites extends FavoritesEvent {}

// Favorites State
class FavoritesState extends Equatable {
  final List<Product> favorites;

  const FavoritesState({this.favorites = const []});

  bool isFavorite(Product product) {
    return favorites.any((p) => p.id == product.id);
  }

  int get totalFavorites => favorites.length;

  FavoritesState copyWith({List<Product>? favorites}) {
    return FavoritesState(favorites: favorites ?? this.favorites);
  }

  @override
  List<Object> get props => [favorites];
}

// Favorites Bloc
class FavoritesBloc extends Bloc<FavoritesEvent, FavoritesState> {
  FavoritesBloc() : super(const FavoritesState()) {
    on<ToggleFavorite>(_onToggleFavorite);
    on<RemoveFavorite>(_onRemoveFavorite);
    on<ClearFavorites>(_onClearFavorites);
  }

  void _onToggleFavorite(ToggleFavorite event, Emitter<FavoritesState> emit) {
    final favorites = List<Product>.from(state.favorites);
    final existingIndex = favorites.indexWhere(
      (product) => product.id == event.product.id,
    );

    if (existingIndex >= 0) {
      // Remove from favorites
      favorites.removeAt(existingIndex);
    } else {
      // Add to favorites
      favorites.add(event.product);
    }

    emit(state.copyWith(favorites: favorites));
  }

  void _onRemoveFavorite(RemoveFavorite event, Emitter<FavoritesState> emit) {
    final favorites = List<Product>.from(state.favorites);
    favorites.removeWhere((product) => product.id == event.product.id);
    emit(state.copyWith(favorites: favorites));
  }

  void _onClearFavorites(ClearFavorites event, Emitter<FavoritesState> emit) {
    emit(const FavoritesState());
  }
}
