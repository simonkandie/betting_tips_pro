import 'package:flutter/material.dart';
import 'package:html/dom.dart' as dom;
import 'package:intl/intl.dart';

DateTime? parseMatchTime(dom.Element match) {
  final timeElement = match.querySelector('time');
  if (timeElement == null) return null;

  final dateString = timeElement.attributes['datetime'];
  final timeString = timeElement.text.trim();
  if (dateString == null || dateString.isEmpty || timeString.isEmpty) {
    return null;
  }

  try {
    return DateFormat('yyyy-MM-dd HH:mm').parse('$dateString $timeString');
  } catch (error) {
    debugPrint('Error parsing time: $error');
    return null;
  }
}
