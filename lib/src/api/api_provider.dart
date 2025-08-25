import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart'as http;
import 'package:intl/intl.dart';
import 'package:nserp/src/model/http_result.dart';
import 'package:nserp/src/model/revision/revision_model.dart';
import 'package:nserp/src/utils/cache.dart';
int userId = CacheService.getIdAgent();
int idSkl = CacheService.getidSkl();
String token = CacheService.getToken();
String db = CacheService.getDb();
String baseUrl() {
  return "https://ndastur.icu/";
}




class ApiProvider {
  var date = DateTime.now();
  var year = DateTime.now().year;
  var month = DateTime.now().month;
  static const _duration = Duration(seconds: 60);
  static Future<HttpResult> _patchRequest(String url, body,) async {
    print(url);
    print(body);
    try {
      http.Response response = await http.patch(
        Uri.parse(url),
        headers: {"Accept": "application/json",},
        body: body,
      ).timeout(_duration);
      return _result(response);
    } on TimeoutException catch (_) {
      return HttpResult(
        isSuccess: false,
        result: "",
        code: -1,
      );
    } on SocketException catch (_) {
      return HttpResult(
        isSuccess: false,
        result: "",
        code: -1,
      );
    }
  }
  static Future<HttpResult> _deleteRequest(String url, body,) async {
    print(url);
    print(body);
    try {
      http.Response response = await http.delete(
        Uri.parse(url),
        headers: {"Accept": "application/json",},
        body: body,
      ).timeout(_duration);
      return _result(response);
    } on TimeoutException catch (_) {
      return HttpResult(
        isSuccess: false,
        result: "",
        code: -1,
      );
    } on SocketException catch (_) {
      return HttpResult(
        isSuccess: false,
        result: "",
        code: -1,
      );
    }
  }
  static Future<HttpResult> _postRequest(String url, body,) async {
    print(url);
    print(body);
    try {
      http.Response response = await http.post(
        Uri.parse(url),
        headers: {"Accept": "application/json",},
        body: body,
      ).timeout(_duration);
      return _result(response);
    } on TimeoutException catch (_) {
      return HttpResult(
        isSuccess: false,
        result: "",
        code: -1,
      );
    } on SocketException catch (_) {
      return HttpResult(
        isSuccess: false,
        result: "",
        code: -1,
      );
    }
  }
  static Future<HttpResult> _postRequestImage(String url, image,idSkl2,) async {
    try {
      var request = http.MultipartRequest('POST', Uri.parse(url));
      request.fields['skl2_image'] = image;
      request.fields['skl2_id'] = idSkl2;
      if (image != "") {
        request.files.add(
          await http.MultipartFile.fromPath("skl2_image", image),
        );
      }
      var response = await request.send();
      http.Response responseData = await http.Response.fromStream(response);
      return _result(responseData);
    } on TimeoutException catch (_) {
      return HttpResult(
        isSuccess: false,
        result: "",
        code: -1,
      );
    } on SocketException catch (_) {
      return HttpResult(
        isSuccess: false,
        result: "",
        code: -1,
      );
    }
  }
  /// API Get Request
  static Future<HttpResult> _getRequest(String url,) async {
    print(url);
    try {
      http.Response response = await http.get(Uri.parse(url),).timeout(_duration);
      return _result(response);
    } on TimeoutException catch (_) {
      return HttpResult(
        isSuccess: false,
        result: "",
        code: -1,
      );
    } on SocketException catch (_) {
      return HttpResult(
        isSuccess: false,
        result: "",
        code: -1,
      );
    }
  }
  static HttpResult _result(http.Response response) {
    print(response.statusCode);
    print(response.body);

    if (response.statusCode >= 200 && response.statusCode <= 299) {
      return HttpResult(
        code: response.statusCode,
        isSuccess: true,
        result: json.decode(utf8.decode(response.bodyBytes)),
      );
    } else {
      try {
        var info = json.decode(
          response.body,
        );
        return HttpResult(
          isSuccess: false,
          code: response.statusCode,
          result: info,
        );
      } catch (_) {
        return HttpResult(
          isSuccess: false,
          code: response.statusCode,
          result: response.body,
        );
      }
    }
  }

