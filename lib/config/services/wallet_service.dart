import 'dart:math';

import 'package:web3dart/web3dart.dart';

class WalletData {
  final String? privateKey;
  final String publicAddress;

  WalletData._({this.privateKey, required this.publicAddress});

  // Tu Project ID de Infura
  static const String _infuraProjectId = '2fe63bb443d34af1b015fbd748415327';

  // URLs para diferentes redes
  static const String _mainnetUrl =
      'https://mainnet.infura.io/v3/$_infuraProjectId';
  static const String _sepoliaUrl =
      'https://sepolia.infura.io/v3/$_infuraProjectId';
  static const String _gasApiUrl =
      'https://gas-api.metaswap.codefi.network/networks/1/suggestedGasFees';

  // Usar testnet para desarrollo
  static String get _currentUrl => _sepoliaUrl;
  static String get _currentNetwork => 'Ethereum Sepolia Testnet';

  // Generar clave privada aleatoria
  static String _generarClavePrivadaAleatoria() {
    final random = Random.secure();
    final bytes = List<int>.generate(32, (i) => random.nextInt(256));
    return bytes.map((byte) => byte.toRadixString(16).padLeft(2, '0')).join('');
  }

  // 📍 Obtener dirección pública desde clave privada
  static String _obtenerDireccionPublica(String privateKey) {
    try {
      final credentials = EthPrivateKey.fromHex(privateKey);
      return credentials.address.hex;
    } catch (e) {
      throw Exception('Error generando dirección pública: $e');
    }
  }

  // CREAR WALLET LOCAL
  static Future<WalletData> crearWalletLocal() async {
    try {
      print('🛡️ Creando wallet local...');

      // 1. Generar clave privada aleatoria
      final privateKey = _generarClavePrivadaAleatoria();
      print('🔑 Clave privada generada');

      // 2. Obtener dirección pública
      final publicAddress = _obtenerDireccionPublica(privateKey);
      print('�� Dirección pública: $publicAddress');

      final wallet = WalletData._(
        privateKey: privateKey,
        publicAddress: publicAddress,
      );

      print('✅ Wallet local creada');
      return wallet;
    } catch (e) {
      print('❌ Error creando wallet local: $e');
      throw Exception('Error creando wallet local: $e');
    }
  }

  // Función para obtener datos de wallet desde dirección pública
  static Future<WalletData> fromPublicAddress(String publicAddress) async {
    try {
      // Validar formato de dirección
      if (!_esDireccionValida(publicAddress)) {
        throw Exception(
          'Dirección de wallet inválida. Debe comenzar con 0x y tener 42 caracteres.',
        );
      }

      return WalletData._(
        privateKey: null, // No tenemos la clave privada
        publicAddress: publicAddress,
      );
    } catch (e) {
      throw Exception('Error al obtener datos de wallet: $e');
    }
  }

  // Función para crear wallet con clave privada
  static Future<WalletData> fromPrivateKey(String privateKey) async {
    try {
      // Validar formato de clave privada
      if (!_esClavePrivadaValida(privateKey)) {
        throw Exception('Clave privada inválida');
      }

      // Obtener dirección pública
      final publicAddress = _obtenerDireccionPublica(privateKey);

      return WalletData._(privateKey: privateKey, publicAddress: publicAddress);
    } catch (e) {
      throw Exception('Error creando wallet con clave privada: $e');
    }
  }

  // Validar dirección Ethereum
  static bool _esDireccionValida(String direccion) {
    return RegExp(r'^0x[a-fA-F0-9]{40}$').hasMatch(direccion);
  }

  // Validar clave privada
  static bool _esClavePrivadaValida(String privateKey) {
    return RegExp(r'^[a-fA-F0-9]{64}$').hasMatch(privateKey);
  }

  // Función para obtener información completa
  @override
  String toString() {
    return '''
WalletData:
  Dirección: $publicAddress
  Clave Privada: ${privateKey != null ? 'Sí' : 'No'}
''';
  }
}
