import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'controller_viewmodel.dart';
import 'widgets/vertical_joystick.dart';
import 'widgets/horizontal_joystick.dart';

class ControllerPage extends ConsumerWidget {
  const ControllerPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(controllerViewModelProvider);
    final viewModel = ref.read(controllerViewModelProvider.notifier);

    return Scaffold(
      backgroundColor: Colors.black,
      body: Container(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: Alignment.center,
            radius: 1.5,
            colors: [Colors.grey[900]!, Colors.black],
          ),
        ),
        child: SafeArea(
          child: Stack(
            children: [
              // Background "Controller" Body (Subtle)
              Center(
                child: Opacity(
                  opacity: 0.05,
                  child: Icon(
                    Icons.videogame_asset,
                    size: 400,
                    color: Colors.white,
                  ),
                ),
              ),

              Positioned(
                top: 10,
                left: 20,
                right: 20,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'EFA KODIARA RC',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 4,
                      ),
                    ),
                    const SizedBox(height: 4),
                    _BatteryIndicator(
                      level: state.batteryLevel,
                      voltage: state.batteryVoltage,
                    ),
                    const SizedBox(height: 8),
                    SegmentedButton<InputMode>(
                      segments: const [
                        ButtonSegment<InputMode>(
                          value: InputMode.screen,
                          icon: Icon(Icons.touch_app, size: 16),
                          label: Text('SCREEN', style: TextStyle(fontSize: 10)),
                        ),
                        ButtonSegment<InputMode>(
                          value: InputMode.both,
                          label: Text('BOTH', style: TextStyle(fontSize: 10)),
                        ),
                        ButtonSegment<InputMode>(
                          value: InputMode.ps4,
                          icon: Icon(Icons.gamepad, size: 16),
                          label: Text('PS4', style: TextStyle(fontSize: 10)),
                        ),
                      ],
                      selected: {state.inputMode},
                      onSelectionChanged: (Set<InputMode> newSelection) {
                        viewModel.setInputMode(newSelection.first);
                      },
                      style: SegmentedButton.styleFrom(
                        backgroundColor: Colors.black45,
                        selectedForegroundColor: Colors.white,
                        selectedBackgroundColor: Colors.grey[700],
                        side: const BorderSide(color: Colors.white10),
                      ),
                    ),
                  ],
                ),
              ),

              // Lateral Movement Buttons (Top Corners)
              Positioned(
                top: 70,
                left: 20,
                child: _Bumper(
                  label: 'LAT L',
                  onTapDown: () => viewModel.setLateralLeft(true),
                  onTapUp: () => viewModel.setLateralLeft(false),
                ),
              ),
              Positioned(
                top: 70,
                right: 20,
                child: _Bumper(
                  label: 'LAT R',
                  onTapDown: () => viewModel.setLateralRight(true),
                  onTapUp: () => viewModel.setLateralRight(false),
                ),
              ),
              Align(
                alignment: Alignment.center,
                child: _Touchpad(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'SPEED: ${state.speed}',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontFamily: 'Courier',
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'STEER: ${state.turnRate}%',
                        style: TextStyle(
                          color: Colors.grey,
                          fontSize: 14,
                          fontFamily: 'Courier',
                        ),
                      ),
                      const SizedBox(height: 15),
                      Text(
                        state.lastDirection,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Roboto',
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Bottom Left: Steer Control (Horizontal Joystick)
              Positioned(
                left: 60,
                bottom: 20,
                child: HorizontalJoystick(
                  label: 'STEER',
                  onChanged: (x) => viewModel.updateLeftStick(x, 0),
                ),
              ),

              // Bottom Right: Drive Control (Vertical Joystick)
              Positioned(
                right: 60,
                bottom: 20,
                child: VerticalJoystick(
                  label: 'DRIVE',
                  onChanged: (y) => viewModel.updateRightStick(0, y),
                ),
              ),

              // PS Button (Central Bottom - Connection Toggle)
              Align(
                alignment: Alignment.bottomCenter,
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 20.0),
                  child: GestureDetector(
                    onTap: () => viewModel.toggleConnection(),
                    child: Container(
                      padding: EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.grey[900],
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: state.isConnected
                              ? Colors.redAccent
                              : Colors.greenAccent,
                          width: 2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color:
                                (state.isConnected
                                        ? Colors.redAccent
                                        : Colors.greenAccent)
                                    .withOpacity(0.3),
                            blurRadius: 15,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                      child: Icon(
                        state.isConnected
                            ? Icons.power_settings_new
                            : Icons.play_arrow,
                        color: state.isConnected
                            ? Colors.redAccent
                            : Colors.greenAccent,
                        size: 32,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Bumper extends StatelessWidget {
  final String label;
  final VoidCallback onTapDown;
  final VoidCallback onTapUp;
  const _Bumper({
    required this.label,
    required this.onTapDown,
    required this.onTapUp,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => onTapDown(),
      onTapUp: (_) => onTapUp(),
      onTapCancel: () => onTapUp(),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.grey[900],
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white10),
        ),
        child: Text(
          label,
          style: TextStyle(color: Colors.white38, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}

class _Touchpad extends StatelessWidget {
  final Widget child;
  const _Touchpad({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 320, // Increased from 220
      height: 180, // Increased from 140
      decoration: BoxDecoration(
        color: Colors.grey[900]!.withOpacity(0.5),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white10),
        boxShadow: [
          BoxShadow(color: Colors.black45, blurRadius: 30, spreadRadius: 10),
        ],
      ),
      child: Center(child: child),
    );
  }
}

class _BatteryIndicator extends StatelessWidget {
  final int level;
  final double voltage;

  const _BatteryIndicator({required this.level, required this.voltage});

  @override
  Widget build(BuildContext context) {
    Color batteryColor;
    IconData batteryIcon;

    if (level > 80) {
      batteryColor = Colors.greenAccent;
      batteryIcon = Icons.battery_full;
    } else if (level > 50) {
      batteryColor = Colors.lightGreenAccent;
      batteryIcon = Icons.battery_5_bar;
    } else if (level > 20) {
      batteryColor = Colors.orangeAccent;
      batteryIcon = Icons.battery_3_bar;
    } else {
      batteryColor = Colors.redAccent;
      batteryIcon = Icons.battery_alert;
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(batteryIcon, color: batteryColor, size: 16),
        const SizedBox(width: 4),
        Text(
          '$level%',
          style: TextStyle(
            color: batteryColor,
            fontSize: 14,
            fontWeight: FontWeight.bold,
            fontFamily: 'monospace',
          ),
        ),
        const SizedBox(width: 8),
        Text(
          '${voltage.toStringAsFixed(2)}V',
          style: TextStyle(
            color: Colors.grey[400],
            fontSize: 12,
            fontFamily: 'monospace',
          ),
        ),
      ],
    );
  }
}
