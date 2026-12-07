import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class ProfileProvider extends ChangeNotifier {
  // Guarda os dados registrados no mapa
  LatLng? localizacaoAtual;
  double? distanciaIfal;
  List<String> historicoLocalizacoes = [];

  // Método equivalente ao addFavorite do modelo
  addLocalizacao(LatLng posicao, double distancia) {
    localizacaoAtual = posicao;
    distanciaIfal = distancia;

    String registro =
        'Lat: ${posicao.latitude.toStringAsFixed(4)}, Lng: ${posicao.longitude.toStringAsFixed(4)} (${distancia.toStringAsFixed(2)} km do IFAL)';
    historicoLocalizacoes.add(registro);

    notifyListeners();
  }

  // Método equivalente ao isFavorite do modelo
  bool hasLocalizacao() {
    return localizacaoAtual != null;
  }
}
