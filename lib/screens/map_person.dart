import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class MapPerson extends StatefulWidget {
  const MapPerson({super.key});

  @override
  State<MapPerson> createState() => _MapPersonState();
}

class _MapPersonState extends State<MapPerson> {
  final Completer<GoogleMapController> _controller = Completer<GoogleMapController>();

  static const LatLng _coordenadasCasa = LatLng(-9.736433, -36.730245);

  static const CameraPosition _posicaoInicial = CameraPosition(
    target: _coordenadasCasa,
    zoom: 20,
  );

  static const CameraPosition _vistaAproximada = CameraPosition(
    bearing: 192,
    target: _coordenadasCasa,
    tilt: 45,
    zoom: 20,
  );

  final Set<Marker> _marcadores = {
    const Marker(
      markerId: MarkerId('casa_pessoa'),
      position: _coordenadasCasa,
      infoWindow: InfoWindow(
        title: 'Casa do Matheus (Pedreiro)',
        snippet: 'Endereço selecionado',
      ),
    ),
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        title: const Text('Casa do Matheus (Pedreiro)'),
      ),
      body: GoogleMap(
        mapType: MapType.normal,
        initialCameraPosition: _posicaoInicial,
        markers: _marcadores,
        onMapCreated: (GoogleMapController controller) {
          _controller.complete(controller);
        },
      ),

      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xff1e1e1e),
        onPressed: _irParaCasa,
        child: const Icon(Icons.place, color: Colors.white),
      ),
    );
  }

  Future<void> _irParaCasa() async {
    final GoogleMapController controller = await _controller.future;
    await controller.animateCamera(
      CameraUpdate.newCameraPosition(_vistaAproximada),
    );
  }
}