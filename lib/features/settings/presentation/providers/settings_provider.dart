import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _themeModeKey = 'theme_mode';
const _amoledKey = 'amoled_enabled';
const _defaultTaxKey = 'default_tax_rate';
const _taxPresetsKey = 'tax_presets';

final themeModeProvider = NotifierProvider<ThemeModeNotifier, int>(
  ThemeModeNotifier.new,
);

/// 0 = system, 1 = light, 2 = dark
class ThemeModeNotifier extends Notifier<int> {
  @override
  int build() {
    _load();
    return 0;
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    state = prefs.getInt(_themeModeKey) ?? 0;
  }

  Future<void> setMode(int mode) async {
    state = mode;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_themeModeKey, mode);
  }
}

final amoledProvider = NotifierProvider<AmoledNotifier, bool>(
  AmoledNotifier.new,
);

class AmoledNotifier extends Notifier<bool> {
  @override
  bool build() {
    _load();
    return false;
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    state = prefs.getBool(_amoledKey) ?? false;
  }

  Future<void> toggle() async {
    state = !state;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_amoledKey, state);
  }
}

// ═══════════════════════════════════════════════════════════════════════
// Tax settings
// ═══════════════════════════════════════════════════════════════════════

/// Default tax rate (percentage, e.g. 13.0 for 13%).
final defaultTaxRateProvider = NotifierProvider<DefaultTaxRateNotifier, double>(
  DefaultTaxRateNotifier.new,
);

class DefaultTaxRateNotifier extends Notifier<double> {
  @override
  double build() {
    _load();
    return 0;
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    state = prefs.getDouble(_defaultTaxKey) ?? 0;
  }

  Future<void> setRate(double rate) async {
    state = rate;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_defaultTaxKey, rate);
  }
}

/// Tax preset: a named tax rate the user can tap to apply.
class TaxPreset {
  final String name;
  final double rate;
  const TaxPreset({required this.name, required this.rate});

  Map<String, dynamic> toJson() => {'name': name, 'rate': rate};
  factory TaxPreset.fromJson(Map<String, dynamic> j) =>
      TaxPreset(name: j['name'] as String, rate: (j['rate'] as num).toDouble());
}

final taxPresetsProvider =
    NotifierProvider<TaxPresetsNotifier, List<TaxPreset>>(
      TaxPresetsNotifier.new,
    );

class TaxPresetsNotifier extends Notifier<List<TaxPreset>> {
  @override
  List<TaxPreset> build() {
    _load();
    return [];
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_taxPresetsKey);
    if (raw != null) {
      final list =
          (json.decode(raw) as List)
              .map((e) => TaxPreset.fromJson(e as Map<String, dynamic>))
              .toList();
      state = list;
    }
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _taxPresetsKey,
      json.encode(state.map((p) => p.toJson()).toList()),
    );
  }

  Future<void> add(TaxPreset preset) async {
    state = [...state, preset];
    await _save();
  }

  Future<void> remove(int index) async {
    final copy = [...state];
    copy.removeAt(index);
    state = copy;
    await _save();
  }
}
