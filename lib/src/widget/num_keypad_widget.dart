import 'package:flutter/material.dart';

class CustomNumKeypad extends StatelessWidget {
  final ValueChanged<String> onKeyPressed;
  final VoidCallback onBackspacePressed;
  final VoidCallback? onSubmitPressed;
  final Color buttonColor;
  final Color textColor;
  final double buttonSize;
  final double fontSize;

  const CustomNumKeypad({
    super.key,
    required this.onKeyPressed,
    required this.onBackspacePressed,
    this.onSubmitPressed,
    this.buttonColor = Colors.blue,
    this.textColor = Colors.white,
    this.buttonSize = 70.0,
    this.fontSize = 24.0,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _buildKey('1'),
            _buildKey('2'),
            _buildKey('3'),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _buildKey('4'),
            _buildKey('5'),
            _buildKey('6'),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _buildKey('7'),
            _buildKey('8'),
            _buildKey('9'),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            if (onSubmitPressed != null) _buildActionKey('OK', onSubmitPressed!),
            _buildKey('0'),
            _buildActionKey(Icons.backspace, onBackspacePressed),
          ],
        ),
      ],
    );
  }

  Widget _buildKey(String value) {
    return SizedBox(
      width: buttonSize,
      height: buttonSize,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: buttonColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(buttonSize / 2),
          ),
        ),
        onPressed: () => onKeyPressed(value),
        child: Text(
          value,
          style: TextStyle(
            color: textColor,
            fontSize: fontSize,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget _buildActionKey(dynamic content, VoidCallback onPressed) {
    return SizedBox(
      width: buttonSize,
      height: buttonSize,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: buttonColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(buttonSize / 2),
          ),
        ),
        onPressed: onPressed,
        child: content is IconData
            ? Icon(content, color: textColor, size: fontSize)
            : Text(
          content,
          style: TextStyle(
            color: textColor,
            fontSize: fontSize,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}