  Future<HttpResult> login(name, password, db, urls) async {
    String url = "${urls}login-api.php?DB=$db";
    var data = {
      "name": name,
      "password": password,
    };
    return await _postRequest(url, json.encode(data));
  }
  /// Product Add Get,Post,Delete API
  Future<HttpResult> getProduct()async{
    db = CacheService.getDb();
    String url = "${baseUrl()}skl2?DB=$db&JWT=$token";
    return await _getRequest(url);
  }
  Future<HttpResult> postProduct(data)async{
    db = CacheService.getDb();
    String url = "${baseUrl()}skl2_ins?DB=$db&JWT=$token";
    return await _postRequest(url,json.encode(data));
  }
  Future<HttpResult> updateProduct(data)async{
    db = CacheService.getDb();
    String url = "${baseUrl()}skl2_upd?DB=$db&JWT=$token";
    return await _postRequest(url,json.encode(data));
  }
  Future<HttpResult> deleteProduct(name,id)async{
    db = CacheService.getDb();
    var body = {
      "NAME":name,
      "ID":id
    };
    String url = "${baseUrl()}skl2_del?DB=$db&JWT=$token";
    return await _postRequest(url,json.encode(body));
  }

  /// Product Type Get Post Delete API
  Future<HttpResult> getProductType()async{
    db = CacheService.getDb();
    String url = "${baseUrl()}tip?DB=$db&JWT=$token";
    return await _getRequest(url);
  }
  Future<HttpResult> postProductType(String name)async{
    db = CacheService.getDb();
    var body = {
      "NAME":name,
      "ST":1
    };
    String url = "${baseUrl()}tip_ins?DB=$db&JWT=$token";
    return await _postRequest(url,json.encode(body));
  }
  Future<HttpResult> deleteProductType(String name,int id)async{
    db = CacheService.getDb();
    var body = {
      "NAME":name,
      "ID":"$id"
    };
    String url = "${baseUrl()}tip_del?DB=$db&JWT=$token";
    return await _postRequest(url,json.encode(body));
  }

  /// Quantity Type Get Post Delete API
  Future<HttpResult> getQuantityType()async{
    db = CacheService.getDb();
    String url = "${baseUrl()}ediz?DB=$db&JWT=$token";
    return await _getRequest(url);
  }
  Future<HttpResult> postQuantityType(String name)async{
    db = CacheService.getDb();
    String url = "${baseUrl()}ediz_ins?DB=$db&JWT=$token";
    var body = {
      "NAME":name,
      "ST":1
    };
    return await _postRequest(url,json.encode(body));
  }
  Future<HttpResult> deleteQuantityType(String name,int id)async{
    db = CacheService.getDb();
    var body = {
      "NAME":name,
      "ID":"$id"
    };
    String url = "${baseUrl()}ediz_del?DB=$db&JWT=$token";
    return await _postRequest(url,json.encode(body));
  }

  /// Get Quantity Type API
  Future<HttpResult> getFirmaType()async{
    db = CacheService.getDb();
    String url = "${baseUrl()}firma?DB=$db&JWT=$token";
    return await _getRequest(url);
  }
  Future<HttpResult> postFirmaType(String name)async{
    db = CacheService.getDb();
    var body = {
      "NAME":name,
      "ST":1
    };
    String url = "${baseUrl()}firma_ins?DB=$db&JWT=$token";
    return await _postRequest(url,json.encode(body));
  }
  Future<HttpResult> deleteFirmaType(String name,int id)async{
    db = CacheService.getDb();
    var body = {
      "NAME":name,
      "ID":"$id"
    };
    String url = "${baseUrl()}firma_del?DB=$db&JWT=$token";
    return await _postRequest(url,json.encode(body));
  }

  /// Barcode API
  Future<HttpResult> getBarcodeDetail(id)async{
    db = CacheService.getDb();
    String url = "${baseUrl()}shtr?DB=$db&ID=$id&JWT=$token";
    return await _getRequest(url);
  }
  Future<HttpResult> getWarehouseBarcode() async {
    token = CacheService.getToken();
    db = CacheService.getDb();
    String url = "${baseUrl()}shtr?DB=${CacheService.getDb()}&JWT=$token";
    return await _getRequest(url);
  }
  Future<HttpResult> postBarcode(name,barcode,idSkl2)async{
    db = CacheService.getDb();
    String url = "${baseUrl()}shtr_ins?DB=$db&JWT=$token";
    var data = {
      "NAME":name,
      "SHTR":barcode,
      "ID_SKL2":idSkl2
    };
    return await _postRequest(url,json.encode(data));
  }
  Future<HttpResult> deleteBarcode(name,id,)async{
    db = CacheService.getDb();
    String url = "${baseUrl()}shtr_del?DB=$db&JWT=$token";
    var data = {
      "NAME":name,
      "ID":id,
    };
    return await _postRequest(url,json.encode(data));
  }

