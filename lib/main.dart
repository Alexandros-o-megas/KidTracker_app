// Ficheiro: lib/main.dart
import 'package:flutter/material.dart';
import 'services/location_service.dart'; // Importa o nosso serviço

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'KidTracker - App Motorista',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final LocationService _locationService = LocationService();
  bool _isLoading = false;
  String _statusMessage = 'Aguardando ação...';
  // ID do veículo do motorista logado (hardcoded para teste)
  final String _veiculoId = '1';

  void _sendLocation() async {
    setState(() {
      _isLoading = true;
      _statusMessage = 'A obter e enviar localização...';
    });

    await _locationService.sendLocation(_veiculoId);

    setState(() {
      _isLoading = false;
      _statusMessage = 'Pedido de envio de localização concluído. Verifique a consola.';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('App do Motorista'),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Text(
                'A enviar localização para o Veículo ID: $_veiculoId',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 30),
              if (_isLoading)
                const CircularProgressIndicator()
              else
                ElevatedButton.icon(
                  icon: const Icon(Icons.location_on),
                  label: const Text('Enviar Localização Agora'),
                  onPressed: _sendLocation,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                  ),
                ),
              const SizedBox(height: 20),
              Text(_statusMessage),
            ],
          ),
        ),
      ),
    );
  }
}