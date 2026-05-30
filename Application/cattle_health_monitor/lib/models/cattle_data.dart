class CattleData {
  final int humidity;
  final int environmentTemperature;
  final int heartRate;
  final int bodyContact;
  final int bodyTemperature;
  final int sensorOrientation;
  final int imuActivity;
  final int grazing;
  final int standing;
  final int looseEar;
  final int dangerousGas;
  final int healthStatus;

  CattleData({
    this.humidity = 0,
    this.environmentTemperature = 0,
    this.heartRate = 0,
    this.bodyContact = 0,
    this.bodyTemperature = 0,
    this.sensorOrientation = 0,
    this.imuActivity = 0,
    this.grazing = 0,
    this.standing = 0,
    this.looseEar = 0,
    this.dangerousGas = 0,
    this.healthStatus = 0,
  });

  factory CattleData.fromMap(Map<dynamic, dynamic> map) {
    return CattleData(
      humidity: _parseInt(map['N2Humidity']),
      environmentTemperature: _parseInt(map['N2Environment Temperature']),
      heartRate: _parseInt(map['N2Heart Rate']),
      bodyContact: _parseInt(map['N2Body Contact']),
      bodyTemperature: _parseInt(map['N2Body Temperature']),
      sensorOrientation: _parseInt(map['N2Sensor Orientation']),
      imuActivity: _parseInt(map['N2IMU Activity']),
      grazing: _parseInt(map['N2Grazing']),
      standing: _parseInt(map['N2Standing']),
      looseEar: _parseInt(map['N2Loose Ear']),
      dangerousGas: _parseInt(map['N2Dangerous Gas']),
      healthStatus: _parseInt(map['N2Health Status']),
    );
  }

  static int _parseInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is double) return value.toInt();
    return int.tryParse(value.toString()) ?? 0;
  }

  bool get isHealthy => healthStatus == 1;
  bool get isBodyContactActive => bodyContact == 1;
  bool get isGasDetected => dangerousGas == 1;
  bool get isGrazing => grazing == 1;
  bool get isStanding => standing == 1;
  bool get hasLooseEar => looseEar == 1;
  bool get isSensorOrientationOk => sensorOrientation == 1;

  String get activityString {
    switch (imuActivity) {
      case 0:
        return 'Resting';
      case 1:
        return 'Standing';
      case 2:
        return 'Grazing';
      case 3:
        return 'Loose Ear';
      default:
        return 'Unknown';
    }
  }

  String get healthStatusString => isHealthy ? 'Healthy' : 'Alert';
}
