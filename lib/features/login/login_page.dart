import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../core/theme/tema.dart';
import '../../core/theme/cores_lastro.dart';

import '../../data/auth/servico_senha.dart';
import '../../data/providers.dart';
import 'auth_controller.dart';

/// Tela de desbloqueio: biometria (se ativa) ou senha.
class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  final _senha = TextEditingController();
  bool _ocultar = true;
  bool _verificando = false;
  String? _erro;
  Duration? _espera;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final falta = await ref.read(servicoSenhaProvider).bloqueioRestante();
      if (falta != null) _iniciarEspera(falta);
      if (falta == null && ref.read(ajustesProvider).biometria) _biometria();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _senha.dispose();
    super.dispose();
  }

  Future<void> _biometria() async {
    await ref.read(authProvider.notifier).entrarComBiometria();
  }

  void _iniciarEspera(Duration total) {
    _timer?.cancel();
    setState(() => _espera = total);
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      final falta = _espera! - const Duration(seconds: 1);
      if (falta <= Duration.zero) {
        t.cancel();
        setState(() {
          _espera = null;
          _erro = null;
        });
      } else {
        setState(() => _espera = falta);
      }
    });
  }

  Future<void> _entrar() async {
    if (_verificando || _espera != null || _senha.text.isEmpty) return;
    setState(() {
      _verificando = true;
      _erro = null;
    });
    final r = await ref.read(authProvider.notifier).entrarComSenha(_senha.text);
    if (!mounted) return;
    setState(() => _verificando = false);
    switch (r) {
      case LoginOk():
        break; // o roteador leva ao Início
      case LoginSenhaErrada(:final tentativasRestantes):
        _senha.clear();
        setState(() => _erro = tentativasRestantes == 1
            ? 'Senha incorreta. Última tentativa antes do bloqueio.'
            : 'Senha incorreta. Restam $tentativasRestantes tentativas.');
        HapticFeedback.mediumImpact();
      case LoginBloqueado(:final espera):
        _senha.clear();
        _iniciarEspera(espera);
        HapticFeedback.heavyImpact();
    }
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final bio = ref.watch(ajustesProvider.select((a) => a.biometria));
    final bloqueado = _espera != null;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const MarcaLastro(),
                  const SizedBox(height: 48),
                  TextField(
                    controller: _senha,
                    enabled: !bloqueado,
                    obscureText: _ocultar,
                    autofocus: !bio,
                    autocorrect: false,
                    enableSuggestions: false,
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) => _entrar(),
                    style: const TextStyle(letterSpacing: 2),
                    decoration: InputDecoration(
                      labelText: 'Senha',
                      prefixIcon: const Icon(Icons.lock_outline_rounded),
                      suffixIcon: IconButton(
                        tooltip: _ocultar ? 'Mostrar senha' : 'Ocultar senha',
                        icon: Icon(_ocultar
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined),
                        onPressed: () => setState(() => _ocultar = !_ocultar),
                      ),
                    ),
                  ),
                  AnimatedSize(
                    duration: const Duration(milliseconds: 200),
                    child: (_erro != null || bloqueado)
                        ? Padding(
                            padding: const EdgeInsets.only(top: 12),
                            child: Text(
                              bloqueado
                                  ? 'Muitas tentativas. Tente de novo em '
                                      '${_espera!.inSeconds} s.'
                                  : _erro!,
                              textAlign: TextAlign.center,
                              style: tema.textTheme.bodyMedium?.copyWith(
                                color: tema.colorScheme.error,
                              ),
                            ),
                          )
                        : const SizedBox(width: double.infinity),
                  ),
                  const SizedBox(height: 20),
                  FilledButton(
                    onPressed: bloqueado || _verificando ? null : _entrar,
                    child: _verificando
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(strokeWidth: 2.5),
                          )
                        : const Text('Entrar'),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Bloqueia sozinho após ${ref.watch(ajustesProvider.select((a) => a.bloqueioMinutos))} min '
                    'em segundo plano',
                    textAlign: TextAlign.center,
                    style: tema.textTheme.bodySmall?.copyWith(
                      color: context.coresLastro.textoFraco,
                    ),
                  ),
                  if (bio) ...[
                    const SizedBox(height: 40),
                    _BotaoBiometria(onPressed: bloqueado ? null : _biometria),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Ícone do app (84 px), "Lastro" em Fraunces e a frase da marca.
class MarcaLastro extends StatelessWidget {
  const MarcaLastro({super.key, this.mostrarFrase = true});
  final bool mostrarFrase;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final escuro = tema.brightness == Brightness.dark;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SvgPicture.asset(
          escuro ? 'assets/branding/lastro-icone.svg' : 'assets/branding/lastro-icone-claro.svg',
          width: 84,
          height: 84,
          excludeFromSemantics: true,
        ),
        const SizedBox(height: 18),
        Text('Lastro', style: TemaLastro.estiloTitulo(tema.colorScheme.onSurface, tamanho: 34)),
        if (mostrarFrase) ...[
          const SizedBox(height: 4),
          Text(
            'Seu dinheiro, com lastro.',
            textAlign: TextAlign.center,
            style: tema.textTheme.bodyMedium?.copyWith(color: context.coresLastro.textoApoio),
          ),
        ],
      ],
    );
  }
}

/// Botão redondo de biometria, embaixo da tela.
class _BotaoBiometria extends StatelessWidget {
  const _BotaoBiometria({required this.onPressed});
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final cor = onPressed == null ? context.coresLastro.textoFraco : tema.colorScheme.primary;
    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(20),
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: tema.cardTheme.color,
                border: tema.brightness == Brightness.light
                    ? Border.all(color: context.coresLastro.borda)
                    : null,
              ),
              child: Icon(Icons.fingerprint_rounded, size: 32, color: cor),
            ),
            const SizedBox(height: 10),
            Text(
              'Entrar com biometria',
              style: tema.textTheme.bodyMedium?.copyWith(color: cor, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}
