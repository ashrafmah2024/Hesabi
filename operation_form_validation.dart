// Form Validation for Operation Creation/Editing
// Add this to your operation form widget

import 'package:flutter/material.dart';
import 'package:logger/logger.dart';

class OperationFormValidator {
  static final Logger _logger = Logger();

  // 1. Service field validation
  static String? validateService(Map<String, dynamic>? service, int? serviceId) {
    if (service == null && serviceId == null) {
      _logger.w('⚠️ محاولة حفظ عملية بدون خدمة');
      return 'يجب تحديد نوع الخدمة المطلوبة';
    }
    return null;
  }

  // 2. Complete operation validation
  static List<String> validateCompleteOperation({
    required String? operationName,
    required int? clientId,
    required Map<String, dynamic>? service,
    required int? serviceId,
    required double? quantity,
    required double? unitPrice,
  }) {
    List<String> errors = [];

    if (operationName == null || operationName.trim().isEmpty) {
      errors.add('يجب إدخال اسم العملية');
    }

    if (clientId == null) {
      errors.add('يجب تحديد العميل');
    }

    if (service == null && serviceId == null) {
      errors.add('يجب تحديد نوع الخدمة المطلوبة');
    }

    if (quantity == null || quantity <= 0) {
      errors.add('يجب إدخال كمية صحيحة أكبر من صفر');
    }

    if (unitPrice == null || unitPrice <= 0) {
      errors.add('يجب إدخال سعر الوحدة');
    }

    // Log validation results
    if (errors.isNotEmpty) {
      _logger.e('❌ أخطاء في التحقق من العملية:');
      for (String error in errors) {
        _logger.e('  - $error');
      }
    } else {
      _logger.i('✅ تم التحقق من بيانات العملية بنجاح');
    }

    return errors;
  }

  // 3. Service dropdown validation widget
  static Widget buildServiceDropdown({
    required List<Map<String, dynamic>> services,
    required int? selectedServiceId,
    required Function(int?) onChanged,
    String? errorText,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DropdownButtonFormField<int>(
          value: selectedServiceId,
          decoration: InputDecoration(
            labelText: 'نوع الخدمة *',
            errorText: errorText,
            border: OutlineInputBorder(),
            prefixIcon: Icon(Icons.build),
          ),
          items: [
            DropdownMenuItem<int>(
              value: null,
              child: Text('اختر نوع الخدمة', style: TextStyle(color: Colors.grey)),
            ),
            ...services.map((service) => DropdownMenuItem<int>(
              value: service['id'],
              child: Text(service['name'] ?? 'خدمة غير معروفة'),
            )).toList(),
          ],
          onChanged: (value) {
            if (value != null) {
              _logger.i('✅ تم تحديد الخدمة: $value');
            }
            onChanged(value);
          },
          validator: (value) {
            if (value == null) {
              return 'يجب تحديد نوع الخدمة';
            }
            return null;
          },
        ),
        if (selectedServiceId == null)
          Padding(
            padding: EdgeInsets.only(top: 8),
            child: Text(
              '⚠️ تحديد الخدمة مطلوب لحساب السعر الصحيح',
              style: TextStyle(
                color: Colors.orange,
                fontSize: 12,
              ),
            ),
          ),
      ],
    );
  }

  // 4. Pre-save operation check
  static Future<bool> validateBeforeSave({
    required Map<String, dynamic> operationData,
    required BuildContext context,
  }) async {
    // Validate the operation data
    final errors = validateCompleteOperation(
      operationName: operationData['operationName'],
      clientId: operationData['clientId'],
      service: operationData['service'],
      serviceId: operationData['service_id'] ?? operationData['serviceId'],
      quantity: operationData['quantity']?.toDouble(),
      unitPrice: operationData['unitPrice']?.toDouble(),
    );

    if (errors.isNotEmpty) {
      // Show validation errors to user
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: Text('خطأ في البيانات'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('يرجى تصحيح الأخطاء التالية:'),
              SizedBox(height: 10),
              ...errors.map((error) => Padding(
                padding: EdgeInsets.only(bottom: 5),
                child: Row(
                  children: [
                    Icon(Icons.error, color: Colors.red, size: 16),
                    SizedBox(width: 5),
                    Expanded(child: Text(error)),
                  ],
                ),
              )).toList(),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text('موافق'),
            ),
          ],
        ),
      );
      return false;
    }

    return true;
  }
}

// 5. Service loading helper
class ServiceHelper {
  static final Logger _logger = Logger();

  // Load services with error handling
  static Future<List<Map<String, dynamic>>> loadServices() async {
    try {
      _logger.i('📥 تحميل قائمة الخدمات');
      
      // TODO: Replace with your actual service loading logic
      // var services = await ServiceAPI.getAll();
      
      List<Map<String, dynamic>> services = []; // Placeholder
      
      if (services.isEmpty) {
        _logger.w('⚠️ لا توجد خدمات متاحة في قاعدة البيانات');
        
        // Create a default service if none exist
        services = [
          {
            'id': 1,
            'name': 'خدمة افتراضية',
            'description': 'خدمة افتراضية للعمليات',
            'is_active': true,
          }
        ];
      }
      
      _logger.i('✅ تم تحميل ${services.length} خدمة');
      return services;
      
    } catch (e) {
      _logger.e('❌ خطأ في تحميل الخدمات: $e');
      return [];
    }
  }

  // Get service by ID with caching
  static Future<Map<String, dynamic>?> getServiceById(int serviceId) async {
    try {
      _logger.i('🔍 البحث عن الخدمة رقم: $serviceId');
      
      // TODO: Replace with your actual service lookup logic
      // var service = await ServiceAPI.getById(serviceId);
      
      Map<String, dynamic>? service; // Placeholder
      
      if (service != null) {
        _logger.i('✅ تم العثور على الخدمة: ${service['name']}');
      } else {
        _logger.w('⚠️ لم يتم العثور على الخدمة رقم: $serviceId');
      }
      
      return service;
      
    } catch (e) {
      _logger.e('❌ خطأ في البحث عن الخدمة: $e');
      return null;
    }
  }
}