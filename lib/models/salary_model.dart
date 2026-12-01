import 'package:flutter/material.dart';

class SalaryModel {
  final String id;
  final String driverId;
  final String driverName;
  final double baseSalary;
  final double bonus;
  final double deduction;
  final double total;
  final String month;
  final bool isPaid;
  final DateTime? paidDate;
  final DateTime createdAt;

  SalaryModel({
    required this.id,
    required this.driverId,
    required this.driverName,
    required this.baseSalary,
    required this.bonus,
    required this.deduction,
    required this.total,
    required this.month,
    this.isPaid = false,
    this.paidDate,
    required this.createdAt,
  });

  factory SalaryModel.fromMap(Map<String, dynamic> map) {
    return SalaryModel(
      id: map['id'] as String,
      driverId: map['driverId'] as String,
      driverName: map['driverName'] as String,
      baseSalary: (map['baseSalary'] as num?)?.toDouble() ?? 0.0,
      bonus: (map['bonus'] as num?)?.toDouble() ?? 0.0,
      deduction: (map['deduction'] as num?)?.toDouble() ?? 0.0,
      total: (map['total'] as num?)?.toDouble() ?? 0.0,
      month: map['month'] as String,
      isPaid: map['isPaid'] as bool? ?? false,
      paidDate: map['paidDate'] != null
          ? DateTime.parse(map['paidDate'])
          : null,
      createdAt: map['createdAt'] is DateTime
          ? map['createdAt'] as DateTime
          : DateTime.parse(map['createdAt']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'driverId': driverId,
      'driverName': driverName,
      'baseSalary': baseSalary,
      'bonus': bonus,
      'deduction': deduction,
      'total': total,
      'month': month,
      'isPaid': isPaid,
      'paidDate': paidDate?.toIso8601String().split('T')[0],
      'createdAt': createdAt.toIso8601String(),
    };
  }
}