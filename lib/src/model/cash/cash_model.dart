// To parse this JSON data, do
//
//     final cashModel = cashModelFromJson(jsonString);

import 'dart:convert';

CashModel cashModelFromJson(String str) => CashModel.fromJson(json.decode(str));

String cashModelToJson(CashModel data) => json.encode(data.toJson());

class CashModel {
  List<CashResult> data;

  CashModel({
    required this.data,
  });

  factory CashModel.fromJson(Map<String, dynamic> json) => CashModel(
    data: json["data"]==null?[]:List<CashResult>.from(json["data"].map((x) => CashResult.fromJson(x))),
  );

  Map<String, dynamic> toJson() => {
    "data": List<dynamic>.from(data.map((x) => x.toJson())),
  };
}

class CashResult {
  num id;
  DateTime sana;
  String yil;
  String oy;
  num pr;
  num klNaqd;
  num klVal;
  num klKarta;
  num klBank;
  num kNaqd;
  num kVal;
  num kKarta;
  num kBank;
  num cNaqd;
  num cVal;
  num cKarta;
  num cBank;
  num hNaqd;
  num hVal;
  num hKarta;
  num hBank;
  num oNaqd;
  num oVal;
  num oKarta;
  num oBank;
  num idChet;
  dynamic act;
  num idHodim;
  List<PaymentResult> tl1;
  List<CostResult> tHar;
  List<dynamic> knv;

  CashResult({
    required this.id,
    required this.sana,
    required this.yil,
    required this.oy,
    required this.pr,
    required this.klNaqd,
    required this.klVal,
    required this.klKarta,
    required this.klBank,
    required this.kNaqd,
    required this.kVal,
    required this.kKarta,
    required this.kBank,
    required this.cNaqd,
    required this.cVal,
    required this.cKarta,
    required this.cBank,
    required this.hNaqd,
    required this.hVal,
    required this.hKarta,
    required this.hBank,
    required this.oNaqd,
    required this.oVal,
    required this.oKarta,
    required this.oBank,
    required this.idChet,
    required this.act,
    required this.idHodim,
    required this.tl1,
    required this.tHar,
    required this.knv,
  });

  factory CashResult.fromJson(Map<String, dynamic> json) => CashResult(
    id: json["ID"]??0,
    sana: DateTime.parse(json["SANA"]),
    yil: json["YIL"],
    oy: json["OY"],
    pr: json["PR"],
    klNaqd: json["KL_NAQD"]??0,
    klVal: json["KL_VAL"]??0,
    klKarta: json["KL_KARTA"]??0,
    klBank: json["KL_BANK"]??0,
    kNaqd: json["K_NAQD"]??0,
    kVal: json["K_VAL"]??0,
    kKarta: json["K_KARTA"]??0,
    kBank: json["K_BANK"]??0,
    cNaqd: json["C_NAQD"]??0,
    cVal: json["C_VAL"]??0,
    cKarta: json["C_KARTA"]??0,
    cBank: json["C_BANK"]??0,
    hNaqd: json["H_NAQD"]??0,
    hVal: json["H_VAL"]??0,
    hKarta: json["H_KARTA"]??0,
    hBank: json["H_BANK"]??0,
    oNaqd: json["O_NAQD"]??0,
    oVal: json["O_VAL"]??0,
    oKarta: json["O_KARTA"]??0,
    oBank: json["O_BANK"]??0,
    idChet: json["ID_CHET"]??0,
    act: json["ACT"],
    idHodim: json["ID_HODIM"]??0,
    tl1: List<PaymentResult>.from(json["TL1"].map((x) => PaymentResult.fromJson(x))),
    tHar: List<CostResult>.from(json["T_HAR"].map((x) => CostResult.fromJson(x))),
    knv: List<dynamic>.from(json["KNV"].map((x) => x)),
  );

  Map<String, dynamic> toJson() => {
    "ID": id,
    "SANA": "${sana.year.toString().padLeft(4, '0')}-${sana.month.toString().padLeft(2, '0')}-${sana.day.toString().padLeft(2, '0')}",
    "YIL": yil,
    "OY": oy,
    "PR": pr,
    "KL_NAQD": klNaqd,
    "KL_VAL": klVal,
    "KL_KARTA": klKarta,
    "KL_BANK": klBank,
    "K_NAQD": kNaqd,
    "K_VAL": kVal,
    "K_KARTA": kKarta,
    "K_BANK": kBank,
    "C_NAQD": cNaqd,
    "C_VAL": cVal,
    "C_KARTA": cKarta,
    "C_BANK": cBank,
    "H_NAQD": hNaqd,
    "H_VAL": hVal,
    "H_KARTA": hKarta,
    "H_BANK": hBank,
    "O_NAQD": oNaqd,
    "O_VAL": oVal,
    "O_KARTA": oKarta,
    "O_BANK": oBank,
    "ID_CHET": idChet,
    "ACT": act,
    "ID_HODIM": idHodim,
    "TL1": List<dynamic>.from(tl1.map((x) => x.toJson())),
    "T_HAR": List<dynamic>.from(tHar.map((x) => x.toJson())),
    "KNV": List<dynamic>.from(knv.map((x) => x)),
  };
}

