import 'package:nserp/src/api/api_provider.dart';
import 'package:nserp/src/database/cart_db/cart_db.dart';
import 'package:nserp/src/database/cash_db/cash_db.dart';
import 'package:nserp/src/database/client_db/client_db.dart';
import 'package:nserp/src/database/income/income_base.dart';
import 'package:nserp/src/database/incomebase/income_base.dart';
import 'package:nserp/src/database/product/product_base.dart';
import 'package:nserp/src/database/product/product_type.dart';
import 'package:nserp/src/database/revision/revision_db.dart';
import 'package:nserp/src/database/warehouse_db/warehouse_db.dart';
import 'package:nserp/src/model/all_model.dart';
import 'package:nserp/src/model/barcode/barcode_model.dart';
import 'package:nserp/src/model/cart/cart_model.dart';
import 'package:nserp/src/model/cash/cash_model.dart';
import 'package:nserp/src/model/client/client_debt_model.dart';
import 'package:nserp/src/model/client/client_modal.dart';
import 'package:nserp/src/model/client/staff_model.dart';
import 'package:nserp/src/model/http_result.dart';
import 'package:nserp/src/model/incomeproductmodel/income_model.dart';
// import 'package:nserp/src/model/income/income_model.dart';
import 'package:nserp/src/model/product/product_model.dart';
import 'package:nserp/src/model/revision/revision_model.dart';
import 'package:nserp/src/model/warehouse/warehouse_model.dart';

import '../model/income/income_model.dart';

class Repository {
  final ApiProvider _provider = ApiProvider();
  final ProductBase _productBase = ProductBase();
  final ProductTypeBase _productTypeBase = ProductTypeBase();
  final ClientDB _clientDB = ClientDB();
  final CashDataBaseHelper _cashDataBaseHelper = CashDataBaseHelper();
  final WarehouseBaseHelper _warehouseBaseHelper = WarehouseBaseHelper();
  final CardDataBaseHelper _cardDataBaseHelper = CardDataBaseHelper();
  final IncomeBase _incomeProductBase = IncomeBase();
  final RevisionDataBase _revisionDataBase = RevisionDataBase();
  final IncomeBasePoduct _incomeBase = IncomeBasePoduct();






  /// WareHouse DataBase
  Future<int> saveWarehouseBase(WarehouseResult data) async => await _warehouseBaseHelper.saveWarehouse(data);
  Future<int> updateWarehouseBase(WarehouseResult data) async => await _warehouseBaseHelper.updateWarehouse(data);
  Future<List<WarehouseResult>> getWarehouseBase(obj) async => await _warehouseBaseHelper.getWarehouse(obj);
  Future<void> clearWarehouseBase() async => await _warehouseBaseHelper.clearWarehouse();
  Future<int> saveWareHouseTypeBase(AllResult data) async => await _warehouseBaseHelper.saveWareHouseType(data);
  Future<int> saveWareHouseFirmaBase(AllResult data) async => await _warehouseBaseHelper.saveWareHouseFirma(data);
  Future<List<AllResult>> getWareHouseTypeBase() async => await _warehouseBaseHelper.getWareHouseType();
  Future<List<AllResult>> getWareHouseFirmaBase() async => await _warehouseBaseHelper.getWareHouseFirma();


  /// Client DataBase
  Future<int> saveClientBase(ClientResult data) async => await _clientDB.saveClient(data);
  Future<int> updateClientBase(ClientResult data) async => await _clientDB.updateClient(data);
  Future<int> saveClientRegionBase(AllResult data) async => await _clientDB.saveClientRegion(data);
  Future<int> saveClientActivityBase(AllResult data) async => await _clientDB.saveClientActivity(data);
  Future<List<ClientResult>> getClientBase(obj) async => await _clientDB.getClient(obj);
  Future<List<AllResult>> getClientActivityBase() async => await _clientDB.getClientActivity();
  Future<List<AllResult>> getClientRegionBase() async => await _clientDB.getClientRegion();
  Future<void> clearClientBase() async => await _clientDB.clearClient();
  Future<int> deleteClientBase(id) async => await _clientDB.deleteClient(id);
  Future<int> saveStaffBase(StaffResult data) async => await _clientDB.saveStaff(data);
  Future<List<StaffResult>> getStaffBase() async => await _clientDB.getStaff();
  Future<int> saveDebtBase(ClientDebtModel item) async => await _clientDB.saveDebt(item);
  Future<List<ClientDebtModel>> getDebtBase() async => await _clientDB.getDebt();
  Future<void> clearDebtClient() async => await _clientDB.clearDebtClient();
  Future<void> clearActivityBase() async => await _clientDB.clearActivity();
  Future<void> clearRegionBase() async => await _clientDB.clearRegion();
  Future<void> clearStaffBase() async => await _clientDB.clearStaff();


