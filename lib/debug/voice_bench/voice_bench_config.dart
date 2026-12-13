import 'package:flutter/foundation.dart';

/// L'écran et le corpus ne sont branchés qu'en debug.
bool get voiceBenchEnabled => kDebugMode;

const deepgramKeyFromDefine = String.fromEnvironment('DEEPGRAM_API_KEY');
