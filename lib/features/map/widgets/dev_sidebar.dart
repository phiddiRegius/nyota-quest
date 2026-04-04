import 'package:flutter/material.dart';
import '../../../core/constants.dart';

/// DEV sidebar — ported from Lovable prototype's DevSidebar.tsx.
/// Camera controls, movement speed, visibility toggles, city selector.
class DevSidebar extends StatelessWidget {
  final bool isOpen;
  final VoidCallback onClose;

  // Camera
  final double pitch;
  final ValueChanged<double> onPitchChanged;
  final double bearing;
  final ValueChanged<double> onBearingChanged;
  final bool bearingLocked;
  final ValueChanged<bool> onBearingLockedChanged;
  final double zoom;
  final ValueChanged<double> onZoomChanged;

  // Movement
  final double moveSpeed;
  final ValueChanged<double> onMoveSpeedChanged;

  // Toggles
  final bool joystickVisible;
  final ValueChanged<bool> onJoystickVisibleChanged;
  final bool keyboardEnabled;
  final ValueChanged<bool> onKeyboardEnabledChanged;

  // City
  final String currentCity;
  final ValueChanged<String> onCityChanged;

  // POIs
  final bool hasPois;
  final int poiCount;
  final VoidCallback onGeneratePois;
  final VoidCallback onClearPois;

  // Reset
  final VoidCallback onResetView;

  // Current position (display only)
  final double lat;
  final double lng;