class CostResult {
  num id;
  num idAgent;
  num idNima;
  num sm;
  String yil;
  String oy;
  DateTime sana;
  String izoh;
  num idSana;
  dynamic idSklPr;
  dynamic idSklPer;
  num idChet;
  num idValuta;
  String agent;
  String name;

  CostResult({
    required this.id,
    required this.idAgent,
    required this.idNima,
    required this.sm,
    required this.yil,
    required this.oy,
    required this.sana,
    required this.izoh,
    required this.idSana,
    required this.idSklPr,
    required this.idSklPer,
    required this.idChet,
    required this.idValuta,
     this.agent = '',
     this.name = '',
  });

  factory CostResult.fromJson(Map<String, dynamic> json) => CostResult(
    id: json["ID"]??0,
    idAgent: json["ID_AGENT"]??0,
    idNima: json["ID_NIMA"]??0,
    sm: json["SM"]??0,
    yil: json["YIL"]??"",
    oy: json["OY"]??"",
    sana: DateTime.parse(json["SANA"]),
    izoh: json["IZOH"]??"",
    idSana: json["ID_SANA"]??0,
    idSklPr: json["ID_SKL_PR"]??0,
    idSklPer: json["ID_SKL_PER"]??0,
    idChet: json["ID_CHET"]??0,
    idValuta: json["ID_VALUTA"]??0,
  );

  Map<String, dynamic> toJson() => {
    "ID": id,
    "ID_AGENT": idAgent,
    "ID_NIMA": idNima,
    "SM": sm,
    "YIL": yil,
    "OY": oy,
    "SANA": "${sana.year.toString().padLeft(4, '0')}-${sana.month.toString().padLeft(2, '0')}-${sana.day.toString().padLeft(2, '0')}",
    "IZOH": izoh,
    "ID_SANA": idSana,
    "ID_SKL_PR": idSklPr,
    "ID_SKL_PER": idSklPer,
    "ID_CHET": idChet,
    "ID_VALUTA": idValuta,
  };
}

class PaymentResult {
  int id;
  dynamic sana;
  String idToch;
  String name;
  num sm;
  num tp;
  num foiz;
  num sm0;
  num idHodimlar;
  num tip;
  num pr;
  num kurs;
  num idAgent;
  num idSklRs;
  num idSklPr;
  num idValuta;
  String izoh;
  num idSana;
  String agent;

  PaymentResult({
    required this.id,
    required this.sana,
    required this.idToch,
    required this.name,
    required this.sm,
    required this.tp,
    required this.foiz,
    required this.sm0,
    required this.idHodimlar,
    required this.tip,
    required this.pr,
    required this.kurs,
    required this.idAgent,
    required this.idSklRs,
    required this.idSklPr,
    required this.idValuta,
    required this.izoh,
    required this.idSana,
    this.agent = "",
  });

  factory PaymentResult.fromJson(Map<String, dynamic> json) => PaymentResult(
    id: json["ID"]??0,
    sana: DateTime.parse(json["SANA"]),
    idToch: json["ID_TOCH"]??"",
    name: json["NAME"]??"",
    sm: json["SM"]??0,
    tp: json["TP"]??0,
    foiz: json["FOIZ"],
    sm0: json["SM0"]??0,
    idHodimlar: json["ID_HODIMLAR"]??0,
    tip: json["TIP"]??0,
    pr: json["PR"]??0,
    kurs: json["KURS"]??0,
    idAgent: json["ID_AGENT"]??0,
    idSklRs: json["ID_SKL_RS"]??0,
    idSklPr: json["ID_SKL_PR"]??0,
    idValuta: json["ID_VALUTA"]??0,
    izoh: json["IZOH"]??"",
    idSana: json["ID_SANA"]??0,
  );

  Map<String, dynamic> toJson() => {
    "ID": id,
    "SANA": sana.toString(),
    "ID_TOCH": idToch,
    "NAME": name,
    "SM": sm,
    "TP": tp,
    "FOIZ": foiz,
    "SM0": sm0,
    "ID_HODIMLAR": idHodimlar,
    "TIP": tip,
    "PR": pr,
    "KURS": kurs,
    "ID_AGENT": idAgent,
    "ID_SKL_RS": idSklRs,
    "ID_SKL_PR": idSklPr,
    "ID_VALUTA": idValuta,
    "IZOH": izoh,
    "ID_SANA": idSana,
  };
}
