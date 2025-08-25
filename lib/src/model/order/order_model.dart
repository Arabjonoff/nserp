// To parse this JSON data, do
//
//     final orderModel = orderModelFromJson(jsonString);

import 'dart:convert';

OrderModel orderModelFromJson(String str) =>
    OrderModel.fromJson(json.decode(str));


class OrderModel {
  List<OrderResult> data;

  OrderModel({
    required this.data,
  });

  OrderModel copyWith({List<OrderResult>? data,}) => OrderModel(data: data ?? this.data,);

  factory OrderModel.fromJson(Map<String, dynamic> json) => OrderModel(data: json["data"] == null?[]:List<OrderResult>.from(json["data"].map((x) => OrderResult.fromJson(x))),);

}

class OrderResult {
  num id;
  num osK;
  num osKS;
  String name;
  String idT;
  DateTime sana;
  String ndoc;
  String izoh;
  num sm;
  num smS;
  num idHodim;
  num idAgent;
  num pr;
  String yil;
  String oy;
  num idSkl;
  dynamic vaqt;
  num idHaridor;
  num kurs;
  num id_skl_to;
  num tlNaqd;
  num tlVal;
  num tlKarta;
  num tlBank;
  num idFaol;
  num idKlass;
  String staff;
  String idAgentName;
  String clientPhone;
  String clientTarget;
  String clientAddress;
  List<SklRsTov> sklRsTov;
  List<SklVzTov> sklVzTov;
  List<SklPerTov> sklPerTov;

  OrderResult({
    required this.id,
    required this.name,
    required this.idT,
    required this.sana,
    required this.ndoc,
    required this.izoh,
    required this.sm,
    required this.smS,
    required this.idHodim,
    required this.idAgent,
    required this.pr,
    required this.yil,
    required this.oy,
    required this.idSkl,
    required this.vaqt,
    required this.idHaridor,
    required this.kurs,
    required this.tlNaqd,
    required this.tlVal,
    required this.tlKarta,
    required this.tlBank,
    required this.idFaol,
    required this.idKlass,
    required this.sklRsTov,
    required this.sklVzTov,
    required this.sklPerTov,
    this.id_skl_to = 0,
    this.osK = 0,
    this.osKS = 0,
    this.staff = '',
    this.idAgentName = "",
    this.clientPhone = "",
    this.clientTarget = "",
    this.clientAddress = "",
  });

  OrderResult copyWith({
    num? id,
    String? name,
    String? idT,
    DateTime? sana,
    String? ndoc,
    String? izoh,
    num? sm,
    num? smS,
    num? idHodim,
    num? idAgent,
    num? pr,
    String? yil,
    String? oy,
    num? idSkl,
    DateTime? vaqt,
    num? idHaridor,
    num? kurs,
    num? tlNaqd,
    num? tlVal,
    num? tlKarta,
    num? tlBank,
    num? idFaol,
    num? idKlass,
    num? id_skl_to,
    List<SklRsTov>? sklRsTov,
    List<SklVzTov>? sklVzTov,
    List<SklPerTov>? sklPerTov,
  }) =>
      OrderResult(
        id: id ?? this.id,
        name: name ?? this.name,
        idT: idT ?? this.idT,
        sana: sana ?? this.sana,
        ndoc: ndoc ?? this.ndoc,
        izoh: this.izoh,
        sm: sm ?? this.sm,
        smS: this.smS,
        idHodim: idHodim ?? this.idHodim,
        idAgent: idAgent ?? this.idAgent,
        pr: pr ?? this.pr,
        yil: yil ?? this.yil,
        oy: oy ?? this.oy,
        idSkl: idSkl ?? this.idSkl,
        vaqt: vaqt ?? this.vaqt,
        idHaridor: idHaridor ?? this.idHaridor,
        kurs: kurs ?? this.kurs,
        tlNaqd: this.tlNaqd,
        tlVal: this.tlVal,
        tlKarta: this.tlKarta,
        tlBank: this.tlBank,
        idFaol: idFaol ?? this.idFaol,
        idKlass: idKlass ?? this.idKlass,
        sklRsTov: sklRsTov ?? this.sklRsTov,
        sklVzTov: sklVzTov ?? this.sklVzTov,
        sklPerTov: sklPerTov ?? this.sklPerTov,
        id_skl_to: id_skl_to ?? this.id_skl_to,
      );

