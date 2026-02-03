import 'dart:convert';
import 'dart:ui';
import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'variables.dart';

void main() => runApp(const WeatherApp());

class WeatherApp extends StatefulWidget {
  const WeatherApp({super.key});
  @override
  State<WeatherApp> createState() => _WeatherAppState();
}

class _WeatherAppState extends State<WeatherApp> {
  @override
  Widget build(BuildContext context) {
    return CupertinoApp(
      debugShowCheckedModeBanner: false,
      theme: CupertinoThemeData(
        brightness: isDarkMode ? Brightness.dark : Brightness.light,
        primaryColor: iconColor,
        scaffoldBackgroundColor: isDarkMode ? CupertinoColors.black : const Color(0xFFF2F2F7),
      ),
      home: const SplashScreen(),
    );
  }
}

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 1500));
    _fadeAnimation = CurvedAnimation(parent: _controller, curve: Curves.easeIn);
    _controller.forward();
    Future.delayed(const Duration(seconds: 4), () {
      if (mounted) Navigator.pushReplacement(context, CupertinoPageRoute(builder: (context) => const MainScaffold()));
    });
  }

  @override
  void dispose() { _controller.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      child: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF0F172A), CupertinoColors.black]),
        ),
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(35),
                child: Image.asset('assets/logo.png', height: 160, width: 160, fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Icon(CupertinoIcons.wind, size: 100, color: iconColor.withOpacity(0.5))),
              ),
              const SizedBox(height: 40),
              const Text("SORA", style: TextStyle(color: CupertinoColors.white, fontSize: 38, fontWeight: FontWeight.w200, letterSpacing: 18)),
              const SizedBox(height: 12),
              Text("Feel the rhythm of the sky", style: TextStyle(color: CupertinoColors.systemGrey.withOpacity(0.6), fontSize: 13, fontStyle: FontStyle.italic, letterSpacing: 2)),
            ],
          ),
        ),
      ),
    );
  }
}

class MainScaffold extends StatefulWidget {
  const MainScaffold({super.key});
  @override
  State<MainScaffold> createState() => _MainScaffoldState();
}

class _MainScaffoldState extends State<MainScaffold> {
  final CupertinoTabController _tabController = CupertinoTabController();

  Future<void> getWeatherData(String searchCity) async {
    try {
      final uri = "https://api.openweathermap.org/data/2.5/forecast?q=${searchCity.trim()}&appid=$api";
      final response = await http.get(Uri.parse(uri));
      var data = jsonDecode(response.body);

      if (data["cod"] == "200") {
        setState(() {
          city = data["city"]["name"];
          forecastData = data["list"];
          var current = data["list"][0];
          weatherCondition = current["weather"][0]["main"];
          temperature = (current["main"]["temp"] - 273.15).toStringAsFixed(0);
          feels_like = (current["main"]["feels_like"] - 273.15).toStringAsFixed(0);
          humidity = current["main"]["humidity"].toString();
          windSpeed = current["wind"]["speed"].toString();
          visibility = (current["visibility"] / 1000).toStringAsFixed(1);
          int offset = data["city"]["timezone"];
          isDaytime = DateTime.now().toUtc().add(Duration(seconds: offset)).hour.between(6, 18);
          if (!searchHistory.contains(city)) searchHistory.insert(0, city);
        });
      } else if (data["cod"] == "404") {
        _showErrorDialog("City Not Found", " '$searchCity'. Please check the spelling!");
      } else {
        _showErrorDialog("Error", "Error to fetch data.");
      }
    } catch (e) {
      debugPrint("Error: $e");
      _showErrorDialog("Connection Error", "Check your internet connection!");
    }
  }

