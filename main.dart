import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:url_launcher/url_launcher.dart';

void main() => runApp(ParkingManijakPro());

class ParkingManijakPro extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        primaryColor: Colors.blueAccent,
        scaffoldBackgroundColor: Color(0xFF121212),
      ),
      home: DashboardScreen(),
    );
  }
}

class DashboardScreen extends StatefulWidget {
  @override
  _DashboardScreenState createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  String selectedPlate = "SU 123-AB"; // Ovde ćemo kasnije vući tvoju listu vozila
  String detectedZone = "Tražim tvoju lokaciju...";
  String smsNumber = "";
  Color zoneColor = Colors.grey;

  @override
  void initState() {
    super.initState();
    _checkLocation();
  }

  // Logika koja prepoznaje tvoj kraj u Subotici
  Future<void> _checkLocation() async {
    Position position = await Geolocator.getCurrentPosition();
    
    setState(() {
      // Primer logike za Suboticu (Prozivka vs Centar)
      if (position.latitude > 46.10) {
        detectedZone = "Subotica - CRVENA ZONA";
        smsNumber = "9241";
        zoneColor = Colors.redAccent;
      } else {
        detectedZone = "Subotica - ZELENA ZONA";
        smsNumber = "9243";
        zoneColor = Colors.greenAccent;
      }
    });
  }

  void _platiParking() async {
    final Uri url = Uri.parse('sms:$smsNumber?body=$selectedPlate');
    if (await canLaunchUrl(url)) {
      await launchUrl(url);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("PARKING MANIJAK PRO"), centerTitle: true, backgroundColor: Colors.transparent),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.location_on, color: zoneColor, size: 60),
          SizedBox(height: 10),
          Text(detectedZone, style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: zoneColor)),
          SizedBox(height: 30),
          
          // Vozilo kartica
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 40),
            child: Container(
              padding: EdgeInsets.all(15),
              decoration: BoxDecoration(color: Colors.white10, borderRadius: BorderRadius.circular(15)),
              child: Row(
                children: [
                  Icon(Icons.directions_car, color: Colors.blueAccent),
                  SizedBox(width: 15),
                  Text(selectedPlate, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
          ),

          Spacer(),
          
          // Glavno dugme za akciju
          GestureDetector(
            onTap: _platiParking,
            child: Container(
              height: 200, width: 200,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: zoneColor, width: 6),
                boxShadow: [BoxShadow(color: zoneColor.withOpacity(0.3), blurRadius: 20)],
              ),
              child: Center(
                child: Text("PLATI\nPARKING", textAlign: TextAlign.center, 
                  style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Colors.white)),
              ),
            ),
          ),
          
          Spacer(),
          Text("Spreman za Suboticu 2026", style: TextStyle(color: Colors.white24)),
          SizedBox(height: 40),
        ],
      ),
    );
  }
}
