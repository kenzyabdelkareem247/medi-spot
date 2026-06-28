import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:url_launcher/url_launcher.dart';

class PharmaciesScreen extends StatefulWidget {
  @override
  _PharmaciesScreenState createState() => _PharmaciesScreenState();
}

class _PharmaciesScreenState extends State<PharmaciesScreen> {
  Position? _currentPosition;
  List<Map<String, dynamic>> _pharmacies = [];
  final MapController _mapController = MapController();
  bool _isLoading = true;
  int? _selectedPharmacyIndex;

  @override
  void initState() {
    super.initState();
    _getCurrentLocation();
  }

  Future<void> _getCurrentLocation() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(tr("location_service_disabled"))),
        );
        setState(() => _isLoading = false);
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.deniedForever) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(tr("location_permission_denied"))),
          );
          setState(() => _isLoading = false);
          return;
        }
      }

      final position = await Geolocator.getCurrentPosition();
      setState(() => _currentPosition = position);
      await _fetchNearbyPharmacies();
    } catch (e) {
      debugPrint("Error getting location: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(tr("location_error"))),
      );
      setState(() => _isLoading = false);
    }
  }

  Future<void> _fetchNearbyPharmacies() async {
    if (_currentPosition == null) return;

    setState(() {
      _isLoading = true;
      _pharmacies = [];
      _selectedPharmacyIndex = null;
    });

    final lat = _currentPosition!.latitude;
    final lon = _currentPosition!.longitude;

    String overpassQuery = """
      [out:json];
      node["amenity"="pharmacy"](around:20000,$lat,$lon);
      out body;
      >;
      out skel qt;
    """;

    final url = Uri.parse(
        "https://overpass-api.de/api/interpreter?data=${Uri.encodeComponent(overpassQuery)}");

    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final decodedResponse = utf8.decode(response.bodyBytes);
        final data = json.decode(decodedResponse);

        List<Map<String, dynamic>> pharmacies = [];
        for (var element in data['elements']) {
          if (element['type'] == 'node') {
            final tags = element['tags'] ?? {};
            final distance = Geolocator.distanceBetween(
                  _currentPosition!.latitude,
                  _currentPosition!.longitude,
                  element['lat'],
                  element['lon'],
                ) /
                1000;

            pharmacies.add({
              'id': element['id'],
              'name': tags['name:en'] ?? tags['name'] ?? tr("unknown_pharmacy"),
              'address': tags['addr:full'] ??
                  tags['addr:street'] ??
                  tr("address_not_available"),
              'phone': tags['phone'] ?? tags['contact:phone'] ?? tr("no_phone"),
              'lat': element['lat'],
              'lon': element['lon'],
              'distance': distance.toStringAsFixed(1),
              'opening_hours': tags['opening_hours'] ?? tr("not_specified"),
            });
          }
        }

        // Sort by distance
        pharmacies.sort((a, b) =>
            double.parse(a['distance']).compareTo(double.parse(b['distance'])));

        setState(() {
          _pharmacies = pharmacies;
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint("Error fetching pharmacy data: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(tr("fetch_pharmacies_error"))),
      );
      setState(() => _isLoading = false);
    }
  }

  void _zoomToPharmacy(int index) {
    final pharmacy = _pharmacies[index];
    _mapController.move(
      LatLng(pharmacy['lat'], pharmacy['lon']),
      16.0,
    );
    setState(() => _selectedPharmacyIndex = index);
  }

  Future<void> _launchMaps(double lat, double lon) async {
    final url = 'https://www.google.com/maps/dir/?api=1&destination=$lat,$lon';
    if (await canLaunch(url)) {
      await launch(url);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(tr("maps_error"))),
      );
    }
  }

  Future<void> _makePhoneCall(String phoneNumber) async {
    final url = 'tel:$phoneNumber';
    if (await canLaunch(url)) {
      await launch(url);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(tr("call_error"))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(tr("pharmacies")),
        actions: [
          IconButton(
            icon: Icon(Icons.refresh),
            onPressed: () {
              _fetchNearbyPharmacies();
              setState(() => _selectedPharmacyIndex = null);
            },
          ),
        ],
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator())
          : _currentPosition == null
              ? Center(child: Text(tr("location_unavailable")))
              : Column(
                  children: [
                    Expanded(
                      flex: 2,
                      child: FlutterMap(
                        mapController: _mapController,
                        options: MapOptions(
                          initialCenter: LatLng(_currentPosition!.latitude,
                              _currentPosition!.longitude),
                          initialZoom: 14.0,
                        ),
                        children: [
                          TileLayer(
                            urlTemplate:
                                "https://tile.openstreetmap.org/{z}/{x}/{y}.png",
                          ),
                          MarkerLayer(
                            markers: [
                              Marker(
                                point: LatLng(_currentPosition!.latitude,
                                    _currentPosition!.longitude),
                                width: 50,
                                height: 50,
                                child: Icon(
                                  Icons.person_pin_circle,
                                  size: 50,
                                  color: Colors.blue,
                                ),
                              ),
                              ..._pharmacies.asMap().entries.map((entry) {
                                final index = entry.key;
                                final pharmacy = entry.value;
                                return Marker(
                                  point:
                                      LatLng(pharmacy['lat'], pharmacy['lon']),
                                  width: 50,
                                  height: 50,
                                  child: GestureDetector(
                                    onTap: () => setState(
                                        () => _selectedPharmacyIndex = index),
                                    child: Icon(
                                      Icons.local_pharmacy,
                                      size: 40,
                                      color: _selectedPharmacyIndex == index
                                          ? Colors.green
                                          : Colors.red,
                                    ),
                                  ),
                                );
                              }),
                            ],
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      flex: 1,
                      child: _pharmacies.isEmpty
                          ? Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.local_pharmacy,
                                      size: 50, color: Colors.grey),
                                  SizedBox(height: 10),
                                  Text(tr("no_pharmacies_found")),
                                ],
                              ),
                            )
                          : ListView.builder(
                              itemCount: _pharmacies.length,
                              itemBuilder: (context, index) {
                                final pharmacy = _pharmacies[index];
                                return GestureDetector(
                                  onTap: () => _zoomToPharmacy(index),
                                  child: Card(
                                    margin: EdgeInsets.symmetric(
                                        horizontal: 10, vertical: 5),
                                    color: _selectedPharmacyIndex == index
                                        ? Colors.grey[200]
                                        : null,
                                    child: ListTile(
                                      leading: Icon(
                                        Icons.local_pharmacy,
                                        color: Colors.red,
                                        size: 30,
                                      ),
                                      title: Text(
                                        pharmacy['name'],
                                        style: TextStyle(
                                            fontWeight: FontWeight.bold),
                                      ),
                                      subtitle: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(pharmacy['address']),
                                          SizedBox(height: 4),
                                          Row(
                                            children: [
                                              Text(
                                                  '${tr("distance")}: ${pharmacy['distance']} km'),
                                              SizedBox(width: 10),
                                              Text(
                                                  '${tr("opening_hours")}: ${pharmacy['opening_hours']}'),
                                            ],
                                          ),
                                        ],
                                      ),
                                      trailing: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          if (pharmacy['phone'] !=
                                              tr("no_phone"))
                                            IconButton(
                                              icon: Icon(Icons.phone,
                                                  color: Colors.green),
                                              onPressed: () => _makePhoneCall(
                                                  pharmacy['phone']),
                                            ),
                                          IconButton(
                                            icon: Icon(Icons.directions,
                                                color: Colors.blue),
                                            onPressed: () => _launchMaps(
                                                pharmacy['lat'],
                                                pharmacy['lon']),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                    ),
                  ],
                ),
    );
  }
}
