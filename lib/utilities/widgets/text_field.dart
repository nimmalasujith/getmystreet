import 'package:flutter/material.dart';

class TextFieldWidget extends StatefulWidget {
  final TextEditingController? controller;
  final Widget? icon;
  final Widget? suffixIcon;
  final String hintText;
  final String? labelText;
  final TextInputType keyboardType;
  final BorderRadiusGeometry borderRadius;
  final bool isEnabled;
  final int maxLines;
  final bool obscureText;
  final Function(String)? onChanged;
  final FormFieldValidator<String>? validator; // ✅ new field

  const TextFieldWidget({
    super.key,
    this.controller,
    required this.hintText,
    this.labelText,
    this.borderRadius = const BorderRadius.all(Radius.circular(8)),
    this.icon,
    this.suffixIcon,
    this.keyboardType = TextInputType.text,
    this.isEnabled = true,
    this.maxLines = 1,
    this.onChanged,
    this.obscureText = false,
    this.validator, // ✅ added
  });

  @override
  State<TextFieldWidget> createState() => _TextFieldWidgetState();
}

class _TextFieldWidgetState extends State<TextFieldWidget> {
  late final FocusNode _focusNode;
  late bool _obscureTextToggle;

  @override
  void initState() {
    super.initState();
    _focusNode = FocusNode();
    _obscureTextToggle = widget.obscureText;
    _focusNode.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  bool get _hasText =>
      widget.controller != null && widget.controller!.text.isNotEmpty;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      margin: EdgeInsets.symmetric(vertical: 6),
      padding: EdgeInsets.only(
        left: 12,
        right: 12,
        top: 8 ,
        bottom: !_hasText ? 8 : 5,
      ),
      decoration: BoxDecoration(
        color: Colors.blueGrey.withOpacity(0.08),
        borderRadius: widget.borderRadius,
        boxShadow: [
          if (_focusNode.hasFocus)
            BoxShadow(
              color: theme.colorScheme.primary.withOpacity(0.08),
              blurRadius: 5,
              offset: const Offset(0, 2),
            ),
        ],
      ),
      alignment: Alignment.centerLeft,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (_hasText)
            Text(
              widget.hintText,
              style: TextStyle(
                fontSize: 9,
                color: Colors.blueGrey.shade700,
                height: 0
              ),
            ),
          TextFormField( // ✅ changed from TextField → TextFormField
            controller: widget.controller,
            focusNode: _focusNode,
            enabled: widget.isEnabled,
            maxLines: widget.maxLines,
            obscureText: _obscureTextToggle,
            keyboardType: widget.keyboardType,
            onChanged: (val) {
              setState(() {}); // refresh hint position dynamically
              widget.onChanged?.call(val);
            },
            validator: widget.validator, // ✅ added validator support
            style: const TextStyle(fontSize: 13, color: Colors.black87),
            decoration: InputDecoration(
              isDense: true,
              prefixIcon: widget.icon,
              suffixIcon: widget.obscureText
                  ? InkWell(
                onTap: () {
                  setState(() {
                    _obscureTextToggle = !_obscureTextToggle;
                  });
                },
                child: Icon(
                  _obscureTextToggle
                      ? Icons.visibility_off
                      : Icons.visibility,
                  size: 18,
                ),
              )
                  : widget.suffixIcon,
              hintText: _hasText ? null : widget.hintText,
              hintStyle: TextStyle(
                fontSize: 12,
                color: Colors.blueGrey.shade700,
                height: 1.4,
              ),
              border: InputBorder.none,
              errorStyle: const TextStyle(
                fontSize: 10,
                color: Colors.redAccent,
              ),
              contentPadding:  EdgeInsets.only(bottom: 5,top: _hasText?2:5),
            ),
          ),
        ],
      ),
    );
  }
}