  factory OrderResult.fromJson(Map<String, dynamic> json) => OrderResult(
    id: json["ID"]??0,
    name: json["NAME"]??"",
    idT: json["ID_T"]??"",
    sana: DateTime.parse(json["SANA"]),
    ndoc: json["NDOC"]??"",
    izoh: json["IZOH"]??"",
    sm: json["SM"]??0,
    smS: json["SM_S"]??0,
    idHodim: json["ID_HODIM"]??0,
    idAgent: json["ID_AGENT"]??0,
    pr: json["PR"]??0,
    yil: json["YIL"]??"",
    oy: json["OY"]??"",
    idSkl: json["ID_SKL"]??0,
    vaqt: DateTime.parse(json["VAQT"]),
    idHaridor: json["ID_HARIDOR"]??0,
    kurs: json["KURS"]??0,
    tlNaqd: json["TL_NAQD"]??0,
    tlVal: json["TL_VAL"]??0,
    tlKarta: json["TL_KARTA"]??0,
    tlBank: json["TL_BANK"]??0,
    idFaol: json["ID_FAOL"]??0,
    idKlass: json["ID_KLASS"]??0,
    id_skl_to: json["ID_SKL_TO"]??0,
    sklRsTov: json["SKL_RS_TOV"] ==null?[]:List<SklRsTov>.from(json["SKL_RS_TOV"].map((x) => SklRsTov.fromJson(x))),
    sklVzTov: json["skl_vz_tov"] ==null?[]:List<SklVzTov>.from(json["skl_vz_tov"].map((x) => SklVzTov.fromJson(x))),
    sklPerTov: json["skl_per_tov"] ==null?[]:List<SklPerTov>.from(json["skl_per_tov"].map((x) => SklPerTov.fromJson(x))),
  );

}

class SklRsTov {
  num id;
  String name;
  num idSkl2;
  num soni;
  num narhi;
  num narhiS;
  num sm;
  num smS;
  num idTip;
  num idFirma;
  num idEdiz;
  num snarhi;
  num snarhiS;
  num ssm;
  num ssmS;
  num fr;
  num frS;
  num vz;
  String shtr;

  SklRsTov({
    required this.id,
    required this.name,
    required this.idSkl2,
    required this.soni,
    required this.narhi,
    required this.narhiS,
    required this.sm,
    required this.smS,
    required this.idTip,
    required this.idFirma,
    required this.idEdiz,
    required this.snarhi,
    required this.snarhiS,
    required this.ssm,
    required this.ssmS,
    required this.fr,
    required this.frS,
    required this.vz,
    required this.shtr,
  });

  SklRsTov copyWith({
    num? id,
    String? name,
    num? idSkl2,
    num? soni,
    num? narhi,
    num? narhiS,
    num? sm,
    num? smS,
    num? idTip,
    num? idFirma,
    num? idEdiz,
    num? snarhi,
    num? snarhiS,
    num? ssm,
    num? ssmS,
    num? fr,
    num? frS,
    num? vz,
    String? shtr,
  }) =>
      SklRsTov(
        id: id ?? this.id,
        name: name ?? this.name,
        idSkl2: idSkl2 ?? this.idSkl2,
        soni: soni ?? this.soni,
        narhi: narhi ?? this.narhi,
        narhiS: this.narhiS,
        sm: sm ?? this.sm,
        smS:  this.smS,
        idTip: idTip ?? this.idTip,
        idFirma: idFirma ?? this.idFirma,
        idEdiz: idEdiz ?? this.idEdiz,
        snarhi:  this.snarhi,
        snarhiS:  this.snarhiS,
        ssm: ssm ?? this.ssm,
        ssmS: ssmS ?? this.ssmS,
        fr: fr ?? this.fr,
        frS: frS ?? this.frS,
        vz: vz ?? this.vz,
        shtr: shtr ?? this.shtr,
      );

  factory SklRsTov.fromJson(Map<String, dynamic> json) => SklRsTov(
    id: json["ID"]??0,
    name: json["NAME"]??"",
    idSkl2: json["ID_SKL2"]??0,
    soni: json["SONI"]??0,
    narhi: json["NARHI"]??0,
    narhiS: json["NARHI_S"]??0,
    sm: json["SM"]??0,
    smS: json["SM_S"]??0,
    idTip: json["ID_TIP"]??0,
    idFirma: json["ID_FIRMA"]??0,
    idEdiz: json["ID_EDIZ"]??0,
    snarhi: json["SNARHI"]??0,
    snarhiS: json["SNARHI_S"]??0,
    ssm: json["SSM"]??0,
    ssmS: json["SSM_S"]??0,
    fr: json["FR"]??0,
    frS: json["FR_S"]??0,
    vz: json["VZ"]??0,
    shtr: json["SHTR"]??"",
  );

