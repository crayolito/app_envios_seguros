import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:web3dart/web3dart.dart';

class ContratoServicio {
  // Tu Project ID de Infura
  static const String _infuraProjectId = '2fe63bb443d34af1b015fbd748415327';
  static const String _sepoliaUrl =
      'https://sepolia.infura.io/v3/$_infuraProjectId';

  // ===== ABI COMPLETO DEL CONTRATO ESCROW =====
  static const String _abiCompletoEscrow =
      '''[{"inputs":[],"stateMutability":"nonpayable","type":"constructor"},{"anonymous":false,"inputs":[{"indexed":true,"internalType":"uint256","name":"transactionId","type":"uint256"},{"indexed":true,"internalType":"address","name":"business","type":"address"}],"name":"BusinessConfirmed","type":"event"},{"anonymous":false,"inputs":[{"indexed":true,"internalType":"uint256","name":"transactionId","type":"uint256"},{"indexed":true,"internalType":"address","name":"business","type":"address"},{"indexed":false,"internalType":"uint256","name":"refundAmount","type":"uint256"}],"name":"CancelledByBusiness","type":"event"},{"anonymous":false,"inputs":[{"indexed":true,"internalType":"uint256","name":"transactionId","type":"uint256"},{"indexed":true,"internalType":"address","name":"user","type":"address"},{"indexed":false,"internalType":"uint256","name":"refundAmount","type":"uint256"}],"name":"CancelledByUser","type":"event"},{"anonymous":false,"inputs":[{"indexed":true,"internalType":"uint256","name":"transactionId","type":"uint256"},{"indexed":true,"internalType":"address","name":"business","type":"address"},{"indexed":false,"internalType":"uint256","name":"amount","type":"uint256"}],"name":"EscrowCompleted","type":"event"},{"anonymous":false,"inputs":[{"indexed":true,"internalType":"uint256","name":"transactionId","type":"uint256"},{"indexed":true,"internalType":"address","name":"user","type":"address"},{"indexed":true,"internalType":"address","name":"business","type":"address"},{"indexed":false,"internalType":"uint256","name":"amount","type":"uint256"},{"indexed":false,"internalType":"string","name":"description","type":"string"}],"name":"EscrowCreated","type":"event"},{"anonymous":false,"inputs":[{"indexed":true,"internalType":"uint256","name":"transactionId","type":"uint256"},{"indexed":true,"internalType":"address","name":"user","type":"address"}],"name":"UserConfirmed","type":"event"},{"inputs":[{"internalType":"uint256","name":"_transactionId","type":"uint256"}],"name":"canUserCancel","outputs":[{"internalType":"bool","name":"canCancel","type":"bool"},{"internalType":"uint256","name":"timeLeft","type":"uint256"}],"stateMutability":"view","type":"function"},{"inputs":[{"internalType":"uint256","name":"_transactionId","type":"uint256"}],"name":"cancelByBusiness","outputs":[],"stateMutability":"nonpayable","type":"function"},{"inputs":[{"internalType":"uint256","name":"_transactionId","type":"uint256"}],"name":"cancelByUser","outputs":[],"stateMutability":"nonpayable","type":"function"},{"inputs":[{"internalType":"uint256","name":"_transactionId","type":"uint256"}],"name":"confirmDelivered","outputs":[],"stateMutability":"nonpayable","type":"function"},{"inputs":[{"internalType":"uint256","name":"_transactionId","type":"uint256"}],"name":"confirmReceived","outputs":[],"stateMutability":"nonpayable","type":"function"},{"inputs":[{"internalType":"address payable","name":"_business","type":"address"},{"internalType":"string","name":"_description","type":"string"}],"name":"createEscrow","outputs":[{"internalType":"uint256","name":"","type":"uint256"}],"stateMutability":"payable","type":"function"},{"inputs":[],"name":"escrowFee","outputs":[{"internalType":"uint256","name":"","type":"uint256"}],"stateMutability":"view","type":"function"},{"inputs":[{"internalType":"uint256","name":"","type":"uint256"}],"name":"escrowTransactions","outputs":[{"internalType":"address payable","name":"user","type":"address"},{"internalType":"address payable","name":"business","type":"address"},{"internalType":"uint256","name":"amount","type":"uint256"},{"internalType":"enum SimpleEscrow.State","name":"state","type":"uint8"},{"internalType":"bool","name":"userConfirmed","type":"bool"},{"internalType":"bool","name":"businessConfirmed","type":"bool"},{"internalType":"string","name":"description","type":"string"},{"internalType":"uint256","name":"createdAt","type":"uint256"},{"internalType":"uint256","name":"cancelDeadline","type":"uint256"}],"stateMutability":"view","type":"function"},{"inputs":[{"internalType":"address","name":"_business","type":"address"}],"name":"getBusinessTransactions","outputs":[{"internalType":"uint256[]","name":"transactionIds","type":"uint256[]"}],"stateMutability":"view","type":"function"},{"inputs":[],"name":"getContractBalance","outputs":[{"internalType":"uint256","name":"","type":"uint256"}],"stateMutability":"view","type":"function"},{"inputs":[{"internalType":"uint256","name":"_transactionId","type":"uint256"}],"name":"getTransaction","outputs":[{"internalType":"address","name":"user","type":"address"},{"internalType":"address","name":"business","type":"address"},{"internalType":"uint256","name":"amount","type":"uint256"},{"internalType":"enum SimpleEscrow.State","name":"state","type":"uint8"},{"internalType":"bool","name":"userConfirmed","type":"bool"},{"internalType":"bool","name":"businessConfirmed","type":"bool"},{"internalType":"string","name":"description","type":"string"},{"internalType":"uint256","name":"createdAt","type":"uint256"},{"internalType":"uint256","name":"cancelDeadline","type":"uint256"},{"internalType":"bool","name":"canStillCancel","type":"bool"}],"stateMutability":"view","type":"function"},{"inputs":[{"internalType":"address","name":"_user","type":"address"}],"name":"getUserTransactions","outputs":[{"internalType":"uint256[]","name":"transactionIds","type":"uint256[]"}],"stateMutability":"view","type":"function"},{"inputs":[],"name":"owner","outputs":[{"internalType":"address payable","name":"","type":"address"}],"stateMutability":"view","type":"function"},{"inputs":[{"internalType":"uint256","name":"_newWindowInSeconds","type":"uint256"}],"name":"setCancelWindow","outputs":[],"stateMutability":"nonpayable","type":"function"},{"inputs":[{"internalType":"uint256","name":"_newFee","type":"uint256"}],"name":"setEscrowFee","outputs":[],"stateMutability":"nonpayable","type":"function"},{"inputs":[],"name":"transactionCounter","outputs":[{"internalType":"uint256","name":"","type":"uint256"}],"stateMutability":"view","type":"function"},{"inputs":[{"internalType":"address payable","name":"_newOwner","type":"address"}],"name":"transferOwnership","outputs":[],"stateMutability":"nonpayable","type":"function"},{"inputs":[],"name":"userCancelWindow","outputs":[{"internalType":"uint256","name":"","type":"uint256"}],"stateMutability":"view","type":"function"},{"inputs":[],"name":"withdrawFees","outputs":[],"stateMutability":"nonpayable","type":"function"}]''';

