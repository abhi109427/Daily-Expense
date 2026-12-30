part of '../app.dart';

class Brand extends StatelessWidget {
  const Brand({super.key, this.size = 76});
  final double size;
  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: context.colors.hero,
      borderRadius: BorderRadius.circular(size * .29),
    ),
    child: CustomPaint(size: Size.square(size), painter: const BrandMark()),
  );
}

class BrandMark extends CustomPainter {
  const BrandMark();
  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 100);
    final stroke = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(
      Path()
        ..moveTo(70, 37)
        ..lineTo(67, 25)
        ..quadraticBezierTo(66, 21, 61, 22)
        ..lineTo(28, 31)
        ..quadraticBezierTo(20, 34, 20, 41)
        ..lineTo(20, 68)
        ..quadraticBezierTo(20, 77, 29, 77)
        ..lineTo(70, 77)
        ..quadraticBezierTo(79, 77, 79, 68)
        ..lineTo(79, 46)
        ..quadraticBezierTo(79, 37, 70, 37)
        ..lineTo(34, 37),
      stroke,
    );
    canvas.drawPath(
      Path()
        ..moveTo(35, 57)
        ..lineTo(43, 64)
        ..lineTo(56, 50),
      stroke..color = const Color(0xff86EFCE),
    );
    canvas.drawCircle(const Offset(70, 57), 3.6, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(BrandMark old) => false;
}

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});
  @override
  Widget build(BuildContext context) => const Scaffold(
    body: Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Brand(),
          Space.block,
          Text(
            'Daily Expense Tracker',
            style: Type.title,
            textAlign: TextAlign.center,
          ),
          Space.block,
          SizedBox.square(
            dimension: 22,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        ],
      ),
    ),
  );
}

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});
  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  bool setup = false;
  @override
  Widget build(BuildContext context) {
    final p = context.colors;
    if (setup) return NameScreen(onBack: () => setState(() => setup = false));
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 470),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Brand(),
                  Space.block,
                  const Text('Daily Expense Tracker', style: Type.title),
                  Space.small,
                  Text(
                    'See where your money goes and keep track of what’s still owed.',
                    style: Type.body.copyWith(
                      color: p.muted,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  const SizedBox(height: 32),
                  for (final (k, title, description) in [
                    (
                      Kind.expense,
                      'Daily expenses',
                      'See how much of your monthly budget is left.',
                    ),
                    (
                      Kind.pay,
                      'To Pay',
                      'Keep track of what you owe and record payments.',
                    ),
                    (
                      Kind.receive,
                      'To Receive',
                      'Follow up on money owed to you, even after a partial payment.',
                    ),
                  ]) ...[
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        TileIcon(k.icon, p.forKind(k)),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(title, style: Type.section),
                              const SizedBox(height: 4),
                              Text(
                                description,
                                style: context.caption.copyWith(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    Space.block,
                  ],
                  Space.gap,
                  Primary(
                    'Get started',
                    () => setState(() => setup = true),
                    icon: LucideIcons.arrowRight,
                  ),
                  Space.gap,
                  Center(
                    child: Text(
                      'Stored on this device. No account needed.',
                      style: context.caption,
                      textAlign: TextAlign.center,
                    ),
                  ),
                  Center(
                    child: TextButton(
                      onPressed: () => importBackup(context),
                      child: const Text('Restore a backup'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class NameScreen extends StatefulWidget {
  const NameScreen({super.key, this.onBack});
  final VoidCallback? onBack;
  @override
  State<NameScreen> createState() => _NameScreenState();
}

class _NameScreenState extends State<NameScreen> {
  final input = TextEditingController();
  bool ready = false;
  String? error;
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!ready) {
      input.text = context.tracker.book.name;
      ready = true;
    }
  }

  @override
  void dispose() {
    input.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tracker;
    final setup = widget.onBack != null;
    return PopScope(
      canPop: !setup,
      onPopInvokedWithResult: (pop, _) {
        if (!pop) widget.onBack?.call();
      },
      child: SubPage(
        setup ? 'Your profile' : 'Edit profile',
        [
          Space.block,
          Center(child: Avatar(input.text, size: 86)),
          Space.block,
          if (setup) ...[
            const Text('What should we call you?', style: Type.title),
            Space.gap,
          ],
          Field(
            'Your name',
            TextField(
              controller: input,
              textCapitalization: TextCapitalization.words,
              maxLength: 40,
              onChanged: (_) => setState(() => error = null),
              decoration: InputDecoration(
                hintText: 'Enter your name',
                counterText: '',
                errorText: error,
              ),
            ),
          ),
          Space.small,
          Text(
            'Your initials appear on your profile and Home.',
            style: context.caption,
          ),
          if (setup)
            TextButton(onPressed: widget.onBack, child: const Text('Back')),
        ],
        bottom: Primary(setup ? 'Continue' : 'Save profile', () async {
          if (input.text.trim().isEmpty) {
            setState(() => error = 'Enter your name.');
            return;
          }
          if (await t.commit(
                context,
                data: t.book.rename(input.text.trim()),
                success: setup ? null : 'Profile updated',
              ) &&
              context.mounted &&
              !setup) {
            Navigator.pop(context);
          }
        }),
      ),
    );
  }
}

class ResultScreen extends StatelessWidget {
  const ResultScreen({
    super.key,
    this.error = false,
    required this.title,
    required this.message,
    this.button = 'Done',
    this.action,
  });
  final bool error;
  final String title, message, button;
  final VoidCallback? action;
  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TileIcon(
                error ? LucideIcons.circleAlert : LucideIcons.check,
                error ? context.colors.expense : context.colors.receive,
                size: 76,
                round: true,
              ),
              Space.block,
              Text(title, style: Type.title, textAlign: TextAlign.center),
              Space.small,
              Text(
                message,
                style: Type.body.copyWith(color: context.colors.muted),
                textAlign: TextAlign.center,
              ),
              Space.block,
              Primary(button, action ?? () => Navigator.of(context).pop()),
            ],
          ),
        ),
      ),
    ),
  );
}

