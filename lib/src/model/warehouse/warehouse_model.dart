
import 'dart:convert';

WarehouseModel warehouseModelFromJson(String str) => WarehouseModel.fromJson(json.decode(str));

String warehouseModelToJson(WarehouseModel data) => json.encode(data.toJson());

class WarehouseModel {
  List<WarehouseResult> data;

  WarehouseModel({
    required this.data,
  });

  factory WarehouseModel.fromJson(Map<String, dynamic> json) => WarehouseModel(
    data: json["data"]==null?[]:List<WarehouseResult>.from(json["data"].map((x) => WarehouseResult.fromJson(x))),
  );

  Map<String, dynamic> toJson() => {
    "data": List<dynamic>.from(data.map((x) => x.toJson())),
  };
}

class WarehouseResult {
  int id;
  String name;
  int idSkl2;
  int idTip;
  int idFirma;
  int idEdiz;
  num narhi;  // Nullable type
  num narhiS; // Nullable type
  num snarhi;
  num snarhiS; // Nullable type
  num snarhi1; // Nullable type
  num snarhi1S; // Nullable type
  num snarhi2;
  num snarhi2S; // Nullable type
  num ksoni; // Nullable type
  num ksm;
  num ksmS; // Nullable type
  num psoni;
  num psm;
  num psmS;
  num rsoni;
  num rsm;
  num rsmS; // Nullable type
  num hsoni;
  num hsm;
  num hsmS;
  num vsoni;
  num vsm;
  num vsmS;
  num vzsoni;
  num vzsm;
  num vzsmS;
  num psksoni;
  num psksm;
  num psksmS;
  num rsksoni;
  num rsksm;
  num rsksmS;
  num osoni; // Nullable type
  num osm;
  num osmS; // Nullable type
  num osmT; // Nullable type
  num osmTS; // Nullable type
  num ksmT;
  num ksmTS;
  String yil;
  String oy;
  int idSkl0;
  num foyda; // Nullable type
  num foydaS;
  num soni;
  num vz; // Nullable type
  num? upk; // Nullable type
  num? idx; // Nullable type
  String photo;
  dynamic sanaSt; // Nullable type
  dynamic md;

  WarehouseResult({
    required this.id,
    required this.name,
    required this.idSkl2,
    required this.idTip,
    required this.idFirma,
    required this.idEdiz,
    required this.narhi,
    required this.narhiS,
    required this.snarhi,
    required this.snarhiS,
    required this.snarhi1,
    required this.snarhi1S,
    required this.snarhi2,
    required this.snarhi2S,
    required this.ksoni,
    required this.ksm,
    required this.ksmS,
    required this.psoni,
    required this.psm,
    required this.psmS,
    required this.rsoni,
    required this.rsm,
    required this.rsmS,
    required this.hsoni,
    required this.hsm,
    required this.hsmS,
    required this.vsoni,
    required this.vsm,
    required this.vsmS,
    required this.vzsoni,
    required this.vzsm,
    required this.vzsmS,
    required this.psksoni,
    required this.psksm,
    required this.psksmS,
    required this.rsksoni,
    required this.rsksm,
    required this.rsksmS,
    required this.osoni,
    required this.osm,
    required this.osmS,
    required this.osmT,
    required this.osmTS,
    required this.ksmT,
    required this.ksmTS,
    required this.yil,
    required this.oy,
    required this.idSkl0,
    required this.foyda,
    required this.foydaS,
    required this.soni,
    required this.vz,
    this.upk,
    this.idx,
    required this.photo,
    this.sanaSt,
    required this.md,
  });

