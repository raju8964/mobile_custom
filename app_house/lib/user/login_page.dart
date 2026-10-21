import 'package:flutter/material.dart';

import 'developer_access.dart';
import 'user_session_controller.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key, required this.session, this.developer});
  final UserSessionController session;

  /// When set, the form takes a VModal API key instead of email and password.
  final DeveloperAccess? developer;
  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final email = TextEditingController();
  final password = TextEditingController();
  final apiKey = TextEditingController();
  @override
  void dispose() {
    email.dispose();
    password.dispose();
    apiKey.dispose();
    super.dispose();
  }

  void useApiKey() {
    final value = apiKey.text;
    apiKey.clear();
    FocusManager.instance.primaryFocus?.unfocus();
    widget.developer?.signInWithKey(value);
  }

  String get failure {
    final reason = widget.developer?.message ?? '';
    return reason.isNotEmpty ? reason : widget.session.message;
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('House Styles')),
    body: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: AnimatedBuilder(
          animation: widget.session,
          builder: (context, _) {
            final state = widget.session.state;
            return SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (state == SessionState.loading ||
                      state == SessionState.resolving) ...[
                    const LinearProgressIndicator(),
                    const SizedBox(height: 16),
                    const Text('Loading your library…'),
                  ] else if (state == SessionState.recoverable ||
                      state == SessionState.denied ||
                      state == SessionState.error) ...[
                    Text(failure),
                    const SizedBox(height: 16),
                    if (widget.session.failureKind ==
                        SessionFailureKind.firebaseIdentityExpired)
                      FilledButton(
                        onPressed: widget.session.signOut,
                        child: const Text('Sign in again'),
                      )
                    else ...[
                      if (widget.session.canRetry)
                        FilledButton(
                          onPressed: widget.session.retry,
                          child: const Text('Retry'),
                        ),
                      TextButton(
                        onPressed: widget.session.signOut,
                        child: const Text('Sign out'),
                      ),
                    ],
                  ] else if (widget.developer != null) ...[
                    const Text(
                      'Sign in to House Styles',
                      style: TextStyle(fontSize: 22),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Developer sign-in: paste your VModal API key. It stays '
                      'in memory and is cleared when you sign out.',
                    ),
                    const SizedBox(height: 20),
                    TextField(
                      key: const Key('api_key'),
                      controller: apiKey,
                      obscureText: true,
                      autocorrect: false,
                      enableSuggestions: false,
                      enableIMEPersonalizedLearning: false,
                      onSubmitted: (_) => useApiKey(),
                      decoration: const InputDecoration(
                        labelText: 'VModal API key',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    if (widget.developer!.message.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      Text(
                        widget.developer!.message,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.error,
                        ),
                      ),
                    ],
                    const SizedBox(height: 16),
                    FilledButton(
                      key: const Key('use_api_key'),
                      onPressed: useApiKey,
                      child: const Text('Continue'),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'For local testing only. A production app signs people '
                      'in with Firebase and gets a scoped key from its backend; '
                      'see the README.',
                      style: TextStyle(fontSize: 12),
                    ),
                  ] else ...[
                    const Text(
                      'Sign in to your house library',
                      style: TextStyle(fontSize: 22),
                    ),
                    const SizedBox(height: 20),
                    TextField(
                      key: const Key('email'),
                      controller: email,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(labelText: 'Email'),
                    ),
                    TextField(
                      key: const Key('password'),
                      controller: password,
                      obscureText: true,
                      decoration: const InputDecoration(labelText: 'Password'),
                    ),
                    if (widget.session.message.isNotEmpty)
                      Text(widget.session.message),
                    const SizedBox(height: 16),
                    FilledButton(
                      key: const Key('sign_in'),
                      onPressed: widget.session.signingIn
                          ? null
                          : () => widget.session.signIn(
                              email.text,
                              password.text,
                            ),
                      child: Text(
                        widget.session.signingIn ? 'Signing in…' : 'Sign in',
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Offline example: configure a fake account to try the signed-in flow.',
                    ),
                  ],
                ],
              ),
            );
          },
        ),
      ),
    ),
  );
}

class ProfileSheet extends StatelessWidget {
  const ProfileSheet({super.key, required this.session});
  final UserSessionController session;
  @override
  Widget build(BuildContext context) => SafeArea(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            session.user?.displayName ?? 'Account',
            style: const TextStyle(fontSize: 22),
          ),
          const SizedBox(height: 12),
          Text(
            session.state == SessionState.ready
                ? 'VMODAL connected'
                : 'VMODAL unavailable',
          ),
          Text('Library: ${session.canRead ? 'read' : 'unavailable'}'),
          Text(
            'Upload and prepare: ${session.canWrite ? 'allowed' : 'unavailable'}',
          ),
          const SizedBox(height: 16),
          const Text(
            'Signing out keeps videos on this device and in the cloud.',
          ),
          const SizedBox(height: 12),
          FilledButton(
            key: const Key('sign_out'),
            onPressed: () {
              Navigator.pop(context);
              session.signOut();
            },
            child: const Text('Sign out'),
          ),
        ],
      ),
    ),
  );
}
