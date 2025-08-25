import 'package:nserp/src/api/repository.dart';
import 'package:nserp/src/model/incomeproductmodel/income_model.dart';
import 'package:rxdart/rxdart.dart';

class CartIncome{
  final Repository _repository = Repository();
  final _fetchIncomeCart = PublishSubject<List<IncomeAddModelProduct>>();
  Stream<List<IncomeAddModelProduct>> get getIncomeStream => _fetchIncomeCart.stream;


  getIncomeCart() async {
    List<IncomeAddModelProduct> res = await _repository.getIncomeProductBaseProduct();
    _fetchIncomeCart.sink.add(res);
  }
  addIncomeCart(IncomeAddModelProduct model) async {
    _repository.saveIncomeProductBaseProduct(model);
    await getIncomeCart();
  }
  updateIncomeCart(IncomeAddModelProduct model) async {
    _repository.updateIncomeProductBaseProduct(model);
    await getIncomeCart();
  }
  deleteIncomeCart(model) async {
    _repository.deleteIncomeProductProduct(model);
    await getIncomeCart();
  }
  deleteIncomeSklPr(id,idSklPr,idSkl2) async {
    _repository.deleteIncomeSklPr(id,idSklPr,idSkl2);
    await getIncomeCart();
  }
  clearIncomeCart() async {
    _repository.clearIncomeProductBaseProduct();
    await getIncomeCart();
  }
  dispose(){
    _fetchIncomeCart.close();
  }
}
final cartIncome = CartIncome();