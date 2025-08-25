// To parse this JSON data, do
//
//     final allModel = allModelFromJson(jsonString);

import 'dart:convert';

AllModel allModelFromJson(String str) => AllModel.fromJson(json.decode(str));

String allModelToJson(AllModel data) => json.encode(data.toJson());

class AllModel {
  dynamic status;
  List<AllResult> data;

  AllModel({
    required this.status,
    required this.data,
  });

  AllModel copyWith({
    bool? status,
    List<AllResult>? data,
  }) =>
      AllModel(
        status: status ?? this.status,
        data: data ?? this.data,
      );

  factory AllModel.fromJson(Map<String, dynamic> json) => AllModel(
    status: json["status"],
    data: List<AllResult>.from(json["data"].map((x) => AllResult.fromJson(x))),
  );

  Map<String, dynamic> toJson() => {
    "status": status,
    "data": List<dynamic>.from(data.map((x) => x.toJson())),
  };
}

class AllResult {
  int id;
  String name;
  int st;
  num SM_S;
  num SONI;
  num FR_S;

  AllResult({
    required this.id,
    required this.name,
    required this.st,
    this.SM_S = 0,
    this.SONI = 0,
    this.FR_S = 0,
  });

  AllResult copyWith({
    int? id,
    String? name,
    int? st,
    num? SM_S,
  }) =>
      AllResult(
        id: id ?? this.id,
        name: name ?? this.name,
        st: st ?? this.st,
        SM_S: st ?? this.SM_S,
      );

  factory AllResult.fromJson(Map<String, dynamic> json) => AllResult(
    id: json["ID"]??0,
    name: json["NAME"]??"",
    st: json["ST"]??0,
    SM_S: json["SM_S"]??0,
    SONI: json["SONI"]??0,
    FR_S: json["FR_S"]??0,
  );

  Map<String, dynamic> toJson() => {
    "ID": id,
    "NAME": name,
    "ST": st,
  };
}
