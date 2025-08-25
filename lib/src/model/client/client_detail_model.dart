import 'dart:convert';

List<ClientDetailModel> clientDetailModelFromJson(String str) => List<ClientDetailModel>.from(json.decode(str).map((x) => ClientDetailModel.fromJson(x)));

class ClientDetailModel {
  int id;
  int idUser;
  int idOper;
  String name;
  DateTime sana;
  num oKarzi;
  num oKarziS;
  num tovar;
  num tovarS;
  num tovarP;
  num tovarPS;
  num tulov;
  num tulovS;
  num tulovP;
  num tulovPS;
  num kaytdi;
  num kaytdiS;
  num kKarzi;
  num kKarziS;
  num skidka;
  num skidkaS;
  String yil;
  String oy;
  String idToch;
  int idToch0;
  int pn;
  int idSklPr;

  ClientDetailModel({
    required this.id,
    required this.idUser,
    required this.idOper,
    required this.name,
    required this.sana,
    required this.oKarzi,
    required this.oKarziS,
    required this.tovar,
    required this.tovarS,
    required this.tovarP,
    required this.tovarPS,
    required this.tulov,
    required this.tulovS,
    required this.tulovP,
    required this.tulovPS,
    required this.kaytdi,
    required this.kaytdiS,
    required this.kKarzi,
    required this.kKarziS,
    required this.skidka,
    required this.skidkaS,
    required this.yil,
    required this.oy,
    required this.idToch,
    required this.idToch0,
    required this.pn,
    required this.idSklPr,
  });

  factory ClientDetailModel.fromJson(Map<String, dynamic> json) => ClientDetailModel(
    id: json["ID"]??0,
    idUser: json["ID_USER"]??0,
    idOper: json["ID_OPER"]??0,
    name: json["NAME"]??"",
    sana: DateTime.parse(json["SANA"]),
    oKarzi: json["O_KARZI"]??0,
    oKarziS: json["O_KARZI_S"]??0,
    tovar: json["TOVAR"]??0,
    tovarS: json["TOVAR_S"]??0,
    tovarP: json["TOVAR_P"]??0,
    tovarPS: json["TOVAR_P_S"]??0,
    tulov: json["TULOV"]??0,
    tulovS: json["TULOV_S"]??0,
    tulovP: json["TULOV_P"]??0,
    tulovPS: json["TULOV_P_S"]??0,
    kaytdi: json["KAYTDI"]??0,
    kaytdiS: json["KAYTDI_S"]??0,
    kKarzi: json["K_KARZI"]??0,
    kKarziS: json["K_KARZI_S"]??0,
    skidka: json["SKIDKA"]??0,
    skidkaS: json["SKIDKA_S"]??0,
    yil: json["YIL"]??"",
    oy: json["OY"]??"",
    idToch: json["ID_TOCH"]??"",
    idToch0: json["ID_TOCH0"]??"",
    pn: json["PN"]??0,
    idSklPr: json["ID_SKL_PR"]??0,
  );
}
