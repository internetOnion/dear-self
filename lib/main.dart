import 'package:dear_self/services/journaling_service.dart';
import 'package:dear_self/ui/journal_app.dart';
import 'package:dear_self/ui/router.dart';
import 'package:flutter/material.dart';

void main() {
  final JournalingService journalingService = JournalingService();
  runApp(JournalApp(router: createRouter(journalingService)));
}
