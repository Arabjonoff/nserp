// To parse this JSON data, do
//
//     final cartModel = cartModelFromJson(jsonString);

import 'dart:convert';

CartModel cartModelFromJson(String str) => CartModel.fromJson(json.decode(str));

String cartModelToJson(CartModel data) => json.encode(data.toJson());

class CartModel {
  int id;
  String name;
  int idSkl2;
  num soni;
  num narhi;
  num narhiS;
  num sm;
  num smS;
  int idTip;
  int idFirma;
  int idEdiz;
  num snarhi;
  num snarhiS;
  num ssm;
  num tsm;
  num tsm_s;
  num tnarhi;
  num tnarhi_s;
  num ssmS;
  num fr;
  num frS;
  dynamic vz;
  String shtr;

  CartModel({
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
     this.tnarhi =0,
     this.tnarhi_s =0,
     this.tsm =0,
     this.tsm_s =0,
  });

  CartModel copyWith({
    int? id,
    String? name,
    int? idSkl2,
    int? soni,
    int? narhi,
    int? narhiS,
    int? sm,
    int? smS,
    int? idTip,
    int? idFirma,
    int? idEdiz,
    int? snarhi,
    int? snarhiS,
    int? ssm,
    int? ssmS,
    int? fr,
    int? frS,
    int? vz,
    String? shtr,
    int? tsm,
    int? tsm_s,
    int? tnarhi,
    int? tnarhi_s,
  }) =>
      CartModel(
        id: id ?? this.id,
        name: name ?? this.name,
        idSkl2: idSkl2 ?? this.idSkl2,
        soni: soni ?? this.soni,
        narhi: narhi ?? this.narhi,
        narhiS: narhiS ?? this.narhiS,
        sm: sm ?? this.sm,
        smS: smS ?? this.smS,
        idTip: idTip ?? this.idTip,
        idFirma: idFirma ?? this.idFirma,
        idEdiz: idEdiz ?? this.idEdiz,
        snarhi: snarhi ?? this.snarhi,
        snarhiS: snarhiS ?? this.snarhiS,
        ssm: ssm ?? this.ssm,
        ssmS: ssmS ?? this.ssmS,
        fr: fr ?? this.fr,
        frS: frS ?? this.frS,
        vz: vz ?? this.vz,
        shtr: shtr ?? this.shtr,
        tnarhi: tnarhi ?? this.tnarhi,
        tnarhi_s: tnarhi_s ?? this.tnarhi_s,
        tsm: tsm ?? this.tsm,
        tsm_s: tsm_s ?? this.tsm_s,
      );


  factory CartModel.fromJson(Map<String, dynamic> json) => CartModel(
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
    tnarhi: json["TNARHI"]??0,
    tnarhi_s: json["TNARHI_S"]??0,
    tsm: json["TSM"]??0,
    tsm_s: json["TSM_S"]??0,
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
    "TNARHI": tnarhi,
    "TNARHI_S": tnarhi_s,
    "TSM": tsm,
    "TSM_S": tsm_s,
  };
}
