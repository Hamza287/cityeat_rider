import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rider/ui/common/app_colors.dart';

class SortCodeInputWidget extends StatefulWidget {
  final Function(String) onChanged;
  final String? initialValue;
  final FocusNode? focusNode;

  const SortCodeInputWidget({
    super.key,
    required this.onChanged,
    this.initialValue,
    this.focusNode,
  });

  @override
  State<SortCodeInputWidget> createState() => _SortCodeInputWidgetState();
}

class _SortCodeInputWidgetState extends State<SortCodeInputWidget> {
  late List<TextEditingController> controllers;
  late List<FocusNode> focusNodes;
  String sortCode = '';

  @override
  void initState() {
    super.initState();
    controllers = List.generate(3, (index) => TextEditingController());
    focusNodes = List.generate(3, (index) => FocusNode());

    // Set initial value if provided
    if (widget.initialValue != null && widget.initialValue!.isNotEmpty) {
      String value = widget.initialValue!.replaceAll('-', '');
      if (value.length == 6) {
        controllers[0].text = value.substring(0, 2);
        controllers[1].text = value.substring(2, 4);
        controllers[2].text = value.substring(4, 6);
        sortCode = value;
      }
    }

    // Add listeners to update sort code
    for (int i = 0; i < controllers.length; i++) {
      controllers[i].addListener(() => _updateSortCode());
    }
  }

  void _updateSortCode() {
    String newSortCode = controllers[0].text + controllers[1].text + controllers[2].text;
    if (newSortCode.length == 6) {
      sortCode = newSortCode;
      widget.onChanged(sortCode);
    } else {
      sortCode = newSortCode;
      widget.onChanged(sortCode);
    }
  }

  @override
  void didUpdateWidget(SortCodeInputWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Update controllers when initialValue changes (e.g., when bank details load)
    // Only update if the value actually changed and we're not currently editing
    if (oldWidget.initialValue != widget.initialValue) {
      // Check if any field currently has focus - if so, don't update to avoid interrupting user
      bool hasFocus = focusNodes.any((node) => node.hasFocus);
      
      if (!hasFocus) {
        // No field has focus, safe to update
        if (widget.initialValue != null && widget.initialValue!.isNotEmpty) {
          String value = widget.initialValue!.replaceAll('-', '');
          if (value.length == 6) {
            // Only update if the value is different to avoid cursor jumping
            String currentValue = controllers[0].text + controllers[1].text + controllers[2].text;
            if (currentValue != value) {
              controllers[0].text = value.substring(0, 2);
              controllers[1].text = value.substring(2, 4);
              controllers[2].text = value.substring(4, 6);
              sortCode = value;
            }
          }
        } else {
          // If initialValue is empty, clear all fields only if user is not editing
          String currentValue = controllers[0].text + controllers[1].text + controllers[2].text;
          if (currentValue.isNotEmpty) {
            controllers[0].text = '';
            controllers[1].text = '';
            controllers[2].text = '';
            sortCode = '';
          }
        }
      }
    }
  }

  void _onChanged(int index, String value) {
    // Only move to next field when 2 digits are entered (forward navigation)
    // Don't move focus backward when clearing - let user stay in current field
    if (value.length == 2 && index < 2) {
      // Move to next field when 2 digits entered
      FocusScope.of(context).requestFocus(focusNodes[index + 1]);
    }
    _updateSortCode();
  }

  @override
  void dispose() {
    for (var controller in controllers) {
      controller.dispose();
    }
    for (var focusNode in focusNodes) {
      focusNode.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _buildInputField(0),
        12.horizontalSpace,
        Text(
          '-',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: kcGreyColor,
                fontWeight: FontWeight.bold,
              ),
        ),
        12.horizontalSpace,
        _buildInputField(1),
        12.horizontalSpace,
        Text(
          '-',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: kcGreyColor,
                fontWeight: FontWeight.bold,
              ),
        ),
        12.horizontalSpace,
        _buildInputField(2),
      ],
    );
  }

  Widget _buildInputField(int index) {
    return SizedBox(
      width: 60.w,
      height: 60.w,
   
      child: TextField(
        cursorColor: kcPrimaryColor,
        controller: controllers[index],
        focusNode: focusNodes[index],
        textAlign: TextAlign.center,
        keyboardType: TextInputType.number,
        maxLength: 2,
        inputFormatters: [
          FilteringTextInputFormatter.digitsOnly,
        ],
        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),

        decoration: InputDecoration(
          counterText: '',
          
          border: InputBorder.none,
          contentPadding: EdgeInsets.zero,
        ),
        onChanged: (value) => _onChanged(index, value),
      ),
    );
  }
}

