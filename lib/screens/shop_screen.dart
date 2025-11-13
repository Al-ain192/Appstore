import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';

class ShopScreen extends StatefulWidget {
  const ShopScreen({super.key});

  @override
  State<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends State<ShopScreen> {
  GoogleMapController? _mapController;
  bool _isMapCreated = false;
  bool _isLoading = false;

  static const LatLng tiendaLocation = LatLng(-12.065631, -75.211377);
  static const String apiKey = "AIzaSyACrwgswTfgDMA9j4o-WLMGeG64QKtGW-0"; // ⚠️ pon tu clave válida

  Position? _userPosition;
  Set<Marker> _markers = {};
  Set<Polyline> _polylines = {};

  String _modoActual = "driving";
  String _modoTexto = "🚗 Auto";
  String _distancia = "Esperando...";
  String _duracion = "Esperando...";

  @override
  void initState() {
    super.initState();
    _markers.add(const Marker(
      markerId: MarkerId('tienda'),
      position: tiendaLocation,
      infoWindow: InfoWindow(title: 'GlowFit Store 🏬'),
    ));
  }

  Future<void> _getUserLocation() async {
    try {
      setState(() => _isLoading = true);
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.deniedForever) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Permiso de ubicación denegado.')),
        );
        return;
      }

      _userPosition = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      if (_isMapCreated && _mapController != null) {
        _mapController!.animateCamera(CameraUpdate.newLatLngZoom(
          LatLng(_userPosition!.latitude, _userPosition!.longitude),
          14,
        ));
      }

      await _calcularRuta(_modoActual);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error obteniendo ubicación: $e")),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _calcularRuta(String modo) async {
    if (_userPosition == null) return;

    setState(() {
      _distancia = "Calculando...";
      _duracion = "Calculando...";
      _polylines.clear();
    });

    final url =
        "https://maps.googleapis.com/maps/api/directions/json?"
        "origin=${_userPosition!.latitude},${_userPosition!.longitude}"
        "&destination=${tiendaLocation.latitude},${tiendaLocation.longitude}"
        "&mode=$modo&language=es&key=$apiKey";

    final response = await http.get(Uri.parse(url));
    final data = json.decode(response.body);

