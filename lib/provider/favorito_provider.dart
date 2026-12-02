import 'package:flutter/material.dart';

class FavoritoProvider extends ChangeNotifier {
  final List<int> _favoritos = [];

  List<int> get favoritos => List.unmodifiable(_favoritos);

  bool isFavorito(int id) => _favoritos.contains(id);

  void adicionar(int id) {
    if (!_favoritos.contains(id)) {
      _favoritos.add(id);
      notifyListeners();
    }
  }

  void remover(int id) {
    if (_favoritos.remove(id)) {
      notifyListeners();
    }
  }

  void alternar(int id) {
    isFavorito(id) ? remover(id) : adicionar(id);
  }
}