  /// Cash DataBase
  Future<int> saveCashBase(PaymentResult data) async => await _cashDataBaseHelper.saveCash(data);
  Future<List<PaymentResult>> getCashBase(obj) async => await _cashDataBaseHelper.getCash(obj);
  Future<void> deleteCashBase(id) async => await _cashDataBaseHelper.deleteCash(id);
  Future<int> updateCashBase(id) async => await _cashDataBaseHelper.updateCash(id);
  Future<void> clearCashBase() async => await _cashDataBaseHelper.clearCash();

  /// Expense Database
  Future<int> saveExpenseBase(AllResult data) async => await _cashDataBaseHelper.saveExpense(data);
  Future<List<AllResult>> getExpenseTypeBase() async => await _cashDataBaseHelper.getExpenseType();
  Future<void> clearExpenseBase() async => await _cashDataBaseHelper.clearExpense();

  /// Product Type save get delete base
  Future<int> saveProductTypeBase(item)  async => await  _productTypeBase.saveProductType(item);
  Future<List<AllResult>> getProductTypeBase()  async => await  _productTypeBase.getProductType();
  Future<void> clearProductTypeBase()  async => await  _productTypeBase.clearProductType();

  /// Quantity save get delete base
  Future<int> saveQuantityTypeBase(item)  async => await  _productTypeBase.saveQuantityType(item);
  Future<List<AllResult>> getQuantityTypBase() => _productTypeBase.getQuantityType();
  Future<void> clearQuantityTypeBase()  async => await  _productTypeBase.clearQuantityType();

  /// Firm type save get delete base
  Future<int> saveFirmaTypeBase(item) async => await _productTypeBase.saveFirmaType(item);
  Future<List<AllResult>> getFirmaTypeBase() => _productTypeBase.getFirmaType();
  Future<void> clearFirmaTypeBase() => _productTypeBase.clearFirmaType();

  /// Barcode save get delete base
  Future<int>saveBarcodeBase(item)  async => await  _productTypeBase.saveBarcode(item);
  Future<int>updateBarcodeBase(item)  async => await  _productTypeBase.updateBarcode(item);
  Future<List<BarcodeResult>>getBarcodeBase()  async => await  _productTypeBase.getBarcode();
  Future<void>clearBarcodeBase()  async => await  _productTypeBase.clearBarcode();

  /// Product save get delete base
  Future<int> deleteProductBase(ProductResult item)async => _productBase.deleteProduct(item);
  Future<int> saveProductBase(ProductResult item)async => _productBase.saveProduct(item);
  Future<List<ProductResult>> getProductBase(String obj)async => _productBase.getProduct(obj);
  Future<List<ProductResult>> productFilter(idTip,)async => _productBase.productFilter(idTip: idTip);
  Future<List<ProductResult>> productFilterFirmaBase(idFirma,)async => _productBase.productFilterFirma(idFirma: idFirma);
  Future<List<ProductResult>> productFilterEdizBase(idEdiz,)async => _productBase.productFilterEdiz(idEdiz: idEdiz);
  Future<int> updateProductBase(id)async => _productBase.updateProduct(id);
  Future<void> clearProductBase()async => _productBase.clearProduct();

  /// Product API
  Future<HttpResult> saveProduct(data) async => _provider.postProduct(data);
  Future<HttpResult> postImage(data,idSkl) async => _provider.postImage(data,idSkl);
  Future<HttpResult> updateProduct(data) async => _provider.updateProduct(data);
  Future<HttpResult> deleteProduct(name,id) async => _provider.deleteProduct(name,id);
  Future<HttpResult> getProduct() async => _provider.getProduct();

