import 'dart:math';
import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gamepads/gamepads.dart';
import '../../../core/udp_service.dart';
import '../../../core/constants.dart';

final udpServiceProvider = Provider((ref) => UdpService());

class StickPosition {
  final double x;
  final double y;
  const StickPosition({this.x = 0, this.y = 0});
}

enum InputMode { screen, ps4, both }

class ControllerState {
  final InputMode inputMode;
  final int speed;
  final int turnRate;
  final String lastDirection;
  final StickPosition leftStick;
  final StickPosition rightStick;
  final bool isRotatingLeft;
  final bool isRotatingRight;
  final bool isAccelerating;
  final bool isBraking;
  final bool isSteeringLeft;
  final bool isSteeringRight;
  final double steeringValue;
  final bool isLateralLeft;
  final bool isLateralRight;
  final bool isReversing;
  final bool isConnected;
  final int batteryLevel;
  final double batteryVoltage;

  ControllerState({
    this.speed = 0,
    this.turnRate = 50,
    this.lastDirection = 'S',
    this.leftStick = const StickPosition(),
    this.rightStick = const StickPosition(),
    this.isRotatingLeft = false,
    this.isRotatingRight = false,
    this.isAccelerating = false,
    this.isBraking = false,
    this.isSteeringLeft = false,
    this.isSteeringRight = false,
    this.steeringValue = 0.0,
    this.isLateralLeft = false,
    this.isLateralRight = false,
    this.isReversing = false,
    this.isConnected = false,
    this.batteryLevel = 0,
    this.batteryVoltage = 0.0,
    this.inputMode = InputMode.both,
  });

  ControllerState copyWith({
    int? speed,
    int? turnRate,
    String? lastDirection,
    StickPosition? leftStick,
    StickPosition? rightStick,
    bool? isRotatingLeft,
    bool? isRotatingRight,
    bool? isAccelerating,
    bool? isBraking,
    bool? isSteeringLeft,
    bool? isSteeringRight,
    double? steeringValue,
    bool? isLateralLeft,
    bool? isLateralRight,
    bool? isReversing,
    bool? isConnected,
    int? batteryLevel,
    double? batteryVoltage,
    InputMode? inputMode,
  }) {
    return ControllerState(
      speed: speed ?? this.speed,
      turnRate: turnRate ?? this.turnRate,
      lastDirection: lastDirection ?? this.lastDirection,
      leftStick: leftStick ?? this.leftStick,
      rightStick: rightStick ?? this.rightStick,
      isRotatingLeft: isRotatingLeft ?? this.isRotatingLeft,
      isRotatingRight: isRotatingRight ?? this.isRotatingRight,
      isAccelerating: isAccelerating ?? this.isAccelerating,
      isBraking: isBraking ?? this.isBraking,
      isSteeringLeft: isSteeringLeft ?? this.isSteeringLeft,
      isSteeringRight: isSteeringRight ?? this.isSteeringRight,
      steeringValue: steeringValue ?? this.steeringValue,
      isLateralLeft: isLateralLeft ?? this.isLateralLeft,
      isLateralRight: isLateralRight ?? this.isLateralRight,
      isReversing: isReversing ?? this.isReversing,
      isConnected: isConnected ?? this.isConnected,
      batteryLevel: batteryLevel ?? this.batteryLevel,
      batteryVoltage: batteryVoltage ?? this.batteryVoltage,
      inputMode: inputMode ?? this.inputMode,
    );
  }
}

class ControllerViewModel extends StateNotifier<ControllerState> {
  final UdpService _udpService;
  DateTime _lastSentTime = DateTime.now();
  double _ps4Lx = 0.0;
  double _ps4Ly = 0.0;
  double _ps4Rx = 0.0;
  double _ps4Ry = 0.0;
  Timer? _speedTimer;

  ControllerViewModel(this._udpService) : super(ControllerState()) {
    _udpService.init().then((_) {
      _udpService.messages.listen(_handleIncomingMessage);
    });
    _initGamepad();
  }

  void _initGamepad() {
    Gamepads.events.listen((GamepadEvent event) {
      if (state.inputMode == InputMode.screen) return;

      if (event.type == KeyType.analog) {
        double val = event.value;
        if (val.abs() < 0.1) val = 0.0; // Deadzone

        bool updated = false;
        if (event.key == 'AXIS_X') { _ps4Lx = val; updated = true; }
        else if (event.key == 'AXIS_Y') { _ps4Ly = val; updated = true; }
        else if (event.key == 'AXIS_Z') { _ps4Rx = val; updated = true; }
        else if (event.key == 'AXIS_RZ') { _ps4Ry = -val; updated = true; } // Inverted Y-axis

        if (updated) {
          state = state.copyWith(
            leftStick: StickPosition(x: _ps4Lx, y: _ps4Ly),
            rightStick: StickPosition(x: _ps4Rx, y: _ps4Ry),
          );
          _processInputs();
        }
      } else if (event.type == KeyType.button) {
        bool isPressed = event.value > 0.5;
        if (event.key == 'BUTTON_L1') {
          setRotatingLeft(isPressed);
        } else if (event.key == 'BUTTON_R1') {
          setRotatingRight(isPressed);
        }
      }
    });
  }

