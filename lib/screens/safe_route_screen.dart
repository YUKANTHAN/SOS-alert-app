// lib/screens/safe_route_screen.dart
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:geolocator/geolocator.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../theme.dart';
import '../config.dart' as app_config;
import '../services/location_service.dart';
import '../services/nearby_service.dart';
import '../services/community_service.dart';

class SafeRouteScreen extends StatefulWidget {
  const SafeRouteScreen({super.key});

  @override
  State<SafeRouteScreen> createState() => _SafeRouteScreenState();
}

class _SafeRouteScreenState extends State<SafeRouteScreen> {
  final LocationService _locationService = LocationService();
  final CommunityService _communityService = CommunityService();
  final NearbyService _nearbyService = NearbyService();
  
  List<Map<String, String>> _safePlaces = [];
  List<CommunityReport> _communityIncidents = [];
  bool _isLoading = true;
  String? _errorMessage;
  final MapController _mapController = MapController();
  List<Marker> _markers = [];
  List<CircleMarker> _circles = [];
  LatLng _currentPos = const LatLng(0, 0);

  @override
  void initState() {
    super.initState();
    _fetchSafetyData();
  }

  Future<void> _fetchSafetyData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final hasPermission = await _locationService.checkPermissions();
      if (!hasPermission) {
        setState(() { _isLoading = false; _errorMessage = 'Location permissions denied.'; });
        return;
      }

      final position = await _locationService.getCurrentLocation();
      _currentPos = LatLng(position.latitude, position.longitude);
      
      // Fetch nearby safe places
      final places = await _nearbyService.getNearbyPlaces(position);
      
      // Fetch community incidents from CommunityService
      final reports = await _communityService.getReports();
      _communityIncidents = reports;