class PinScreen extends StatefulWidget {
  const PinScreen({
    super.key,
    this.setup = false,
    this.unlock = false,
    this.onVerified,
  });
  final bool setup, unlock;
  final VoidCallback? onVerified;
  @override
  State<PinScreen> createState() => _PinScreenState();
}

class _PinScreenState extends State<PinScreen> {
  String digits = '';
  String? first, error;
  bool busy = false;
  int attempts = 0, wait = 0;
  Timer? timer;
  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  Future<void> enter(String digit) async {
    if (busy || wait > 0 || digits.length >= 6) return;
    setState(() {
      digits += digit;
      error = null;
    });
    if (digits.length < 6) return;
    final t = context.tracker;
    if (widget.setup && first == null) {
      setState(() {
        first = digits;
        digits = '';
      });
      return;
    }
    if (widget.setup && digits != first) {
      setState(() {
        digits = '';
        first = null;
        error = 'PINs didn’t match. Create a new PIN.';
      });
      return;
    }
    setState(() => busy = true);
    try {
      final saved = widget.setup ? null : t.prefs.pin;
      final verifier = kIsWeb
          ? await pinVerifier(digits, saved: saved)
          : await Isolate.run(_derive(digits, saved));
      if (!mounted) return;
      if (widget.setup) {
        if (await t.commit(
              context,
              settings: t.prefs.copy(pin: verifier),
              success: 'App lock is on',
            ) &&
            mounted) {
          Navigator.pop(context, true);
        }
      } else if (verifier == saved) {
        if (widget.unlock) {
          widget.onVerified?.call();
        } else {
          Navigator.pop(context, true);
        }
      } else {
        attempts++;
        error = 'Incorrect PIN. Try again.';
        if (attempts % 5 == 0) {
          wait = 30;
          timer = Timer.periodic(const Duration(seconds: 1), (timer) {
            if (mounted) setState(() => wait--);
            if (wait == 0) timer.cancel();
          });
        }
      }
    } catch (_) {
      error = 'Couldn’t check the PIN. Try again.';
    } finally {
      if (mounted) {
        setState(() {
          digits = '';
          busy = false;
        });
      }
    }
  }

  static Future<String> Function() _derive(String digits, String? saved) =>
      () => pinVerifier(digits, saved: saved);

