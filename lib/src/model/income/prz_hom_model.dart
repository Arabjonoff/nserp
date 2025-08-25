import 'dart:convert';

PrzHomModel przHomModelFromJson(String str) => PrzHomModel.fromJson(json.decode(str));

String przHomModelToJson(PrzHomModel data) => json.encode(data.toJson());

class PrzHomModel {
  List<PrzHomeResult> data;

  PrzHomModel({
    required this.data,
  });

  factory PrzHomModel.fromJson(Map<String, dynamic> json) => PrzHomModel(
    data: List<PrzHomeResult>.from(json["data"].map((x) => PrzHomeResult.fromJson(x))),
  );

  Map<String, dynamic> toJson() => {
    "data": List<dynamic>.from(data.map((x) => x.toJson())),
  };
}

class PrzHomeResult {
  num id;
  String name;
  num idSkl2;
  num idSklTov;
  num soni;
  num nr;
  num narhi;
  num narhiS;
  num sm;
  num smS;

  PrzHomeResult({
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

  factory PrzHomeResult.fromJson(Map<String, dynamic> json) => PrzHomeResult(
    id: json["ID"],
    name: json["NAME"],
    idSkl2: json["ID_SKL2"],
    idSklTov: json["ID_SKL_TOV"],
    soni: json["SONI"],
    nr: json["NR"],
    narhi: json["NARHI"]??10,
    narhiS: json["NARHI_S"]??10,
    sm: json["SM"],
    smS: json["SM_S"],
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