  void setInputMode(InputMode mode) {
    state = state.copyWith(inputMode: mode);
    // Reset sticks on mode switch
    state = state.copyWith(
      leftStick: const StickPosition(),
      rightStick: const StickPosition(),
    );
    _processInputs();
  }

  void _handleIncomingMessage(String message) {
    // Expected format: BAT:X,V:Y.YY
    if (message.startsWith('BAT:')) {
      try {
        final parts = message.split(',');
        if (parts.length >= 2) {
          final batPart = parts[0].substring(4); // After "BAT:"
          final vPart = parts[1].substring(2); // After "V:"

          final level = int.tryParse(batPart) ?? 0;
          final voltage = double.tryParse(vPart) ?? 0.0;

          state = state.copyWith(batteryLevel: level, batteryVoltage: voltage);
        }
      } catch (e) {
        print('Error parsing battery message: $e');
      }
    }
  }

  void _throttledSend(String command) {
    final now = DateTime.now();
    if (now.difference(_lastSentTime).inMilliseconds > 50 ||
        command == AppConstants.cmdStop ||
        command == AppConstants.cmdBrake ||
        command == AppConstants.cmdStart ||
        command == AppConstants.cmdDisconnect) {
      _udpService.sendCommand(command);
      _lastSentTime = now;
    }
  }

  void updateLeftStick(double x, double y) {
    if (state.inputMode == InputMode.ps4) return;
    state = state.copyWith(
      leftStick: StickPosition(x: x, y: y),
    );
    _processInputs();
  }

  void updateRightStick(double x, double y) {
    if (state.inputMode == InputMode.ps4) return;
    state = state.copyWith(
      rightStick: StickPosition(x: x, y: y),
    );
    _processInputs();
  }

  void toggleConnection() {
    if (state.isConnected) {
      _udpService.sendCommand(AppConstants.cmdDisconnect);
      state = state.copyWith(isConnected: false, lastDirection: 'DISCONNECTED');
    } else {
      _udpService.sendCommand(AppConstants.cmdStart);
      state = state.copyWith(isConnected: true, lastDirection: 'CONNECTED');
    }
  }

  void setAccelerating(bool active) {
    state = state.copyWith(isAccelerating: active);
    if (active) {
      _startSpeedTimer();
    }
  }

  void setBraking(bool active) {
    state = state.copyWith(
      isBraking: active,
      isReversing: active ? state.isReversing : false,
    );
    if (active) {
      _startSpeedTimer();
    }
  }

  void setSteeringLeft(bool active) {
    state = state.copyWith(isSteeringLeft: active);
    if (active) {
      _startSpeedTimer();
    }
  }

  void setSteeringRight(bool active) {
    state = state.copyWith(isSteeringRight: active);
    if (active) {
      _startSpeedTimer();
    }
  }

  void setLateralLeft(bool active) {
    state = state.copyWith(isLateralLeft: active);
    if (active) _startSpeedTimer();
  }

  void setLateralRight(bool active) {
    state = state.copyWith(isLateralRight: active);
    if (active) _startSpeedTimer();
  }

  void _startSpeedTimer() {
    if (_speedTimer != null && _speedTimer!.isActive) return;
    _speedTimer = Timer.periodic(const Duration(milliseconds: 50), (timer) {
      _updateSpeedLogic();
    });
  }

  void _updateSpeedLogic() {
    _processInputs();

    if (!state.isAccelerating &&
        !state.isBraking &&
        !state.isSteeringLeft &&
        !state.isSteeringRight &&
        !state.isLateralLeft &&
        !state.isLateralRight &&
        state.speed == 0 &&
        state.steeringValue.abs() < 0.01) {
      _speedTimer?.cancel();
    }
  }

  void setRotatingLeft(bool active) {
    state = state.copyWith(isRotatingLeft: active);
    if (active) {
      _udpService.sendCommand(AppConstants.cmdRotateLeft);
    } else {
      // Send Brake on release
      _udpService.sendCommand(AppConstants.cmdBrake);
      state = state.copyWith(lastDirection: AppConstants.cmdBrake);
      // Wait a bit before resuming normal input to ensure brake is registered?
      // Or just let _processInputs handle the transition.
      Future.delayed(const Duration(milliseconds: 200), () => _processInputs());
    }
  }

  void setRotatingRight(bool active) {
    state = state.copyWith(isRotatingRight: active);
    if (active) {
      _udpService.sendCommand(AppConstants.cmdRotateRight);
    } else {
      // Send Brake on release
      _udpService.sendCommand(AppConstants.cmdBrake);
      state = state.copyWith(lastDirection: AppConstants.cmdBrake);
      Future.delayed(const Duration(milliseconds: 200), () => _processInputs());
    }
  }

