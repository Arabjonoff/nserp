import 'dart:convert';

ChartModel chartModelFromJson(String str) => ChartModel.fromJson(json.decode(str));

String chartModelToJson(ChartModel data) => json.encode(data.toJson());

class ChartModel {
  List<Map<String, dynamic>> data;
  List<Chart> chart;
  num fark;
  num farkS;
  dynamic sm;
  dynamic smS;
  num soni;
  num kagent;
  num kagentIsh;
  num kech;
  num kechS;
  num qarzSoni;
  num qarz;
  num qarzS;
  num qarz1;
  num qarz1S;
  num qarz1Soni;
  num s01Soni;
  num s01Osm;
  num s01OsmS;
  num s01Osoni;
  List<Tochka> tochka1;
  List<Tochka> tochka;

  ChartModel({
    required this.data,
    required this.chart,
    required this.fark,
    required this.farkS,
    required this.sm,
    required this.smS,
    required this.soni,
    required this.kagent,
    required this.kagentIsh,
    required this.kech,
    required this.kechS,
    required this.qarzSoni,
    required this.qarz,
    required this.qarzS,
    required this.qarz1,
    required this.qarz1S,
    required this.qarz1Soni,
    required this.s01Soni,
    required this.s01Osm,
    required this.s01OsmS,
    required this.s01Osoni,
    required this.tochka1,
    required this.tochka,
  });

  ChartModel copyWith({
    List<Map<String, dynamic>>? data,
    List<Chart>? chart,
    num? fark,
    num? farkS,
    dynamic sm,
    dynamic smS,
    num? soni,
    num? kagent,
    num? kagentIsh,
    num? kech,
    num? kechS,
    num? qarzSoni,
    num? qarz,
    num? qarzS,
    num? qarz1,
    num? qarz1S,
    num? qarz1Soni,
    num? s01Soni,
    num? s01Osm,
    num? s01OsmS,
    num? s01Osoni,
    List<Tochka>? tochka1,
    List<Tochka>? tochka,
  }) =>
      ChartModel(
        data: data ?? this.data,
        chart: chart ?? this.chart,
        fark: fark ?? this.fark,
        farkS: farkS ?? this.farkS,
        sm: sm ?? this.sm,
        smS: smS ?? this.smS,
        soni: soni ?? this.soni,
        kagent: kagent ?? this.kagent,
        kagentIsh: kagentIsh ?? this.kagentIsh,
        kech: kech ?? this.kech,
        kechS: kechS ?? this.kechS,
        qarzSoni: qarzSoni ?? this.qarzSoni,
        qarz: qarz ?? this.qarz,
        qarzS: qarzS ?? this.qarzS,
        qarz1: qarz1 ?? this.qarz1,
        qarz1S: qarz1S ?? this.qarz1S,
        qarz1Soni: qarz1Soni ?? this.qarz1Soni,
        s01Soni: s01Soni ?? this.s01Soni,
        s01Osm: s01Osm ?? this.s01Osm,
        s01OsmS: s01OsmS ?? this.s01OsmS,
        s01Osoni: s01Osoni ?? this.s01Osoni,
        tochka1: tochka1 ?? this.tochka1,
        tochka: tochka ?? this.tochka,
      );

  factory ChartModel.fromJson(Map<String, dynamic> json) => ChartModel(
    data: json["data"] ==null?[]:List<Map<String, dynamic>>.from(json["data"].map((x) => Map.from(x).map((k, v) => MapEntry<String, dynamic>(k, v)))),
    chart: List<Chart>.from(json["chart"].map((x) => Chart.fromJson(x))),
    fark: json["FARK"]??0,
    farkS: json["FARK_S"]??0,
    sm: json["SM"]??0,
    smS: json["SM_S"]??0,
    soni: json["SONI"]??0,
    kagent: json["KAGENT"]??0,
    kagentIsh: json["KAGENT_ISH"]??0,
    kech: json["KECH"]??0,
    kechS: json["KECH_S"]??0,
    qarzSoni: json["QARZ_SONI"]??0,
    qarz: json["QARZ"]??0,
    qarzS: json["QARZ_S"]??0,
    qarz1: json["QARZ1"]??0,
    qarz1S: json["QARZ1_S"]??0,
    qarz1Soni: json["QARZ1_SONI"]??0,
    s01Soni: json["S01_SONI"]??0,
    s01Osm: json["S01_OSM"]??0,
    s01OsmS: json["S01_OSM_S"]??0,
    s01Osoni: json["S01_OSONI"]??0,
    tochka1: List<Tochka>.from(json["tochka1"].map((x) => Tochka.fromJson(x))),
    tochka: List<Tochka>.from(json["tochka"].map((x) => Tochka.fromJson(x))),
  );

  Map<String, dynamic> toJson() => {
    "data": List<dynamic>.from(data.map((x) => Map.from(x).map((k, v) => MapEntry<String, dynamic>(k, v)))),
    "chart": List<dynamic>.from(chart.map((x) => x.toJson())),
    "FARK": fark,
    "FARK_S": farkS,
    "SM": sm,
    "SM_S": smS,
    "SONI": soni,
    "KAGENT": kagent,
    "KAGENT_ISH": kagentIsh,
    "KECH": kech,
    "KECH_S": kechS,
    "QARZ_SONI": qarzSoni,
    "QARZ": qarz,
    "QARZ_S": qarzS,
    "QARZ1": qarz1,
    "QARZ1_S": qarz1S,
    "QARZ1_SONI": qarz1Soni,
    "S01_SONI": s01Soni,
    "S01_OSM": s01Osm,
    "S01_OSM_S": s01OsmS,
    "S01_OSONI": s01Osoni,
    "tochka1": List<dynamic>.from(tochka1.map((x) => x.toJson())),
    "tochka": List<dynamic>.from(tochka.map((x) => x.toJson())),
  };
}

class Chart {
  num kNaqd;
  num kVal;
  num kKarta;
  num kBank;

  Chart({
    required this.kNaqd,
    required this.kVal,
    required this.kKarta,
    required this.kBank,
  });

  Chart copyWith({
    num? kNaqd,
    num? kVal,
    num? kKarta,
    num? kBank,
  }) =>
      Chart(
        kNaqd: kNaqd ?? this.kNaqd,
        kVal: kVal ?? this.kVal,
        kKarta: kKarta ?? this.kKarta,
        kBank: kBank ?? this.kBank,
      );

  factory Chart.fromJson(Map<String, dynamic> json) => Chart(
    kNaqd: json["K_NAQD"]??0,
    kVal: json["K_VAL"]??0,
    kKarta: json["K_KARTA"]??0,
    kBank: json["K_BANK"]??0,
  );

  Map<String, dynamic> toJson() => {
    "K_NAQD": kNaqd,
    "K_VAL": kVal,
    "K_KARTA": kKarta,
    "K_BANK": kBank,
  };
}

class Tochka {
  num osK;
  num osKS;

  Tochka({
    required this.osK,
    required this.osKS,
  });

  Tochka copyWith({
    num? osK,
    num? osKS,
  }) =>
      Tochka(
        osK: osK ?? this.osK,
        osKS: osKS ?? this.osKS,
      );

  factory Tochka.fromJson(Map<String, dynamic> json) => Tochka(
    osK: json["OS_K"]??0,
    osKS: json["OS_K_S"]??0,
  );

  Map<String, dynamic> toJson() => {
    "OS_K": osK,
    "OS_K_S": osKS,
  };
}
