class ApiEndpoints {
  // 基础 API 路径前缀
  static const String _apiV1 = '/app/api/v1';
  static const String _apiV1Byplatform = '/platform/api/v1';

  // --- 认证与账号相关 ---
  static const String loginByPhone = '$_apiV1/auth/login';
  static const String loginByEmail = '$_apiV1/auth/login/email';
  static const String registerByEmail = '$_apiV1/auth/register/email';
  static const String registerByPhone = '$_apiV1/auth/register';
  static const String resetPassword = '$_apiV1/auth/password/reset/email';
  static const String resetPasswordByPhone = '$_apiV1/auth/password/reset/phone';
  static const String logout = '$_apiV1/auth/logout';
  static const String emailCode = '$_apiV1/auth/verification-codes/email';
  static const String phoneCode = '$_apiV1/auth/verification-codes/phone';
  static const String deleteAccount = '$_apiV1/auth/me/account/delete';

  // --- 用户与家庭相关 ---
  static const String homeList = '$_apiV1/me/homes';
  static String homeInfo(String homeId) => '$_apiV1/homes/$homeId';
  static const String userInfo = '$_apiV1/auth/me';
  static const String uploadAvatar = '$_apiV1/auth/me/avatar';
  static const String countries = '$_apiV1Byplatform/countries';
  static const String feedbacks = '$_apiV1/me/feedbacks';
  static const String feedbackImages = '$_apiV1/me/feedbacks/images';
  static String feedbackDetail(String feedbackId) => '$_apiV1/me/feedbacks/$feedbackId';

  // --- 设备与硬件控制相关 ---
  static const String products = '$_apiV1/products';
  static const String devices = '$_apiV1/me/devices';
  static String deviceProperties(String deviceId) => '$_apiV1/devices/$deviceId/properties';
  static String deviceInvoke(String deviceId) => '$_apiV1/devices/$deviceId/properties/set';
  static String checkFirmware(String deviceId) => '$_apiV1/devices/$deviceId/ota/pending';
  static String upgradeFirmware(String deviceId, String recordId) => '$_apiV1/devices/$deviceId/ota/$recordId/dispatch';
  static String deviceName(String deviceId) => '$_apiV1/devices/$deviceId';
  static String deviceBind(String homeId) => '$_apiV1/homes/$homeId/devices';
  static String deviceUnBind(String homeId, String deviceId) => '$_apiV1/homes/$homeId/devices/$deviceId';
  static String deviceLogs(String deviceId) => '$_apiV1/devices/$deviceId/attr-logs';
  static String deviceLiveVideo(String deviceId) => '$_apiV1/devices/$deviceId/live/publisher-token';

  // --- 设备呼唤录音相关 ---
  /// POST 上传音频文件
  static String deviceAudioFiles(String homeId, String deviceId) =>
      '$_apiV1/homes/$homeId/devices/$deviceId/audios/files';

  /// GET 音频列表 / POST 新增设备音频
  static String deviceAudios(String homeId, String deviceId) => '$_apiV1/homes/$homeId/devices/$deviceId/audios';

  /// PATCH 修改名称 / DELETE 删除设备音频
  static String deviceAudioItem(String homeId, String deviceId, String audioId) =>
      '$_apiV1/homes/$homeId/devices/$deviceId/audios/$audioId';

  /// GET 查询设备音频同步状态
  static String deviceAudioSyncStatus(String homeId, String deviceId, String audioId) =>
      '$_apiV1/homes/$homeId/devices/$deviceId/audios/$audioId/sync-status';

  // --- 设备事件（抓拍图片 / 视频片段） ---
  /// GET 查询家庭下的设备事件列表
  static String homeEventClips(String homeId) => '$_apiV1/homes/$homeId/event-clips';

  /// GET 查询单条设备事件详情（用于过期签名 URL 续期）
  static String eventClipDetail(String clipId) => '$_apiV1/event-clips/$clipId';

  // --- 设备&宠物统计 ---
  static String deviceHealthStats(String homeId, String deviceId) =>
      '$_apiV1/homes/$homeId/devices/$deviceId/health/stats';

  // --- 宠物档案相关 ---
  static String pets(String homeId) => '$_apiV1/homes/$homeId/pets';
  static String petAvatar(String homeId) => '$_apiV1/homes/$homeId/pets/avatar';
  static String addPet(String homeId) => '$_apiV1/homes/$homeId/pets';
  static String updatePetInfo(String homeId, String petId) => '$_apiV1/homes/$homeId/pets/$petId';
  static String deletePet(String homeId, String petId) => '$_apiV1/homes/$homeId/pets/$petId';
  static const String breeds = '$_apiV1/pets/breeds';

  // --- MQTT 动态鉴权与订阅相关 ---
  static const String mqttUri = '$_apiV1Byplatform/bootstrap';
  static const String mqttCredentials = '$_apiV1/me/mqtt/credentials/refresh';
  static String mqttSubscribe(String deviceId) => '$_apiV1/me/mqtt/subscriptions/$deviceId';
  static const String mqttSubscribeSync = '$_apiV1/me/mqtt/subscriptions/sync';
}
