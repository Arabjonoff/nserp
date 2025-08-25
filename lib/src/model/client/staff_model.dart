
import 'dart:convert';

StaffModel staffModelFromJson(String str) => StaffModel.fromJson(json.decode(str));
String staffModelToJson(StaffModel data) => json.encode(data.toJson());
class StaffModel {
  bool status;
  List<StaffResult> data;

  StaffModel({
    required this.status,
    required this.data,
  });

  factory StaffModel.fromJson(Map<String, dynamic> json) => StaffModel(
    status: json["status"],
    data: List<StaffResult>.from(json["data"].map((x) => StaffResult.fromJson(x))),
  );

  Map<String, dynamic> toJson() => {
    "status": status,
    "data": List<dynamic>.from(data.map((x) => x.toJson())),
  };
}

class StaffResult {
  int id;
  String name;
  String fio;
  String tel;
  int tip;
  String pas;
  int oklad;
  int oylik;
  int skl;
  int idSkl;
  int st;
  String? shtr;
  int sms;
  dynamic vaqt;

  StaffResult({
    required this.id,
    required this.name,
    required this.fio,
    required this.tel,
    required this.tip,
    required this.pas,
    required this.oklad,
    required this.oylik,
    required this.skl,
    required this.idSkl,
    required this.st,
    required this.shtr,
    required this.sms,
    required this.vaqt,
  });

  factory StaffResult.fromJson(Map<String, dynamic> json) => StaffResult(
    id: json["ID"]??0,
    name: json["NAME"]??"",
    fio: json["FIO"]??"",
    tel: json["TEL"]??"",
    tip: json["TIP"]??0,
    pas: json["PAS"]??0,
    oklad: json["OKLAD"]??0,
    oylik: json["OYLIK"]??0,
    skl: json["SKL"]??0,
    idSkl: json["ID_SKL"]??0,
    st: json["ST"]??0,
    shtr: json["SHTR"]??"",
    sms: json["SMS"]??0,
    vaqt: DateTime.parse(json["VAQT"]),
  );

  Map<String, dynamic> toJson() => {
    "ID": id,
    "NAME": name,
    "FIO": fio,
    "TEL": tel,
    "TIP": tip,
    "PAS": pas,
    "OKLAD": oklad,
    "OYLIK": oylik,
    "SKL": skl,
    "ID_SKL": idSkl,
    "ST": st,
    "SHTR": shtr,
    "SMS": sms,
    "VAQT": vaqt.toString(),
  };
}
