// Ficheiro: lib/services/location_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:geolocator/geolocator.dart';

class LocationService {
  // !! MUITO IMPORTANTE !!
  // Substitui este IP pelo endereço de IP da tua máquina na rede local.
  // 'localhost' ou '127.0.0.1' NÃO FUNCIONA a partir do emulador/dispositivo.
  // Para descobrir o teu IP, usa `ipconfig` (Windows) ou `ifconfig` (macOS/Linux) no terminal.
  static const String _baseUrl = 'http://10.148.130.194:8080/api/localizacoes'; 

  /// Pede permissão e obtém a localização atual. Lança uma exceção em caso de erro.
  Future<Position> _getCurrentPosition() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw 'Serviços de localização estão desativados.';
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        throw 'Permissão de localização negada.';
      }
    }

    if (permission == LocationPermission.deniedForever) {
      throw 'Permissão de localização negada permanentemente.';
    }

    return await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high);
  }

  /// Tenta enviar a localização atual para o backend.
  Future<void> sendLocation(String veiculoId) async {
    try {
      final position = await _getCurrentPosition();

      final url = Uri.parse('$_baseUrl/veiculo/$veiculoId');
      final body = jsonEncode({
        'lat': position.latitude,
        'lon': position.longitude,
        'velocidade': position.speed,
        'timestamp': DateTime.now().millisecondsSinceEpoch,
      });
      
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json; charset=UTF-8',
          // Futuramente: 'Authorization': 'Bearer TEU_TOKEN_JWT'
        },
        body: body,
      );

      if (response.statusCode == 200) {
        print('SUCESSO: Localização enviada. Lat: ${position.latitude}, Lon: ${position.longitude}');
      } else {
        print('ERRO ao enviar localização. Status: ${response.statusCode}, Body: ${response.body}');
      }
    } catch (e) {
      print('EXCEÇÃO ao enviar localização: $e');
    }
  }
}