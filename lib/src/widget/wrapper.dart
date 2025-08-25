import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:nserp/src/ui/main/no_internet_screen.dart';

class InternetWrapper extends StatelessWidget {
  final Widget child;
  const InternetWrapper({required this.child, super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<bool>(
      stream: internetStream,
      builder: (context, snapshot) {
        if (snapshot.hasData && !snapshot.data!) {
          print("snapshot.data");
          return NoInternetScreen();
        }
        print(".data");
        return child;
      },
    );
  }
  Stream<bool> get internetStream async* {
    final connectivity = Connectivity();
    await for (var result in connectivity.onConnectivityChanged) {
      yield result == ConnectivityResult.none;
    }
  }
}