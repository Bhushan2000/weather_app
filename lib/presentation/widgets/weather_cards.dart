import 'package:flutter/material.dart';
import 'dart:ui';
import 'package:weather_app/domain/entities/weather_entity.dart';
import 'package:weather_app/presentation/widgets/weather_painters.dart';
import 'package:intl/intl.dart';

class GlassmorphicContainer extends StatelessWidget {
  final Widget child;
  final double blur;
  final double opacity;
  final double borderRadius;

  const GlassmorphicContainer({
    super.key,
    required this.child,
    this.blur = 10,
    this.opacity = 0.1,
    this.borderRadius = 25,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(opacity),
            borderRadius: BorderRadius.circular(borderRadius),
            border: Border.all(color: Colors.white.withOpacity(0.2), width: 1.5),
          ),
          child: child,
        ),
      ),
    );
  }
}

class HourlyTemperatureCard extends StatelessWidget {
  final List<HourlyForecast> hourly;
  final bool isDay;

  const HourlyTemperatureCard({super.key, required this.hourly, required this.isDay});

  @override
  Widget build(BuildContext context) {
    if (hourly.isEmpty) return const SizedBox.shrink();

    // Sort and reorder hourly list based on current time
    final sortedHourly = List<HourlyForecast>.from(hourly)
      ..sort((a, b) => a.time.compareTo(b.time));

    final now = DateTime.now();
    int closestIndex = 0;
    Duration minDiff = sortedHourly[0].time.difference(now).abs();
    for (int i = 1; i < sortedHourly.length; i++) {
      final diff = sortedHourly[i].time.difference(now).abs();
      if (diff < minDiff) {
        minDiff = diff;
        closestIndex = i;
      }
    }

    final displayList = sortedHourly.sublist(closestIndex)..addAll(sortedHourly.sublist(0, closestIndex));
    // Use all available data for the graph to keep it synced with the labels
    final temperatures = displayList.map((e) => e.temp).toList();
    const double itemWidth = 50.0;
    final double totalWidth = displayList.length * itemWidth;

    return GlassmorphicContainer(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  Icon(
                    Icons.access_time,
                    size: 14,
                    color: (isDay ? Colors.black : Colors.white).withOpacity(0.5),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    "HOURLY FORECAST",
                    style: TextStyle(
                      fontSize: 12,
                      letterSpacing: 1.2,
                      fontWeight: FontWeight.w600,
                      color: (isDay ? Colors.black : Colors.white).withOpacity(0.5),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 15),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: SizedBox(
                width: totalWidth,
                height: 140,
                child: Stack(
                  children: [
                    // Graph Layer - Sized to match the total content width
                    Positioned(
                      top: 40,
                      bottom: 30,
                      left: 0,
                      width: totalWidth,
                      child: CustomPaint(
                        painter: HourlyTemperaturePainter(
                          temperatures: temperatures,
                          isDay: isDay,
                        ),
                      ),
                    ),
                    // Labels Layer
                    Row(
                      children: List.generate(displayList.length, (index) {
                        final forecast = displayList[index];
                        bool isForecastDay = forecast.time.hour >= 6 && forecast.time.hour < 18;
                        bool isNow = index == 0;

                        return SizedBox(
                          width: itemWidth,
                          height: 140,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                isNow ? "Now" : DateFormat('h a').format(forecast.time),
                                style: TextStyle(
                                  color: isDay ? Colors.black87 : Colors.white,
                                  fontSize: 11,
                                  fontWeight: isNow ? FontWeight.bold : FontWeight.normal,
                                ),
                              ),
                              Icon(
                                getWeatherIcon(forecast.condition, forecast.temp, isForecastDay),
                                color: isDay ? Colors.black87 : Colors.white,
                                size: 20,
                              ),
                              const Spacer(), // Space reserved for the graph
                              Text(
                                "${forecast.temp.round()}°",
                                style: TextStyle(
                                  color: isDay ? Colors.black87 : Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class WeeklyTemperatureCard extends StatelessWidget {
  final List<DailyForecast> daily;
  final bool isDay;
  final double? currentTemp;

  const WeeklyTemperatureCard({
    super.key,
    required this.daily,
    required this.isDay,
    this.currentTemp,
  });

  @override
  Widget build(BuildContext context) {
    if (daily.isEmpty) return const SizedBox.shrink();

    final now = DateTime.now();
    final String todayName = DateFormat('EEEE').format(now); // Full name e.g. Friday

    // Reorder the list to start from Today
    List<DailyForecast> sortedDaily = List.from(daily);
    
    int todayIdxInList = sortedDaily.indexWhere((d) {
      String dName = d.day.toUpperCase();
      String tName = todayName.toUpperCase();
      // Match full name or first 3 letters
      return dName == tName || dName.startsWith(tName.substring(0, 3));
    });

    if (todayIdxInList != -1) {
      sortedDaily = [
        ...sortedDaily.sublist(todayIdxInList),
        ...sortedDaily.sublist(0, todayIdxInList),
      ];
    }

    // Calculate global min and max for the week to scale the bars accurately
    double minWeekTemp = daily.map((e) => e.minTemp).reduce((a, b) => a < b ? a : b);
    double maxWeekTemp = daily.map((e) => e.maxTemp).reduce((a, b) => a > b ? a : b);
    double totalRange = maxWeekTemp - minWeekTemp;
    if (totalRange == 0) totalRange = 1;

    return GlassmorphicContainer(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.calendar_month_outlined,
                  size: 14,
                  color: (isDay ? Colors.black : Colors.white).withOpacity(0.5),
                ),
                const SizedBox(width: 8),
                Text(
                  "7-DAY FORECAST",
                  style: TextStyle(
                    fontSize: 12,
                    letterSpacing: 1.2,
                    fontWeight: FontWeight.w600,
                    color: (isDay ? Colors.black : Colors.white).withOpacity(0.5),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            ...sortedDaily.map((forecast) {
              final bool isToday = forecast.day.toUpperCase().startsWith(todayName.substring(0, 3).toUpperCase());
              
              // Calculate relative positions for the data-driven temperature bar
              double startPadding = (forecast.minTemp - minWeekTemp) / totalRange;
              double barWidth = (forecast.maxTemp - forecast.minTemp) / totalRange;

              return Container(
                padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(
                  border: Border(
                    top: BorderSide(
                      color: (isDay ? Colors.black : Colors.white).withOpacity(0.05),
                      width: 1,
                    ),
                  ),
                ),
                child: Row(
                  children: [
                    SizedBox(
                      width: 80,
                      child: Text(
                        isToday ? "Today" : (forecast.day.length > 3 ? forecast.day.substring(0, 3) : forecast.day),
                        style: TextStyle(
                          color: isDay ? Colors.black87 : Colors.white,
                          fontWeight: isToday ? FontWeight.bold : FontWeight.w500,
                          fontSize: 16,
                        ),
                      ),
                    ),
                    Icon(
                      getWeatherIcon(forecast.condition, forecast.maxTemp, true),
                      color: isDay ? Colors.black87 : Colors.white,
                      size: 24,
                    ),
                    const SizedBox(width: 20),
                    Text(
                      "${forecast.minTemp.round()}°",
                      style: TextStyle(
                        color: (isDay ? Colors.black : Colors.white).withOpacity(0.5),
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Container(
                        height: 4,
                        decoration: BoxDecoration(
                          color: (isDay ? Colors.black : Colors.white).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(2),
                        ),
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            final width = constraints.maxWidth;
                            return Stack(
                              alignment: Alignment.centerLeft,
                              children: [
                                // Range bar
                                Positioned(
                                  left: startPadding * width,
                                  width: barWidth * width,
                                  child: Container(
                                    height: 4,
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        colors: [
                                          Colors.blue.shade300,
                                          Colors.orange.shade300,
                                        ],
                                      ),
                                      borderRadius: BorderRadius.circular(2),
                                    ),
                                  ),
                                ),
                                // Current temperature indicator dot (for today only)
                                if (isToday && currentTemp != null)
                                  Positioned(
                                    left: (((currentTemp! - minWeekTemp) / totalRange) * width).clamp(0, width - 6),
                                    child: Container(
                                      width: 6,
                                      height: 6,
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        shape: BoxShape.circle,
                                        border: Border.all(color: Colors.black26, width: 0.5),
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.black.withOpacity(0.2),
                                            blurRadius: 2,
                                            spreadRadius: 1,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                              ],
                            );
                          },
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      "${forecast.maxTemp.round()}°",
                      textAlign: TextAlign.right,
                      style: TextStyle(
                        color: isDay ? Colors.black87 : Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}

class CelestialScheduleCard extends StatelessWidget {
  final String title;
  final String rise;
  final String set;
  final bool isSun;
  final Color color;
  final double progress;
  final bool isDay;

  const CelestialScheduleCard({
    super.key,
    required this.title,
    required this.rise,
    required this.set,
    required this.isSun,
    required this.color,
    required this.progress,
    required this.isDay,
  });

  @override
  Widget build(BuildContext context) {
    return GlassmorphicContainer(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  isSun ? Icons.wb_sunny_outlined : Icons.nightlight_outlined,
                  size: 14,
                  color: (isDay ? Colors.black : Colors.white).withOpacity(0.5),
                ),
                const SizedBox(width: 8),
                Text(
                  title.toUpperCase(),
                  style: TextStyle(
                    fontSize: 12,
                    letterSpacing: 1.2,
                    fontWeight: FontWeight.w600,
                    color: (isDay ? Colors.black : Colors.white).withOpacity(0.5),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 30),
            SizedBox(
              height: 60,
              width: double.infinity,
              child: CustomPaint(
                painter: CelestialPathPainter(
                  progress: progress,
                  color: color,
                  isSun: isSun,
                ),
              ),
            ),
            const SizedBox(height: 15),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("Rise", style: TextStyle(color: isDay ? Colors.black54 : Colors.white60, fontSize: 11)),
                    Text(rise, style: TextStyle(color: isDay ? Colors.black87 : Colors.white, fontWeight: FontWeight.bold)),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text("Set", style: TextStyle(color: isDay ? Colors.black54 : Colors.white60, fontSize: 11)),
                    Text(set, style: TextStyle(color: isDay ? Colors.black87 : Colors.white, fontWeight: FontWeight.bold)),
                  ],
                ),
              ],
            )
          ],
        ),
      ),
    );
  }
}

class WeatherDetailCard extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final bool isDay;
  final Widget? animatedGraphic;

  const WeatherDetailCard({
    super.key,
    required this.icon,
    required this.value,
    required this.label,
    required this.isDay,
    this.animatedGraphic,
  });

  @override
  Widget build(BuildContext context) {
    return GlassmorphicContainer(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (animatedGraphic != null)
            SizedBox(height: 45, width: 45, child: animatedGraphic)
          else
            Icon(icon, color: isDay ? Colors.black87 : Colors.white, size: 28),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: isDay ? Colors.black87 : Colors.white,
            ),
          ),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: isDay ? Colors.black54 : Colors.white70,
            ),
          ),
        ],
      ),
    );
  }
}

class WeatherWideCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool isDay;

  const WeatherWideCard({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.isDay,
  });

  @override
  Widget build(BuildContext context) {
    return GlassmorphicContainer(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
        child: Row(
          children: [
            Icon(icon, color: isDay ? Colors.black87 : Colors.white, size: 24),
            const SizedBox(width: 20),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: isDay ? Colors.black87 : Colors.white,
                  ),
                ),
                Text(
                  subtitle, 
                  style: TextStyle(
                    fontSize: 12, 
                    color: (isDay ? Colors.black : Colors.white).withOpacity(0.5)
                  )
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

IconData getWeatherIcon(String condition, double temp, bool isDay) {
  final cond = condition.toLowerCase();
  
  if (temp > 35) return Icons.whatshot; // Temperature based override
  if (temp < 0) return Icons.ac_unit; // Temperature based override
  
  if (cond.contains('thunderstorm') || cond.contains('lightning')) return Icons.bolt;
  if (cond.contains('rain') || cond.contains('drizzle')) return Icons.umbrella;
  if (cond.contains('snow')) return Icons.ac_unit;
  if (cond.contains('cloud')) return Icons.cloud;
  if (cond.contains('clear')) return isDay ? Icons.wb_sunny : Icons.nightlight_round;
  
  return isDay ? Icons.wb_sunny_outlined : Icons.nightlight_round_outlined;
}
