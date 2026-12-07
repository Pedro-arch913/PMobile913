import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class MapaEmpresa extends StatefulWidget {
  final String nomeEmpresa;
  final LatLng destino;

  const MapaEmpresa({super.key, required this.nomeEmpresa, required this.destino});

  @override
  State<MapaEmpresa> createState() => _MapaEmpresaState();
}

class _MapaEmpresaState extends State<MapaEmpresa> {
  late Future<Position> futurePosicao;

  @override
  void initState() {
    super.initState();
    futurePosicao = _determinePosition();
  }

  Future<Position> _determinePosition() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return Future.error('O serviço de localização está desativado.');
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return Future.error('Permissão de localização negada.');
      }
    }

    if (permission == LocationPermission.deniedForever) {
      return Future.error(
        'Permissão de localização negada permanentemente. Ative nas configurações do aparelho.',
      );
    }

    return await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        timeLimit: Duration(seconds: 15),
      ),
    );
  }

  double _zoomPorDistancia(double km) {
    if (km < 1) return 15;
    if (km < 5) return 13;
    if (km < 20) return 11;
    if (km < 100) return 9;
    return 6;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Localização - ${widget.nomeEmpresa}')),
      body: FutureBuilder<Position>(
        future: futurePosicao,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      snapshot.error.toString(),
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.white70),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () {
                        setState(() {
                          futurePosicao = _determinePosition();
                        });
                      },
                      child: const Text('Tentar novamente'),
                    ),
                  ],
                ),
              ),
            );
          }

          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final pos = snapshot.requireData;
          final minhaLocalizacao = LatLng(pos.latitude, pos.longitude);

          final distancia = Geolocator.distanceBetween(
            minhaLocalizacao.latitude,
            minhaLocalizacao.longitude,
            widget.destino.latitude,
            widget.destino.longitude,
          );
          final km = distancia / 1000;

          final markers = <Marker>{
            Marker(
              markerId: const MarkerId('usuario'),
              position: minhaLocalizacao,
              infoWindow: const InfoWindow(title: 'Você está aqui!'),
            ),
            Marker(
              markerId: const MarkerId('destino'),
              position: widget.destino,
              infoWindow: InfoWindow(
                title: widget.nomeEmpresa,
                snippet: 'Distância de ${km.toStringAsFixed(2)} km',
              ),
            ),
          };

          final centro = LatLng(
            (minhaLocalizacao.latitude + widget.destino.latitude) / 2,
            (minhaLocalizacao.longitude + widget.destino.longitude) / 2,
          );

          return GoogleMap(
            mapType: MapType.normal,
            markers: markers,
            initialCameraPosition: CameraPosition(
              target: centro,
              zoom: _zoomPorDistancia(km),
            ),
            onMapCreated: (controller) async {
              await Future.delayed(const Duration(milliseconds: 500));
              if (!mounted) return;
              controller.showMarkerInfoWindow(const MarkerId('destino'));
            },
          );
        },
      ),
    );
  }
}