// To parse this JSON data, do
//
//     final clientDebtModel = clientDebtModelFromJson(jsonString);

import 'dart:convert';

List<ClientDebtModel> clientDebtModelFromJson(String str) => List<ClientDebtModel>.from(json.decode(str).map((x) => ClientDebtModel.fromJson(x)));

String clientDebtModelToJson(List<ClientDebtModel> data) => json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

class ClientDebtModel {
  int id;
  int tp;
  String idToch;
  num osK;
  num osKS;

  ClientDebtModel({
    required this.id,
    required this.tp,
    required this.idToch,
    required this.osK,
    required this.osKS,
  });

  factory ClientDebtModel.fromJson(Map<String, dynamic> json) => ClientDebtModel(
    id: json["ID"]??0,
    tp: json["TP"]??0,
    idToch: json["ID_TOCH"]??"",
    osK: json["OS_K"]??0,
    osKS: json["OS_K_S"]??0,
  );

  Map<String, dynamic> toJson() => {
    "ID": id,
    "TP": tp,
    "ID_TOCH": idToch,
    "OS_K": osK,
    "OS_K_S": osKS,
};
}