  /// Sklad API
  Future<HttpResult> getSklad(year,month,idSkl)async{
    db = CacheService.getDb();
    String url = "${baseUrl()}sklad01?DB=$db&YIL=$year&OY=$month&ID_SKL0=$idSkl&JWT=$token";
    return await _getRequest(url);
  }
  Future<HttpResult> postImage(image,idSkl2)async{
    db = CacheService.getDb();
    String url = "${baseUrl()}image?DB=$db&JWT=$token";
    return  await _postRequestImage(url,image,idSkl2);
  }
  Future<HttpResult> getIncome(year,month,idSkl)async{
    db = CacheService.getDb();
    String url = "${baseUrl()}kirim?DB=$db&ID_SKL=$idSkl&YIL=$year&OY=$month&JWT=$token";
    return await _getRequest(url);
  }
  Future<HttpResult> addIncome(Map map,)async{
    db = CacheService.getDb();
    String url = "${baseUrl()}kirim0_ins?DB=$db&JWT=$token";
    return  await _postRequest(url,json.encode(map));
  }
  Future<HttpResult> updateIncome(Map map)async{
    db = CacheService.getDb();
    String url = "${baseUrl()}kirim0_upd?DB=$db&JWT=$token";
    return await _patchRequest(url,json.encode(map));
  }
  Future<HttpResult> deleteIncome(id)async{
    db = CacheService.getDb();
    String url = "${baseUrl()}kirim0_del?ID=$id&DB=$db&JWT=$token";
    var body = {
      "ID":id
    };
    return await _deleteRequest(url,json.encode(body));
  }
  Future<HttpResult> lockIncome(id,prov)async{
    db = CacheService.getDb();
    String url = "${baseUrl()}kirim0_prov?DB=$db&JWT=$token";
    var data = {
      "ID":id,
      "PROV":prov
    };
    return await _patchRequest(url,json.encode(data));
  }


  /// Client Api
  Future<HttpResult> addClient(Map<String, dynamic> item)async{
    db = CacheService.getDb();
    String url = "${baseUrl()}haridor_ins?DB=$db&JWT=$token";
    return _postRequest(url, json.encode(item));
  }
  Future<HttpResult> deleteClient(int id,String idT,name)async{
    db = CacheService.getDb();
    String url = "${baseUrl()}haridor_del?DB=$db&JWT=$token";
    var body = {
      "ID":id,
      "NAME": "$idT,$name"
    };
    return await _postRequest(url,json.encode(body));
  }
  Future<HttpResult> getClient()async{
    String url = "${baseUrl()}haridor?DB=$db&YIL=$year&OY=$month&ID_SKL=${CacheService.getidSkl()}&JWT=$token";
    return await _getRequest(url);
  }
  Future<HttpResult> getStaff() async {
    token = CacheService.getToken();
    db = CacheService.getDb();
    String url = "${baseUrl()}hodimlar?ST=1&DB=${CacheService.getDb()}&JWT=$token";
    return await _getRequest(url);
  }
  Future<HttpResult> updateStaff(data) async {
    token = CacheService.getToken();
    db = CacheService.getDb();
    String url = "${baseUrl()}hodimlar_upd?ST=1&DB=${CacheService.getDb()}&JWT=$token";
    return await _postRequest(url,json.encode(data));
  }
  Future<HttpResult> updateClient(item)async{
    String url = "${baseUrl()}haridor_upd?DB=$db&JWT=$token";
    return await _postRequest(url,json.encode(item));
  }
  Future<HttpResult> addClientType(name)async{
    String url = "${baseUrl()}faol_ins?DB=$db&JWT=$token";
    var body = {
      "NAME":name,
      "ST":1,
    };
    return await _postRequest(url, json.encode(body));
  }
  Future<HttpResult> getClientActivity()async{
    db = CacheService.getDb();
    String url = "${baseUrl()}faol?DB=$db&JWT=$token";
    return await _getRequest(url);
  }
  Future<HttpResult> deleteClientType(name,id)async{
    db = CacheService.getDb();
    String url = "${baseUrl()}faol_del?DB=$db&JWT=$token";
    var body = {
      "NAME":name,
      "ID":"$id"
    };
    return await _postRequest(url, json.encode(body));
  }
  Future<HttpResult> addClientClass(name)async{
    db = CacheService.getDb();
    String url = "${baseUrl()}klass_ins?DB=$db&JWT=$token";
    var body = {
      "NAME":name,
      "ST":1,
    };
    return await _postRequest(url, json.encode(body));
  }
  Future<HttpResult> getClientClass()async{
    db = CacheService.getDb();
    String url = "${baseUrl()}klass?DB=$db&JWT=$token";
    return await _getRequest(url);
  }
  Future<HttpResult> deleteClientClass(name,id)async{
    db = CacheService.getDb();
    String url = "${baseUrl()}klass_del?DB=$db&JWT=$token";
    var body = {
      "NAME":name,
      "ID":"$id"
    };
    return await _postRequest(url, json.encode(body));
  }
  Future<HttpResult> getClientDebt() async {
    token = CacheService.getToken();
    db = CacheService.getDb();
    String url = "${baseUrl()}tochka?DB=$db&&YIL=$year&OY=$month&JWT=$token";
    return await _getRequest(url);
  }
  /// Document post and get api
  Future<HttpResult> setDoc(int st)async{
    db = CacheService.getDb();
    /// 1 income
    /// 2 outcome
    /// 5 warehouse
    String url = "${baseUrl()}setndocs?DB=$db&JWT=$token";
    var body = {
      "ST":st,
      "PR":0
    };
    return await _postRequest(url,json.encode(body));
  }
  Future<HttpResult> getDoc(int st)async{
    db = CacheService.getDb();
    String url = "${baseUrl()}getndocs?ST=$st&DB=$db&JWT=$token";
    return await _getRequest(url,);
  }

