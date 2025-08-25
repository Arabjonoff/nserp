// To parse this JSON data, do
//
//     final currencyModel = currencyModelFromJson(jsonString);

import 'dart:convert';

CurrencyModel currencyModelFromJson(String str) => CurrencyModel.fromJson(json.decode(str));

String currencyModelToJson(CurrencyModel data) => json.encode(data.toJson());

class CurrencyModel {
  bool status;
  int kurs;
  String tel1;
  String tel2;
  String boss;
  String buh;
  String manzil;
  String ver;
  dynamic sana;
  int st;
  String name;
  int sm;
  int vl;
  String ftSum;
  String ftVal;
  String ftSoni;
  int sms;
  int haridortel;
  int idHar;
  int bot;
  int nFor;
  int n1Mn;
  int n2Mn;
  int n3Mn;
  int n1Mx;
  int n2Mx;
  int n3Mx;
  int kunYop;
  int kunId;

  CurrencyModel({
    required this.status,
    required this.kurs,
    required this.tel1,
    required this.tel2,
    required this.boss,
    required this.buh,
    required this.manzil,
    required this.ver,
    required this.sana,
    required this.st,
    required this.name,
    required this.sm,
    required this.vl,
    required this.ftSum,
    required this.ftVal,
    required this.ftSoni,
    required this.sms,
    required this.haridortel,
    required this.idHar,
    required this.bot,
    required this.nFor,
    required this.n1Mn,
    required this.n2Mn,
    required this.n3Mn,
    required this.n1Mx,
    required this.n2Mx,
    required this.n3Mx,
    required this.kunYop,
    required this.kunId,
  });

  CurrencyModel copyWith({
    bool? status,
    int? kurs,
    String? tel1,
    String? tel2,
    String? boss,
    String? buh,
    String? manzil,
    String? ver,
    dynamic sana,
    int? st,
    String? name,
    int? sm,
    int? vl,
    String? ftSum,
    String? ftVal,
    String? ftSoni,
    int? sms,
    int? haridortel,
    int? idHar,
    int? bot,
    int? nFor,
    int? n1Mn,
    int? n2Mn,
    int? n3Mn,
    int? n1Mx,
    int? n2Mx,
    int? n3Mx,
    int? kunYop,
    int? kunId,
  }) =>
      CurrencyModel(
        status: status ?? this.status,
        kurs: kurs ?? this.kurs,
        tel1: tel1 ?? this.tel1,
        tel2: tel2 ?? this.tel2,
        boss: boss ?? this.boss,
        buh: buh ?? this.buh,
        manzil: manzil ?? this.manzil,
        ver: ver ?? this.ver,
        sana: sana ?? this.sana,
        st: st ?? this.st,
        name: name ?? this.name,
        sm: sm ?? this.sm,
        vl: vl ?? this.vl,
        ftSum: ftSum ?? this.ftSum,
        ftVal: ftVal ?? this.ftVal,
        ftSoni: ftSoni ?? this.ftSoni,
        sms: sms ?? this.sms,
        haridortel: haridortel ?? this.haridortel,
        idHar: idHar ?? this.idHar,
        bot: bot ?? this.bot,
        nFor: nFor ?? this.nFor,
        n1Mn: n1Mn ?? this.n1Mn,
        n2Mn: n2Mn ?? this.n2Mn,
        n3Mn: n3Mn ?? this.n3Mn,
        n1Mx: n1Mx ?? this.n1Mx,
        n2Mx: n2Mx ?? this.n2Mx,
        n3Mx: n3Mx ?? this.n3Mx,
        kunYop: kunYop ?? this.kunYop,
        kunId: kunId ?? this.kunId,
      );

  factory CurrencyModel.fromJson(Map<String, dynamic> json) => CurrencyModel(
    status: json["STATUS"],
    kurs: json["KURS"],
    tel1: json["TEL1"],
    tel2: json["TEL2"],
    boss: json["BOSS"],
    buh: json["BUH"],
    manzil: json["MANZIL"],
    ver: json["VER"],
    sana: json["SANA"],
    st: json["ST"],
    name: json["NAME"],
    sm: json["SM"],
    vl: json["VL"],
    ftSum: json["FT_SUM"],
    ftVal: json["FT_VAL"],
    ftSoni: json["FT_SONI"],
    sms: json["SMS"],
    haridortel: json["HARIDORTEL"],
    idHar: json["ID_HAR"],
    bot: json["BOT"],
    nFor: json["N_FOR"],
    n1Mn: json["N1_MN"],
    n2Mn: json["N2_MN"],
    n3Mn: json["N3_MN"],
    n1Mx: json["N1_MX"],
    n2Mx: json["N2_MX"],
    n3Mx: json["N3_MX"],
    kunYop: json["KUN_YOP"],
    kunId: json["KUN_ID"],
  );

  Map<String, dynamic> toJson() => {
    "STATUS": status,
    "KURS": kurs,
    "TEL1": tel1,
    "TEL2": tel2,
    "BOSS": boss,
    "BUH": buh,
    "MANZIL": manzil,
    "VER": ver,
    "SANA": sana,
    "ST": st,
    "NAME": name,
    "SM": sm,
    "VL": vl,
    "FT_SUM": ftSum,
    "FT_VAL": ftVal,
    "FT_SONI": ftSoni,
    "SMS": sms,
    "HARIDORTEL": haridortel,
    "ID_HAR": idHar,
    "BOT": bot,
    "N_FOR": nFor,
    "N1_MN": n1Mn,
    "N2_MN": n2Mn,
    "N3_MN": n3Mn,
    "N1_MX": n1Mx,
    "N2_MX": n2Mx,
    "N3_MX": n3Mx,
    "KUN_YOP": kunYop,
    "KUN_ID": kunId,
  };
}
