// Debugging Solutions for Service Null Issue
// Add these methods to your operation management class

import 'package:logger/logger.dart';

class OperationDebuggingHelper {
  static final Logger _logger = Logger();

  // 1. Enhanced logging for operation data validation
  static void validateOperationData(Map<String, dynamic> operationData) {
    _logger.i('🔍 التحقق من بيانات العملية: ${operationData['id']}');
    
    // Check service field specifically
    if (operationData['service'] == null) {
      _logger.e('⛔ حقل service فارغ أو null في العملية: ${operationData['id']}');
      _logger.w('📊 بيانات العملية الكاملة: $operationData');
      
      // Check if there's a service_id that could be used
      if (operationData['serviceId'] != null || operationData['service_id'] != null) {
        _logger.i('💡 يوجد service_id: ${operationData['serviceId'] ?? operationData['service_id']}');
      }
    }
    
    // Log other critical fields
    final criticalFields = ['clientId', 'operationName', 'quantity', 'unitPrice'];
    for (String field in criticalFields) {
      if (operationData[field] == null) {
        _logger.w('⚠️ حقل مهم فارغ: $field في العملية ${operationData['id']}');
      }
    }
  }

  // 2. Service lookup and recovery method
  static Future<Map<String, dynamic>?> attemptServiceRecovery(
    int operationId, 
    Map<String, dynamic> operationData
  ) async {
    _logger.i('🔄 محاولة استرداد بيانات الخدمة للعملية: $operationId');
    
    try {
      // Option 1: Try to find service by operation type or name
      String? operationName = operationData['operationName'];
      if (operationName != null) {
        // This would need to be implemented based on your service lookup logic
        var service = await _findServiceByOperationName(operationName);
        if (service != null) {
          _logger.i('✅ تم العثور على الخدمة من اسم العملية: ${service['name']}');
          return service;
        }
      }
      
      // Option 2: Try default service for client
      int? clientId = operationData['clientId'];
      if (clientId != null) {
        var defaultService = await _findDefaultServiceForClient(clientId);
        if (defaultService != null) {
          _logger.i('✅ تم العثور على الخدمة الافتراضية للعميل: ${defaultService['name']}');
          return defaultService;
        }
      }
      
      // Option 3: Use most common service
      var commonService = await _findMostCommonService();
      if (commonService != null) {
        _logger.w('⚠️ استخدام الخدمة الأكثر شيوعاً: ${commonService['name']}');
        return commonService;
      }
      
    } catch (e) {
      _logger.e('❌ خطأ في استرداد الخدمة: $e');
    }
    
    return null;
  }

  // 3. Validation before saving operations
  static bool validateOperationBeforeSave(Map<String, dynamic> operationData) {
    List<String> errors = [];
    
    if (operationData['service'] == null && operationData['service_id'] == null) {
      errors.add('يجب تحديد الخدمة');
    }
    
    if (operationData['clientId'] == null) {
      errors.add('يجب تحديد العميل');
    }
    
    if (operationData['quantity'] == null || operationData['quantity'] <= 0) {
      errors.add('يجب تحديد كمية صحيحة');
    }
    
    if (errors.isNotEmpty) {
      _logger.e('❌ أخطاء في التحقق من العملية:');
      for (String error in errors) {
        _logger.e('  - $error');
      }
      return false;
    }
    
    _logger.i('✅ تم التحقق من العملية بنجاح');
    return true;
  }

  // Helper methods (implement based on your database/API structure)
  static Future<Map<String, dynamic>?> _findServiceByOperationName(String operationName) async {
    // TODO: Implement service lookup by operation name
    // Example: return await ServiceAPI.findByOperationName(operationName);
    return null;
  }
  
  static Future<Map<String, dynamic>?> _findDefaultServiceForClient(int clientId) async {
    // TODO: Implement default service lookup for client
    // Example: return await ServiceAPI.findDefaultForClient(clientId);
    return null;
  }
  
  static Future<Map<String, dynamic>?> _findMostCommonService() async {
    // TODO: Implement most common service lookup
    // Example: return await ServiceAPI.findMostCommon();
    return null;
  }
}

// 4. Enhanced operation model with service validation
class Operation {
  final int id;
  final String operationName;
  final String clientName;
  final Map<String, dynamic>? service;
  final int? serviceId;
  // ... other fields

  Operation({
    required this.id,
    required this.operationName,
    required this.clientName,
    this.service,
    this.serviceId,
    // ... other fields
  });

  // Factory method with service validation
  factory Operation.fromJson(Map<String, dynamic> json) {
    // Log the raw data for debugging
    OperationDebuggingHelper.validateOperationData(json);
    
    return Operation(
      id: json['id'],
      operationName: json['operationName'],
      clientName: json['clientName'],
      service: json['service'],
      serviceId: json['service_id'] ?? json['serviceId'],
      // ... other fields
    );
  }

  // Method to check if operation has valid service
  bool hasValidService() {
    return service != null || serviceId != null;
  }

  // Method to get service display name
  String getServiceDisplayName() {
    if (service != null && service!['name'] != null) {
      return service!['name'];
    }
    if (serviceId != null) {
      return 'خدمة رقم: $serviceId';
    }
    return 'الخدمة غير معرفة في قاعدة البيانات';
  }
}