  /// Income add,get,delete api
  Future<HttpResult> addIncomeSklPr(Map body)async{
    db = CacheService.getDb();
    String url = "${baseUrl()}kirim1_ins?DB=$db&JWT=$token";
    return await _postRequest(url,json.encode(body));
  }
  Future<HttpResult> updateIncomeSklPr(Map body)async{
    db = CacheService.getDb();
    String url = "${baseUrl()}kirim1_upd?DB=$db&JWT=$token";
    return await _patchRequest(url,json.encode(body));
  }
  Future<HttpResult> deleteIncomeSklPr(id,idSklPr,idSkl2)async{
    db = CacheService.getDb();
    String url = "${baseUrl()}kirim1_del?ID=$id&ID_SKL_PR=$idSklPr&ID_SKL2=$idSkl2&DB=$db&SANA=${DateFormat('yyyy-MM-dd').format(DateTime.now())}&JWT=$token";
    return await _deleteRequest(url,{});
  }

  /// Outcome add,get,delete api
  Future<HttpResult> addDocOrder(Map item) async {
    token = CacheService.getToken();
    db = CacheService.getDb();
    String url =
        "${baseUrl()}chikim0_ins?DB=${CacheService.getDb()}&JWT=$token";
    return await _postRequest(url, json.encode(item));
  }
  Future<HttpResult> updateDocOutcome(Map item)async{
    db = CacheService.getDb();
    String url = "${baseUrl()}chikim0_upd?DB=$db&JWT=$token";
    return await _patchRequest(url,json.encode(item));
  }
  Future<HttpResult> addOrderItemSklRs(data, idSkl) async {
    token = CacheService.getToken();
    db = CacheService.getDb();
    String url =
        "${baseUrl()}chikim1_ins?DB=${CacheService.getDb()}&&ID_SKL=$idSkl&JWT=$token";
    return await _postRequest(url, json.encode(data));
  }
  Future<HttpResult> updateOrderItemSklRs(data) async {
    token = CacheService.getToken();
    db = CacheService.getDb();
    String url =
        "${baseUrl()}chikim1_upd?DB=${CacheService.getDb()}&JWT=$token";
    return await _patchRequest(url, json.encode(data));
  }
  Future<HttpResult> deleteOrderItemSklRs(id, idSklRs, idSkl2) async {
    token = CacheService.getToken();
    db = CacheService.getDb();
    String url = "${baseUrl()}chikim1_del?ID=$id&ID_SKL_RS=$idSklRs&ID_SKL2=$idSkl2&DB=${CacheService.getDb()}&JWT=$token";
    return await _deleteRequest(url, {});
  }


  Future<HttpResult> deleteOrder(id) async {
    token = CacheService.getToken();
    db = CacheService.getDb();
    String url =
        "${baseUrl()}chikim0_del?DB=${CacheService.getDb()}&&ID=$id&JWT=$token";
    var data = {"ID": id};
    return await _deleteRequest(url, json.encode(data));
  }

