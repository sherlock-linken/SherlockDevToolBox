/// Android设备数据模型
class AndroidDevice {
  /// 设备ID（序列号）
  final String id;
  
  /// 设备型号
  final String model;
  
  /// 设备状态
  final String status;
  
  const AndroidDevice({
    required this.id,
    required this.model,
    required this.status,
  });
  
  /// 从ADB输出解析设备信息
  /// ADB输出格式通常为: "device_id\tdevice_status"
  factory AndroidDevice.fromAdbOutput(String line) {
    final parts = line.trim().split('\t');
    if (parts.length >= 2) {
      return AndroidDevice(
        id: parts[0].trim(),
        model: parts[0].trim(), // 默认使用ID作为model，后续可通过getprop获取真实model
        status: parts[1].trim(),
      );
    }
    throw FormatException('无效的ADB设备输出格式: $line');
  }
  
  /// 创建带有真实型号信息的设备对象
  AndroidDevice copyWithModel(String realModel) {
    return AndroidDevice(
      id: id,
      model: realModel,
      status: status,
    );
  }
  
  /// 设备是否在线
  bool get isOnline => status == 'device';
  
  /// 设备是否离线
  bool get isOffline => status == 'offline';
  
  /// 设备是否未授权
  bool get isUnauthorized => status == 'unauthorized';
  
  /// 获取状态显示文本
  String get statusDisplayText {
    switch (status) {
      case 'device':
        return '在线';
      case 'offline':
        return '离线';
      case 'unauthorized':
        return '未授权';
      default:
        return status;
    }
  }
  
  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is AndroidDevice &&
        other.id == id &&
        other.model == model &&
        other.status == status;
  }
  
  @override
  int get hashCode => Object.hash(id, model, status);
  
  @override
  String toString() {
    return 'AndroidDevice(id: $id, model: $model, status: $status)';
  }
}