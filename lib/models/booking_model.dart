import 'package:flutter/material.dart';

class BookingModel {
  final String id;
  final String customerName;
  final String? customerPhone;
  final String? pickupLocation;
  final String? dropLocation;
  final String? vehicleId;
  final String? driverId;
  final double amount;
  final String status;
  final String bookingDate;
  final DateTime createdAt;

  BookingModel({
    required this.id,
    required this.customerName,
    this.customerPhone,
    this.pickupLocation,
    this.dropLocation,
    this.vehicleId,
    this.driverId,
    required this.amount,
    required this.status,
    required this.bookingDate,
    required this.createdAt,
  });

  factory BookingModel.fromMap(Map<String, dynamic> map) {
    return BookingModel(
      id: map['id'] as String,
      customerName: map['customerName'] as String,
      customerPhone: map['customerPhone'] as String?,
      pickupLocation: map['pickupLocation'] as String?,
      dropLocation: map['dropLocation'] as String?,
      vehicleId: map['vehicleId'] as String?,
      driverId: map['driverId'] as String?,
      amount: (map['amount'] as num?)?.toDouble() ?? 0.0,
      status: map['status'] as String,
      bookingDate: map['bookingDate'] as String,
      createdAt: map['createdAt'] is DateTime
          ? map['createdAt'] as DateTime
          : DateTime.parse(map['createdAt']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'customerName': customerName,
      'customerPhone': customerPhone,
      'pickupLocation': pickupLocation,
      'dropLocation': dropLocation,
      'vehicleId': vehicleId,
      'driverId': driverId,
      'amount': amount,
      'status': status,
      'bookingDate': bookingDate,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}