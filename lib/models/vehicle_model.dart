import 'package:flutter/material.dart';

class VehicleModel {
  final String id;
  final String carName;
  final String modelNo;
  final String numberPlate;
  final int year;
  final String? assignedDriverId;
  final String status;
  final double totalKm;
  final DateTime createdAt;

  VehicleModel({
    required this.id,
    required this.carName,
    required this.modelNo,
    required this.numberPlate,
    required this.year,
    this.assignedDriverId,
    required this.status,
    required this.totalKm,
    required this.createdAt,
  });

  factory VehicleModel.fromMap(Map<String, dynamic> map) {
    return VehicleModel(
      id: map['id'] as String,
      carName: map['carName'] as String,
      modelNo: map['modelNo'] as String,
      numberPlate: map['numberPlate'] as String,
      year: map['year'] as int,
      assignedDriverId: map['assignedDriverId'] as String?,
      status: map['status'] as String,
      totalKm: (map['totalKm'] as num?)?.toDouble() ?? 0.0,
      createdAt: map['createdAt'] is DateTime
          ? map['createdAt'] as DateTime
          : DateTime.parse(map['createdAt']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'carName': carName,
      'modelNo': modelNo,
      'numberPlate': numberPlate,
      'year': year,
      'assignedDriverId': assignedDriverId,
      'status': status,
      'totalKm': totalKm,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}