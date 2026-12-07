import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:pmobile913/api/profile_api.dart';
import 'package:pmobile913/domain/profile.dart';
import 'package:pmobile913/provider/profile_provider.dart';
import 'package:pmobile913/screens/map_profile.dart';
import 'package:provider/provider.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  late Future<Profile> futureProfile;

  @override
  void initState() {
    super.initState();
    // Substituído o ProfileDao() por ProfileApi()
    futureProfile = ProfileApi().buscarProfile();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              "Perfil",
              style: GoogleFonts.inter(
                textStyle: const TextStyle(
                  color: Color(0xFFff6b00),
                  fontWeight: FontWeight.w800,
                  fontSize: 24,
                ),
              ),
            ),
          ],
        ),
      ),
      body: FutureBuilder<Profile>(
        future: futureProfile,
        builder: (context, snapshot) {
          if (snapshot.hasData) {
            Profile profile = snapshot.requireData;
            return buildListView(profile);
          } else if (snapshot.hasError) {
            return const Center(
              child: Text(
                "Erro ao carregar dados",
                style: TextStyle(color: Colors.white),
              ),
            );
          }
          return const Center(child: CircularProgressIndicator());
        },
      ),
    );
  }

  Widget buildListView(Profile profile) {
    // LEITURA DO PROVIDER
    final profileProvider = context.watch<ProfileProvider>();

    return ListView(
      children: [
        Padding(
          padding: const EdgeInsets.all(14),
          child: Center(
            child: CircleAvatar(
              foregroundImage: profile.avatarUrl.isNotEmpty
                  ? NetworkImage(profile.avatarUrl)
                  : const NetworkImage(
                      'https://cdn-icons-png.flaticon.com/512/3106/3106921.png',
                    ),
              backgroundColor: const Color(0xFF6F6F6F),
              radius: 100,
            ),
          ),
        ),
        const SizedBox(height: 15),
        Center(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFF2d2d2d),
              borderRadius: BorderRadius.circular(60),
            ),
            child: Text(
              profile.username,
              style: const TextStyle(
                fontSize: 30,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
        ),
        Container(
          alignment: Alignment.topLeft,
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFF666666),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Email: ${profile.email}',
                style: const TextStyle(color: Colors.white),
              ),
              Text(
                'Telephone: ${profile.telephone}',
                style: const TextStyle(color: Colors.white),
              ),
              Text(
                'Location: ${profile.location}',
                style: const TextStyle(color: Colors.white),
              ),


              // EXIBIÇÃO DOS DADOS RECUPERADOS DO PROVIDER
              Text(
                profileProvider.hasLocalizacao()
                    ? 'GPS Atual: ${profileProvider.localizacaoAtual!.latitude.toStringAsFixed(4)}, ${profileProvider.localizacaoAtual!.longitude.toStringAsFixed(4)}'
                    : 'GPS Atual: Não registrado (abra o mapa)',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              if (profileProvider.distanciaIfal != null)
                Text(
                  'Distância até o IFAL: ${profileProvider.distanciaIfal!.toStringAsFixed(2)} km',
                  style: const TextStyle(color: Colors.white),
                ),
            ],
          ),
        ),
        const SizedBox(height: 15),
        Container(
          alignment: Alignment.center,
          child: ElevatedButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const MapProfile(),
                ),
              );
            },
            child: const Text(
              'Sua localização',
              style: TextStyle(color: Color(0xFFFFFFFF)),
            ),
          ),
        ),
        // Lista de histórico (igual ao ListView.builder da FavoritePage)
        if (profileProvider.historicoLocalizacoes.isNotEmpty) ...[
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 20, 16, 8),
            child: Text(
              'Histórico de Localizações:',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
          ),
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: profileProvider.historicoLocalizacoes.length,
            itemBuilder: (context, i) {
              return ListTile(
                leading: const Icon(Icons.location_on, color: Color(0xFFff6b00)),
                title: Text(profileProvider.historicoLocalizacoes[i]),
              );
            },
          ),
        ],
      ],
    );
  }
}
