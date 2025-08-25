import 'dart:convert';

Skl2TarModel2 skl2TarModelFromJson(String str) => Skl2TarModel2.fromJson(json.decode(str));

String skl2TarModelToJson(Skl2TarModel2 data) => json.encode(data.toJson());

class Skl2TarModel2 {
  bool status;
  List<Skl2Result> data;

  Skl2TarModel2({
    required this.status,
    required this.data,
  });

  factory Skl2TarModel2.fromJson(Map<String, dynamic> json) => Skl2TarModel2(
    status: json["status"],
    data: List<Skl2Result>.from(json["data"].map((x) => Skl2Result.fromJson(x))),
  );

  Map<String, dynamic> toJson() => {
    "status": status,
    "data": List<dynamic>.from(data.map((x) => x.toJson())),
  };
}

class Skl2Result {
  int id;
  String name;
  int idTip;
  int idSkl2;
  int idSkl20;
  num soni;
  double nr;

  Skl2Result({
    required this.id,
    required this.name,
    required this.idTip,
    required this.idSkl2,
    required this.idSkl20,
    required this.soni,
    required this.nr,
  });

  factory Skl2Result.fromJson(Map<String, dynamic> json) => Skl2Result(
    id: json["ID"],
    name: json["NAME"],
    idTip: json["ID_TIP"],
    idSkl2: json["ID_SKL2"],
    idSkl20: json["ID_SKL20"],
    soni: json["SONI"],
    nr: json["NR"]?.toDouble(),
  );

  Map<String, dynamic> toJson() => {
    "ID": id,
    "NAME": name,
    "ID_TIP": idTip,
    "ID_SKL2": idSkl2,
    "ID_SKL20": idSkl20,
    "SONI": soni,
    "NR": nr,
  };
}
