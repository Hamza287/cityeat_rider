import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rider/responses/delivery_request_response.dart';
import 'package:rider/responses/order_response.dart';
import 'package:rider/ui/common/app_colors.dart';
import 'package:rider/ui/dialogs/verification_dialog/verification_dialog_dialog_model.dart';
import 'package:stacked/stacked.dart';
import 'package:stacked_services/stacked_services.dart';

class VerificationDialogDialog
    extends StackedView<VerificationDialogDialogModel> {
  final DialogRequest request;
  final Function(DialogResponse) completer;

  const VerificationDialogDialog({
    super.key,
    required this.request,
    required this.completer,
  });

  @override
  Widget builder(
    BuildContext context,
    VerificationDialogDialogModel viewModel,
    Widget? child,
  ) {
    final OrderModel data = request.data as OrderModel;
    final expectedCode = data.verificationCode ?? '';

    final TextEditingController codeController = TextEditingController();
    String? errorMessage;

    return AlertDialog(
      title: Text(
        request.title ?? 'Verification Required',
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              fontSize: 16.sp,
            ),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            request.description ??
                'Please enter the verification code from the customer.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontSize: 14.sp,
                ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: codeController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              border: OutlineInputBorder(),
              labelText: 'Verification Code',
            ),
            maxLength: 4,
          ),
        ],
      ),
      actions: [
        TextButton(
          style: ButtonStyle(
            foregroundColor: WidgetStateProperty.all(kcBlackColor),
          ),
          onPressed: () => completer(DialogResponse(confirmed: false)),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () {
            final input = codeController.text.trim();
            if (input == expectedCode) {
              completer(DialogResponse(confirmed: true));
            } else {
              viewModel.showValidationError();
            }
          },
          style: ElevatedButton.styleFrom(foregroundColor: kcPrimaryColor),
          child: const Text('Verify'),
        ),
      ],
    );
  }

  @override
  VerificationDialogDialogModel viewModelBuilder(BuildContext context) =>
      VerificationDialogDialogModel();
}