  Future<HttpResult> addPayment(Map payment)async{
    token = CacheService.getToken();
    db = CacheService.getDb();
    String url = "${baseUrl()}tl1_reg?DB=$db&JWT=$token";
    return await _postRequest(url,json.encode(payment));
  }
  Future<HttpResult> updatePayment(Map payment)async{
    token = CacheService.getToken();
    db = CacheService.getDb();
    String url = "${baseUrl()}tl1_upd?DB=$db&JWT=$token";
    return await _patchRequest(url,json.encode(payment));
  }


  Future<HttpResult> deletePayment(id, idSana) async {
    token = CacheService.getToken();
    db = CacheService.getDb();
    String url = "${baseUrl()}tl1_del?DB=${CacheService.getDb()}&&ID=$id&ID_SANA=$idSana&YIL=$year&OY=$month&JWT=$token";
    return await _deleteRequest(url, {});
  }
  /// ///////////////////////////// ////////////////////////////
  Future<HttpResult> getTypeExpense()async{
    db = CacheService.getDb();
    String url = "${baseUrl()}s_har?DB=$db&JWT=$token";
    return await _getRequest(url);
  }
  Future<HttpResult> addExpense(Map item)async{
    db = CacheService.getDb();
    String url = "${baseUrl()}t_har_ins?DB=$db&JWT=$token";
    return await _postRequest(url,json.encode(item));
  }
  Future<HttpResult> updateExpense(Map item)async{
    db = CacheService.getDb();
    String url = "${baseUrl()}t_har_upd?DB=$db&JWT=$token";
    return await _patchRequest(url,json.encode(item));
  }
  Future<HttpResult> deleteExpense(id,idSana)async{
    db = CacheService.getDb();
    String url = "${baseUrl()}t_har_del?DB=$db&&ID=$id&ID_SANA=$idSana";
    return await _deleteRequest(url,{});
  }
  Future<HttpResult> getDatePayment()async{
    db = CacheService.getDb();
    String url = "${baseUrl()}tl0_reg?DB=$db&JWT=$token";
    var data = {
      "SANA":DateFormat('yyyy-MM-dd').format(DateTime.now()),
      "YIL":DateTime.now().year.toString(),
      "OY":DateTime.now().month.toString(),
      "ID_CHET":1
    };
    return await _postRequest(url,json.encode(data));
  }
  Future<HttpResult> getPaymentsDaily(DateTime date)async{
    db = CacheService.getDb();
    String url = "${baseUrl()}tl0Sana?DB=$db&YIL=${date.year}&OY=${date.month}&SANA=${DateFormat("yyyy-MM-dd").format(date)}&JWT=$token";
    return await _getRequest(url);
  }
  Future<HttpResult> getSkladPer(year,month,idSkl)async{
    db = CacheService.getDb();
    String url = "${baseUrl()}skl01_per2?DB=$db&JWT=$token";
    var body = {
      "YIL":year,
      "OY":month,
      "ID_SKL":idSkl
    };
    return await _patchRequest(url, json.encode(body));
  }
  Future<HttpResult> resetSkladPer(body,year,month,idSkl)async{
    db = CacheService.getDb();
    String url = "${baseUrl()}perechet2?DB=$db&YIL=$year&OY=$month&ID_SKL=$idSkl&JWT=$token";
    return await _postRequest(url, json.encode(body));
  }
  Future<HttpResult> getSkladSkl2(year,month,idSkl)async{
    db = CacheService.getDb();
    String url = "${baseUrl()}sklad01_skl2_list?DB=$db&YIL=$year&OY=$month&ID_SKL0=$idSkl&JWT=$token";
    return await _getRequest(url,);
  }
  Future<HttpResult> resetSkladSkl2(body,year,month,idSkl)async{
    db = CacheService.getDb();
    String url = "${baseUrl()}yangioy2?DB=$db&YIL=$year&OY=$month&ID_SKL0=$idSkl&JWT=$token";
    return await _patchRequest(url, json.encode(body));
  }
  Future<HttpResult> getWareHouse(idSkl) async {
    token = CacheService.getToken();
    db = CacheService.getDb();
    String url = "${baseUrl()}sklad01?DB=${CacheService.getDb()}&&YIL=$year&OY=$month&ID_SKL0=$idSkl&JWT=$token";
    return await _getRequest(url);
  }
  Future<HttpResult> getImageWarehouse() async {
    token = CacheService.getToken();
    db = CacheService.getDb();
    String url = "${baseUrl()}skl2?DB=${CacheService.getDb()}&JWT=$token";
    return await _getRequest(url);
  }
  Future<HttpResult> getWareHouseType() async {
    token = CacheService.getToken();
    db = CacheService.getDb();
    String url = "${baseUrl()}tip?DB=${CacheService.getDb()}&JWT=$token";
    return await _getRequest(url);
  }
  Future<HttpResult> getWareHouseList() async {
    token = CacheService.getToken();
    db = CacheService.getDb();
    String url = "${baseUrl()}s_skl?DB=${CacheService.getDb()}&JWT=$token";
    return await _getRequest(url,);
  }