  void _showErrorDialog(String title, String message) {
    showCupertinoDialog(
      context: context,
      builder: (context) => CupertinoAlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          CupertinoDialogAction(child: const Text("OK"), onPressed: () => Navigator.pop(context)),
        ],
      ),
    );
  }

  String displayTemp(dynamic val) {
    if (val == "--") return "--";
    double t = (val is String) ? double.parse(val) : val.toDouble();
    return isCelsius ? t.toStringAsFixed(0) : ((t * 9 / 5) + 32).toStringAsFixed(0);
  }

  String getWeatherIcon(String condition, {bool? daytime}) {
    String folder = (daytime ?? isDaytime) ? "day" : "night";
    String cond = condition.toLowerCase();

    if (cond.contains("thunderstorm")) return "assets/weather/$folder/thunderstorm.png";
    if (cond.contains("rain") || cond.contains("drizzle")) return "assets/weather/$folder/rain.png";
    if (cond.contains("snow")) return "assets/weather/$folder/snow.png";
    if (cond.contains("cloud")) return "assets/weather/$folder/clouds.png";
    if (cond.contains("clear")) return "assets/weather/$folder/clear.png";

    // Atmosphere icons (mist, fog, haze)
    return "assets/weather/$folder/atmosphere.png";
  }

  String getBackground() {
    String time = isDaytime ? "day" : "night";
    String cond = weatherCondition.toLowerCase();

    // synchronized keywords with getWeatherIcon
    if (cond.contains("thunderstorm")) return "assets/weather/bgs/${time}_thunder.jpg";
    if (cond.contains("rain") || cond.contains("drizzle")) return "assets/weather/bgs/${time}_rain.jpg";
    if (cond.contains("snow")) return "assets/weather/bgs/${time}_snow.jpg";
    if (cond.contains("cloud")) return "assets/weather/bgs/${time}_clouds.jpg";

    // Eto yung alignment para sa "atmosphere.png" icon
    if (cond.contains("mist") || cond.contains("fog") || cond.contains("haze")) {
      return "assets/weather/bgs/${time}atmosphere.jpg";
    }

    return "assets/weather/bgs/${time}_clear.jpg";
  }
  @override
  void initState() { super.initState(); getWeatherData(city); }

  @override
  Widget build(BuildContext context) {
    return CupertinoTabScaffold(
      controller: _tabController,
      tabBar: CupertinoTabBar(
        backgroundColor: isDarkMode ? CupertinoColors.black.withOpacity(0.8) : CupertinoColors.white.withOpacity(0.8),
        activeColor: iconColor,
        items: const [
          BottomNavigationBarItem(icon: Icon(CupertinoIcons.house_fill), label: "Home"),
          BottomNavigationBarItem(icon: Icon(CupertinoIcons.settings), label: "Settings"),
        ],
      ),
      tabBuilder: (context, index) => index == 0 ? _buildHome() : _buildSettings(),
    );
  }

  // --- GLASSMORPHISM WRAPPER ---
  Widget _glassMorphic(Widget child) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          decoration: BoxDecoration(
            color: CupertinoColors.white.withOpacity(0.1),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: CupertinoColors.white.withOpacity(0.2)),
          ),
          child: child,
        ),
      ),
    );
  }

  Widget _buildHome() {
    return CupertinoPageScaffold(
      child: Stack(
        children: [
          Positioned.fill(child: Image.asset(getBackground(), fit: BoxFit.cover, errorBuilder: (c,e,s) => Container(color: CupertinoColors.systemBlue))),
          Positioned.fill(child: Container(color: CupertinoColors.black.withOpacity(0.2))),
          SafeArea(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              children: [
                const SizedBox(height: 10),
                Center(child: Text(city, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: CupertinoColors.white))),
                const SizedBox(height: 30),
                Center(child: Column(children: [
                  Image.asset(getWeatherIcon(weatherCondition), height: 110, errorBuilder: (c,e,s) => const Icon(CupertinoIcons.cloud_fill, size: 110, color: CupertinoColors.white)),
                  Text("${displayTemp(temperature)}°", style: const TextStyle(fontSize: 90, fontWeight: FontWeight.w200, color: CupertinoColors.white)),
                  Text(weatherCondition.toUpperCase(), style: const TextStyle(letterSpacing: 4, color: CupertinoColors.systemGrey4)),
                ])),
                const SizedBox(height: 30),
                _sectionTitle("HOURLY FORECAST"),
                _buildHourlyRow(),
                const SizedBox(height: 25),
                _sectionTitle("5-DAY FORECAST"),
                _glassMorphic(_buildFiveDayForecast()),
                const SizedBox(height: 25),
                _sectionTitle("DETAILS"),
                _buildDetailsGrid(),
                const SizedBox(height: 100),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSettings() {
    Color mainTextColor = isDarkMode ? CupertinoColors.white : CupertinoColors.black;
    Color scaffoldColor = isDarkMode ? CupertinoColors.black : const Color(0xFFF2F2F7);

    return CupertinoPageScaffold(
      backgroundColor: scaffoldColor,
      child: CustomScrollView(
        slivers: [
          CupertinoSliverNavigationBar(
            largeTitle: Text("Settings", style: TextStyle(color: mainTextColor)),
            backgroundColor: scaffoldColor,
            border: null,
          ),
          SliverToBoxAdapter(
            child: Column(
              children: [
                _buildModernSection("APPEARANCE", [
                  CupertinoListTile(
                    title: Text("Dark Mode", style: TextStyle(color: mainTextColor)),
                    leading: Icon(CupertinoIcons.moon_fill, color: iconColor),
                    trailing: CupertinoSwitch(activeColor: iconColor, value: isDarkMode, onChanged: (v) => setState(() => isDarkMode = v)),
                  ),
                  CupertinoListTile(
                    title: Text("Theme Color", style: TextStyle(color: mainTextColor)),
                    leading: Icon(CupertinoIcons.paintbrush_fill, color: iconColor),
                    trailing: const CupertinoListTileChevron(),
                    onTap: _showColorSheet,
                  ),
                ]),
                _buildModernSection("UNITS & PREFERENCES", [
                  CupertinoListTile(
                    title: Text("Temperature", style: TextStyle(color: mainTextColor)),
                    additionalInfo: Text(tempUnit, style: TextStyle(color: isDarkMode ? CupertinoColors.systemGrey : CupertinoColors.systemGrey2)),
                    leading: Icon(CupertinoIcons.thermometer, color: iconColor),
                    trailing: const CupertinoListTileChevron(),
                    onTap: () => _showUnitSheet("Temp"),
                  ),
                  CupertinoListTile(
                    title: Text("Wind Speed", style: TextStyle(color: mainTextColor)),
                    additionalInfo: Text(windUnit, style: TextStyle(color: isDarkMode ? CupertinoColors.systemGrey : CupertinoColors.systemGrey2)),
                    leading: Icon(CupertinoIcons.wind, color: iconColor),
                    trailing: const CupertinoListTileChevron(),
                    onTap: () => _showUnitSheet("Wind"),
                  ),
                ]),
                _buildModernSection("LOCATION", [
                  CupertinoListTile(
                    title: Text("Current City", style: TextStyle(color: mainTextColor)),
                    additionalInfo: Text(city, style: TextStyle(color: isDarkMode ? CupertinoColors.systemGrey : CupertinoColors.systemGrey2)),
                    leading: Icon(CupertinoIcons.location_solid, color: iconColor),
                    trailing: const CupertinoListTileChevron(),
                    onTap: _openLocationSearch,
                  ),
                ]),
                const SizedBox(height: 100),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildModernSection(String title, List<Widget> children) {
    return CupertinoListSection.insetGrouped(
      header: Text(title, style: TextStyle(fontSize: 13, color: isDarkMode ? CupertinoColors.systemGrey : CupertinoColors.black.withOpacity(0.6), fontWeight: FontWeight.w600)),
      backgroundColor: isDarkMode ? CupertinoColors.black : const Color(0xFFF2F2F7),
      decoration: BoxDecoration(color: isDarkMode ? const Color(0xFF1C1C1E) : CupertinoColors.white, borderRadius: BorderRadius.circular(12)),
      children: children,
    );
  }

  Widget _sectionTitle(String title) => Padding(padding: const EdgeInsets.only(bottom: 8), child: Text(title, style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: CupertinoColors.white.withOpacity(0.6))));

  Widget _buildHourlyRow() => Container(height: 120, margin: const EdgeInsets.only(top: 10), child: ListView.builder(scrollDirection: Axis.horizontal, itemCount: forecastData.length > 8 ? 8 : forecastData.length, itemBuilder: (context, i) {
    var item = forecastData[i];
    var time = DateFormat('ha').format(DateTime.parse(item['dt_txt']));
    return _glassMorphic(_hourlyTile(time, item['weather'][0]['main'], item['main']['temp'] - 273.15));
  }));

  Widget _hourlyTile(String time, String cond, double temp) => Container(width: 75, padding: const EdgeInsets.all(10), child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
    Text(time, style: const TextStyle(color: CupertinoColors.white, fontSize: 12)),
    const SizedBox(height: 5),
    Image.asset(getWeatherIcon(cond), height: 30, errorBuilder: (c,e,s) => const Icon(CupertinoIcons.cloud, color: CupertinoColors.white, size: 20)),
    const SizedBox(height: 5),
    Text("${displayTemp(temp)}°", style: const TextStyle(color: CupertinoColors.white, fontWeight: FontWeight.bold)),
  ]));

  Widget _buildFiveDayForecast() {
    List filtered = [];
    for (var i = 0; i < forecastData.length; i += 8) filtered.add(forecastData[i]);
    return Container(padding: const EdgeInsets.all(15), child: Column(children: filtered.map((item) {
      var date = DateFormat('EEEE').format(DateTime.parse(item['dt_txt']));
      return Padding(padding: const EdgeInsets.symmetric(vertical: 8), child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Expanded(child: Text(date, style: const TextStyle(color: CupertinoColors.white, fontWeight: FontWeight.w500))),
        Image.asset(getWeatherIcon(item['weather'][0]['main']), height: 25),
        const SizedBox(width: 10),
        Text("${displayTemp(item['main']['temp'] - 273.15)}°", style: const TextStyle(color: CupertinoColors.white, fontWeight: FontWeight.bold)),
      ]));
    }).toList()));
  }

  Widget _buildDetailsGrid() => GridView.count(shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), crossAxisCount: 2, crossAxisSpacing: 15, mainAxisSpacing: 15, childAspectRatio: 1.4, children: [
    _glassMorphic(_detailTile(CupertinoIcons.thermometer, "Feels Like", "${displayTemp(feels_like)}°")),
    _glassMorphic(_detailTile(CupertinoIcons.drop_fill, "Humidity", "$humidity%")),
    _glassMorphic(_detailTile(CupertinoIcons.wind, "Wind", "$windSpeed $windUnit")),
    _glassMorphic(_detailTile(CupertinoIcons.eye_fill, "Visibility", "$visibility km")),
  ]);

  Widget _detailTile(IconData icon, String label, String value) => Container(padding: const EdgeInsets.all(15), child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
    Icon(icon, color: iconColor, size: 22),
    Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: const TextStyle(fontSize: 12, color: CupertinoColors.systemGrey4)),
      Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: CupertinoColors.white)),
    ]),
  ]));

  void _showUnitSheet(String type) {
    showCupertinoModalPopup(context: context, builder: (context) => CupertinoActionSheet(title: Text("Select $type Unit"), actions: [
      CupertinoActionSheetAction(child: Text(type == "Temp" ? "Celsius (°C)" : "m/s"), onPressed: () { setState(() { if (type == "Temp") { tempUnit = "Celsius (°C)"; isCelsius = true; } else { windUnit = "m/s"; } }); Navigator.pop(context); }),
      CupertinoActionSheetAction(child: Text(type == "Temp" ? "Fahrenheit (°F)" : "km/h"), onPressed: () { setState(() { if (type == "Temp") { tempUnit = "Fahrenheit (°F)"; isCelsius = false; } else { windUnit = "km/h"; } }); Navigator.pop(context); }),
    ], cancelButton: CupertinoActionSheetAction(child: const Text("Cancel"), onPressed: () => Navigator.pop(context))));
  }

  void _showColorSheet() {
    showCupertinoModalPopup(context: context, builder: (context) => CupertinoActionSheet(title: const Text("App Accent"), actions: presetColors.map((c) => CupertinoActionSheetAction(child: Text("Change Theme", style: TextStyle(color: c)), onPressed: () { setState(() => iconColor = c); Navigator.pop(context); })).toList(), cancelButton: CupertinoActionSheetAction(child: const Text("Cancel"), onPressed: () => Navigator.pop(context))));
  }

  void _openLocationSearch() => Navigator.push(context, CupertinoPageRoute(builder: (context) => LocationSearchPage(onSelect: (val) { getWeatherData(val); Navigator.pop(context); _tabController.index = 0; })));
}

extension HourRange on int { bool between(int min, int max) => this >= min && this < max; }

class LocationSearchPage extends StatelessWidget {
  final Function(String) onSelect;
  const LocationSearchPage({super.key, required this.onSelect});
  @override
  Widget build(BuildContext context) {
    TextEditingController ctrl = TextEditingController();
    return CupertinoPageScaffold(navigationBar: const CupertinoNavigationBar(middle: Text("Select Location")), child: SafeArea(child: Column(children: [
      Padding(padding: const EdgeInsets.all(15), child: CupertinoSearchTextField(controller: ctrl, onSubmitted: onSelect, placeholder: "Search city...")),
      Expanded(child: ListView.builder(itemCount: searchHistory.length, itemBuilder: (context, i) => CupertinoListTile(title: Text(searchHistory[i]), leading: const Icon(CupertinoIcons.time), onTap: () => onSelect(searchHistory[i])))),
    ])));
  }
}