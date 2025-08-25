import 'package:nserp/src/api/repository.dart';
import 'package:nserp/src/model/income/income_model.dart';
import 'package:nserp/src/model/incomeproductmodel/income_model.dart';
import 'package:rxdart/rxdart.dart';

class CartIncome{
  final Repository _repository = Repository();
  final _fetchIncomeCart = PublishSubject<List<IncomeAddModel>>();
  Stream<List<IncomeAddModel>> get getIncomeStream => _fetchIncomeCart.stream;


  getIncomeCart() async {
    List<IncomeAddModel> res = await _repository.getIncomeProductBase();
    _fetchIncomeCart.sink.add(res);
  }
  addIncomeCart(IncomeAddModel model) async {
    _repository.saveIncomeProductBase(model);
    await getIncomeCart();
  }
  updateIncomeCart(IncomeAddModel model) async {
    _repository.updateIncomeProductBase(model);
    await getIncomeCart();
  }
  deleteIncomeCart(model) async {
    _repository.deleteIncomeProduct(model);
    await getIncomeCart();
  }
  deleteIncomeSklPr(id,idSklPr,idSkl2,date, month) async {
    _repository.prz1_del(id,idSklPr,idSkl2,date, month);
    await getIncomeCart();
  }
  clearIncomeCart() async {
    _repository.clearIncomeProductBase();
    await getIncomeCart();
  }
  dispose(){
    _fetchIncomeCart.close();
  }
}
final cartIncome = CartIncome();