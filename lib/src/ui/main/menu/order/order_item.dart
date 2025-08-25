import 'package:flutter/material.dart';
import 'package:nserp/main.dart';
import 'package:nserp/src/model/order/order_model.dart';
import 'package:nserp/src/theme/app_colors.dart';

class OrderItemScreen extends StatelessWidget {
  final List<SklRsTov> data;
  const OrderItemScreen({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ListView.builder(
        itemCount: data.length,
          itemBuilder: (ctx,index){
        return ListTile(
          title: Text(data[index].name),
          subtitle: data[index].snarhi ==0?Text("${priceFormat(data[index].snarhiS)} x ${data[index].soni} = ${priceFormat(data[index].ssmS)} \$",style: TextStyle(color: AppColors.green)):Text("${priceFormat(data[index].snarhi.toInt())} x ${data[index].soni} = ${priceFormat(data[index].ssm.toInt())} so'm",style: TextStyle(color: AppColors.green),),
        );
      }),
    );
  }
}
