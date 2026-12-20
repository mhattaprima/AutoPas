import 'package:material_ui/material_ui.dart';

import '../../core/theme.dart';
import '../../core/widgets.dart';

class P1PinLoginScreen extends StatefulWidget {
  const P1PinLoginScreen({
    super.key,
    required this.onUnlocked,
    this.onBackToLauncher,
  });

  final VoidCallback onUnlocked;
  final VoidCallback? onBackToLauncher;

  @override
  State<P1PinLoginScreen> createState() => _P1PinLoginScreenState();
}

class _P1PinLoginScreenState extends State<P1PinLoginScreen> {
  // shortcut: demo staff PIN 123456; replace with Supabase Auth + hashed staff PIN table before live rollout
  static const _demoPin = '123456';
  String _pin = '';
  String? _error;

  void _press(String digit) {
    if (_pin.length >= 6) return;
    setState(() {
      _pin += digit;
      _error = null;
    });
    if (_pin.length == 6) {
      if (_pin == _demoPin) {
        widget.onUnlocked();
      } else {
        setState(() {
          _error = 'PIN salah. Gunakan PIN demo: 123456';
          _pin = '';
        });
      }
    }
  }

  void _backspace() {
    if (_pin.isEmpty) return;
    setState(() {
      _pin = _pin.substring(0, _pin.length - 1);
      _error = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AutoPasColors.carbon,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 20),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  if (widget.onBackToLauncher != null)
                    TextButton.icon(
                      onPressed: widget.onBackToLauncher,
                      icon: const Icon(Icons.swap_horiz_rounded,
                          size: 18, color: AutoPasColors.onDarkMuted),
                      label: Text(
                        'Ganti Mode',
                        style: bodyStyle(
                            size: 12, color: AutoPasColors.onDarkMuted),
                      ),
                    )
                  else
                    const SizedBox.shrink(),
                  StatusPill.gold('POS KASIR'),
                ],
              ),
              const Spacer(),
              Image.asset(
                'assets/images/smkn_pasirian.png',
                width: 60,
                height: 72,
                fit: BoxFit.contain,
              ),
              const SizedBox(height: 12),
              const AutoPasWordmark(onDark: true, size: 28),
              const SizedBox(height: 4),
              Text(
                'Rizky Pratama · Kasir TKR',
                style: bodyStyle(size: 13, color: AutoPasColors.onDarkMuted),
              ),
              const SizedBox(height: 6),
              Text(
                'Masukkan PIN 6 digit (demo: 123456)',
                style: bodyStyle(size: 11.5, color: AutoPasColors.onDarkMuted),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(6, (i) {
                  final filled = i < _pin.length;
                  return Container(
                    width: 14,
                    height: 14,
                    margin: const EdgeInsets.symmetric(horizontal: 7),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: filled
                          ? AutoPasColors.crimson
                          : AutoPasColors.carbonSurface,
                      border: Border.all(
                        color: filled
                            ? AutoPasColors.crimson
                            : AutoPasColors.carbonBorder,
                        width: 1.5,
                      ),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 10),
              SizedBox(
                height: 18,
                child: _error == null
                    ? null
                    : Text(
                        _error!,
                        style: bodyStyle(
                          size: 12,
                          weight: FontWeight.w600,
                          color: const Color(0xFFFCA5A5),
                        ),
                      ),
              ),
              const Spacer(),
              for (final row in const [
                ['1', '2', '3'],
                ['4', '5', '6'],
                ['7', '8', '9'],
              ])
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(
                    children: [
                      for (final d in row)
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 6),
                            child: _PinKey(
                              label: d,
                              onTap: () => _press(d),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              Row(
                children: [
                  const Expanded(child: SizedBox.shrink()),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      child: _PinKey(label: '0', onTap: () => _press('0')),
                    ),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      child: SizedBox(
                        height: 56,
                        child: TextButton(
                          onPressed: _backspace,
                          style: TextButton.styleFrom(
                            foregroundColor: AutoPasColors.onDarkMuted,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: const Icon(Icons.backspace_outlined, size: 22),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PinKey extends StatelessWidget {
  const _PinKey({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 56,
      child: Material(
        color: AutoPasColors.carbonSurface,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AutoPasColors.carbonBorder),
            ),
            alignment: Alignment.center,
            child: Text(
              label,
              style: headingStyle(
                size: 22,
                weight: FontWeight.w700,
                color: AutoPasColors.onDark,
                tabular: true,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