  void _processInputs() {
    if (state.isRotatingLeft || state.isRotatingRight) {
      state = state.copyWith(lastDirection: state.isRotatingLeft ? 'G' : 'H');
      return;
    }

    int currentSpeed = state.speed;
    double steeringVal = state.steeringValue;
    String direction = AppConstants.cmdStop;

    // Update progressive steering
    if (state.isSteeringLeft) {
      steeringVal = (steeringVal - 0.1).clamp(-1.0, 1.0);
    } else if (state.isSteeringRight) {
      steeringVal = (steeringVal + 0.1).clamp(-1.0, 1.0);
    } else if (steeringVal.abs() > 0.05) {
      // Return to center
      steeringVal += (steeringVal > 0 ? -0.1 : 0.1);
      if (steeringVal.abs() < 0.1) steeringVal = 0.0;
    } else {
      steeringVal = 0.0;
    }

    double lx = state.leftStick.x;
    if (steeringVal.abs() > 0.01) {
      lx = steeringVal;
    }

    final rx = state.rightStick.x;
    final ry = state.rightStick.y;

    // Determine speed and direction
    bool reversingNow = state.isReversing;

    if (state.isLateralLeft) {
      direction = AppConstants.cmdLeftLateral;
      currentSpeed = 255;
    } else if (state.isLateralRight) {
      direction = AppConstants.cmdRightLateral;
      currentSpeed = 255;
    } else if (ry.abs() > 0.1 || rx.abs() > 0.1 || lx.abs() > 0.1) {
      // Joystick Control (Direct Mapping)
      double magnitude = sqrt(rx * rx + ry * ry).clamp(0, 1.0);
      // For the vertical joystick, use Y directly for speed
      if (ry.abs() > 0.1) magnitude = ry.abs();
      
      currentSpeed = (magnitude * 255).toInt();
      
      if (ry < -0.1) {
        direction = _getForwardDirection(lx);
      } else if (ry > 0.1) {
        direction = _getBackwardDirection(lx);
      } else {
        // Lateral movement or small adjustments
        if (rx < -0.5) direction = AppConstants.cmdLeftLateral;
        else if (rx > 0.5) direction = AppConstants.cmdRightLateral;
        else {
          direction = AppConstants.cmdBrake;
          currentSpeed = 0;
        }
      }
    } else if (state.isAccelerating || state.isBraking) {
      // Legacy Button Logic (if still used via external controller)
      if (state.isBraking) {
        if (currentSpeed > 0 && !reversingNow) {
          direction = AppConstants.cmdBrake;
          currentSpeed = 0; // Instant brake as requested
        } else {
          reversingNow = true;
          direction = _getBackwardDirection(lx);
          currentSpeed = (currentSpeed + 35).clamp(0, 255);
        }
      } else if (state.isAccelerating) {
        direction = _getForwardDirection(lx);
        currentSpeed = (currentSpeed + 35).clamp(0, 255);
      }
    } else {
      // No active input (Joystick released or Buttons released)
      direction = AppConstants.cmdBrake;
      currentSpeed = 0;
    }

    double turnMagnitude = lx.abs().clamp(0, 1.0);
    int newTurnRate = (turnMagnitude * 100).toInt();
    if (newTurnRate == 0) newTurnRate = 50;

    if (currentSpeed != state.speed ||
        newTurnRate != state.turnRate ||
        direction != state.lastDirection ||
        steeringVal != state.steeringValue ||
        reversingNow != state.isReversing) {
      state = state.copyWith(
        speed: currentSpeed,
        turnRate: newTurnRate,
        lastDirection: direction,
        steeringValue: steeringVal,
        isReversing: reversingNow,
      );

      if (direction == AppConstants.cmdStop ||
          direction == AppConstants.cmdBrake) {
        _udpService.sendCommand(direction);
      } else {
        _udpService.sendCommand('${AppConstants.cmdSpeedPrefix}$currentSpeed');
        if ([
          AppConstants.cmdForwardLeft,
          AppConstants.cmdForwardRight,
          AppConstants.cmdBackwardLeft,
          AppConstants.cmdBackwardRight,
        ].contains(direction)) {
          _udpService.sendCommand(
            '${AppConstants.cmdTurnRatePrefix}$newTurnRate',
          );
          _throttledSend('$direction$newTurnRate');
        } else {
          _throttledSend(direction);
        }
      }
    }
  }

  String _getForwardDirection(double lx) {
    if (lx < -0.3) return AppConstants.cmdForwardLeft;
    if (lx > 0.3) return AppConstants.cmdForwardRight;
    return AppConstants.cmdForward;
  }

  String _getBackwardDirection(double lx) {
    if (lx < -0.3) return AppConstants.cmdBackwardLeft;
    if (lx > 0.3) return AppConstants.cmdBackwardRight;
    return AppConstants.cmdBackward;
  }

  void emergencyBrake() {
    state = state.copyWith(lastDirection: AppConstants.cmdBrake, speed: 0);
    _udpService.sendCommand(AppConstants.cmdBrake);
  }
}

final controllerViewModelProvider =
    StateNotifierProvider<ControllerViewModel, ControllerState>((ref) {
      final udpService = ref.watch(udpServiceProvider);
      return ControllerViewModel(udpService);
    });
