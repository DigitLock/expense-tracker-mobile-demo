import 'package:flutter/foundation.dart';

class GrpcDebugInfo {
  final String method;
  final int statusCode;
  final String statusName;
  final int durationMs;
  final int protobufBytes;
  final int jsonEquivBytes;

  GrpcDebugInfo({
    required this.method,
    required this.statusCode,
    required this.statusName,
    required this.durationMs,
    required this.protobufBytes,
    required this.jsonEquivBytes,
  });

  double get savingsPercent {
    if (jsonEquivBytes == 0) return 0;
    return ((jsonEquivBytes - protobufBytes) / jsonEquivBytes * 100);
  }
}

class GrpcDebugNotifier extends ValueNotifier<GrpcDebugInfo?> {
  GrpcDebugNotifier() : super(null);

  void update(GrpcDebugInfo info) {
    value = info;
  }
}
