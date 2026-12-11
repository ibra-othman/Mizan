import 'package:flutter/material.dart';

import '../state.dart';
import '../theme.dart';
import 'ui.dart';

/// Full-screen PIN gate. The code is stored on the device only, and the screen
/// is reachable from «القفل والخصوصية» → «اقفل دلوقتي».
class LockScreen extends StatefulWidget {
  const LockScreen({super.key});

  @override
  State<LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends State<LockScreen> {
  String _entered = '';
  String? _error;

  void _tap(String digit) {
    if (_entered.length >= 4) return;
    setState(() {
      _entered += digit;
      _error = null;
    });
    if (_entered.length == 4) {
      final s = MzScope.of(context);
      final ok = s.unlock(_entered);
      if (!ok) {
        setState(() {
          _entered = '';
          _error = 'الكود غلط، جرّب تاني';
        });
      }
    }
  }

  void _del() {
    if (_entered.isEmpty) return;
    setState(() => _entered = _entered.substring(0, _entered.length - 1));
  }

  @override
  Widget build(BuildContext context) {
    final s = MzScope.of(context);
    return Scaffold(
      backgroundColor: Mz.navy900,
      body: Container(
        decoration: const BoxDecoration(gradient: Mz.sidebarGradient),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Mz.c(Color(0xFFFBEBC4)), Mz.c(Color(0xFFE7C583)), Mz.c(Color(0xFFCFA65C))],
                      ),
                    ),
                    child: Center(child: Text('م', style: kufi(size: 30, color: Mz.navy800))),
                  ),
                  const SizedBox(height: 16),
                  Text('ميزان مقفول', style: kufi(size: 24, color: Colors.white)),
                  const SizedBox(height: 6),
                  Text('اكتب الكود السري عشان تفتح',
                      style: mzt(size: 12.5, weight: FontWeight.w600, color: Mz.c(Color(0xFFA9BAD6)))),
                  const SizedBox(height: 26),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      for (var i = 0; i < 4; i++)
                        Container(
                          margin: const EdgeInsets.symmetric(horizontal: 7),
                          width: 16,
                          height: 16,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: i < _entered.length ? Mz.amber2 : Colors.transparent,
                            border: Border.all(color: Mz.c(Color(0xFF6C82A8)), width: 1.5),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    height: 18,
                    child: Text(
                      _error ?? (_entered.isEmpty ? 'الكود الافتراضي 2468' : ''),
                      style: mzt(
                        size: 11.5,
                        weight: FontWeight.w700,
                        color: _error == null ? Mz.c(Color(0xFF6C82A8)) : Mz.c(Color(0xFFFFB4A8)),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 300),
                    child: Column(
                      children: [
                        for (final row in const [
                          ['1', '2', '3'],
                          ['4', '5', '6'],
                          ['7', '8', '9'],
                          ['', '0', 'del'],
                        ])
                          Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: Row(
                              children: [
                                for (final k in row)
                                  Expanded(
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(horizontal: 5),
                                      child: k.isEmpty
                                          ? const SizedBox(height: 56)
                                          : InkWell(
                                              onTap: k == 'del' ? _del : () => _tap(k),
                                              borderRadius: BorderRadius.circular(16),
                                              child: Container(
                                                height: 56,
                                                decoration: BoxDecoration(
                                                  color: Colors.white.withValues(alpha: 0.08),
                                                  borderRadius: BorderRadius.circular(16),
                                                  border: Border.all(
                                                      color: Colors.white.withValues(alpha: 0.12)),
                                                ),
                                                child: Center(
                                                  child: k == 'del'
                                                      ? const Icon(Icons.backspace_outlined,
                                                          size: 19, color: Colors.white70)
                                                      : Text(k,
                                                          style: mzt(
                                                              size: 21,
                                                              weight: FontWeight.w700,
                                                              color: Colors.white)),
                                                ),
                                              ),
                                            ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: () {
                      // No server, no account: the local code is the only gate.
                      showMzSnack(
                          context, 'الكود محفوظ على الجهاز ده بس — مفيش سيرفر يسترجعه.');
                    },
                    child: Text('نسيت الكود؟',
                        style: mzt(size: 12, weight: FontWeight.w700, color: Mz.amber2)),
                  ),
                  Text('الحساب: ${s.userName}',
                      style: mzt(size: 10.5, weight: FontWeight.w600, color: Mz.c(Color(0xFF6C82A8)))),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
