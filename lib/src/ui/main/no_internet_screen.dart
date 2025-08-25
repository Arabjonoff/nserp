import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:nserp/src/ui/main/main_screen.dart';

class NoInternetScreen extends StatelessWidget {
  const NoInternetScreen({super.key});
  Future<bool> checkInternetConnection() async {
    final connectivityResult = await Connectivity().checkConnectivity();
    return connectivityResult != ConnectivityResult.none;
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.signal_wifi_off, size: 64, color: Colors.red),
            SizedBox(height: 16),
            Text(
              "Internet yo'q",
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            Text(
              "Iltimos, internetga ulaning va qayta urinib ko'ring.",
              style: TextStyle(fontSize: 16),
            ),
            SizedBox(height: 16),
            ElevatedButton(
              onPressed: () async {
                if (await checkInternetConnection()) {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (context) => MainScreen()),
                  );
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text("Internet hali yo'q")),
                  );
                }
              },
              child: Text("Qayta urinish"),
            ),
          ],
        ),
      ),
    );
  }
}