  Future<void> biometric() async {
    if (busy) return;
    final t = context.tracker;
    setState(() => busy = true);
    try {
      if (await t.device.identify() && mounted) {
        widget.onVerified?.call();
        return;
      }
    } catch (_) {
      /* The PIN remains available on unsupported devices. */
    }
    if (mounted) {
      setState(() {
        busy = false;
        error = 'Use your PIN or try biometrics again.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.colors;
    final bio = widget.unlock && context.tracker.prefs.biometric;
    final title = widget.setup
        ? first == null
              ? 'Create a PIN'
              : 'Confirm your PIN'
        : widget.unlock
        ? 'Welcome back'
        : 'Verify your PIN';
    final content = SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TileIcon(
                LucideIcons.lockKeyhole,
                p.accent,
                size: 62,
                round: true,
              ),
              Space.block,
              Text(title, style: Type.title, textAlign: TextAlign.center),
              Space.small,
              Text(
                widget.setup
                    ? first == null
                          ? 'Choose six digits you’ll remember. There’s no PIN recovery.'
                          : 'Enter the same six digits again.'
                    : 'Enter your six-digit PIN to continue.',
                style: Type.body.copyWith(color: p.muted),
                textAlign: TextAlign.center,
              ),
              Space.block,
              Semantics(
                label: '${digits.length} of 6 digits entered',
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (int i = 0; i < 6; i++)
                      Container(
                        width: 14,
                        height: 14,
                        margin: const EdgeInsets.symmetric(horizontal: 7),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: i < digits.length ? p.accent : p.line,
                        ),
                      ),
                  ],
                ),
              ),
              Space.gap,
              if (busy)
                const SizedBox.square(
                  dimension: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              else
                Text(
                  wait > 0 ? 'Try again in $wait seconds' : error ?? ' ',
                  style: Type.small.copyWith(color: p.expense),
                  textAlign: TextAlign.center,
                ),
              Space.gap,
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 320),
                child: Column(
                  children: [
                    for (final row in ['123', '456', '789', 'b0x'])
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          for (final key in row.split(''))
                            SizedBox(
                              width: 64,
                              height: 64,
                              child: key == 'x'
                                  ? IconButton(
                                      tooltip: 'Delete digit',
                                      onPressed: busy || digits.isEmpty
                                          ? null
                                          : () => setState(
                                              () => digits = digits.substring(
                                                0,
                                                digits.length - 1,
                                              ),
                                            ),
                                      icon: const Icon(LucideIcons.delete),
                                    )
                                  : key == 'b'
                                  ? bio
                                        ? IconButton(
                                            tooltip: 'Unlock with biometrics',
                                            onPressed: biometric,
                                            icon: Icon(
                                              LucideIcons.fingerprint,
                                              size: 30,
                                              color: p.accent,
                                            ),
                                          )
                                        : null
                                  : TextButton(
                                      onPressed: busy || wait > 0
                                          ? null
                                          : () => enter(key),
                                      child: FittedBox(
                                        child: Text(
                                          key,
                                          style: Type.title.copyWith(
                                            color: p.ink,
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
      ),
    );
    if (widget.unlock) return Material(color: p.canvas, child: content);
    return Scaffold(appBar: AppBar(), body: content);
  }
}

class BiometricScreen extends StatefulWidget {
  const BiometricScreen({super.key});
  @override
  State<BiometricScreen> createState() => _BiometricScreenState();
}

class _BiometricScreenState extends State<BiometricScreen> {
  String? error;
  @override
  Widget build(BuildContext context) => SubPage(
    'Biometric unlock',
    [
      Space.block,
      Center(
        child: TileIcon(
          LucideIcons.fingerprint,
          context.colors.accent,
          size: 78,
          round: true,
        ),
      ),
      Space.block,
      const Text(
        'Unlock with a glance or touch',
        style: Type.title,
        textAlign: TextAlign.center,
      ),
      Space.gap,
      Text(
        'Use the face or fingerprint registered on this device. Your PIN will still work.',
        style: Type.body.copyWith(color: context.colors.muted),
        textAlign: TextAlign.center,
      ),
      if (error != null) ...[
        Space.gap,
        Text(
          error!,
          style: Type.label.copyWith(color: context.colors.expense),
          textAlign: TextAlign.center,
        ),
      ],
    ],
    bottom: Primary('Enable biometrics', () async {
      final t = context.tracker;
      try {
        if (await t.device.identify() && context.mounted) {
          if (await t.commit(
                context,
                settings: t.prefs.copy(biometric: true),
                success: 'Biometric unlock enabled',
              ) &&
              context.mounted) {
            Navigator.pop(context);
          }
          return;
        }
      } catch (_) {
        /* Display an actionable fallback. */
      }
      if (mounted) {
        setState(
          () => error =
              'Couldn’t verify. Check your device’s biometric settings or keep using your PIN.',
        );
      }
    }),
  );
}