  /// Quantity Type API
  Future<HttpResult> getQuantityType() async => _provider.getQuantityType();
  Future<HttpResult> postQuantityType(name) async => _provider.postQuantityType(name);
  Future<HttpResult> deleteQuantityType(name,id) async => _provider.deleteQuantityType(name,id);

  /// Barcode API
  Future<HttpResult> getBarcodeDetail(id) async => _provider.getBarcodeDetail(id);
  Future<HttpResult> getWarehouseBarcode()async => await _provider.getWarehouseBarcode();
  Future<HttpResult> postBarcode(name,barcode,idSkl2) async => _provider.postBarcode(name,barcode,idSkl2);
  Future<HttpResult> deleteBarcode(name,id) async => _provider.deleteBarcode(name,id);

  /// Product Frima API
  Future<HttpResult> getFirmaType() async => _provider.getFirmaType();
  Future<HttpResult> postFirmaType(name) async => _provider.postFirmaType(name);
  Future<HttpResult> deleteFirmaType(name,id) async => _provider.deleteFirmaType(name,id);

  /// Product Type API
  Future<HttpResult> postProductType(name) async => _provider.postProductType(name);
  Future<HttpResult> deleteProductType(name,id) async => _provider.deleteProductType(name,id);
  Future<HttpResult> getProductType() async => _provider.getProductType();

  /// Income API
  Future<HttpResult> getIncome(year,month,idSkl) async => _provider.getIncome(year,month,idSkl);
  Future<HttpResult> addIncome(data) async => _provider.addIncome(data);
  Future<HttpResult> updateIncome(data) async => _provider.updateIncome(data);
  Future<HttpResult> deleteIncome(id) async => _provider.deleteIncome(id);
  Future<HttpResult> deleteIncomeSklPr(id,idSklPr,idSkl2) async => _provider.deleteIncomeSklPr(id,idSklPr,idSkl2);
  Future<HttpResult> addIncomeSklPr(id) async => _provider.addIncomeSklPr(id);
  Future<HttpResult> updateIncomeSklPr(data) async => _provider.updateIncomeSklPr(data);

  /// Income Product base
  Future<int> saveIncomeProductBase(item) => _incomeProductBase.saveIncome(item);
  Future<List<IncomeAddModel>> getIncomeProductBase() => _incomeProductBase.getIncome();
  Future<int> updateIncomeProductBase(item) => _incomeProductBase.updateIncome(item);
  Future<int> deleteIncomeProduct(item) => _incomeProductBase.deleteIncome(item);
  Future<void>clearIncomeProductBase() => _incomeProductBase.clearIncome();




  Future<int> saveIncomeProductBaseProduct(item) => _incomeBase.saveIncome(item);
  Future<List<IncomeAddModelProduct>> getIncomeProductBaseProduct() => _incomeBase.getIncome();
  Future<int> updateIncomeProductBaseProduct(item) => _incomeBase.updateIncome(item);
  Future<int> deleteIncomeProductProduct(item) => _incomeBase.deleteIncome(item);
  Future<void>clearIncomeProductBaseProduct() => _incomeBase.clearIncome();

  /// Revision Base
  Future<int> saveRevisionBase(item) => _revisionDataBase.saveRevision(item);
  Future<List<SklRevTov>> getRevisionBase() => _revisionDataBase.getRevision();
  Future<int> updateRevisionBase(item) => _revisionDataBase.updateRevision(item);
  Future<int> deleteRevisionBase(item) => _revisionDataBase.deleteRevision(item);
  Future<void>clearRevisionBase() => _revisionDataBase.clearRevision();



  /// Client Repository Bloc
  Future<HttpResult> getClient() async => await _provider.getClient();
  Future<HttpResult> addClient(item) async => await _provider.addClient(item);
  Future<HttpResult> updateClient(Map item) async => await _provider.updateClient(item);
  Future<HttpResult> deleteClient(id,idT,name) async => await _provider.deleteClient(id,idT,name);
  Future<HttpResult> getClientActivity() async => await _provider.getClientActivity();
  Future<HttpResult> getClientRegion() async => await _provider.getClientClass();
  Future<HttpResult> getStaff() async => await _provider.getStaff();
  Future<HttpResult> updateStaff(data) async => await _provider.updateStaff(data);
  Future<HttpResult> getClientDebt() async => await _provider.getClientDebt();
  Future<HttpResult> clientDetail(year,month,idT)async => await _provider.clientDetail(year,month,idT);
  Future<HttpResult> getSkl2(idT,startDate,endDate,idSkl)async => await _provider.getSkl2(idT,startDate,endDate,idSkl);


