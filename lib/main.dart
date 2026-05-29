import 'package:flutter/material.dart';
import 'dart:async';

void main() => runApp(const PomodoroApp());

class PomodoroApp extends StatelessWidget {
  const PomodoroApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: Colors.red),
      useMaterial3: true,
    ),
    home: const PomodoroScreen(),
  );
}

class PomodoroScreen extends StatefulWidget {
  const PomodoroScreen({super.key});
  @override
  State<PomodoroScreen> createState() => _PomodoroScreenState();
}

class _PomodoroScreenState extends State<PomodoroScreen> {
  static const int workMinutes = 25;
  static const int breakMinutes = 5;

  int remainingSeconds = workMinutes * 60;
  bool isRunning = false;
  bool isWork = true;
  int sessionsCompleted = 0;
  Timer? timer;

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  void toggleTimer() {
    setState(() {
      isRunning = !isRunning;
      if (isRunning) {
        startTimer();
      } else {
        timer?.cancel();
      }
    });
  }

  void startTimer() {
    timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        if (remainingSeconds > 0) {
          remainingSeconds--;
        } else {
          onTimerComplete();
        }
      });
    });
  }

  void onTimerComplete() {
    timer?.cancel();
    isRunning = false;

    if (isWork) {
      sessionsCompleted++;
    }

    isWork = !isWork;
    remainingSeconds = (isWork ? workMinutes : breakMinutes) * 60;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          isWork ? 'Break over! Time to work!' : 'Work done! Take a break!',
        ),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  void reset() {
    setState(() {
      timer?.cancel();
      isRunning = false;
      isWork = true;
      remainingSeconds = workMinutes * 60;
    });
  }

  @override
  Widget build(BuildContext context) {
    final minutes = remainingSeconds ~/ 60;
    final seconds = remainingSeconds % 60;
    final progress = isWork
        ? 1 - (remainingSeconds / (workMinutes * 60))
        : 1 - (remainingSeconds / (breakMinutes * 60));

    return Scaffold(
      appBar: AppBar(title: const Text('Pomodoro Timer'), centerTitle: true),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                isWork ? '🔴 Work Time' : '🟢 Break Time',
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 40),
              SizedBox(
                width: 250,
                height: 250,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    CircularProgressIndicator(
                      value: progress,
                      strokeWidth: 12,
                      color: isWork ? Colors.red : Colors.green,
                    ),
                    Center(
                      child: Text(
                        '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}',
                        style: const TextStyle(
                          fontSize: 60,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 40),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ElevatedButton.icon(
                    onPressed: toggleTimer,
                    icon: Icon(isRunning ? Icons.pause : Icons.play_arrow),
                    label: Text(isRunning ? 'Pause' : 'Start'),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 32,
                        vertical: 16,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  IconButton(
                    onPressed: reset,
                    icon: const Icon(Icons.refresh),
                    iconSize: 32,
                  ),
                ],
              ),
              const SizedBox(height: 40),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      const Text(
                        '📊 Statistics',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Sessions completed: $sessionsCompleted',
                        style: const TextStyle(fontSize: 16),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
