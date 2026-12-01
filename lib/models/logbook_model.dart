import 'package:flutter/material.dart';

class LogbookModel {
  final String id;
  final String? driverId;
  final String vehicleNumber;
  final double startOdometer;
  final double endOdometer;
  final String? source;
  final String? destination;
  final double? fuel;
  final double? toll;
  final Map<String, dynamic>? govtMetadata;
  final String billStatus;
  final String logDate;
  final List<Map<String, dynamic>>? routeStops;
  final bool notWentAnywhere;
  final DateTime createdAt;

  LogbookModel({
    required this.id,
    this.driverId,
    required this.vehicleNumber,
    required this.startOdometer,
    required this.endOdometer,
    this.source,
    this.destination,
    this.fuel,
    this.toll,
    this.govtMetadata,
    required this.billStatus,
    required this.logDate,
    this.routeStops,
    this.notWentAnywhere = false,
    required this.createdAt,
  });

  factory LogbookModel.fromMap(Map<String, dynamic> map) {
    return LogbookModel(
      id: map['id'] as String,
      driverId: map['driverId'] as String?,
      vehicleNumber: map['vehicleNumber'] as String,
      startOdometer: (map['startOdometer'] as num?)?.toDouble() ?? 0.0,
      endOdometer: (map['endOdometer'] as num?)?.toDouble() ?? 0.0,
      source: map['source'] as String?,
      destination: map['destination'] as String?,
      fuel: (map['fuel'] as num?)?.toDouble(),
      toll: (map['toll'] as num?)?.toDouble(),
      govtMetadata: map['govtMetadata'] as Map<String, dynamic>?,
      billStatus: map['billStatus'] as String,
      logDate: map['logDate'] as String,
      routeStops: (map['routeStops'] as List?)?.cast<Map<String, dynamic>>(),
      notWentAnywhere: map['notWentAnywhere'] as bool? ?? false,
      createdAt: map['createdAt'] is DateTime
          ? map['createdAt'] as DateTime
          : DateTime.parse(map['createdAt']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'driverId': driverId,
      'vehicleNumber': vehicleNumber,
      'startOdometer': startOdometer,
      'endOdometer': endOdometer,
      'source': source,
      'destination': destination,
      'fuel': fuel,
      'toll': toll,
      'govtMetadata': govtMetadata,
      'billStatus': billStatus,
      'logDate': logDate,
      'routeStops': routeStops,
      'notWentAnywhere': notWentAnywhere,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}