  // ===== FUNCIÓN COMPLETA Y ROBUSTA PARA CREAR ESCROW =====
  static Future<String> crearEscrowCompleto({
    required String direccionContrato,
    required String clavePrivada,
    required String direccionNegocio,
    required String descripcion,
    required double montoETH,
  }) async {
    try {
      print('�� Iniciando creación de escrow en Sepolia...');
      print('💰 Monto: $montoETH ETH');
      print('🏢 Negocio: $direccionNegocio');
      print('�� Descripción: $descripcion');

      // 1. Validar parámetros
      _validarParametros(
        direccionContrato,
        clavePrivada,
        direccionNegocio,
        descripcion,
        montoETH,
      );

      // 2. Crear cliente Web3
      final clienteWeb3 = Web3Client(_sepoliaUrl, http.Client());

      // 3. Crear credenciales
      final credenciales = EthPrivateKey.fromHex(clavePrivada);

      // 4. Obtener nonce para evitar transacciones duplicadas
      final nonce = await clienteWeb3.getTransactionCount(credenciales.address);

      // 5. Obtener precio del gas
      final gasPrice = await _obtenerPrecioGas();

      // 6. Convertir ETH a Wei
      final montoWei = EtherAmount.fromUnitAndValue(
        EtherUnit.wei,
        ethAWei(montoETH),
      );

      // 7. Crear contrato con ABI completo
      final contrato = DeployedContract(
        ContractAbi.fromJson(_abiCompletoEscrow, 'EscrowContract'),
        EthereumAddress.fromHex(direccionContrato),
      );

      // 8. Obtener función createEscrow
      final funcion = contrato.function('createEscrow');

      // 9. Validar dirección del negocio
      final direccionNegocioValidada = EthereumAddress.fromHex(
        direccionNegocio,
      );

      // 10. Crear transacción con parámetros optimizados
      final transaccion = Transaction.callContract(
        contract: contrato,
        function: funcion,
        parameters: [
          direccionNegocioValidada, // address payable _business
          descripcion, // string _description
        ],
        value: montoWei, // EtherAmount para payable
        gasPrice: gasPrice,
        maxGas: 500000, // Gas límite aumentado
        nonce: nonce,
      );

      print('📡 Enviando transacción...');
      print('⛽ Gas Price: ${gasPrice.getInWei} Wei');
      print('�� Nonce: $nonce');

      // 11. Enviar transacción
      final hashTransaccion = await clienteWeb3.sendTransaction(
        credenciales,
        transaccion,
        chainId: 11155111, // Sepolia chain ID
      );

      print('✅ Escrow creado exitosamente!');
      print('📝 Hash: $hashTransaccion');
      print('💰 Monto: $montoETH ETH');
      print('🏢 Negocio: $direccionNegocio');
      print('�� Descripción: $descripcion');
      print('�� Ver en: https://sepolia.etherscan.io/tx/$hashTransaccion');

      return hashTransaccion;
    } catch (e) {
      print('❌ Error creando escrow: $e');
      throw Exception('Error creando escrow: $e');
    }
  }