  Map<String, dynamic> toJson() => {
    "ID": id,
    "NAME": name,
    "ID_SKL2": idSkl2,
    "SONI": soni,
    "NARHI": narhi,
    "NARHI_S": narhiS,
    "SM": sm,
    "SM_S": smS,
    "ID_TIP": idTip,
    "ID_FIRMA": idFirma,
    "ID_EDIZ": idEdiz,
    "SNARHI": snarhi,
    "SNARHI_S": snarhiS,
    "SSM": ssm,
    "SSM_S": ssmS,
    "FR": fr,
    "FR_S": frS,
    "VZ": vz,
    "SHTR": shtr,
  };
}
class SklVzTov {
  num id;
  String name;
  num idSkl2;
  num soni;
  num narhi;
  num narhiS;
  num sm;
  num smS;
  num idTip;
  num idFirma;
  num idEdiz;
  num snarhi;
  num snarhiS;
  num ssm;
  num ssmS;
  num fr;
  num frS;
  num vz;
  String shtr;

  SklVzTov({
    required this.id,
    required this.name,
    required this.idSkl2,
    required this.soni,
    required this.narhi,
    required this.narhiS,
    required this.sm,
    required this.smS,
    required this.idTip,
    required this.idFirma,
    required this.idEdiz,
    required this.snarhi,
    required this.snarhiS,
    required this.ssm,
    required this.ssmS,
    required this.fr,
    required this.frS,
    required this.vz,
    required this.shtr,
  });

  SklVzTov copyWith({
    num? id,
    String? name,
    num? idSkl2,
    num? soni,
    num? narhi,
    num? narhiS,
    num? sm,
    num? smS,
    num? idTip,
    num? idFirma,
    num? idEdiz,
    num? snarhi,
    num? snarhiS,
    num? ssm,
    num? ssmS,
    num? fr,
    num? frS,
    num? vz,
    String? shtr,
  }) =>
      SklVzTov(
        id: id ?? this.id,
        name: name ?? this.name,
        idSkl2: idSkl2 ?? this.idSkl2,
        soni: soni ?? this.soni,
        narhi: narhi ?? this.narhi,
        narhiS: this.narhiS,
        sm: sm ?? this.sm,
        smS:  this.smS,
        idTip: idTip ?? this.idTip,
        idFirma: idFirma ?? this.idFirma,
        idEdiz: idEdiz ?? this.idEdiz,
        snarhi:  this.snarhi,
        snarhiS:  this.snarhiS,
        ssm: ssm ?? this.ssm,
        ssmS: ssmS ?? this.ssmS,
        fr: fr ?? this.fr,
        frS: frS ?? this.frS,
        vz: vz ?? this.vz,
        shtr: shtr ?? this.shtr,
      );

  factory SklVzTov.fromJson(Map<String, dynamic> json) => SklVzTov(
    id: json["ID"]??0,
    name: json["NAME"]??"",
    idSkl2: json["ID_SKL2"]??0,
    soni: json["SONI"]??0,
    narhi: json["NARHI"]??0,
    narhiS: json["NARHI_S"]??0,
    sm: json["SM"].tonum()??0,
    smS: json["SM_S"]??0,
    idTip: json["ID_TIP"]??0,
    idFirma: json["ID_FIRMA"]??0,
    idEdiz: json["ID_EDIZ"]??0,
    snarhi: json["SNARHI"]??0,
    snarhiS: json["SNARHI_S"]??0,
    ssm: json["SSM"]??0,
    ssmS: json["SSM_S"]??0,
    fr: json["FR"]??0,
    frS: json["FR_S"]??0,
    vz: json["VZ"]??0,
    shtr: json["SHTR"]??"",
  );

