import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

class DataBaseHelper {
  static final DataBaseHelper instance = DataBaseHelper.internal();

  factory DataBaseHelper() => instance;

  static Database? _db;

  DataBaseHelper.internal();

  Future<Database> get db async {
    if (_db != null) {
      return _db!;
    }
    _db = await initDatabase();

    return _db!;
  }

  Future<Database> initDatabase() async {
    var databasePath = await getDatabasesPath();
    String path = p.join(databasePath, 'nadmin.db');
    Database db = await databaseFactory.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: 1,
        onCreate: (db, version) async {
          /// Product Type Base
          await db.execute('''
          CREATE TABLE warehouseType (
            ID INTEGER PRIMARY KEY,
            NAME TEXT,
            ST INTEGER
          )
          ''');

          /// Product Firma Base
          await db.execute('''
          CREATE TABLE warehouseFirma (
            ID INTEGER,
            NAME TEXT,
            ST INTEGER
          )
          ''');

          /// Product Ediz Base
          await db.execute('''
          CREATE TABLE quantity_type (
            ID INTEGER,
            NAME TEXT,
            ST INTEGER
          )
          ''');

          /// Barcode  Base
          await db.execute('''
          CREATE TABLE barcode (
            ID INTEGER,
            NAME TEXT,
            SHTR TEXT,
            ID_SKL2 INTEGER,
            VAQT TEXT
          )
          ''');

          /// Product Base
          await db.execute('''
          CREATE TABLE product (
            ID INTEGER,
            NAME TEXT,
            ID_TIP INTEGER,
            ID_FIRMA INTEGER,
            ID_EDIZ INTEGER,
            PHOTO TEXT,
            VZ REAL,
            MSONI REAL,
            ST INTEGER,
            UPK INTEGER,
            IDX INTEGER,
            SHTR TEXT,
            tipName TEXT,
            firmName TEXT,
            edizName TEXT
          )
          ''');

          /// Client Base
          await db.execute('''
          CREATE TABLE client (
        ID INTEGER PRIMARY KEY,
        NAME TEXT,
        ID_T TEXT,
        IZOH TEXT,
        MANZIL TEXT,
        TEL TEXT,
        TP INTEGER,
        ID_NARH INTEGER,
        ID_FAOL INTEGER,
        ID_KLASS INTEGER,
        ID_AGENT INTEGER,
        ID_HODIMLAR INTEGER,
        NAQD INTEGER,
        PAS TEXT,
        H1 INTEGER,
        H2 INTEGER,
        H3 INTEGER,
        H4 INTEGER,
        H5 INTEGER,
        H6 INTEGER,
        H7 INTEGER,
        LAT TEXT,
        LOT TEXT,
        MULJAL TEXT,
        K_MANZIL TEXT,
        ST INTEGER
          )
          ''');

          /// Agents Base
          await db.execute('''
      CREATE TABLE staff (
        ID INTEGER PRIMARY KEY,
        NAME TEXT,
        FIO TEXT,
        TEL TEXT,
        TIP INTEGER,
        PAS TEXT,
        OKLAD INTEGER,
        OYLIK INTEGER,
        SKL INTEGER,
        ID_SKL INTEGER,
        ST INTEGER,
        SHTR TEXT,
        SMS INTEGER,
        VAQT TEXT
      )
    ''');

          /// Client Debt Base
          await db.execute('''
          CREATE TABLE client_debt (
            ID INTEGER,
            ID_TOCH TEXT,
            TP INTEGER,
            OS_K REAL,
            OS_K_S REAL
          )
          ''');

          /// Client Active Type
          await db.execute('''
          CREATE TABLE clientActivity (
            ID INTEGER,
            NAME TEXT,
            ST INTEGER
          )
          ''');

          /// Client Region Type
          await db.execute('''
          CREATE TABLE clientRegion (
            ID INTEGER,
            NAME TEXT,
            ST INTEGER
          )
          ''');

          /// Expense Type
          await db.execute('''
          CREATE TABLE expense (
            ID INTEGER,
            NAME TEXT,
            ST INTEGER
          )
          ''');

          /// Income Product
          await db.execute('''
      CREATE TABLE incomeProduct (
        ID INTEGER,
        ID_SKL_PR INTEGER,
        ID_SKL_ISH INTEGER,
        ID_SKL_PER INTEGER,
        ID_SKL2 INTEGER,
        NAME TEXT,
        ID_TIP INTEGER,
        ID_FIRMA INTEGER,
        ID_EDIZ INTEGER,
        SONI REAL,
        NARHI REAL,
        NARHI_S REAL,
        SM REAL,
        SM_S REAL,
        SNARHI REAL,
        SNARHI_S REAL,
        SNARHI1 REAL,
        SNARHI1_S REAL,
        SNARHI2 REAL,
        SNARHI2_S REAL,
        TNARHI REAL,
        TNARHI_S REAL,
        TSM REAL,
        TSM_S REAL,
        price REAL,
        SSM REAL,
        SSM_S REAL,
        SHTR TEXT
      )
    ''');
          await db.execute('''
      CREATE TABLE incomeBase (
        ID INTEGER,
        ID_SKL_PR INTEGER,
        ID_SKL_PER INTEGER,
        ID_SKL2 INTEGER,
        NAME TEXT,
        ID_TIP INTEGER,
        ID_FIRMA INTEGER,
        ID_EDIZ INTEGER,
        SONI REAL,
        NARHI REAL,
        NARHI_S REAL,
        SM REAL,
        SM_S REAL,
        SNARHI REAL,
        SNARHI_S REAL,
        SNARHI1 REAL,
        SNARHI1_S REAL,
        SNARHI2 REAL,
        SNARHI2_S REAL,
        TNARHI REAL,
        TNARHI_S REAL,
        TSM REAL,
        TSM_S REAL,
        price REAL,
        SSM REAL,
        SSM_S REAL,
        SHTR TEXT
      )
    ''');

          /// Sklad
          await db.execute('''
      CREATE TABLE warehouse (
        ID INTEGER PRIMARY KEY,
        NAME TEXT,
        ID_SKL2 INTEGER,
        ID_TIP INTEGER,
        ID_FIRMA INTEGER,
        ID_EDIZ INTEGER,
        NARHI REAL,
        NARHI_S REAL,
        SNARHI REAL,
        SNARHI_S REAL,
        SNARHI1 REAL,
        SNARHI1_S REAL,
        SNARHI2 REAL,
        SNARHI2_S REAL,
        KSONI REAL,
        KSM REAL,
        KSM_S REAL,
        PSONI REAL,
        PSM REAL,
        PSM_S REAL,
        RSONI REAL,
        RSM REAL,
        RSM_S REAL,
        HSONI REAL,
        HSM REAL,
        HSM_S REAL,
        VSONI REAL,
        VSM REAL,
        VSM_S REAL,
        VZSONI REAL,
        VZSM REAL,
        VZSM_S REAL,
        PSKSONI REAL,
        PSKSM REAL,
        PSKSM_S REAL,
        RSKSONI REAL,
        RSKSM REAL,
        RSKSM_S REAL,
        OSONI REAL,
        OSM REAL,
        OSM_S REAL,
        OSM_T REAL,
        OSM_T_S REAL,
        KSM_T REAL,
        KSM_T_S REAL,
        YIL TEXT,
        OY TEXT,
        ID_SKL0 INTEGER,
        FOYDA REAL,
        FOYDA_S REAL,
        SONI REAL,
        VZ REAL,
        UPK INTEGER,
        IDX INTEGER,
        PHOTO TEXT
      )
    ''');

          /// Warehouse Sklad List
          await db.execute('''
          CREATE TABLE skladlist (
            ID INTEGER,
            NAME TEXT,
            ST INTEGER
          )
          ''');

          /// Outcome Product

          await db.execute('''
      CREATE TABLE outcomeProduct(
        ID INTEGER,
        ID_SKL_RS INTEGER,
        ID_SKL2 INTEGER,
        NAME TEXT,
        ID_TIP INTEGER,
        ID_FIRMA INTEGER,
        ID_EDIZ INTEGER,
        SONI REAL,
        NARHI REAL,
        NARHI_S REAL,
        SM REAL,
        SM_S REAL,
        SNARHI REAL,
        SNARHI_S REAL,
        SSM REAL,
        SSM_S REAL,
        FR_S REAL,
        FR REAL,
        ST REAL,
        SHTR TEXT,
        VZ TEXT
      )
    ''');
          /// Revision Product
          await db.execute('''
      CREATE TABLE revision(
        "ID" INTEGER,
        "NAME" TEXT,
        "ID_SKL2" INTEGER,
        "SONI" REAL,
        "N_SONI" REAL,
        "F_SONI" REAL,
        "NARHI" REAL,
        "NARHI_S" REAL,
        "SNARHI" REAL,
        "SNARHI_S" REAL,
        "SNARHI1" REAL,
        "SNARHI1_S" REAL,
        "SNARHI2" REAL,
        "SNARHI2_S" REAL
      )
    ''');

          /// Cart List
          await db.execute('''
          CREATE TABLE cart (
            ID INTEGER PRIMARY KEY,
            ID_SKL_RS INTEGER,
            ID_SKL2 INTEGER,
            NAME TEXT,
            ID_TIP INTEGER,
            ID_FIRMA INTEGER,
            ID_EDIZ INTEGER,
            SONI REAL,
            NARHI REAL,
            NARHI_S REAL,
            SM REAL,
            SM_S REAL,
            SNARHI REAL,
            SNARHI_S REAL,
            SSM REAL,
            SSM_S REAL,
            FR_S REAL,
            TNARHI REAL,
            TNARHI_S REAL,
            TSM REAL,
            TSM_S REAL,
            FR REAL,
            SHTR TEXT,
            VZ TEXT
           )
          ''');
          await db.execute('''
    CREATE TABLE clientDebt ( 
      ID INTEGER, 
      ID_USER INTEGER,
      ID_OPER INTEGER,
      NAME TEXT,
      SANA TEXT,
      O_KARZI REAL,
      O_KARZI_S REAL,
      TOVAR REAL,
      TOVAR_S REAL,
      TOVAR_P REAL,
      TOVAR_P_S REAL,
      TULOV REAL,
      TULOV_S REAL,
      TULOV_P REAL,
      TULOV_P_S REAL,
      KAYTDI REAL,
      KAYTDI_S REAL,
      K_KARZI REAL,
      K_KARZI_S REAL,
      SKIDKA REAL,
      SKIDKA_S REAL,
      YIL TEXT,
      OY TEXT,
      ID_TOCH TEXT,
      ID_TOCH0 INTEGER,
      PN INTEGER,
      ID_SKL_PR INTEGER
      )
     ''');
          await db.execute('''
    CREATE TABLE cash ( 
      ID INTEGER PRIMARY KEY, 
      ID_TOCH TEXT,
      SANA TEXT,
      SM REAL,
      SM0 REAL,
      FOIZ REAL,
      NAME TEXT,
      IZOH TEXT,
      ID_HODIMLAR INTEGER,
      TIP INTEGER,
      TP INTEGER,
      PR INTEGER,
      KURS INTEGER,
      ID_AGENT INTEGER,
      ID_SKL_RS INTEGER,
      ID_VALUTA INTEGER,
      ID_SANA INTEGER,
      ID_SKL_PR INTEGER
      )
     ''');
        },
      ),
    );
    return db;
  }

  Future<void> deleteDatabase() async {
    String databasesPath = await getDatabasesPath();
    String path = p.join(databasesPath, 'nadmin');
    return databaseFactory.deleteDatabase(path);
  }
}
