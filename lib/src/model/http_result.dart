class HttpResult {
  int code;
  bool isSuccess;
  dynamic result;

  HttpResult({
    required this.code,
    required this.isSuccess,
    required this.result,
  });
}
