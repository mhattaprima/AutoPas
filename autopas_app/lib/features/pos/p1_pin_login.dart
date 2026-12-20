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
      body: SafeArea(
        child: Column(
          children: [
            SizedBox(
              height: 52,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    if (widget.onBackToLauncher != null)
                      Flexible(
                        child: InkWell(
                          onTap: widget.onBackToLauncher,
                          child: Text(
                            '← Ganti Mode',
                            overflow: TextOverflow.ellipsis,
                            style: bodyStyle(
                              size: 12,
                              weight: FontWeight.w500,
                              color: AutoPasColors.textMuted,
                            ),
                          ),
                        ),
                      )
                    else
                      Expanded(
                        child: Text(
                          'AutoPas POS · Kasir TKR',
                          overflow: TextOverflow.ellipsis,
                          style: bodyStyle(
                            size: 12,
                            weight: FontWeight.w500,
                            color: AutoPasColors.textMuted,
                          ),
                        ),
                      ),
                    const SizedBox(width: 8),
                    Text(
                      'PIN demo: 123456',
                      style: bodyStyle(
                        size: 12,
                        weight: FontWeight.w600,
                        color: AutoPasColors.crimson,
                        tabular: true,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const Hairline(anchor: true),
            const Spacer(),
            Image.asset(
              'assets/images/smkn_pasirian.png',
              width: 48,
              height: 60,
              fit: BoxFit.contain,
            ),
            const SizedBox(height: 10),
            Text('Rizky Pratama', style: headingStyle(size: 26)),
            const SizedBox(height: 4),
            Text(
              'Masukkan PIN 6 digit untuk membuka kasir',
              style: bodyStyle(size: 13, color: AutoPasColors.textMuted),
            ),
            const SizedBox(height: 22),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(6, (i) {
                final filled = i < _pin.length;
                final current = i == _pin.length;
                return Container(
                  width: 12,
                  height: 12,
                  margin: const EdgeInsets.symmetric(horizontal: 7),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: filled
                        ? AutoPasColors.crimson
                        : AutoPasColors.tonal,
                    border: Border.all(
                      color: filled
                          ? AutoPasColors.crimson
                          : current
                              ? AutoPasColors.ink
                              : AutoPasColors.hairline,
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
                        color: AutoPasColors.crimson,
                      ),
                    ),
            ),
            const Spacer(),
            const Hairline(),
            Container(
              color: AutoPasColors.tonal,
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 22),
              child: Column(
                children: [
                  for (final row in const [
                    ['1', '2', '3'],
                    ['4', '5', '6'],
                    ['7', '8', '9'],
                  ])
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        children: [
                          for (final d in row)
                            Expanded(
                              child: Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 4),
                                child: _PinKey(label: d, onTap: () => _press(d)),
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
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: _PinKey(label: '0', onTap: () => _press('0')),
                        ),
                      ),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: SizedBox(
                            height: 60,
                            child: TextButton(
                              onPressed: _backspace,
                              child: Text(
                                'Hapus',
                                style: bodyStyle(
                                  size: 13,
                                  weight: FontWeight.w600,
                                  color: AutoPasColors.textMuted,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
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
      height: 60,
      child: Material(
        color: AutoPasColors.surface,
        shape: const RoundedRectangleBorder(
          side: BorderSide(color: AutoPasColors.hairline),
        ),
        child: InkWell(
          onTap: onTap,
          child: Center(
            child: Text(
              label,
              style: headingStyle(size: 26, tabular: true),
            ),
          ),
        ),
      ),
    );
  }
}