  const DevSidebar({
    super.key,
    required this.isOpen,
    required this.onClose,
    required this.pitch,
    required this.onPitchChanged,
    required this.bearing,
    required this.onBearingChanged,
    required this.bearingLocked,
    required this.onBearingLockedChanged,
    required this.zoom,
    required this.onZoomChanged,
    required this.moveSpeed,
    required this.onMoveSpeedChanged,
    required this.joystickVisible,
    required this.onJoystickVisibleChanged,
    required this.keyboardEnabled,
    required this.onKeyboardEnabledChanged,
    required this.currentCity,
    required this.onCityChanged,
    required this.hasPois,
    required this.poiCount,
    required this.onGeneratePois,
    required this.onClearPois,
    required this.onResetView,
    required this.lat,
    required this.lng,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedPositioned(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeInOut,
      top: 0,
      bottom: 0,
      right: isOpen ? 0 : -320,
      width: 310,
      child: Material(
        color: Colors.transparent,
        child: Container(
          decoration: BoxDecoration(
            color: const Color(0xE6141423), // glassDark at ~90% opacity
            border: Border(
              left: BorderSide(color: Colors.white.withOpacity(0.08)),
            ),
          ),
          child: SafeArea(
            child: Column(
              children: [
                // Header
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 8, 0),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.redAccent,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: const Text(
                          'DEV',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Text(
                        'Developer Settings',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const Spacer(),
                      IconButton(
                        icon: Icon(Icons.close,
                            color: Colors.white38, size: 20),
                        onPressed: onClose,
                      ),
                    ],
                  ),
                ),

                // Position readout
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.04),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      '${lat.toStringAsFixed(5)}, ${lng.toStringAsFixed(5)}',
                      style: const TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 11,
                        color: Colors.white38,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 4),

                // Scrollable controls
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    children: [
                      // ── City selector ──
                      _SectionHeader('City'),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: [
                          _CityChip(
                            label: 'Shanghai',
                            isActive: currentCity == 'shanghai',
                            onTap: () => onCityChanged('shanghai'),
                          ),
                          _CityChip(
                            label: 'Chongqing',
                            isActive: currentCity == 'chongqing',
                            onTap: () => onCityChanged('chongqing'),
                          ),
                          _CityChip(
                            label: 'My Location',
                            isActive: currentCity == 'live',
                            onTap: () => onCityChanged('live'),
                            icon: Icons.my_location,
                          ),
                        ],
                      ),

                      const SizedBox(height: 16),

                      // ── Camera controls ──
                      _SectionHeader('Camera'),
                      const SizedBox(height: 8),

                      _SliderRow(
                        label: 'Pitch',
                        value: pitch,
                        min: 0,
                        max: 60,
                        displayValue: '${pitch.round()}°',
                        onChanged: onPitchChanged,
                      ),

                      Row(
                        children: [
                          Expanded(
                            child: _SliderRow(
                              label: 'Bearing',
                              value: bearing,
                              min: 0,
                              max: 360,
                              displayValue: '${bearing.round()}°',
                              onChanged: bearingLocked ? null : onBearingChanged,
                            ),
                          ),
                          const SizedBox(width: 4),
                          _ToggleChip(
                            label: bearingLocked ? 'Locked' : 'Free',
                            icon: bearingLocked
                                ? Icons.lock
                                : Icons.lock_open,
                            isActive: bearingLocked,
                            onTap: () =>
                                onBearingLockedChanged(!bearingLocked),
                          ),
                        ],
                      ),

                      _SliderRow(
                        label: 'Zoom',
                        value: zoom,
                        min: AppConstants.minZoom,
                        max: AppConstants.maxZoom,
                        displayValue: zoom.toStringAsFixed(1),
                        onChanged: onZoomChanged,
                      ),

                      const SizedBox(height: 16),

                      // ── Movement ──
                      _SectionHeader('Movement'),
                      const SizedBox(height: 8),

                      _SliderRow(
                        label: 'Speed',
                        value: moveSpeed,
                        min: 5,
                        max: 60,
                        displayValue: '${moveSpeed.round()} m/s',
                        onChanged: onMoveSpeedChanged,
                      ),

                      const SizedBox(height: 16),

                      // ── Toggles ──
                      _SectionHeader('Controls'),
                      const SizedBox(height: 8),

                      _ToggleRow(
                        label: 'Joystick',
                        icon: Icons.gamepad,
                        value: joystickVisible,
                        onChanged: onJoystickVisibleChanged,
                      ),
                      const SizedBox(height: 6),
                      _ToggleRow(
                        label: 'Keyboard (WASD / Arrows)',
                        icon: Icons.keyboard,
                        value: keyboardEnabled,
                        onChanged: onKeyboardEnabledChanged,
                      ),

                      const SizedBox(height: 16),

                      // ── POIs ──
                      _SectionHeader('Test POIs'),
                      const SizedBox(height: 8),

                      if (hasPois)
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.04),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: Colors.white.withOpacity(0.06)),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.place, size: 14,
                                  color: Colors.greenAccent.withOpacity(0.6)),
                              const SizedBox(width: 6),
                              Text(
                                '$poiCount POIs active',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: Colors.greenAccent.withOpacity(0.7),
                                ),
                              ),
                              const Spacer(),
                              GestureDetector(
                                onTap: onClearPois,
                                child: Text(
                                  'Clear',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: Colors.redAccent.withOpacity(0.7),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                      const SizedBox(height: 8),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: onGeneratePois,
                          icon: Icon(
                            hasPois ? Icons.refresh : Icons.add_location_alt,
                            size: 16,
                          ),
                          label: Text(hasPois
                              ? 'Regenerate at current pos'
                              : 'Generate POIs here'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.greenAccent.withOpacity(0.7),
                            side: BorderSide(
                                color: Colors.greenAccent.withOpacity(0.2)),
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 24),

                      // ── Reset ──
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: onResetView,
                          icon: const Icon(Icons.refresh, size: 16),
                          label: const Text('Reset View'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.white54,
                            side: BorderSide(
                                color: Colors.white.withOpacity(0.12)),
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ── Helper widgets ──

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader(this.title);

  @override
  Widget build(BuildContext context) {
    return Text(
      title.toUpperCase(),
      style: TextStyle(
        color: Colors.white.withOpacity(0.3),
        fontSize: 10,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.2,
      ),
    );
  }
}

class _SliderRow extends StatelessWidget {
  final String label;
  final double value;
  final double min;
  final double max;
  final String displayValue;
  final ValueChanged<double>? onChanged;

  const _SliderRow({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.displayValue,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final disabled = onChanged == null;
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          SizedBox(
            width: 50,
            child: Text(
              label,
              style: TextStyle(
                color: disabled ? Colors.white12 : Colors.white38,
                fontSize: 11,
              ),
            ),
          ),
          Expanded(
            child: SliderTheme(
              data: SliderThemeData(
                activeTrackColor:
                    disabled ? Colors.white10 : Colors.white24,
                inactiveTrackColor: Colors.white.withOpacity(0.06),
                thumbColor:
                    disabled ? Colors.white12 : Colors.white54,
                overlayColor: Colors.white.withOpacity(0.05),
                trackHeight: 2,
                thumbShape:
                    const RoundSliderThumbShape(enabledThumbRadius: 6),
              ),
              child: Slider(
                value: value.clamp(min, max),
                min: min,
                max: max,
                onChanged: onChanged,
              ),
            ),
          ),
          SizedBox(
            width: 48,
            child: Text(
              displayValue,
              textAlign: TextAlign.right,
              style: TextStyle(
                fontFamily: 'monospace',
                fontSize: 10,
                color: disabled ? Colors.white12 : Colors.white38,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ToggleRow extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _ToggleRow({
    required this.label,
    required this.icon,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => onChanged(!value),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: value
              ? Colors.white.withOpacity(0.06)
              : Colors.white.withOpacity(0.02),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: value
                ? Colors.white.withOpacity(0.12)
                : Colors.white.withOpacity(0.04),
          ),
        ),
        child: Row(
          children: [
            Icon(icon,
                size: 16,
                color: value ? Colors.white54 : Colors.white24),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  color: value ? Colors.white70 : Colors.white30,
                ),
              ),
            ),
            Container(
              width: 32,
              height: 18,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(9),
                color: value
                    ? Colors.greenAccent.withOpacity(0.3)
                    : Colors.white.withOpacity(0.08),
              ),
              child: AnimatedAlign(
                duration: const Duration(milliseconds: 150),
                alignment:
                    value ? Alignment.centerRight : Alignment.centerLeft,
                child: Container(
                  width: 14,
                  height: 14,
                  margin: const EdgeInsets.symmetric(horizontal: 2),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: value ? Colors.greenAccent : Colors.white30,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CityChip extends StatelessWidget {
  final String label;
  final bool isActive;
  final VoidCallback onTap;
  final IconData? icon;

  const _CityChip({
    required this.label,
    required this.isActive,
    required this.onTap,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: isActive
              ? Colors.white.withOpacity(0.1)
              : Colors.white.withOpacity(0.03),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isActive
                ? Colors.white.withOpacity(0.2)
                : Colors.white.withOpacity(0.06),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 12,
                  color: isActive ? Colors.white70 : Colors.white30),
              const SizedBox(width: 4),
            ],
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                color: isActive ? Colors.white70 : Colors.white30,
                fontWeight: isActive ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ToggleChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool isActive;
  final VoidCallback onTap;

  const _ToggleChip({
    required this.label,
    required this.icon,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: isActive
              ? Colors.amber.withOpacity(0.15)
              : Colors.white.withOpacity(0.04),
          borderRadius: BorderRadius.circular(6),
          border: Border.all(
            color: isActive
                ? Colors.amber.withOpacity(0.3)
                : Colors.white.withOpacity(0.06),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon,
                size: 12,
                color: isActive ? Colors.amber : Colors.white30),
            const SizedBox(width: 3),
            Text(
              label,
              style: TextStyle(
                fontSize: 9,
                color: isActive ? Colors.amber : Colors.white30,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
