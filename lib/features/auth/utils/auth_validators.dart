/// 认证模块通用账号格式校验器（统一登录、注册、找回密码的手机与邮箱正则）
class AuthValidators {
  AuthValidators._();

  /// 手机号格式校验（5-15 位纯数字，兼容多国家地区号段）
  static final RegExp phoneRegExp = RegExp(r'^\d{5,15}$');

  /// 邮箱格式校验
  static final RegExp emailRegExp = RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$');

  /// 校验是否为合法手机号
  static bool isValidPhone(String value) => phoneRegExp.hasMatch(value.trim());

  /// 校验是否为合法邮箱
  static bool isValidEmail(String value) => emailRegExp.hasMatch(value.trim());

  /// 按当前输入模式（手机 / 邮箱）校验账号格式
  static bool isValidAccount(String value, {required bool isPhoneMode}) {
    return isPhoneMode ? isValidPhone(value) : isValidEmail(value);
  }
}
