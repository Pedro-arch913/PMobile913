import 'dart:async';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:provider/provider.dart';
import 'package:pmobile913/provider/profile_provider.dart';

class MapProfile extends StatefulWidget {
  const MapProfile({super.key});

  @override
  State<MapProfile> createState() => MapProfileState();
}

class MapProfileState extends State<MapProfile> {
  final Completer<GoogleMapController> _controller =
      Completer<GoogleMapController>();

  static const LatLng _destinoIfal =
      LatLng(-9.74556307057823, -36.631331541524695);

  static const CameraPosition _kGooglePlex = CameraPosition(
    target: _destinoIfal,
    zoom: 16,
  );

  LatLng? _usuario;
  double? _distancia;
  Set<Marker> _marcadores = {};

  @override
  void initState() {
    super.initState();

    // Inicializa o marcador do destino primeiro
    _marcadores = {
      const Marker(
        markerId: MarkerId('ifal'),
        position: _destinoIfal,
        infoWindow: InfoWindow(title: 'IFAL'),
      ),
    };

    // Chama apenas UMA vez para evitar conflito de permissão
    _obterLocalizacao();
  }

  // Serviço de localização ativo
  Future<void> _obterLocalizacao() async {
    bool servicoAtivo = await Geolocator.isLocationServiceEnabled();

    if (!servicoAtivo) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Ative o serviço de localização'),
        ),
      );
      return;
    }

    // Permissões
    LocationPermission permissao = await Geolocator.checkPermission();

    if (permissao == LocationPermission.denied) {
      permissao = await Geolocator.requestPermission();

      if (permissao == LocationPermission.denied) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Permissão de localização negada.'),
          ),
        );
        return;
      }
    }

    if (permissao == LocationPermission.deniedForever) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Permissão negada permanentemente.'),
        ),
      );
      return;
    }

    // Localização atual
    // Protege a chamada do GPS com try/catch
    try {
      Position posicao = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
        ),
      );

      LatLng userLatLng = LatLng(
        posicao.latitude,
        posicao.longitude,
      );

      double distanciaMetros = Geolocator.distanceBetween(
        userLatLng.latitude,
        userLatLng.longitude,
        _destinoIfal.latitude,
        _destinoIfal.longitude,
      );

      double distanciaKm = distanciaMetros / 1000;

      if (!mounted) return;

      setState(() {
        _usuario = userLatLng;
        _distancia = distanciaKm;

        _marcadores = {
          Marker(
            markerId: const MarkerId('usuario'),
            position: userLatLng,
            icon: BitmapDescriptor.defaultMarkerWithHue(
              BitmapDescriptor.hueAzure,
            ),
            infoWindow: InfoWindow(
              title: 'Sua Posição',
              snippet:
                  'Distância até o IFAL: ${distanciaKm.toStringAsFixed(2)} km',
            ),
          ),
          Marker(
            markerId: const MarkerId('ifal'),
            position: _destinoIfal,
            icon: BitmapDescriptor.defaultMarkerWithHue(
              BitmapDescriptor.hueRed,
            ),
            infoWindow: InfoWindow(
              title: 'IFAL',
              snippet: 'Distância: ${distanciaKm.toStringAsFixed(2)} km',
            ),
          ),
        };
      });

      // REGISTRO NO PROVIDER (igual ao addFavorite)
      context.read<ProfileProvider>().addLocalizacao(userLatLng, distanciaKm);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erro ao obter localização: $e'),
        ),
      );
    }
  }

  Future<void> _irParaUsuario() async {
    // Se ainda não tem localização, busca e continua para mover a câmera
    if (_usuario == null) {
      await _obterLocalizacao();
    }

    if (_usuario == null) return;

    final GoogleMapController controller = await _controller.future;

    await controller.animateCamera(
      CameraUpdate.newCameraPosition(
        CameraPosition(target: _usuario!, zoom: 16),
      ),
    );
  }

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
        title: const Text('Mapa'),
      ),
      body: GoogleMap(
        mapType: MapType.normal,
        initialCameraPosition: _kGooglePlex,
        markers: _marcadores,
        onMapCreated: (GoogleMapController controller) {
          _controller.complete(controller);
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _irParaUsuario,
        label: const Text(
          'Sua localização',
          style: TextStyle(color: Color(0xFFFFFFFF)),
        ),
        icon: const Icon(
          Icons.pin_drop,
          color: Color(0xFFFFFFFF),
        ),
      ),
    );
  }
}