  /// Cash Repository Bloc
  Future<HttpResult> getPaymentsDaily(date) async => await _provider.getPaymentsDaily(date);
  Future<HttpResult> addPayment(data) async => await _provider.addPayment(data);
  Future<HttpResult> updatePayment(data) async => await _provider.updatePayment(data);
  Future<HttpResult> deletePayment(id,idSana) async => await _provider.deletePayment(id,idSana);
  Future<HttpResult> getDatePayment() async => await _provider.getDatePayment();

  /// Expanse Repository Bloc
  Future<HttpResult> getExpenseType() async => await _provider.getTypeExpense();
  Future<HttpResult> getExpense(date) async => await _provider.getPaymentsDaily(date);
  Future<HttpResult> addExpense(data) async => await _provider.addExpense(data);
  Future<HttpResult> updateExpense(data) async => await _provider.updateExpense(data);
  Future<HttpResult> deleteExpense(id,idSana) async => await _provider.deleteExpense(id,idSana);

  /// Order Repository Bloc
  Future<HttpResult> getOrder(startDate,endDate,idSkl) async => await _provider.getOrder(startDate,endDate,idSkl);
  Future<HttpResult> setDoc(st) async => await _provider.setDoc(st);
  Future<HttpResult> getDoc(st) async => await _provider.getDoc(st);
  Future<HttpResult> addDocOrder(data) async => await _provider.addDocOrder(data);
  Future<HttpResult> updateDocOutcome(data) async => await _provider.updateDocOutcome(data);
  Future<HttpResult> deleteOrder(id) async => await _provider.deleteOrder(id);
  Future<HttpResult> addOrderItemSklRs(data,idSkl) async => await _provider.addOrderItemSklRs(data,idSkl);
  Future<HttpResult> updateOrderItemSklRs(data) async => await _provider.updateOrderItemSklRs(data);
  Future<HttpResult> lockOrder(id,prov) async => await _provider.lockOrder(id,prov);
  Future<HttpResult> deleteOrderSklRs(id,idSklRs,idSkl2) async => await _provider.deleteOrderItemSklRs(id,idSklRs,idSkl2);

  /// Warehouse Repository Bloc
  Future<HttpResult> getImageWarehouse() async => await _provider.getImageWarehouse();
  Future<HttpResult> getWareHouse(idSkl) async => await _provider.getWareHouse(idSkl);
  Future<HttpResult> getWareHouseType() async => await _provider.getWareHouseType();
  Future<HttpResult> getWareHouseList() async => await _provider.getWareHouseList();

  /// Warehouse Transfer Bloc
  Future<HttpResult> getWarehouseTransfer(year,month,idSkl) => _provider.getWarehouseTransfer(year,month,idSkl);
  Future<HttpResult> warehouseTransferItemDelete(id,idSklPer,idSkl2) => _provider.warehouseTransferItemDelete(id,idSklPer,idSkl2);
  Future<HttpResult> warehouseTransferItemUpdate(data) => _provider.warehouseTransferItemUpdate(data);
  Future<HttpResult> warehouseTransferItem(data) => _provider.warehouseTransferItem(data);
  Future<HttpResult> warehouseTransfer(data) => _provider.warehouseTransfer(data);
  Future<HttpResult> deleteWarehouseTransfer(data) => _provider.deleteWarehouseTransfer(data);
  Future<HttpResult> lockWarehouse(id,prov) => _provider.lockWarehouse(id,prov);

  /// Cart DataBase
  Future<int> saveCartBase(data) async => await _cardDataBaseHelper.saveCart(data);
  Future<List<CartModel>> getCartBase(obj) async => await _cardDataBaseHelper.getCart(obj);
  Future<void> deleteCartBase(id) async => await _cardDataBaseHelper.deleteCart(id);
  Future<int> updateCartBase(id) async => await _cardDataBaseHelper.updateCart(id);
  Future<void> clearCartBase() async => await _cardDataBaseHelper.clearCart();