  // ===== FUNCIONES AUXILIARES =====

  // Validar parámetros de entrada
  static void _validarParametros(
    String direccionContrato,
    String clavePrivada,
    String direccionNegocio,
    String descripcion,
    double montoETH,
  ) {
    if (!esDireccionValida(direccionContrato)) {
      throw Exception('Dirección del contrato inválida');
    }
    if (!esDireccionValida(direccionNegocio)) {
      throw Exception('Dirección del negocio inválida');
    }
    if (clavePrivada.isEmpty || !clavePrivada.startsWith('0x')) {
      throw Exception('Clave privada inválida');
    }
    if (descripcion.isEmpty) {
      throw Exception('Descripción no puede estar vacía');
    }
    if (montoETH <= 0) {
      throw Exception('Monto debe ser mayor a 0');
    }
  }

  // Obtener precio del gas
  static Future<EtherAmount> _obtenerPrecioGas() async {
    try {
      final response = await http.post(
        Uri.parse(_sepoliaUrl),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'jsonrpc': '2.0',
          'method': 'eth_gasPrice',
          'params': [],
          'id': 1,
        }),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final gasPriceHex = data['result'];
        final gasPrice = BigInt.parse(gasPriceHex.substring(2), radix: 16);
        return EtherAmount.fromUnitAndValue(EtherUnit.wei, gasPrice);
      }

      // Precio por defecto si falla
      return EtherAmount.fromUnitAndValue(EtherUnit.gwei, 20);
    } catch (e) {
      print('⚠️ Error obteniendo gas price, usando valor por defecto');
      return EtherAmount.fromUnitAndValue(EtherUnit.gwei, 20);
    }
  }

  // Validar dirección Ethereum
  static bool esDireccionValida(String direccion) {
    return RegExp(r'^0x[a-fA-F0-9]{40}$').hasMatch(direccion);
  }

  // Convertir Wei a ETH
  static String weiAEth(BigInt wei) {
    final ethBigInt = wei ~/ BigInt.from(1000000000000000000);
    final remainder = wei % BigInt.from(1000000000000000000);
    final decimal = remainder / BigInt.from(1000000000000000000);
    final ethValue = ethBigInt.toDouble() + decimal;
    return ethValue.toStringAsFixed(6);
  }

  // Convertir ETH a Wei
  static BigInt ethAWei(double eth) {
    return BigInt.from(eth * 1000000000000000000);
  }

  // ===== FUNCIÓN PARA VERIFICAR BALANCE =====
  static Future<String> obtenerBalanceSepolia(String direccion) async {
    try {
      final response = await http.post(
        Uri.parse(_sepoliaUrl),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'jsonrpc': '2.0',
          'method': 'eth_getBalance',
          'params': [direccion, 'latest'],
          'id': 1,
        }),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final balanceWei = data['result'] ?? '0x0';
        return weiAEth(BigInt.parse(balanceWei.substring(2), radix: 16));
      }
      return '0.0';
    } catch (e) {
      return '0.0';
    }
  }
}
