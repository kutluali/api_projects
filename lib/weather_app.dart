// ignore_for_file: prefer_interpolation_to_compose_strings

import 'package:api_projects/model/weather.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

class WeatherApp extends StatefulWidget {
  const WeatherApp({super.key});

  @override
  State<WeatherApp> createState() => _WeatherAppState();
}

class _WeatherAppState extends State<WeatherApp> {
  final List<String> cities = ["Ankara", "İstanbul", "İzmir", "Van", "Londra"];

  String? secilenSehir;
  Future<Weather>? weatherFuture;
  void selectedCity(String city) {
    setState(() {
      secilenSehir = city;
      weatherFuture = getWeather(city);
    });
  }

  final dio = Dio(
    BaseOptions(
      baseUrl: "https://api.openweathermap.org/data/2.5",
      queryParameters: {
        "appid": "37bd77dccde1cf285f462bb0fe0920d5",
        "lang": "tr",
        "units": "metric",
      },
    ),
  );

  Future<Weather> getWeather(String selectedCity) async {
    final response = await dio.get(
      "/weather",
      queryParameters: {"q": selectedCity},
    ); // url linkten gelen weather

    var model = Weather.fromJson(response.data);
    debugPrint(model.name);
    return model;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        if (weatherFuture != null)
          FutureBuilder(
            future: weatherFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError) {
                return Center(child: Text(snapshot.error.toString()));
              }
              if (snapshot.hasData) {
                return _buildWeatherCard(snapshot.data!);
              }
              return SizedBox();
            },
          ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(18.0),
            child: GridView.builder(
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                //childAspectRatio:3 / 4, //dikeyde daha geniş olur. 0 Üzeride yatayda daha geniş
              ),
              itemCount: cities.length,
              itemBuilder: (context, index) {
                final isSelected = secilenSehir == cities[index];
                return GestureDetector(
                  onTap: () => selectedCity(cities[index]),
                  child: Card(
                    color: isSelected
                        ? Theme.of(context).colorScheme.primaryContainer
                        : null,
                    child: Center(child: Text(cities[index])),
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  _buildWeatherCard(Weather weather) {
    String capitalize(String s) =>
        s.isNotEmpty ? s[0].toUpperCase() + s.substring(1) : s;

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(18.0),
          child: Column(
            children: [
              Text(
                weather.name,
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              SizedBox(height: 10),
              Text(
                weather.main.temp.round().toString() + "°C",
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              SizedBox(height: 10),
              Text(
                capitalize(
                  weather.weather[0].description ?? "Değer Bulunamadı",
                ),
                style: Theme.of(context).textTheme.displaySmall,
              ),
              SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Column(
                    children: [
                      Icon(Icons.water_drop),
                      SizedBox(height: 6),
                      Text(weather.main.humidity.round().toString()),
                    ],
                  ),
                  SizedBox(width: 40),
                  Column(
                    children: [
                      Icon(Icons.air),
                      SizedBox(height: 6),
                      Text(weather.wind.speed.round().toString()),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
