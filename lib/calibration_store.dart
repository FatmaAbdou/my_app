import 'package:shared_preferences/shared_preferences.dart';

class CalibrationStore {
  static const String _offsetXKey = 'offset_x';
  static const String _offsetYKey = 'offset_y';
  static const String _offsetZKey = 'offset_z';

  final SharedPreferencesAsync _prefs = SharedPreferencesAsync();

  // Load saved calibration offsets.
  // Return zeros if no calibration has been saved yet.
  Future<List<double>> loadOffsets() async {
    final x = await _prefs.getDouble(_offsetXKey) ?? 0.0;
    final y = await _prefs.getDouble(_offsetYKey) ?? 0.0;
    final z = await _prefs.getDouble(_offsetZKey) ?? 0.0;

    return [x, y, z];
  }

  // Save the three calibration offsets.
  Future<void> saveOffsets(List<double> offsets) async {
    await _prefs.setDouble(_offsetXKey, offsets[0]);
    await _prefs.setDouble(_offsetYKey, offsets[1]);
    await _prefs.setDouble(_offsetZKey, offsets[2]);
  }
}