      if (mounted) {
        setState(() {
          _safePlaces = places;
          _isLoading = false;
          _updateMapLayers(places, _communityIncidents);
          _mapController.move(_currentPos, 14);
        });
      }
    } catch (e) {
      if (mounted) setState(() { _isLoading = false; _errorMessage = 'Error fetching safety data.'; });
    }
  }

  void _updateMapLayers(List<Map<String, String>> places, List<dynamic> incidents) {
    List<Marker> newMarkers = [];
    List<CircleMarker> newCircles = [];

    // Current Location Marker
    newMarkers.add(Marker(
      point: _currentPos,
      width: 40,
      height: 40,
      child: const Icon(Icons.my_location, color: Colors.blue, size: 30),
    ));

    // 1. Safe Haven Markers (Police/Hospital)
    for (var place in places) {
      final lat = double.tryParse(place['lat']!) ?? 0;
      final lng = double.tryParse(place['lng']!) ?? 0;
      final point = LatLng(lat, lng);
      
      newMarkers.add(Marker(
        point: point,
        width: 40,
        height: 40,
        child: GestureDetector(
          onTap: () => _showPlaceInfo(place),
          child: Icon(
            place['type'] == 'Police Station' ? Icons.local_police : Icons.medication,
            color: place['type'] == 'Police Station' ? Colors.blueAccent : Colors.redAccent,
            size: 30,
          ),
        ),
      ));

      newCircles.add(CircleMarker(
        point: point,
        radius: 400,
        useRadiusInMeter: true,
        color: Colors.green.withOpacity(0.1),
        borderStrokeWidth: 0,
      ));
    }

    // 2. Community Incident Markers (Warning)
    for (var incident in incidents) {
      final point = LatLng(incident.latitude, incident.longitude);
      newMarkers.add(Marker(
        point: point,
        width: 40,
        height: 40,
        child: GestureDetector(
          onTap: () => _showIncidentInfo(incident),
          child: const Icon(Icons.warning_rounded, color: Colors.orange, size: 30),
        ),
      ));

      newCircles.add(CircleMarker(
        point: point,
        radius: 200,
        useRadiusInMeter: true,
        color: Colors.orange.withOpacity(0.15),
        borderStrokeWidth: 0,
      ));
    }

    setState(() {
      _markers = newMarkers;
      _circles = newCircles;
    });
  }

  void _showPlaceInfo(Map<String, String> place) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("${place['name']} - SAFE HAVEN"),
        backgroundColor: Colors.blueGrey,
      )
    );
  }

  void _showIncidentInfo(dynamic incident) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("${incident.type}: ${incident.description}"),
        backgroundColor: Colors.orange,
      )
    );
  }

  void _reportIncident() {
    String type = 'Suspicious Activity';
    TextEditingController descController = TextEditingController();

    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1a1a1a),
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(ctx).viewInsets.bottom + 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('REPORT INCIDENT', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            const Text('Share safety alerts with other SheGuard users nearby.', style: TextStyle(color: Colors.white54, fontSize: 12)),
            const SizedBox(height: 20),
            DropdownButtonFormField<String>(
              value: type,
              dropdownColor: const Color(0xFF2a2a2a),
              style: const TextStyle(color: Colors.white),
              items: ['Suspicious Activity', 'Poor Lighting', 'Harassment', 'Physical Threat'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
              onChanged: (v) => type = v!,
              decoration: const InputDecoration(labelText: 'Type of Danger', labelStyle: TextStyle(color: Colors.amber)),
            ),
            const SizedBox(height: 20),
            TextField(
              controller: descController,
              autofocus: true,
              textInputAction: TextInputAction.send,
              onSubmitted: (_) async {
                if (descController.text.isNotEmpty) {
                  await http.post(
                    Uri.parse('${app_config.Config.baseUrl}/api/incidents'),
                    headers: {'Content-Type': 'application/json'},
                    body: json.encode({
                      'latitude': _currentPos.latitude,
                      'longitude': _currentPos.longitude,
                      'type': type,
                      'description': descController.text,
                    }),
                  );
                  Navigator.pop(ctx);
                  _fetchSafetyData();
                }
              },
              style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(labelText: 'Description', labelStyle: TextStyle(color: Colors.white54)),
            ),
            const SizedBox(height: 30),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () async {
                  await http.post(
                    Uri.parse('${app_config.Config.baseUrl}/api/incidents'),
                    headers: {'Content-Type': 'application/json'},
                    body: json.encode({
                      'latitude': _currentPos.latitude,
                      'longitude': _currentPos.longitude,
                      'type': type,
                      'description': descController.text,
                    }),
                  );
                  Navigator.pop(ctx);
                  _fetchSafetyData();
                },
                style: ElevatedButton.styleFrom(backgroundColor: Colors.amber, foregroundColor: Colors.black),
                child: const Text('SUBMIT ALERT'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MyAppTheme.background,
      body: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.fromLTRB(25, 60, 25, 20),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF2A2A2A), Color(0xFF0F0F0F)],
                begin: Alignment.topCenter, end: Alignment.bottomCenter,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('SAFETY RADAR', style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w900)),
                    Text('Live updates from community researchers', style: TextStyle(color: Colors.white54, fontSize: 12)),
                  ],
                ),
                IconButton(
                  onPressed: _fetchSafetyData,
                  icon: const Icon(Icons.refresh, color: Colors.white),
                  style: IconButton.styleFrom(backgroundColor: Colors.white10),
                )
              ],
            ),
          ),

          // Map View
          Expanded(
            flex: 3,
            child: Stack(
              children: [
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 20),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(24),
                    child: _isLoading 
                      ? const Center(child: CircularProgressIndicator()) 
                      : FlutterMap(
                          mapController: _mapController,
                          options: MapOptions(
                            center: _currentPos,
                            zoom: 14,
                            maxZoom: 18,
                          ),
                          children: [
                            TileLayer(
                              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                              userAgentPackageName: 'com.example.my_project',
                            ),
                            CircleLayer(circles: _circles),
                            MarkerLayer(markers: _markers),
                          ],
                        ),
                  ),
                ),
                Positioned(
                  bottom: 20,
                  right: 40,
                  child: FloatingActionButton.extended(
                    onPressed: _reportIncident,
                    backgroundColor: Colors.amber,
                    foregroundColor: Colors.black,
                    icon: const Icon(Icons.add_alert),
                    label: const Text('REPORT DANGER', style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                )
              ],
            ),
          ),

          // Nearby Safe List
          Expanded(
            flex: 2,
            child: ListView.builder(
              padding: const EdgeInsets.all(20),
              itemCount: _safePlaces.length,
              itemBuilder: (ctx, i) {
                final place = _safePlaces[i];
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: MyAppTheme.glassmorphism(borderRadius: 16),
                  child: ListTile(
                    leading: Icon(
                      place['type'] == 'Police Station' ? Icons.local_police : Icons.medication,
                      color: place['type'] == 'Police Station' ? Colors.blueAccent : Colors.redAccent,
                    ),
                    title: Text(place['name']!, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    subtitle: Text(place['address']!, style: const TextStyle(color: Colors.white54, fontSize: 11)),
                    onTap: () {
                      _mapController.move(LatLng(double.parse(place['lat']!), double.parse(place['lng']!)), 16);
                    },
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