  Future<HttpResult> getOrder(startDate, endDate, idSkl) async {
    token = CacheService.getToken();
    db = CacheService.getDb();
    String url = "${baseUrl()}chikim2?DB=${CacheService.getDb()}&DT1=$startDate&DT2=$endDate&ID_SKL=$idSkl&&YIL=$year&OY=$month&JWT=$token";
    return await _getRequest(url,);
  }
  Future<HttpResult> lockOrder(id,prov)async{
    db = CacheService.getDb();
    String url = "${baseUrl()}chikim0_prov?DB=$db&JWT=$token";
    var data = {
      "ID":id,
      "PROV":prov
    };
    return await _patchRequest(url,json.encode(data));
  }
  Future<HttpResult> warehouseTransfer(Map data)async{
    db = CacheService.getDb();
    String url = "${baseUrl()}per0_ins?DB=$db&JWT=$token";
    return await _postRequest(url,json.encode(data));
  }
  Future<HttpResult> warehouseTransferItem(Map data)async{
    db = CacheService.getDb();

    String url = "${baseUrl()}per1_ins?DB=$db&JWT=$token";
    return await _postRequest(url,json.encode(data));
  }
  Future<HttpResult> warehouseTransferItemUpdate(Map data)async{
    db = CacheService.getDb();
    String url = "${baseUrl()}per1_upd?DB=$db&JWT=$token";
    return await _patchRequest(url,json.encode(data));
  }
  Future<HttpResult> warehouseTransferItemDelete(id,idSklPer,idSkl2)async{
    db = CacheService.getDb();
    String url = "${baseUrl()}per1_del?DB=$db&ID=$id&ID_SKL_PER=$idSklPer&ID_SKL2=$idSkl2&JWT=$token";
    return await _deleteRequest(url,{});
  }
  Future<HttpResult> getWarehouseTransfer(year,month,idSkl)async{
    db = CacheService.getDb();
    String url = "${baseUrl()}per?DB=$db&ID_SKL=$idSkl&YIL=$year&OY=$month&JWT=$token";
    return await _getRequest(url);
  }
  Future<HttpResult> lockWarehouse(id,prov)async{
    db = CacheService.getDb();
    String url = "${baseUrl()}per0_prov?DB=$db&JWT=$token";
    var data = {
      "ID":id,
      "PROV":prov
    };
    return await _patchRequest(url,json.encode(data));
  }
  Future<HttpResult> deleteWarehouseTransfer(id)async{
    db = CacheService.getDb();
    String url = "${baseUrl()}per0_del?DB=$db&&ID=$id&JWT=$token";
    var data = {
      "ID":id,
    };
    return await _deleteRequest(url,json.encode(data));
  }
  Future<HttpResult> getCurrency()async{
    db = CacheService.getDb();
    String url = "${baseUrl()}getkurs?DB=$db&JWT=$token";
    return await _getRequest(url);
  }
  Future<HttpResult> addCurrency(data)async{
    db = CacheService.getDb();
    String url = "${baseUrl()}kurs_ins?DB=$db&JWT=$token";
    return await _postRequest(url,json.encode(data));
  }
  Future<HttpResult> getCurrencyList()async{
    db = CacheService.getDb();
    String url = "${baseUrl()}getkurslist?DB=$db&JWT=$token";
    return await _getRequest(url);
  }
  Future<HttpResult> getBalance(DateTime date)async{
    db = CacheService.getDb();
    String url = "${baseUrl()}get_blns?DB=$db&YIL=${date.year}&OY=${date.month}&SANA=${DateFormat('yyyy-MM-dd').format(date)}&JWT=$token";
    return await _getRequest(url);
  }
  Future<HttpResult> getIncomePrice(idSkl2,id)async{
    db = CacheService.getDb();
    String url = "${baseUrl()}kirim_narh?ID_SKL2=$idSkl2&DB=$db&&ID=$id&YIL=$year&OY=$month&JWT=$token";
    return await _getRequest(url);
  }
  Future<HttpResult> getOldDebtClient(year,month)async{
    db = CacheService.getDb();
    String url = "${baseUrl()}tochka2?DB=$db&YIL=$year&OY=$month&JWT=$token";
    return await _getRequest(url);
  }
  Future<HttpResult> postNewDebtClient(year,month,List<Map> data)async{
    db = CacheService.getDb();
    String url = "${baseUrl()}tochka_yangi_oy?DB=$db&YIL=$year&OY=$month&TP=1&JWT=$token";
    return await _postRequest(url,json.encode(data));
  }
  Future<HttpResult> getStaffPermission(id)async{
    db = CacheService.getDb();
    String url = "${baseUrl()}user-per.php/user_per?DB=$db&ID=$id&JWT=$token";
    return await _getRequest(url);
  }
  Future<HttpResult> getAgentPermission(id)async{
    db = CacheService.getDb();
    String url = "${baseUrl()}user-per.php/user_per0?DB=$db&ID=$id&JWT=$token";
    return await _getRequest(url);
  }
  Future<HttpResult> postStaffPermission(map,id)async{
    db = CacheService.getDb();
    String url = "${baseUrl()}user-per.php/user_dost_upd?DB=$db&&ID=$id&JWT=$token";
    return await _postRequest(url,json.encode(map));
  }
  Future<HttpResult> postAgentPermission(map,id)async{
    db = CacheService.getDb();
    String url = "${baseUrl()}user-per.php/user_dost0_upd?DB=$db&&ID=$id&JWT=$token";
    return await _postRequest(url,json.encode(map));
  }

