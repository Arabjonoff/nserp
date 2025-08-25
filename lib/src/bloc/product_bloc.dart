import 'package:nserp/src/api/repository.dart';
import 'package:nserp/src/dialog/toast_dialog.dart';
import 'package:nserp/src/model/all_model.dart';
import 'package:nserp/src/model/http_result.dart';
import 'package:nserp/src/model/product/product_model.dart';
import 'package:rxdart/rxdart.dart';

class ProductBloc{
  final Repository _repository = Repository();
  final _fetchProductInfo = PublishSubject<List<ProductResult>>();
  Stream<List<ProductResult>> get getProductStream => _fetchProductInfo.stream;
  getProductAll(obj,search)async{
    List<AllResult> productType = await _repository.getProductTypeBase();
    List<AllResult> quantityType = await _repository.getQuantityTypBase();
    List<AllResult> firmaType = await _repository.getFirmaTypeBase();
    if(search){
      List<ProductResult> productBase = await _repository.getProductBase(obj,);
      for(int i =0; i<productBase.length;i++){
        for(int j =0; j<productType.length;j++){
          if(productBase[i].idTip == productType[j].id){
            productBase[i].tipName = productType[j].name;
          }
        }
        for(int j =0; j<quantityType.length;j++){
          if(productBase[i].idEdiz == quantityType[j].id){
            productBase[i].edizName = quantityType[j].name;
          }
        }
        for(int j =0; j<firmaType.length;j++) {
          if (productBase[i].idFirma == firmaType[j].id) {
            productBase[i].firmaName = firmaType[j].name;
          }
        }
      }
      _fetchProductInfo.sink.add(productBase);
    }else{
      List<ProductResult> productBase = await _repository.getProductBase(obj,);
      if(productBase.isEmpty){
        HttpResult result = await _repository.getProduct();
        var data = ProductModel.fromJson(result.result);
        for (int i = 0; i < data.data.length; i++) {
          for (int j = 0; j < productType.length; j++) {
            if (data.data[i].idTip == productType[j].id) {
              data.data[i].tipName = productType[j].name;
            }
          }
          for (int j = 0; j < quantityType.length; j++) {
            if (data.data[i].idEdiz == quantityType[j].id) {
              data.data[i].edizName = quantityType[j].name;
            }
          }
          for (int j = 0; j < firmaType.length; j++) {
            if (data.data[i].idFirma == firmaType[j].id) {
              data.data[i].firmaName = firmaType[j].name;
            }
          }
          _repository.saveProductBase(data.data[i]);
        }

        _fetchProductInfo.sink.add(data.data);
      }else{
        for(int i =0; i<productBase.length;i++){
          for(int j =0; j<productType.length;j++){
            if(productBase[i].idTip == productType[j].id){
              productBase[i].tipName = productType[j].name;
            }
          }
          for(int j =0; j<quantityType.length;j++){
            if(productBase[i].idEdiz == quantityType[j].id){
              productBase[i].edizName = quantityType[j].name;
            }
          }
          for(int j =0; j<firmaType.length;j++) {
            if (productBase[i].idFirma == firmaType[j].id) {
              productBase[i].firmaName = firmaType[j].name;
            }
          }
        }
        _fetchProductInfo.sink.add(productBase);
      }
    }
  }
  productFilter(idTip)async{
    List<AllResult> productType = await _repository.getProductTypeBase();
    List<AllResult> quantityType = await _repository.getQuantityTypBase();
    List<AllResult> firmaType = await _repository.getFirmaTypeBase();
    List<ProductResult> productBase = await _repository.productFilter(idTip);
    for(int i =0; i<productBase.length;i++){
      for(int j =0; j<productType.length;j++){
        if(productBase[i].idTip == productType[j].id){
          productBase[i].tipName = productType[j].name;
        }
      }
      for(int j =0; j<quantityType.length;j++){
        if(productBase[i].idEdiz == quantityType[j].id){
          productBase[i].edizName = quantityType[j].name;
        }
      }
      for(int j =0; j<firmaType.length;j++) {
        if (productBase[i].idFirma == firmaType[j].id) {
          productBase[i].firmaName = firmaType[j].name;
        }
      }
    }
    _fetchProductInfo.sink.add(productBase);
  }
  productFilterFirma(idFirma)async{
    List<AllResult> productType = await _repository.getProductTypeBase();
    List<AllResult> quantityType = await _repository.getQuantityTypBase();
    List<AllResult> firmaType = await _repository.getFirmaTypeBase();
    List<ProductResult> productBase = await _repository.productFilterFirmaBase(idFirma);
    for(int i =0; i<productBase.length;i++){
      for(int j =0; j<productType.length;j++){
        if(productBase[i].idTip == productType[j].id){
          productBase[i].tipName = productType[j].name;
        }
      }
      for(int j =0; j<quantityType.length;j++){
        if(productBase[i].idEdiz == quantityType[j].id){
          productBase[i].edizName = quantityType[j].name;
        }
      }
      for(int j =0; j<firmaType.length;j++) {
        if (productBase[i].idFirma == firmaType[j].id) {
          productBase[i].firmaName = firmaType[j].name;
        }
      }
    }
    _fetchProductInfo.sink.add(productBase);
  }
  productFilterEdiz(idEdiz)async{
    List<AllResult> productType = await _repository.getProductTypeBase();
    List<AllResult> quantityType = await _repository.getQuantityTypBase();
    List<AllResult> firmaType = await _repository.getFirmaTypeBase();
    List<ProductResult> productBase = await _repository.productFilterEdizBase(idEdiz);
    for(int i =0; i<productBase.length;i++){
      for(int j =0; j<productType.length;j++){
        if(productBase[i].idTip == productType[j].id){
          productBase[i].tipName = productType[j].name;
        }
      }
      for(int j =0; j<quantityType.length;j++){
        if(productBase[i].idEdiz == quantityType[j].id){
          productBase[i].edizName = quantityType[j].name;
        }
      }
      for(int j =0; j<firmaType.length;j++) {
        if (productBase[i].idFirma == firmaType[j].id) {
          productBase[i].firmaName = firmaType[j].name;
        }
      }
    }
    _fetchProductInfo.sink.add(productBase);
  }

  clearProduct()async{
    await _repository.clearProductBase();
    await getProductAll('', false);
  }
  deleteProduct(name,id,ProductResult porduct,context)async{
    HttpResult result = await _repository.deleteProduct(name,id);
    if(result.result["status"]){
      ToastDialog.showSuccessToast(context, "Tovar o'chirldi");
      await _repository.deleteProductBase(porduct);
      await getProductAll('', true);
    }else{
      ToastDialog.showErrorToast(context, result.result["message"],result.code);
    }
  }
  dispose(){
    _fetchProductInfo.close();
  }
  @override
  String toString() {
    return 'ProductBloc{}';
  }
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
          other is ProductBloc &&
              runtimeType == other.runtimeType;

  @override
  int get hashCode => runtimeType.hashCode;

  ProductBloc._internal();
  static final ProductBloc _singleton = ProductBloc._internal();
  factory ProductBloc() => _singleton;

}
final productBloc = ProductBloc();