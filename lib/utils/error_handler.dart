import 'package:flutter/material.dart';
import 'dart:async';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../services/supabase_tips_service.dart';

class ErrorHandler {
  static String getErrorMessage(dynamic error) {
    if (error is SupabaseTipsException) {
      return error.message;
    } else if (error is http.ClientException || error is SocketException) {
      return 'Network connection issue. Please check your internet and try again.';
    } else if (error is TimeoutException) {
      return 'Request took too long. Please try again.';
    } else if (error is FormatException) {
      return 'Data format error. We\'re working to fix this.';
    } else {
      return 'Something went wrong. Please try again.';
    }
  }
}