  factory WarehouseResult.fromJson(Map<String, dynamic> json) => WarehouseResult(
    id: json["ID"] ?? 0,
    name: json["NAME"] ?? '',
    idSkl2: json["ID_SKL2"] ?? 0,
    idTip: json["ID_TIP"] ?? 0,
    idFirma: json["ID_FIRMA"] ?? 0,
    idEdiz: json["ID_EDIZ"] ?? 0,
    narhi: json["NARHI"] ?? 0,
    narhiS: json["NARHI_S"] ?? 0,
    snarhi: json["SNARHI"] ?? 0,
    snarhiS: json["SNARHI_S"]?? 0,
    snarhi1: json["SNARHI1"]??0,
    snarhi1S: json["SNARHI1_S"] ?? 0,
    snarhi2: json["SNARHI2"] ?? 0,
    snarhi2S: json["SNARHI2_S"] ?? 0,
    ksoni: json["KSONI"] ?? 0,
    ksm: json["KSM"] ?? 0,
    ksmS: json["KSM_S"] ?? 0,
    psoni: json["PSONI"] ?? 0,
    psm: json["PSM"] ?? 0,
    psmS: json["PSM_S"] ?? 0,
    rsoni: json["RSONI"] ?? 0,
    rsm: json["RSM"] ?? 0,
    rsmS: json["RSM_S"] ?? 0,
    hsoni: json["HSONI"] ?? 0,
    hsm: json["HSM"] ?? 0,
    hsmS: json["HSM_S"] ?? 0,
    vsoni: json["VSONI"] ?? 0,
    vsm: json["VSM"] ?? 0,
    vsmS: json["VSM_S"] ?? 0,
    vzsoni: json["VZSONI"] ?? 0,
    vzsm: json["VZSM"] ?? 0,
    vzsmS: json["VZSM_S"] ?? 0,
    psksoni: json["PSKSONI"] ?? 0,
    psksm: json["PSKSM"] ?? 0,
    psksmS: json["PSKSM_S"] ?? 0,
    rsksoni: json["RSKSONI"] ?? 0,
    rsksm: json["RSKSM"] ?? 0,
    rsksmS: json["RSKSM_S"] ?? 0,
    osoni: json["OSONI"] ?? 0,
    osm: json["OSM"] ?? 0,
    osmS: json["OSM_S"]  ?? 0,
    osmT: json["OSM_T"] ?? 0,
    osmTS: json["OSM_T_S"]?? 0,
    ksmT: json["KSM_T"] ?? 0,
    ksmTS: json["KSM_T_S"] ?? 0,
    yil: json["YIL"] ?? '',
    oy: json["OY"] ?? '',
    idSkl0: json["ID_SKL0"] ?? 0,
    foyda: json["FOYDA"] ?? 0,
    foydaS: json["FOYDA_S"] ?? 0,
    soni: json["SONI"] ?? 0,
    vz: json["VZ"] ?? 0,
    upk: json["UPK"],
    idx: json["IDX"],
    photo: json["PHOTO"] ?? '',
    sanaSt: json["SANA_ST"]?? 0,
    md: json["MD"],
  );

  Map<String, dynamic> toJson() => {
    "ID": id,
    "NAME": name,
    "ID_SKL2": idSkl2,
    "ID_TIP": idTip,
    "ID_FIRMA": idFirma,
    "ID_EDIZ": idEdiz,
    "NARHI": narhi.toInt(),
    "NARHI_S": narhiS,
    "SNARHI": snarhi.toInt(),
    "SNARHI_S": snarhiS,
    "SNARHI1": snarhi1.toInt(),
    "SNARHI1_S": snarhi1S,
    "SNARHI2": snarhi2.toInt(),
    "SNARHI2_S": snarhi2S,
    "KSONI": ksoni,
    "KSM": ksm,
    "KSM_S": ksmS,
    "PSONI": psoni,
    "PSM": psm,
    "PSM_S": psmS,
    "RSONI": rsoni,
    "RSM": rsm,
    "RSM_S": rsmS,
    "HSONI": hsoni,
    "HSM": hsm,
    "HSM_S": hsmS,
    "VSONI": vsoni,
    "VSM": vsm,
    "VSM_S": vsmS,
    "VZSONI": vzsoni,
    "VZSM": vzsm,
    "VZSM_S": vzsmS,
    "PSKSONI": psksoni,
    "PSKSM": psksm,
    "PSKSM_S": psksmS,
    "RSKSONI": rsksoni,
    "RSKSM": rsksm,
    "RSKSM_S": rsksmS,
    "OSONI": osoni,
    "OSM": osm,
    "OSM_S": osmS,
    "OSM_T": osmT,
    "OSM_T_S": osmTS,
    "KSM_T": ksmT,
    "KSM_T_S": ksmTS,
    "YIL": yil,
    "OY": oy,
    "ID_SKL0": idSkl0,
    "FOYDA": foyda,
    "FOYDA_S": foydaS,
    "SONI": soni,
    "VZ": vz,
    "PHOTO": photo,
    "UPK": upk,
    "IDX": idx,
  };
}