  Map<String, dynamic> toJson() => {
    "ID": id,
    "NAME": name,
    "ID_SKL2": idSkl2,
    "SONI": soni,
    "NARHI": narhi,
    "NARHI_S": narhiS,
    "SM": sm,
    "SM_S": smS,
    "ID_TIP": idTip,
    "ID_FIRMA": idFirma,
    "ID_EDIZ": idEdiz,
    "SNARHI": snarhi,
    "SNARHI_S": snarhiS,
    "SSM": ssm,
    "SSM_S": ssmS,
    "FR": fr,
    "FR_S": frS,
    "VZ": vz,
    "SHTR": shtr,
  };
}
class SklPerTov {
  num id;
  String name;
  num idSkl2;
  num soni;
  num narhi;
  num narhiS;
  num sm;
  num smS;
  num idTip;
  num idEdiz;
  num snarhi;
  num snarhiS;
  num ssm;
  num ssmS;
  num tnarhi;
  num tnarhiS;
  dynamic tsm;
  dynamic tsmS;
  String shtr;

  SklPerTov({
    required this.id,
    required this.name,
    required this.idSkl2,
    required this.soni,
    required this.narhi,
    required this.narhiS,
    required this.sm,
    required this.smS,
    required this.idTip,
    required this.idEdiz,
    required this.snarhi,
    required this.snarhiS,
    required this.ssm,
    required this.ssmS,
    required this.tnarhi,
    required this.tnarhiS,
    required this.tsm,
    required this.tsmS,
    required this.shtr,
  });

  SklPerTov copyWith({
    num? id,
    String? name,
    num? idSkl2,
    num? soni,
    num? narhi,
    num? narhiS,
    num? sm,
    num? smS,
    num? idTip,
    num? idEdiz,
    num? snarhi,
    num? snarhiS,
    num? ssm,
    num? ssmS,
    num? tnarhi,
    num? tnarhiS,
    dynamic tsm,
    dynamic tsmS,
    String? shtr,
  }) =>
      SklPerTov(
        id: id ?? this.id,
        name: name ?? this.name,
        idSkl2: idSkl2 ?? this.idSkl2,
        soni: soni ?? this.soni,
        narhi: narhi ?? this.narhi,
        narhiS: narhiS ?? this.narhiS,
        sm: sm ?? this.sm,
        smS: smS ?? this.smS,
        idTip: idTip ?? this.idTip,
        idEdiz: idEdiz ?? this.idEdiz,
        snarhi: snarhi ?? this.snarhi,
        snarhiS: snarhiS ?? this.snarhiS,
        ssm: ssm ?? this.ssm,
        ssmS: ssmS ?? this.ssmS,
        tnarhi: tnarhi ?? this.tnarhi,
        tnarhiS: tnarhiS ?? this.tnarhiS,
        tsm: tsm ?? this.tsm,
        tsmS: tsmS ?? this.tsmS,
        shtr: shtr ?? this.shtr,
      );

  factory SklPerTov.fromJson(Map<String, dynamic> json) =>
      SklPerTov(
        id: json["ID"],
        name: json["NAME"],
        idSkl2: json["ID_SKL2"],
        soni: json["SONI"],
        narhi: json["NARHI"],
        narhiS: json["NARHI_S"],
        sm: json["SM"],
        smS: json["SM_S"],
        idTip: json["ID_TIP"],
        idEdiz: json["ID_EDIZ"],
        snarhi: json["SNARHI"],
        snarhiS: json["SNARHI_S"],
        ssm: json["SSM"],
        ssmS: json["SSM_S"],
        tnarhi: json["TNARHI"],
        tnarhiS: json["TNARHI_S"],
        tsm: json["TSM"],
        tsmS: json["TSM_S"],
        shtr: json["SHTR"],
      );
  Map<String, dynamic> toJson() => {
    "ID": id,
    "NAME": name,
    "ID_SKL2": idSkl2,
    "SONI": soni,
    "NARHI": narhi,
    "NARHI_S": narhiS,
    "SM": sm,
    "SM_S": smS,
    "ID_TIP": idTip,
    "ID_FIRMA": 0,
    "ID_EDIZ": idEdiz,
    "SNARHI": snarhi,
    "SNARHI_S": snarhiS,
    "SSM": ssm,
    "SSM_S": ssmS,
    "FR": 0,
    "FR_S": 0,
    "VZ": 0,
    "SHTR": shtr,
    "TSM": tsm,
    "TSM_S": tsmS,
    "TNARHI": tnarhi,
    "TNARHI_S": tnarhiS,
  };
}