  /// Get Currency Type Api
  Future<HttpResult> getCurrencyTypeApi()async => await _provider.getCurrency();
  Future<HttpResult> addCurrency(data)async => await _provider.addCurrency(data);
  Future<HttpResult> getCurrencyList()async => await _provider.getCurrencyList();


  Future<HttpResult> login(name, password, db,url) async => await _provider.login(name, password, db,url);
  Future<HttpResult> getIncomePrice(idSkl2,id) => _provider.getIncomePrice(idSkl2,id);
  Future<HttpResult> lockIncome(id,prov) => _provider.lockIncome(id,prov);

  /// Staff Permission
  Future<HttpResult> getStaffPermission(id) => _provider.getStaffPermission(id);
  Future<HttpResult> postStaffPermission(map,id) => _provider.postStaffPermission(map,id);
  /// Agent Permission
  Future<HttpResult> postAgentPermission(map,id) => _provider.postAgentPermission(map,id);
  Future<HttpResult> getAgentPermission(id) => _provider.getAgentPermission(id);


  /// Return Order Repository Bloc
  Future<HttpResult> getReturnOrder(startDate,endDate,idSkl) async => await _provider.getReturnOrder(startDate,endDate,idSkl);
  Future<HttpResult> returnAddDocOrder(data) async => await _provider.returnAddDocOrder(data);
  Future<HttpResult> returnDeleteOrder(id) async => await _provider.returnDeleteOrder(id);
  Future<HttpResult> returnAddOrderItemSklRs(data) async => await _provider.returnAddOrderItemSklRs(data);
  Future<HttpResult> returnUpdateOrderItemSklRs(data) async => await _provider.returnUpdateOrderItemSklRs(data);
  Future<HttpResult> returnDeleteOrderItemSklRs(id,idSklRs,idSkl2) async => await _provider.returnDeleteOrderItemSklRs(id,idSklRs,idSkl2);
  Future<HttpResult> lockOrderVoz(id,prov) async => await _provider.lockOrderVoz(id,prov);

  /// Revision Repository Bloc
  Future<HttpResult> getRevision(date,idSkl) async => await _provider.getRevision(date,idSkl);
  Future<HttpResult> addRevision(data) async => await _provider.postRevision(data);
  Future<HttpResult> deleteRevision(data) async => await _provider.deleteRevision(data);
  Future<HttpResult> lockRevision(id,prov) async => await _provider.lockRevision(id,prov);



  Future<HttpResult> getSkladPer(year,month,idSkl) async => await _provider.getSkladPer(year,month,idSkl);
  Future<HttpResult> resetSkladPer(body,year,month,idSkl) => _provider.resetSkladPer(body,year,month,idSkl);


  Future<HttpResult> getBalance(data) async => await _provider.getBalance(data);
  Future<HttpResult> chartDayData(db,startDate,endDate) => _provider.chartDayData(db,startDate,endDate);

  Future<HttpResult> skl2_tar_batch(data) async => await _provider.skl2_tar_batch(data);
  Future<HttpResult> skl2_tar() async => await _provider.skl2_tar();
  Future<HttpResult> skl2_tar_delete(data, id) async => await _provider.skl2_tar_delete(data, id);


  Future<HttpResult> prz(date, month) async => await _provider.prz(date, month);

  Future<HttpResult> prz0_ins(data) async => await _provider.prz0_ins(data);

  Future<HttpResult> prz0_upd(data) async => await _provider.prz0_upd(data);

  Future<HttpResult> prz0_del(id, date, month) async => await _provider.prz0_del(id, date, month);

  Future<HttpResult> prz0_prov(data) async => await _provider.prz0_prov(data);

  Future<HttpResult> prz1_ins(data) async => await _provider.prz1_ins(data);

  Future<HttpResult> prz1_upd(data) async => await _provider.prz1_upd(data);

  Future<HttpResult> prz1_del(id, id_ish, id_skl2, date, month) async => await _provider.prz1_del(id, id_ish, id_skl2, date, month);

  Future<HttpResult> prz_hom(id) async => await _provider.prz_hom(id);

  Future<HttpResult> gettovarstat(year, month, what) async => await _provider.gettovarstat(year, month, what);

}