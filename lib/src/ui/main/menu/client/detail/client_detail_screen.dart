import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:nserp/main.dart';
import 'package:nserp/src/bloc/client/detail/client_detail_bloc.dart';
import 'package:nserp/src/bloc/client/detail/client_product_info_bloc.dart';
import 'package:nserp/src/model/client/client_detail_model.dart';
import 'package:nserp/src/model/client/client_modal.dart';
import 'package:nserp/src/model/order/order_model.dart';
import 'package:nserp/src/theme/app_colors.dart';
import 'package:nserp/src/theme/app_fonts.dart';
import 'package:nserp/src/theme/app_theme.dart';
import 'package:nserp/src/utils/cache.dart';
import 'package:provider/provider.dart';

class ClientDetailScreen extends StatefulWidget {
  final ClientResult data;
  const ClientDetailScreen({super.key, required this.data});

  @override
  State<ClientDetailScreen> createState() => _ClientDetailScreenState();
}

class _ClientDetailScreenState extends State<ClientDetailScreen> {
  int month = DateTime.now().month;
  int year = DateTime.now().year;

  @override
  void initState() {
    clientDetailBloc.getAllClient(year, month, widget.data.idT);
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    ThemeProvider provider = Provider.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.data.name),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(50.0),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Card(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  DropdownButtonHideUnderline(
                    child: DropdownButton<int>(
                      value: year,
                      icon: const SizedBox(),
                      onChanged: (newYear) {
                        setState(() {
                          year = newYear!;
                          clientDetailBloc.getAllClient(year, month, widget.data.idT);
                        });
                      },
                      items: List.generate(5, (index) {
                        int currentYear = DateTime.now().year - index;
                        return DropdownMenuItem(
                          value: currentYear,
                          child: Text('  $currentYear   ',style: AppStyle.medium(provider.themeMode().textColor),),
                        );
                      }),
                    ),
                  ),
                  DropdownButtonHideUnderline(
                    child: DropdownButton<int>(
                      value: month,
                      icon: const SizedBox(),
                      padding: EdgeInsets.zero,
                      onChanged: (newMonth) {
                        setState(() {
                          month = newMonth!;
                          clientDetailBloc.getAllClient(year, month, widget.data.idT);
                        });
                      },
                      items: List.generate(12, (index) {
                        int currentMonth = index + 1;
                        return DropdownMenuItem(
                          value: currentMonth,
                          child: Text(DateFormat('MMMM').format(DateTime(0, currentMonth)),style: AppStyle.medium(provider.themeMode().textColor),),
                        );
                      }),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      body: StreamBuilder<List<ClientDetailModel>>(
        stream: clientDetailBloc.getClientDetailStream,
        builder: (context, snapshot) {
          if (snapshot.hasData) {
            var data = snapshot.data!;
            return ListView.builder(
              itemCount: data.length,
              itemBuilder: (ctx, index) {
                return Card(
                  child: data[index].idOper == 1?ListTile(
                    onTap: () {
                      showBottomDialog(ctx, data[index].idToch, data[index].sana, provider);
                    },
                    title: Text(
                      data[index].name,
                      style: AppStyle.medium(provider.themeMode().textColorBold),
                    ),
                    subtitle: checkIdOper(data[index], provider),
                    trailing: Text(DateFormat('yyyy-MM-dd').format(data[index].sana)),
                  ):ListTile(
                    title: Text(
                      data[index].name,
                      style: AppStyle.medium(provider.themeMode().textColorBold),
                    ),
                    subtitle: checkIdOper(data[index], provider),
                    trailing: Text(DateFormat('yyyy-MM-dd').format(data[index].sana)),
                  ),
                );
              },
            );
          }
          return const SizedBox();
        },
      ),
    );
  }

  showBottomDialog(context, idT, sana, ThemeProvider provider) {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
          child: SizedBox(
            width: MediaQuery.of(context).size.width,
            child: StreamBuilder<List<OrderResult>>(
              stream: clientProductInfoBloc.getClientProductInfo,
              builder: (context, snapshot) {
                if (snapshot.hasData) {
                  var data = snapshot.data!;
                  return ListView.builder(
                    itemCount: data.length,
                    itemBuilder: (ctx, index) {
                      return ListView.builder(
                        shrinkWrap: true,
                        itemCount: data[index].sklRsTov.length,
                        itemBuilder: (ctx, i) {
                          return ListTile(
                            title: Text(data[index].sklRsTov[i].name),
                            subtitle: data[index].sklRsTov[i].snarhi == 0 ? Text(
                              "${priceFormat(data[index].sklRsTov[i].snarhiS)} x ${data[index].sklRsTov[i].soni} = ${priceFormat(data[index].sklRsTov[i].ssmS)} \$",
                              style:  TextStyle(color: AppColors.green),
                            ) : Text(
                              "${priceFormat(data[index].sklRsTov[i].snarhi)} x ${data[index].sklRsTov[i].soni} = ${priceFormat(data[index].sklRsTov[i].ssm)} so'm",
                              style:  TextStyle(color: AppColors.green),
                            ),
                          );
                        },
                      );
                    },
                  );
                } else {
                  clientProductInfoBloc.getAllProductInfo(
                    idT,
                    DateFormat('yyyy-MM-dd').format(sana),
                    DateFormat('yyyy-MM-dd').format(sana),
                    CacheService.getidSkl(),
                  );
                  return Container();
                }
              },
            ),
          ),
        );
      },
    );
  }

  Widget checkIdOper(ClientDetailModel data, ThemeProvider provider) {
    switch (data.idOper) {
      case 0:
        return Row(
          children: [
            Text(
              "${priceFormat(data.oKarzi)} uzs | ",
              style: AppStyle.bodyTex(provider.themeMode().textColorBold),
            ),
            Text(
              "${priceFormat(data.oKarziS)} \$",
              style: AppStyle.bodyTex(provider.themeMode().textColorBold),
            ),
          ],
        );
      case 1:
        return Row(
          children: [
            Text(
              "${priceFormat(data.tovar)} uzs | ",
              style: AppStyle.bodyTex(provider.themeMode().textColorBold),
            ),
            Text(
              "${priceFormat(data.tovarS)} \$",
              style: AppStyle.bodyTex(provider.themeMode().textColorBold),
            ),
          ],
        );
      case 2:
        return Row(
          children: [
            Text(
              "${priceFormat(data.tulov)} uzs | ",
              style: AppStyle.bodyTex(provider.themeMode().textColorBold),
            ),
            Text(
              "${priceFormat(data.tulovS)} \$",
              style: AppStyle.bodyTex(provider.themeMode().textColorBold),
            ),
          ],
        );
      case 3:
        return Row(
          children: [
            Text(
              "${priceFormat(data.kaytdi)} uzs | ",
              style: AppStyle.bodyTex(provider.themeMode().textColorBold),
            ),
            Text(
              "${priceFormat(data.kaytdiS)} \$",
              style: AppStyle.bodyTex(provider.themeMode().textColorBold),
            ),
          ],
        );
      case 4:
        return Row(
          children: [
            Text(
              "${priceFormat(data.skidka)} uzs | ",
              style: AppStyle.bodyTex(provider.themeMode().textColorBold),
            ),
            Text(
              "${priceFormat(data.skidkaS)} \$",
              style: AppStyle.bodyTex(provider.themeMode().textColorBold),
            ),
          ],
        );
      case 5:
        return Row(
          children: [
            Text(
              "${priceFormat(data.tovarP)} uzs | ",
              style: AppStyle.bodyTex(provider.themeMode().textColorBold),
            ),
            Text(
              "${priceFormat(data.tovarPS)} \$",
              style: AppStyle.bodyTex(provider.themeMode().textColorBold),
            ),
          ],
        );
      case 6:
        return Row(
          children: [
            Text(
              "${priceFormat(data.tulovP)} uzs | ",
              style: AppStyle.bodyTex(provider.themeMode().textColorBold),
            ),
            Text(
              "${priceFormat(data.tulovPS)} \$",
              style: AppStyle.bodyTex(provider.themeMode().textColorBold),
            ),
          ],
        );
      case 10:
        return Row(
          children: [
            Text(
              "${priceFormat(data.oKarzi)} uzs | ",
              style: AppStyle.bodyTex(provider.themeMode().textColorBold),
            ),
            Text(
              "${priceFormat(data.oKarziS)} \$",
              style: AppStyle.bodyTex(provider.themeMode().textColorBold),
            ),
          ],
        );
      default:
        return const Text('');
    }
  }
}
