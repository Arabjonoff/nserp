
import 'dart:convert';
ProductModel productModelFromJson(String str) => ProductModel.fromJson(json.decode(str));

String productModelToJson(ProductModel data) => json.encode(data.toJson());

class ProductModel {
  bool status;
  List<ProductResult> data;

  ProductModel({
    required this.status,
    required this.data,
  });

  ProductModel copyWith({
    bool? status,
    List<ProductResult>? data,
  }) =>
      ProductModel(
        status: status ?? this.status,
        data: data ?? this.data,
      );

  factory ProductModel.fromJson(Map<String, dynamic> json) => ProductModel(
    status: json["status"],
    data: List<ProductResult>.from(json["data"].map((x) => ProductResult.fromJson(x))),
  );

  Map<String, dynamic> toJson() => {
    "status": status,
    "data": List<dynamic>.from(data.map((x) => x.toJson())),
  };
}

class ProductResult {
  int id;
  int pr;
  String name;
  int idTip;
  String tipName;
  int idFirma;
  String firmaName;
  int idEdiz;
  String edizName;
  String photo;
  String? shtr;
  double vz;
  num msoni;
  int st;
  num upk;
  num idx;
  num narhi;
  num narhiS;
  num snarhi;
  num snarhiS;
  num snarhi1;
  num snarhiS1;
  num snarhi2;
  num snarhiS2;

  ProductResult({
    required this.id,
    required this.name,
     this.pr=0,
    required this.idTip,
    required this.idFirma,
    required this.idEdiz,
    required this.photo,
    required this.vz,
    required this.msoni,
    required this.st,
    this.upk = 0,
    this.idx = 0,
    this.tipName = '',
    this.firmaName = '',
    this.edizName = '',
    this.shtr = '',
    this.narhi = 0,
    this.narhiS= 0,
    this.snarhi= 0,
    this.snarhiS = 0,
    this.snarhi1 = 0,
    this.snarhiS1 = 0,
    this.snarhi2 = 0,
    this.snarhiS2= 0,
  });

  factory ProductResult.fromJson(Map<String, dynamic> json) => ProductResult(
    id: json["ID"]??0,
    name: json["NAME"]??"",
    idTip: json["ID_TIP"]??0,
    idFirma: json["ID_FIRMA"]??0,
    idEdiz: json["ID_EDIZ"]??0,
    photo: json["PHOTO"]??"",
    vz: json["VZ"]?.toDouble(),
    msoni: json["MSONI"]??0,
    st: json["ST"]??0,
    upk: json["UPK"]??0,
    idx: json["IDX"]??0,
    pr: json["PRZ"]??0,
  );

  Map<String, dynamic> toJson() => {
    "ID": id,
    "NAME": name,
    "ID_TIP": idTip,
    "ID_FIRMA": idFirma,
    "ID_EDIZ": idEdiz,
    "PHOTO": photo,
    "VZ": pr,
    "MSONI": msoni,
    "ST": st,
    "UPK": upk,
    "IDX": idx,
    "edizName": edizName,
    "firmName": firmaName,
    "tipName": tipName,
    "SHTR": shtr,
  };
}
