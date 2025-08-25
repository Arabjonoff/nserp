// ignore_for_file: library_private_types_in_public_api

import 'dart:ui';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:nserp/src/api/repository.dart';
import 'package:nserp/src/model/client/client_modal.dart';
import 'package:nserp/src/theme/app_colors.dart';
import 'package:nserp/src/theme/app_theme.dart';
import 'package:nserp/src/utils/cache.dart';
import 'package:provider/provider.dart';

class ClientMapScreen extends StatefulWidget {
  const ClientMapScreen({super.key});

  @override
  _ClientMapScreenState createState() => _ClientMapScreenState();
}

class _ClientMapScreenState extends State<ClientMapScreen> {
  BitmapDescriptor? _peopleIcon;
  final Repository _repository = Repository();
  GoogleMapController? _controller;
  LatLng _selectedPosition = LatLng(40.779335, 72.2372453); // Default position
  Set<Marker> _markers = {};
  String _darkMapStyle = '';
  double time = 0;
  List<ClientResult> _data = [];
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _initializeMap();
    _loadPeopleIcon();
  }
  Future<void> _loadPeopleIcon() async {
    _peopleIcon = await BitmapDescriptor.asset(
      const ImageConfiguration(size: Size(48, 48)), // Ikonka o'lchami
      'assets/images/logo_inline.png',
    );
  }

  @override
  void dispose() {
    _controller?.dispose();
    _searchController.dispose();
    super.dispose();
  }
  Future<BitmapDescriptor> _createCustomMarker() async {
    final pictureRecorder = PictureRecorder();
    final canvas = Canvas(pictureRecorder);
    const double size = 120.0;

    final paint = Paint()..color = AppColors.green; // Asosiy ko'k rang
    final innerCirclePaint = Paint()..color = Color(0xFFFFFFFF); // Oq rang

    // Dumaloq qismi
    canvas.drawCircle(
      Offset(size / 2, size / 2.5), // Dumaloq qism markazi
      size / 3, // Dumaloq qism radiusi
      paint,
    );

    // Ichki kichik oq doira
    canvas.drawCircle(
      Offset(size / 2, size / 2.5),
      size / 6,
      innerCirclePaint,
    );

    // Pastki uchli qism
    final path = Path()
      ..moveTo(size / 2, size) // Markerning pastki uchli nuqtasi
      ..lineTo(size / 3, size / 1.8) // Chap tomoni
      ..lineTo(2 * size / 3, size / 1.8) // O'ng tomoni
      ..close();
    canvas.drawPath(path, paint);

    // Yakuniy rasmni yaratish
    final picture = pictureRecorder.endRecording();
    final image = await picture.toImage(size.toInt(), size.toInt());
    final byteData = await image.toByteData(format: ImageByteFormat.png);
    final bytes = byteData!.buffer.asUint8List();
    return BitmapDescriptor.fromBytes(bytes);
  }


  Future<void> _initializeMap() async {
    await _setMarkers();
    _darkMapStyle = await DefaultAssetBundle.of(context).loadString('assets/map/map_style.json');
    await _determinePosition();
  }

  Future<void> _setMarkers() async {
    List<ClientResult> clients = await _repository.getClientBase('');
    final customMarker = await _createCustomMarker(); // Maxsus marker

    Set<Marker> markers = clients.where((item) => item.lot.isNotEmpty).map((item) {
      final clientPosition = LatLng(double.parse(item.lat), double.parse(item.lot));
      final distance = Geolocator.distanceBetween(
        _selectedPosition.latitude,
        _selectedPosition.longitude,
        clientPosition.latitude,
        clientPosition.longitude,
      );
      time = (distance / 1000) / (40) * 60;
      if(item.idAgent ==CacheService.getIdAgent()){
        return Marker(
          markerId: MarkerId(item.name),
          position: clientPosition,
          icon: customMarker, // Yangi rangli marker
          infoWindow: InfoWindow(
            title: item.name,
            snippet: "Uzoqda: ${(distance / 1000).toStringAsFixed(1)} km \nVaqti ${time.toStringAsFixed(0)} daqiqa",
            onTap: () {
              // _showClientInfo(item);
            },
          ),
        );
      }
      return Marker(
        markerId: MarkerId(item.name),
        position: LatLng(92.443, 98.32),
        icon: customMarker, // Yangi rangli marker
      );
    }).toSet();

    // markers.add(Marker(
    //   draggable: true,
    //   icon: _peopleIcon!,
    //   visible: true,
    //   markerId: const MarkerId('my_location'),
    //   position: _selectedPosition,
    //   infoWindow: const InfoWindow(title: 'Sizning joyingiz'),
    // ));

    setState(() {
      _markers = markers;
      _data = clients;
    });
  }
  void _searchMarker(String query) {
    var foundMarker = _markers.firstWhere(
          (marker) => marker.markerId.value.toLowerCase().contains(query.toLowerCase()),
      orElse: () => const Marker(markerId: MarkerId('NotFound')),
    );

    if (foundMarker.markerId.value != 'NotFound') {
      _controller?.animateCamera(
        CameraUpdate.newCameraPosition(
          CameraPosition(
            target: foundMarker.position,
            zoom: 15,
          ),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Mijoz topilmadi')),
      );
    }
  }

  void _showClientInfo(ClientResult client) {
    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return Padding(
          padding: EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                client.name,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 10.h),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    "Telefon raqmi",
                    style: TextStyle(
                      fontSize: 16,
                    ),
                  ),
                  Text(
                    client.tel,
                    style: const TextStyle(
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    "Faoliyat turi",
                    style: TextStyle(
                      fontSize: 16,
                    ),
                  ),
                  Text(
                    client.activity,
                    style: const TextStyle(
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    "Hududi",
                    style: TextStyle(
                      fontSize: 16,
                    ),
                  ),
                  Text(
                    client.region,
                    style: const TextStyle(
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    "Agent",
                    style: TextStyle(
                      fontSize: 16,
                    ),
                  ),
                  Text(
                    client.staff,
                    style: const TextStyle(
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    ThemeProvider provider = Provider.of(context);
    return Scaffold(
      appBar: AppBar(
        title: CupertinoSearchTextField(
          style: TextStyle(color: provider.themeMode().textColor),
          placeholder: "Qidiruv...",
          controller: _searchController,
          onChanged: _searchMarker,
        ),
      ),
      body: _data.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : GoogleMap(
        myLocationButtonEnabled: true,
        myLocationEnabled: true,
        initialCameraPosition: CameraPosition(
          target: _selectedPosition,
          zoom: 11,
        ),
        markers: _markers,
        onMapCreated: (GoogleMapController controller) {
          _controller = controller;
          _controller?.setMapStyle(_darkMapStyle);
        },
      ),
    );
  }

  Future<void> _determinePosition() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      print("object1");
      return Future.error('Location services are disabled.');
    }

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        print("object2");
        return Future.error('Location permissions are denied');

      }
    }

    if (permission == LocationPermission.deniedForever) {
      print("object3");
      return Future.error('Location permissions are permanently denied');
    }

    Position position = await Geolocator.getCurrentPosition();
    setState(() {
      _selectedPosition = LatLng(position.latitude, position.longitude);
      _controller?.animateCamera(CameraUpdate.newLatLng(_selectedPosition));
    });
  }
}