    if (data["status"] == "OK") {
      final route = data["routes"][0];
      final polylinePoints = route["overview_polyline"]["points"];
      final legs = route["legs"][0];
      final distancia = legs["distance"]["text"];
      final duracion = legs["duration"]["text"];
      final decodedPolyline = _decodePolyline(polylinePoints);

      setState(() {
        _distancia = distancia;
        _duracion = duracion;
        _polylines.add(Polyline(
          polylineId: const PolylineId("ruta"),
          color: Colors.black,
          width: 5,
          points: decodedPolyline,
        ));
        _markers.add(Marker(
          markerId: const MarkerId('user'),
          position: LatLng(
            _userPosition!.latitude,
            _userPosition!.longitude,
          ),
          infoWindow: const InfoWindow(title: "Tu ubicación 📍"),
        ));
      });
    } else {
      if (data["status"] == "ZERO_RESULTS") {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            backgroundColor: Colors.black87,
            content: Text("No hay ruta disponible. Cambiando a 🚗 Auto..."),
          ),
        );
        _cambiarModo("driving");
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error de API: ${data["status"]}")),
        );
        setState(() {
          _distancia = "Error";
          _duracion = "Error";
        });
      }
    }
  }

  List<LatLng> _decodePolyline(String encoded) {
    List<LatLng> points = [];
    int index = 0, len = encoded.length;
    int lat = 0, lng = 0;

    while (index < len) {
      int b, shift = 0, result = 0;
      do {
        b = encoded.codeUnitAt(index++) - 63;
        result |= (b & 0x1f) << shift;
        shift += 5;
      } while (b >= 0x20);
      int dlat = (result & 1) != 0 ? ~(result >> 1) : (result >> 1);
      lat += dlat;

      shift = 0;
      result = 0;
      do {
        b = encoded.codeUnitAt(index++) - 63;
        result |= (b & 0x1f) << shift;
        shift += 5;
      } while (b >= 0x20);
      int dlng = (result & 1) != 0 ? ~(result >> 1) : (result >> 1);
      lng += dlng;

      points.add(LatLng(lat / 1E5, lng / 1E5));
    }
    return points;
  }

  Future<void> _abrirRuta() async {
    if (_userPosition == null) return;
    final url =
        "https://www.google.com/maps/dir/?api=1"
        "&origin=${_userPosition!.latitude},${_userPosition!.longitude}"
        "&destination=${tiendaLocation.latitude},${tiendaLocation.longitude}"
        "&travelmode=$_modoActual";
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  void _cambiarModo(String nuevoModo) {
    setState(() {
      _modoActual = nuevoModo;
      if (nuevoModo == "driving") {
        _modoTexto = "🚗 Auto";
      } else if (nuevoModo == "walking") {
        _modoTexto = "🚶 Caminando";
      } else {
        _modoTexto = "🏍️ Moto/Bici";
      }
    });
    _calcularRuta(nuevoModo);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text(
          "Tienda GlowFit 🛍️",
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        elevation: 2,
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: Stack(
        children: [
          GoogleMap(
            initialCameraPosition: const CameraPosition(
              target: tiendaLocation,
              zoom: 14,
            ),
            onMapCreated: (controller) {
              _mapController = controller;
              _isMapCreated = true;
            },
            myLocationEnabled: true,
            zoomControlsEnabled: false,
            markers: _markers,
            polylines: _polylines,
          ),
          Positioned(
            bottom: 15,
            left: 10,
            right: 10,
            child: Column(
              children: [
                // 🔹 Tarjeta de información
                Card(
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                  color: Colors.white,
                  elevation: 5,
                  shadowColor: Colors.black12,
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      children: [
                        Text("Ruta recomendada ($_modoTexto)",
                            style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.black)),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            _infoItem(Icons.route, _distancia, "Distancia"),
                            _infoItem(Icons.timer, _duracion, "Duración"),
                          ],
                        ),
                        const SizedBox(height: 12),
                        ElevatedButton.icon(
                          onPressed: _abrirRuta,
                          icon: const Icon(Icons.navigation, color: Colors.white),
                          label: const Text("Abrir en Google Maps"),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.black,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 10),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 15),

                // 🔹 Botones centrados
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _modoButton("driving", "🚗 Auto"),
                    const SizedBox(width: 10),
                    _modoButton("walking", "🚶 Caminando"),
                    const SizedBox(width: 10),
                    _modoButton("bicycling", "🏍️ Moto/Bici"),
                  ],
                ),

                const SizedBox(height: 15),

                FloatingActionButton(
                  backgroundColor: Colors.black,
                  child: _isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Icon(Icons.my_location, color: Colors.white),
                  onPressed: _isLoading ? null : _getUserLocation,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoItem(IconData icon, String valor, String titulo) {
    return Column(
      children: [
        Icon(icon, color: Colors.black),
        const SizedBox(height: 4),
        Text(valor,
            style: const TextStyle(
                fontWeight: FontWeight.bold, fontSize: 16, color: Colors.black)),
        Text(titulo,
            style: const TextStyle(color: Colors.black54, fontSize: 13)),
      ],
    );
  }

  Widget _modoButton(String modo, String texto) {
    final isActive = _modoActual == modo;
    return ElevatedButton(
      onPressed: () => _cambiarModo(modo),
      style: ElevatedButton.styleFrom(
        backgroundColor: isActive ? Colors.black : Colors.white,
        foregroundColor: isActive ? Colors.white : Colors.black,
        side: BorderSide(
            color: isActive ? Colors.black : Colors.grey.shade400, width: 1),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      ),
      child: Text(
        texto,
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
    );
  }
}
