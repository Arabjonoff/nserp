import 'dart:convert';

PrzModel przModelFromJson(String str) => PrzModel.fromJson(json.decode(str));

String przModelToJson(PrzModel data) => json.encode(data.toJson());

class PrzModel {
  List<PrzResult> data;

  PrzModel({
    required this.data,
  });

  factory PrzModel.fromJson(Map<String, dynamic> json) => PrzModel(
    data: List<PrzResult>.from(json["data"].map((x) => PrzResult.fromJson(x))),
  );

  Map<String, dynamic> toJson() => {
    "data": List<dynamic>.from(data.map((x) => x.toJson())),
  };
}

class PrzResult {
  int id;
  DateTime sana;
  String ndoc;
  String izoh;
  num sm;
  num smS;
  int ssm;
  num ssmS;
  dynamic har;
  dynamic harS;
  int idHodim;
  int pr;
  int yil;
  int oy;
  int idSkl;
  DateTime vaqt;
  int idSklHom;
  List<SklIshTov> sklIshTov;
  List<SklIshHom> sklIshHom;

  PrzResult({
    required this.id,
    required this.sana,
    required this.ndoc,
    required this.izoh,
    required this.sm,
    required this.smS,
    required this.ssm,
    required this.ssmS,
    required this.har,
    required this.harS,
    required this.idHodim,
    required this.pr,
    required this.yil,
    required this.oy,
    required this.idSkl,
    required this.vaqt,
    required this.idSklHom,
    required this.sklIshTov,
    required this.sklIshHom,
  });

  factory PrzResult.fromJson(Map<String, dynamic> json) => PrzResult(
    id: json["ID"],
    sana: DateTime.parse(json["SANA"]),
    ndoc: json["NDOC"]??"",
    izoh: json["IZOH"]??"",
    sm: json["SM"]??0,
    smS: json["SM_S"]??0,
    ssm: json["SSM"]??0,
    ssmS: json["SSM_S"]??0,
    har: json["HAR"]??0,
    harS: json["HAR_S"]??0,
    idHodim: json["ID_HODIM"]??0,
    pr: json["PR"]??0,
    yil: json["YIL"]??0,
    oy: json["OY"]??0,
    idSkl: json["ID_SKL"]??0,
    vaqt: DateTime.parse(json["VAQT"]),
    idSklHom: json["ID_SKL_HOM"]??0,
    sklIshTov: json["skl_ish_tov"]==null?<SklIshTov>[]:List<SklIshTov>.from(json["skl_ish_tov"].map((x) => SklIshTov.fromJson(x))),
    sklIshHom: json["skl_ish_hom"]==null?<SklIshHom>[]:List<SklIshHom>.from(json["skl_ish_hom"].map((x) => SklIshHom.fromJson(x))),
  );

  Map<String, dynamic> toJson() => {
    "ID": id,
    "SANA": "${sana.year.toString().padLeft(4, '0')}-${sana.month.toString().padLeft(2, '0')}-${sana.day.toString().padLeft(2, '0')}",
    "NDOC": ndoc,
    "IZOH": izoh,
    "SM": sm,
    "SM_S": smS,
    "SSM": ssm,
    "SSM_S": ssmS,
    "HAR": har,
    "HAR_S": harS,
    "ID_HODIM": idHodim,
    "PR": pr,
    "YIL": yil,
    "OY": oy,
    "ID_SKL": idSkl,
    "VAQT": vaqt.toIso8601String(),
    "ID_SKL_HOM": idSklHom,
    "skl_ish_tov": List<dynamic>.from(sklIshTov.map((x) => x.toJson())),
    "skl_ish_hom": List<dynamic>.from(sklIshHom.map((x) => x.toJson())),
  };
}

class SklIshHom {
  int id;
  String name;
  int idSkl2;
  int idSklTov;
  num soni;
  num nr;
  num narhi;
  num narhiS;
  num sm;
  num smS;

  SklIshHom({
    required this.id,
    required this.name,
    required this.idSkl2,
    required this.idSklTov,
    required this.soni,
    required this.nr,
    required this.narhi,
    required this.narhiS,
    required this.sm,
    required this.smS,
  });

  factory SklIshHom.fromJson(Map<String, dynamic> json) => SklIshHom(
    id: json["ID"]??0,
    name: json["NAME"]??"",
    idSkl2: json["ID_SKL2"]??0,
    idSklTov: json["ID_SKL_TOV"]??0,
    soni: json["SONI"]??0,
    nr: json["NR"]??0,
    narhi: json["NARHI"]??0,
    narhiS: json["NARHI_S"]??0,
    sm: json["SM"]??0,
    smS: json["SM_S"]??0,
  );

  Map<String, dynamic> toJson() => {
    "ID": id,
    "NAME": name,
    "ID_SKL2": idSkl2,
    "ID_SKL_TOV": idSklTov,
    "SONI": soni,
    "NR": nr,
    "NARHI": narhi,
    "NARHI_S": narhiS,
    "SM": sm,
    "SM_S": smS,
  };
}

class SklIshTov {
  int id;
  String name;
  int idSkl2;
  num soni;
  num tnarhi;
  num tnarhiS;
  num tsm;
  num tsmS;
  num snarhi;
  num snarhiS;
  num ssm;
  num ssmS;
  num fr;
  num frS;

  SklIshTov({
    required this.id,
    required this.name,
    required this.idSkl2,
    required this.soni,
    required this.tnarhi,
    required this.tnarhiS,
    required this.tsm,
    required this.tsmS,
    required this.snarhi,
    required this.snarhiS,
    required this.ssm,
    required this.ssmS,
    required this.fr,
    required this.frS,
  });

  factory SklIshTov.fromJson(Map<String, dynamic> json) => SklIshTov(
    id: json["ID"]??0,
    name: json["NAME"]??"",
    idSkl2: json["ID_SKL2"]??0,
    soni: json["SONI"]??0,
    tnarhi: json["TNARHI"]??0,
    tnarhiS: json["TNARHI_S"]??0,
    tsm: json["TSM"]??0,
    tsmS: json["TSM_S"]??0,
    snarhi: json["SNARHI"]??0,
    snarhiS: json["SNARHI_S"]??0,
    ssm: json["SSM"]??0,
    ssmS: json["SSM_S"]??0,
    fr: json["FR"]??0,
    frS: json["FR_S"]??0,
  );

  Map<String, dynamic> toJson() => {
    "ID": id,
    "NAME": name,
    "ID_SKL2": idSkl2,
    "SONI": soni,
    "TNARHI": tnarhi,
    "TNARHI_S": tnarhiS,
    "TSM": tsm,
    "TSM_S": tsmS,
    "SNARHI": snarhi,
    "SNARHI_S": snarhiS,
    "SSM": ssm,
    "SSM_S": ssmS,
    "FR": fr,
    "FR_S": frS,
  };
}
