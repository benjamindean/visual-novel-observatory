import '../../../core/widgets/app_toast.dart';
import '../../../core/widgets/app_back_button.dart';
import '../../../core/widgets/content_bottom_padding.dart';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../auth/providers/auth_provider.dart';
import '../../../core/utils/error_utils.dart';
import '../../../theme/app_theme.dart';
import '../../../vn/widgets/vndb_source_note.dart';
import 'login_header_icon.dart';
import 'login_instructions_card.dart';
import 'login_token_input.dart';
import 'login_error_banner.dart';
import 'login_submit_button.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final TextEditingController _tokenController = TextEditingController();
  bool _isValidating = false;
  String? _errorMessage;

  @override
  void dispose() {
    _tokenController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    if (_isValidating) {
      return;
    }

    final token = _tokenController.text.trim();

    if (token.isEmpty) {
      showAppToast(context, 'Please enter a token', isError: true);

      return;
    }

    setState(() {
      _isValidating = true;
      _errorMessage = null;
    });

    var didConnect = false;

    try {
      await ref.read(authProvider.notifier).connect(token);

      if (!mounted) {
        return;
      }

      didConnect = true;
      context.pop(true);
    } catch (e) {
      if (!mounted) {
        return;
      }

      setState(() {
        _errorMessage = cleanErrorMessage(e);
      });
    } finally {
      if (mounted && !didConnect) {
        setState(() {
          _isValidating = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        title: const Text('Connect VNDB'),
        backgroundColor: context.appBackground,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            24,
            24,
            24,
            contentBottomPadding(context),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 16),
              const LoginHeaderIcon(),
              const SizedBox(height: 24),
              Text(
                'Observatory syncs with your VNDB account via a secure API token.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: context.appTextSecondary,
                ),
              ),
              const SizedBox(height: 32),
              const LoginInstructionsCard(),
              const SizedBox(height: 32),
              LoginTokenInput(controller: _tokenController),
              const SizedBox(height: 24),
              if (_errorMessage != null) ...[
                LoginErrorBanner(message: _errorMessage!),
                const SizedBox(height: 24),
              ],
              LoginSubmitButton(
                isValidating: _isValidating,
                onPressed: _handleLogin,
              ),
              const SizedBox(height: 24.0),
              const VndbSourceNote(),
            ],
          ),
        ),
      ),
    );
  }
}
