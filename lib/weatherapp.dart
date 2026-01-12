import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:demotodo/service/weather_api.dart';
import 'package:demotodo/models/weather_model.dart';

class WeatherApp extends StatefulWidget {
  const WeatherApp({super.key});

  @override
  State<WeatherApp> createState() => _WeatherAppState();
}

class _WeatherAppState extends State<WeatherApp> {
  final TextEditingController locationController = TextEditingController();

  final List<String> locations = [
    "Kochi",
    "Trivandrum",
    "Calicut",
    "Bangalore",
    "Chennai",
    "Delhi",
    "Mumbai",
    "Hyderabad",
    "Pune",
    "Kolkata",
  ];

  WeatherModel? weatherData;
  bool isLoading = false;
  bool isCelsius = true;

  String currentBackground = 'assets/images/raainnn.jpg';

  Future<void> getWeather(String location) async {
    setState(() => isLoading = true);

    try {
      final data = await WeatherService.fetchWeather(location);
      final bg = getWeatherBackground(data.current.condition.text);

      setState(() {
        weatherData = data;
        currentBackground = bg;
      });
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Error: $e")));
    }

    setState(() => isLoading = false);
  }

  String getWeatherBackground(String condition) {
    condition = condition.toLowerCase();

    if (condition.contains('sun') || condition.contains('clear')) {
      return 'assets/images/sun.jpg';
    } else if (condition.contains('cloud') ||
        condition.contains('mist') ||
        condition.contains('fog') ||
        condition.contains('haze')) {
      return 'assets/images/cloudy.jpg';
    } else if (condition.contains('rain') ||
        condition.contains('drizzle') ||
        condition.contains('thunder')) {
      return 'assets/images/raainnn.jpg';
    } else if (condition.contains('snow')) {
      return 'assets/images/snow.jpg';
    } else {
      return 'assets/images/sun.jpg';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          AnimatedSwitcher(
            duration: const Duration(seconds: 1),
            child: SizedBox.expand(
              key: ValueKey(currentBackground),
              child: Image.asset(currentBackground, fit: BoxFit.cover),
            ),
          ),

          Container(color: Colors.black.withOpacity(0.4)),

          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Autocomplete<String>(
                          optionsBuilder: (TextEditingValue value) {
                            if (value.text.isEmpty) {
                              return locations;
                            }

                            return locations.where(
                              (city) => city.toLowerCase().contains(
                                value.text.toLowerCase(),
                              ),
                            );
                          },
                          onSelected: (selection) {
                            locationController.text = selection;
                            getWeather(selection);
                          },
                          fieldViewBuilder:
                              (context, controller, focusNode, _) {
                                locationController.text = controller.text;
                                return TextField(
                                  controller: controller,
                                  focusNode: focusNode,
                                  style: const TextStyle(color: Colors.white),
                                  onSubmitted: getWeather,
                                  decoration: InputDecoration(
                                    hintText: "Select city",
                                    hintStyle: const TextStyle(
                                      color: Colors.white70,
                                    ),
                                    filled: true,
                                    fillColor: Colors.white.withOpacity(0.2),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(14),
                                      borderSide: BorderSide.none,
                                    ),
                                  ),
                                );
                              },
                        ),
                      ),
                      const SizedBox(width: 10),
                      IconButton(
                        icon: const Icon(Icons.search, color: Colors.white),
                        onPressed: () {
                          if (locationController.text.isNotEmpty) {
                            getWeather(locationController.text);
                          }
                        },
                      ),
                    ],
                  ),

                  const SizedBox(height: 30),

                  if (isLoading)
                    const CircularProgressIndicator(color: Colors.white)
                  else if (weatherData != null)
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            children: [
                              Text(
                                weatherData?.location.name ?? "Weather App",
                                style: const TextStyle(
                                  fontSize: 32,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                weatherData?.location.country ?? "Country",
                                style: const TextStyle(
                                  fontSize: 18,
                                  color: Colors.white70,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                weatherData?.location.localtime ?? "12:00 PM",
                                style: const TextStyle(
                                  fontSize: 16,
                                  color: Colors.white70,
                                ),
                              ),
                            ],
                          ),

                          Column(
                            children: [
                              Text(
                                isCelsius
                                    ? "${weatherData!.current.tempC.round()}°"
                                    : "${weatherData!.current.tempF.round()}°",
                                style: const TextStyle(
                                  fontSize: 96,
                                  fontWeight: FontWeight.w300,
                                  color: Colors.white,
                                ),
                              ),
                              Text(
                                weatherData!.current.condition.text,
                                style: const TextStyle(
                                  fontSize: 20,
                                  color: Colors.white70,
                                ),
                              ),
                              const SizedBox(height: 10),
                              GestureDetector(
                                onTap: () {
                                  setState(() {
                                    isCelsius = !isCelsius;
                                  });
                                },
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white24,
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    isCelsius ? "°F" : "°C",
                                    style: const TextStyle(color: Colors.white),
                                  ),
                                ),
                              ),
                            ],
                          ),

                          GlassBox(
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                weatherStat(
                                  "Wind",
                                  "${weatherData!.current.windKph} km/h",
                                ),
                                weatherStat(
                                  "Humidity",
                                  "${weatherData!.current.humidity}%",
                                ),
                                weatherStat(
                                  "Precip",
                                  "${weatherData!.current.precipMm} mm",
                                ),
                              ],
                            ),
                          ),

                          GlassBox(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  "24 hour forecast",
                                  style: TextStyle(color: Colors.white70),
                                ),
                                const SizedBox(height: 10),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: List.generate(
                                    6,
                                    (index) => Column(
                                      children: const [
                                        Icon(Icons.cloud, color: Colors.white),
                                        SizedBox(height: 6),
                                        Text(
                                          "25°",
                                          style: TextStyle(color: Colors.white),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class GlassBox extends StatelessWidget {
  final Widget child;

  const GlassBox({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.2),
            borderRadius: BorderRadius.circular(22),
          ),
          child: child,
        ),
      ),
    );
  }
}

Widget weatherStat(String title, String value) {
  return Column(
    children: [
      Text(title, style: const TextStyle(color: Colors.white70, fontSize: 14)),
      const SizedBox(height: 6),
      Text(
        value,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 18,
          fontWeight: FontWeight.bold,
        ),
      ),
    ],
  );
}
