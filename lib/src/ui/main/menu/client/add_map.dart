import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:nserp/src/theme/app_colors.dart';
import 'package:nserp/src/theme/app_fonts.dart';
import 'package:nserp/src/utils/rx_bus.dart';

class AddMapScreen extends StatefulWidget {
  final double lat, lot;
  final String address;

  const AddMapScreen({
    super.key,
    this.lat = 40.779335,
    this.lot = 72.2372453,
    this.address = 'Joy nomi',
  });

  @override
  State<AddMapScreen> createState() => _AddMapScreenState();
}

class _AddMapScreenState extends State<AddMapScreen> {
  late LatLng _selectedPosition;
  late String _locationName;
  String _darkMapStyle = '';
  GoogleMapController? mapController;

  @override
  void initState() {
    super.initState();
    _selectedPosition = LatLng(widget.lat, widget.lot);
    _locationName = widget.address;
    _loadMapStyle();
    _determinePosition();
  }

  Future<void> _loadMapStyle() async {
    _darkMapStyle = await DefaultAssetBundle.of(context)
        .loadString('assets/map/map_style.json');
  }

  Future<void> _determinePosition() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        throw 'Location services are disabled.';
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          throw 'Location permissions are denied';
        }
      }

      if (permission == LocationPermission.deniedForever) {
        throw 'Location permissions are permanently denied.';
      }

      Position position = await Geolocator.getCurrentPosition();
      setState(() {
        _selectedPosition = LatLng(position.latitude, position.longitude);
        mapController?.animateCamera(CameraUpdate.newLatLng(_selectedPosition));
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    }
  }

  Future<void> _onMapTapped(LatLng position) async {
    setState(() {
      _selectedPosition = position;
    });

    try {
      List<Placemark> placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );

      setState(() {
        _locationName = placemarks.isNotEmpty
            ? "${placemarks[0].name}, ${placemarks[0].locality}"
            : "Nom topilmadi";
      });
    } catch (e) {
      setState(() {
        _locationName = "Xatolik yuz berdi";
      });
    }
  }

  void _saveLocation() {
    RxBus.post(_selectedPosition.latitude.toString(), tag: "lat");
    RxBus.post(_selectedPosition.longitude.toString(), tag: "lot");
    RxBus.post(_locationName, tag: "address");
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(),
      body: Stack(
        children: [
          _buildGoogleMap(),
          _buildLocationCard(),
        ],
      ),
    );
  }

  AppBar _buildAppBar() {
    return AppBar(
      title: const Text('Xaritada'),
      actions: [
        Card(
          child: TextButton(
            onPressed: _saveLocation,
            child: Text("Saqlash", style: AppStyle.medium(AppColors.green)),
          ),
        ),
      ],
    );
  }

  Widget _buildGoogleMap() {
    return GoogleMap(
      myLocationButtonEnabled: true,
      myLocationEnabled: true,
      onMapCreated: (controller) {
        mapController = controller;
        mapController?.setMapStyle(_darkMapStyle);
      },
      initialCameraPosition: CameraPosition(
        target: _selectedPosition,
        zoom: 12.0,
      ),
      onTap: _onMapTapped,
      markers: {
        Marker(
          markerId: const MarkerId('selected-location'),
          position: _selectedPosition,
        ),
      },
    );
  }

  Widget _buildLocationCard() {
    return Positioned(
      top: 10.r,
      left: 20.w,
      right: 20.w,
      child: Card(
        child: Container(
          padding: EdgeInsets.all(15.r),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(15.r),
          ),
          child: Text(
            'Kilent manzili: $_locationName',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
        ),
      ),
    );
  }
}