  Future<HttpResult> getReturnOrder(startDate, endDate, idSkl) async {
    token = CacheService.getToken();
    db = CacheService.getDb();
    String url = "${baseUrl()}voz?DB=${CacheService.getDb()}&DT1=$startDate&DT2=$endDate&ID_SKL=$idSkl&&YIL=$year&OY=$month&JWT=$token";
    return await _getRequest(url,);
  }
  Future<HttpResult> returnAddDocOrder(Map item) async {
    token = CacheService.getToken();
    db = CacheService.getDb();
    String url = "${baseUrl()}voz0_ins?DB=${CacheService.getDb()}&JWT=$token";
    return await _postRequest(url, json.encode(item));
  }
  Future<HttpResult> returnDeleteOrder(id) async {
    token = CacheService.getToken();
    db = CacheService.getDb();
    String url = "${baseUrl()}voz0_del?DB=${CacheService.getDb()}&&ID=$id&JWT=$token";
    var data = {"ID": id};
    return await _deleteRequest(url, json.encode(data));
  }
  Future<HttpResult> returnAddOrderItemSklRs(data,) async {
    token = CacheService.getToken();
    db = CacheService.getDb();
    String url = "${baseUrl()}voz1_ins?DB=${CacheService.getDb()}&&ID_SKL=${CacheService.getidSkl()}&JWT=$token";
    return await _postRequest(url, json.encode(data));
  }
  Future<HttpResult> returnUpdateOrderItemSklRs(data) async {
    token = CacheService.getToken();
    db = CacheService.getDb();
    String url = "${baseUrl()}voz1_upd?DB=${CacheService.getDb()}&JWT=$token";
    return await _patchRequest(url, json.encode(data));
  }
  Future<HttpResult> returnDeleteOrderItemSklRs(id, idSklRs, idSkl2) async {
    token = CacheService.getToken();
    db = CacheService.getDb();
    String url = "${baseUrl()}voz1_del?ID=$id&ID_SKL_RS=$idSklRs&ID_SKL2=$idSkl2&DB=${CacheService.getDb()}&JWT=$token";
    return await _deleteRequest(url, {});
  }
  Future<HttpResult> lockOrderVoz(id, prov) async {
    token = CacheService.getToken();
    db = CacheService.getDb();
    String url =
        "${baseUrl()}voz0_prov?DB=${CacheService.getDb()}&JWT=$token";
    var data = {
      "ID": id,
      "PROV": prov,
      "OY": month,
      "YIL": year,
    };
    return await _patchRequest(url, json.encode(data));
  }
  Future<HttpResult> getRevision(DateTime date,idSkl)async{
    db = CacheService.getDb();
    String url = "${baseUrl()}rev?DB=$db&YIL=${date.year}&OY=${date.month}&ID_SKL=$idSkl&JWT=$token";
    return await _getRequest(url);
  }
  Future<HttpResult> postRevision(RevisionResult map)async{
    db = CacheService.getDb();
    String url = "${baseUrl()}omb_rev_m?DB=$db&YIL=$year&OY=$month&ID_SKL=${CacheService.getidSkl()}&JWT=$token";
    return await _postRequest(url,json.encode(map));
  }
  Future<HttpResult> deleteRevision(id)async{
    db = CacheService.getDb();
    String url = "${baseUrl()}rev0_del?DB=$db&ID=$id&JWT=$token";
    var data = {"ID":id};
    return await _deleteRequest(url,json.encode(data));
  }
  Future<HttpResult> lockRevision(id,prov)async{
    String url = "${baseUrl()}rev0_prov?DB=$db&JWT=$token";
    var data = {
      "ID":id,
      "PROV":prov
    };
    return await _patchRequest(url,json.encode(data));
  }

