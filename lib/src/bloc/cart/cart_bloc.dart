
import 'package:nserp/src/api/repository.dart';
import 'package:nserp/src/bloc/warehouse/warehouse_bloc.dart';
import 'package:nserp/src/model/cart/cart_model.dart';
import 'package:nserp/src/model/warehouse/warehouse_model.dart';
import 'package:nserp/src/utils/cache.dart';
import 'package:rxdart/rxdart.dart';

class CartBloc {
  final Repository _repository = Repository();
  final _fetchCartInfo = PublishSubject<List<CartModel>>();

  Stream<List<CartModel>> get getCartStream => _fetchCartInfo.stream;

  getAllCart(obj) async {
    List<CartModel> cartBase = await _repository.getCartBase(obj);
    _fetchCartInfo.sink.add(cartBase);
  }

  saveCart(data, warehouse, count) async {
    await _repository.saveCartBase(data);
    WarehouseResult warehouseResult = WarehouseResult(
        id: warehouse.id,
        name: warehouse.name,
        idSkl2: warehouse.idSkl2,
        idTip: warehouse.idTip,
        idFirma: warehouse.idFirma,
        idEdiz: warehouse.idEdiz,
        narhi: warehouse.narhi,
        narhiS: warehouse.narhiS,
        snarhi: warehouse.snarhi,
        snarhiS: warehouse.snarhiS,
        snarhi1: warehouse.snarhi1,
        snarhi1S: warehouse.snarhi1S,
        snarhi2: warehouse.snarhi2,
        snarhi2S: warehouse.snarhi2S,
        ksoni: warehouse.ksoni,
        ksm: warehouse.ksm,
        ksmS: warehouse.ksmS,
        psoni: warehouse.psoni,
        psm: warehouse.psm,
        psmS: warehouse.psmS,
        rsoni: warehouse.rsoni,
        rsm: warehouse.rsm,
        rsmS: warehouse.rsmS,
        hsoni: warehouse.hsoni,
        hsm: warehouse.hsm,
        hsmS: warehouse.hsmS,
        vsoni: warehouse.vsoni,
        vsm: warehouse.vsm,
        vsmS: warehouse.vsmS,
        vzsoni: warehouse.vzsoni,
        vzsm: warehouse.vzsm,
        vzsmS: warehouse.vzsmS,
        psksoni: warehouse.psksoni,
        psksm: warehouse.psksm,
        psksmS: warehouse.psksmS,
        rsksoni: warehouse.rsksoni,
        rsksm: warehouse.rsksm,
        rsksmS: warehouse.rsksmS,
        osoni: warehouse.osoni - count,
        osm: warehouse.osm,
        osmS: warehouse.osmS,
        osmT: warehouse.osmT,
        osmTS: warehouse.osmTS,
        ksmT: warehouse.ksmT,
        ksmTS: warehouse.ksmTS,
        yil: warehouse.yil,
        oy: warehouse.oy,
        idSkl0: warehouse.idSkl0,
        foyda: warehouse.foyda,
        foydaS: warehouse.foydaS,
        soni: warehouse.soni,
        vz: warehouse.vz,
        photo: warehouse.photo,
        md: warehouse.md);
    await _repository.updateWarehouseBase(warehouseResult);
    warehouseBloc.getAllWarehouse(CacheService.getidSkl(), '',false);
    await getAllCart('');
  }
  saveCartTransaction(data, count) async {
    await _repository.saveCartBase(data);
    warehouseBloc.getAllWarehouse(CacheService.getidSkl(), '',false);
    await getAllCart('');
  }


  updateCart(data) async {
    await _repository.updateCartBase(data);
    await getAllCart('');
  }

  deleteCart(id) async {
    await _repository.deleteCartBase(id);
    await getAllCart('');
  }

  clearCart() async {
    await _repository.clearCartBase();
    await getAllCart('');
  }
}

final cartBloc = CartBloc();
