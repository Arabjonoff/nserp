import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:nserp/src/bloc/idDate/id_date_bloc.dart';
import 'package:nserp/src/bloc/permission_bloc.dart';
import 'package:nserp/src/bloc/warehouse/warehouse_list_bloc.dart';
import 'package:nserp/src/ui/main/main_screen.dart';
import 'package:nserp/src/ui/main/menu/menu_screen.dart';
import 'package:nserp/src/utils/cache.dart';

class PinCodeScreen extends StatefulWidget {
  const PinCodeScreen({super.key});

  @override
  _PinCodeScreenState createState() => _PinCodeScreenState();
}

class _PinCodeScreenState extends State<PinCodeScreen> {
  final int pinLength = 4;
  String enteredPin = '';
  bool isAnimating = false, error = false;

  @override
  void initState() {
    staffPermission.getAllStaffPermission(CacheService.getIdAgent());
    getDateBloc.getDateId();
    wareHouseListBloc.getAllWarehouseList(context);
    super.initState();
  }

  void onPinEntered(String digit) {
    setState(() => error = false);
    if (enteredPin.length < pinLength) {
      setState(() => enteredPin += digit);
      if (enteredPin.length == pinLength) {
        if (CacheService.getPinCode().isEmpty) {
          CacheService.savePinCode(enteredPin);
          Navigator.popUntil(context, (predicate) => predicate.isFirst);
          Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const MainScreen()));
        } else {
          _checkPin(enteredPin);
        }
      }
    }
  }

  void _checkPin(String pin) {
    if (pin == CacheService.getPinCode()) {
      setState(() => isAnimating = true);
      Future.delayed(const Duration(milliseconds: 300), () {
        Navigator.popUntil(context, (predicate) => predicate.isFirst);
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const MainScreen()));
      });
    } else {
      setState(() {
        enteredPin = '';
        error = true;
      });
    }
  }

  void onDelete() {
    if (enteredPin.isNotEmpty) {
      setState(() => enteredPin = enteredPin.substring(0, enteredPin.length - 1));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pin kodni kiriting'), automaticallyImplyLeading: false),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const SizedBox(height: 64),
          AnimatedOpacity(
            opacity: isAnimating ? 0.0 : 1.0,
            duration: const Duration(milliseconds: 300),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                pinLength,
                    (index) => _buildPinCircle(index < enteredPin.length),
              ),
            ),
          ),
          const Spacer(),
          buildNumberPad(),
          const Spacer(),
        ],
      ),
    );
  }

  Widget _buildPinCircle(bool isFilled) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 400),
      width: 40,
      height: 40,
      margin: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isFilled ? const Color(0xFF01AC6A) : (error ? Colors.red : Colors.grey),
      ),
      transform: Matrix4.translationValues(0, isAnimating ? -10.0 : 0, 0),
    );
  }

  Widget buildNumberPad() {
    final keys = [['1', '2', '3'], ['4', '5', '6'], ['7', '8', '9'], [' ', '0', '⌫']];
    return Column(
      children: keys.map((row) => Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: row.map((digit) => _buildKey(digit)).toList(),
      )).toList(),
    );
  }

  Widget _buildKey(String digit) {
    if (digit.isEmpty) return SizedBox(width: 100.w);
    return Padding(
      padding: const EdgeInsets.all(12.0),
      child: SizedBox(
        width: 100,
        height: 80,
        child: ElevatedButton(
          onPressed: () {
            SystemSound.play(SystemSoundType.click);
            digit == '⌫' ? onDelete() : onPinEntered(digit);
          },
          style: ElevatedButton.styleFrom(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          ),
          child: Text(digit, style: const TextStyle(fontSize: 24), textAlign: TextAlign.center),
        ),
      ),
    );
  }
}