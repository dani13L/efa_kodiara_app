import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'constants.dart';

class UdpService {
  RawDatagramSocket? _socket;
  final _messageController = StreamController<String>.broadcast();
  
  Stream<String> get messages => _messageController.stream;

  Future<void> init() async {
    try {
      _socket = await RawDatagramSocket.bind(InternetAddress.anyIPv4, 0);
      if (kDebugMode) {
        print('UDP Socket bound to ${_socket?.address.address}:${_socket?.port}');
      }
      
      _socket?.listen((RawSocketEvent event) {
        if (event == RawSocketEvent.read) {
          final datagram = _socket?.receive();
          if (datagram != null) {
            final message = utf8.decode(datagram.data);
            _messageController.add(message);
            if (kDebugMode) {
              print('UDP Received: $message from ${datagram.address.address}:${datagram.port}');
            }
          }
        }
      });
    } catch (e) {
      if (kDebugMode) {
        print('Error binding UDP socket: $e');
      }
    }
  }

  void sendCommand(String command) {
    if (_socket == null) {
      init().then((_) => _send(command));
    } else {
      _send(command);
    }
  }

  void _send(String command) {
    if (_socket == null) return;
    
    final List<int> data = utf8.encode(command);
    final destination = InternetAddress(AppConstants.esp32Ip);
    
    _socket?.send(data, destination, AppConstants.esp32Port);
    
    if (kDebugMode) {
      print('UDP Sent: $command to ${AppConstants.esp32Ip}:${AppConstants.esp32Port}');
    }
  }

  void dispose() {
    _socket?.close();
    _messageController.close();
  }
}
