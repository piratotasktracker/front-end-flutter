import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:front_end_flutter_tracker/bloc/login/login_cubit.dart';
import 'package:front_end_flutter_tracker/localization/app_localizations.dart';
import 'package:front_end_flutter_tracker/presentation/login/widgets/login_app_bar.dart';
import 'package:front_end_flutter_tracker/sl.dart';
import 'package:front_end_flutter_tracker/styles/typography.dart';

/// Signing in updates the session; the router then leaves this screen.
class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => DependencyInjectionManager.sl<LoginCubit>(),
      child: const Scaffold(appBar: LoginAppBar(), body: _LoginForm()),
    );
  }
}

class _LoginForm extends StatefulWidget {
  const _LoginForm();

  @override
  State<_LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<_LoginForm> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();

  static final _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit() {
    final cubit = context.read<LoginCubit>();
    if (cubit.state is! LoginLoadingState && _formKey.currentState!.validate()) {
      cubit.login(email: _email.text.trim(), password: _password.text);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 500),
        child: Form(
          key: _formKey,
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                l10n.login_title,
                textAlign: TextAlign.center,
                style: AppTypography.displaySmall().copyWith(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 13),
              Text(l10n.login_headline, textAlign: TextAlign.center, style: AppTypography.titleSmall()),
              const SizedBox(height: 67),
              TextFormField(
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                autofillHints: const [AutofillHints.email],
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(border: const OutlineInputBorder(), labelText: l10n.email),
                validator: (value) {
                  final email = value?.trim() ?? '';
                  if (email.isEmpty) {
                    return l10n.please_enter_email;
                  }
                  return _emailPattern.hasMatch(email) ? null : l10n.please_enter_valid_email;
                },
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _password,
                obscureText: true,
                autofillHints: const [AutofillHints.password],
                decoration: InputDecoration(border: const OutlineInputBorder(), labelText: l10n.password),
                onFieldSubmitted: (_) => _submit(),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return l10n.password_not_absent;
                  }
                  return value.length < 3 ? l10n.password_3_characters : null;
                },
              ),
              const SizedBox(height: 10),
              BlocConsumer<LoginCubit, ILoginState>(
                listener: (context, state) {
                  if (state is LoginErrorState) {
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(state.error.result)));
                  }
                },
                builder: (context, state) => ElevatedButton(
                  onPressed: state is LoginLoadingState ? null : _submit,
                  child: state is LoginLoadingState
                      ? const SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2))
                      : Text(l10n.login),
                ),
              ),
              const SizedBox(height: 10),
              // Password recovery has no backend endpoint yet.
              TextButton(onPressed: null, child: Text(l10n.forgot_password)),
            ],
          ),
        ),
      ),
    );
  }
}