  Future<HttpResult> clientDetail(year, month, idT) async {
    token = CacheService.getToken();
    db = CacheService.getDb();
    String url =
        "${baseUrl()}hisob?DB=${CacheService.getDb()}&YIL=$year&OY=$month&ID_TOCH=$idT&TP=0&JWT=$token";
    return await _getRequest(url);
  }
  Future<HttpResult> getSkl2(idT, startDate, endDate, idSkl) async {
    String url = "${baseUrl()}chikim2?DB=${CacheService.getDb()}&ID_T=$idT&DT1=$startDate&DT2=$endDate&ID_SKL=$idSkl&JWT=$token";
    return await _getRequest(url);
  }
  Future<HttpResult> chartDayData(db, startDate, endDate) async {
    String url = "${baseUrl()}statKun?DB=$db&SANA=$startDate&SANA2=$endDate&JWT=$token";
    return await _getRequest(url);
  }
  Future<HttpResult> skl2_tar() async {
    String url = "${baseUrl()}skl2_tar?DB=$db";
    return await _getRequest(url);
  }

  Future<HttpResult> skl2_tar_batch(data) async {
    String url = "${baseUrl()}skl2_tar_batch?DB=$db&JWT=$token";
    return await _postRequest(url, json.encode(data));
  }
  Future<HttpResult> skl2_tar_delete(data,id) async {
    String url = "${baseUrl()}Delete_skl2_tar?DB=$db&JWT=$token&ID=$id";
    return await _postRequest(url, json.encode(data));
  }
  Future<HttpResult> prz(date,month) async {
    String url = "${baseUrl()}prz?YIL=$date&OY=$month&ID_SKL=1&DB=$db&JWT=$token";
    return await _getRequest(url);
  }

  Future<HttpResult> prz0_ins(data) async {
    String url = "${baseUrl()}prz0_ins?DB=$db&JWT=$token";
    return await _postRequest(url, json.encode(data));
  }
  Future<HttpResult> prz0_upd(data) async {
    String url = "${baseUrl()}prz0_upd?DB=$db&JWT=$token";
    return await _postRequest(url, json.encode(data));
  }
  Future<HttpResult> prz0_del(id,date,month) async {
    String url = "${baseUrl()}prz0_del?ID=$id&DB=$db&JWT=$token&YIL=$date&OY=$month";
    return await _deleteRequest(url, json.encode(id));
  }
  Future<HttpResult> prz0_prov(data) async {
    String url = "${baseUrl()}prz0_prov?DB=$db&JWT=$token";
    return await _patchRequest(url, json.encode(data));
  }
  Future<HttpResult> prz1_ins(data) async {
    String url = "${baseUrl()}prz1_ins?DB=$db&JWT=$token";
    return await _postRequest(url, json.encode(data));
  }
  Future<HttpResult> prz1_upd(data) async {
    String url = "${baseUrl()}prz1_upd?DB=$db&JWT=$token";
    return await _patchRequest(url, json.encode(data));
  }
  Future<HttpResult> prz1_del(id,id_ish,id_skl2,date,month) async {
    String url = "${baseUrl()}prz1_del?ID=$id&ID_SKL_ISH=$id_ish&ID_SKL2=$id_skl2&DB=$db&JWT=$token&YIL=$date&OY=$month";
    return await _deleteRequest(url, json.encode(id));
  }
  Future<HttpResult> prz_hom(id) async {
    String url = "${baseUrl()}prz_hom?ID_SKL_TOV=$id&DB=$db&JWT=$token";
    return await _getRequest(url,);
  }
  Future<HttpResult> gettovarstat(year,month,what) async {
    String url = "${baseUrl()}gettovarstat?DB=${db}&YIL=$year&OY=$month&SKL=$idSkl&WHAT=$what&VALUTA=1";
    return await _getRequest(url,);
  }
}