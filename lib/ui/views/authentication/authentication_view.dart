import 'package:flutter/material.dart';
import 'package:stacked/stacked.dart';

import 'authentication_viewmodel.dart';

class AuthenticationView extends StackedView<AuthenticationViewModel> {
  const AuthenticationView({super.key});

  @override
  Widget builder(
    BuildContext context,
    AuthenticationViewModel viewModel,
    Widget? child,
  ) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      body: Container(
        padding: const EdgeInsets.only(left: 25.0, right: 25.0),
      ),
    );
  }

  @override
  AuthenticationViewModel viewModelBuilder(
    BuildContext context,
  ) =>
      AuthenticationViewModel();
}
