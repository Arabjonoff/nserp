import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:nserp/main.dart';
import 'package:nserp/src/api/repository.dart';
import 'package:nserp/src/bloc/revision/cart_revision_bloc.dart';
import 'package:nserp/src/dialog/center_dialog.dart';
import 'package:nserp/src/dialog/toast_dialog.dart';
import 'package:nserp/src/model/revision/revision_model.dart';
import 'package:nserp/src/theme/app_colors.dart';
import 'package:nserp/src/theme/app_fonts.dart';
import 'package:nserp/src/utils/cache.dart';
import 'package:nserp/src/widget/button_widget.dart';
import 'package:nserp/src/widget/textfield_widget.dart';

class RevisionCartScreen extends StatefulWidget {
  final String ndoc;
  final int id;
  final ScrollController scrollController;
  const RevisionCartScreen({super.key, required this.scrollController, this.ndoc = '999', this.id = 0});

  @override
  State<RevisionCartScreen> createState() => _RevisionCartScreenState();
}

class _RevisionCartScreenState extends State<RevisionCartScreen> {
  double _revisionCount = 0, _count = 0, _priceUzs = 0, _priceUsd = 0;
  double _revisionPriceUzs = 0, _revisionPriceUsd = 0;

  @override
  void initState() {
    super.initState();
    revisionCartBloc.getRevisionAll();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cardDark,
      body: StreamBuilder<List<SklRevTov>>(
        stream: revisionCartBloc.fetchRevisionCartInfo,
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final data = snapshot.data!;
          _calculateTotals(data);

          return _buildCartContent(data);
        },
      ),
    );
  }

  void _calculateTotals(List<SklRevTov> data) {
    _revisionCount = 0;
    _count = 0;
    _priceUzs = 0;
    _priceUsd = 0;
    _revisionPriceUzs = 0;
    _revisionPriceUsd = 0;

    for (final item in data) {
      _revisionCount += item.nSoni;
      _count += item.soni;
      _priceUzs += item.nSoni * item.snarhi;
      _priceUsd += item.nSoni * item.snarhiS;
      _revisionPriceUzs += item.soni * item.snarhi;
      _revisionPriceUsd += item.soni * item.snarhiS;
    }
  }

  Widget _buildCartContent(List<SklRevTov> data) {
    return ListView.separated(
      controller: widget.scrollController,
      itemCount: data.length+1,
      separatorBuilder: (_, __) => Divider(color: Colors.grey.shade700),
      itemBuilder: (ctx, index) {
        if(index == data.length) {
          return _buildSummarySection(data);
        }
        return _buildCartItem(data[index], index);
        },
    );
  }

  Widget _buildCartItem(SklRevTov item, int index) {
    return ListTile(
      onTap: () => _showEditDialog(item),
      leading: Text("${index + 1}", style: AppStyle.bodyTex(Colors.white)),
      title: Text(item.name, style: AppStyle.bodyTex(Colors.white)),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("revizya soni: ${priceFormat(item.nSoni)}"),
          Text("ombor soni: ${priceFormat(item.soni)}"),
          Text("faqr soni: ${priceFormat(item.soni - item.nSoni)}"),
        ],
      ),
      trailing: IconButton(
        icon: const Icon(Icons.delete, color: Colors.red),
        onPressed: () => _showDeleteConfirmation(item.id),
      ),
    );
  }

  Widget _buildSummarySection(List<SklRevTov> data) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 16),
      padding: const EdgeInsets.all(4),
      child: Column(
        children: [
          _buildSummaryRow("Soni:", priceFormat(_count)),
          const Divider(),
          _buildSummaryRow("Reviziya soni:", priceFormat(_revisionCount)),
          const Divider(),
          _buildSummaryRow("Farqi:", priceFormat(_count - _revisionCount)),
          const Divider(),
          _buildSummaryRow(
            "Jami:",
            "${priceFormat(_priceUzs)} so'm | ${priceFormat(_priceUsd)} \$",
            isBold: true,
          ),
          const Divider(),
          _buildSummaryRow(
            "Farqi:",
            "${priceFormat(_revisionPriceUzs - _priceUzs)} so'm | ${priceFormat(_revisionPriceUsd - _priceUsd)} \$",
            isBold: true,
          ),
          const Divider(),
          SizedBox(height: 34.h),
          ButtonWidget(
            text: "Saqlash",
            onTap: () => _saveRevision(data),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value, {bool isBold = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: AppStyle.caption(Colors.white)),
        Text(value, style: isBold
            ? AppStyle.medium(Colors.white)
            : AppStyle.caption(Colors.white)),
      ],
    );
  }

  Future<void> _showEditDialog(SklRevTov data) async {
    final controller = TextEditingController(text: priceFormat(data.nSoni));

    await showModalBottomSheet(
      isScrollControlled: true,
      context: context,
      builder: (context) => _EditDialog(
        productName: data.name,
        controller: controller,
        onSave: () => _updateRevision(data, controller.text),
      ),
    );
  }

  void _updateRevision(SklRevTov data, String value) {
    try {
      data.nSoni = double.parse(value);
      revisionCartBloc.updateRevision(data);
      Navigator.pop(context);
    } catch (e) {
      ToastDialog.showErrorToast(context, "Noto'g'ri format", 0);
    }
  }

  void _showDeleteConfirmation(int id) {
    CenterDialog.showDeleteDialog(
      context,
          () {
        try {
          revisionCartBloc.deleteRevision(id);
          Navigator.pop(context);
        } catch (e) {
          ToastDialog.showErrorToast(context, e.toString(), 0);
        }
      },
      false,
    );
  }

  Future<void> _saveRevision(List<SklRevTov> data) async {
    CenterDialog.showLoadingDialog(context);

    try {
      final repository = Repository();
      final revision = RevisionResult(
        id: widget.id,
        sana: DateTime.now(),
        ndoc: widget.ndoc,
        izoh: '',
        sm: _revisionPriceUzs,
        smS: _revisionPriceUsd,
        idHodim: CacheService.getIdAgent(),
        pr: 0,
        yil: DateTime.now().year.toString(),
        oy: DateTime.now().month.toString(),
        idSkl: 1,
        vaqt: DateTime.now().toString(),
        f1: 0,
        f2: 0,
        nSm: _priceUzs,
        nSmS: _priceUsd,
        st: 1,
        sklRevTov: data,
      );

      final res = await repository.addRevision(revision);

      if (res.result["status"] == true) {
        Navigator.pop(context);
        revisionCartBloc.clearRevision();
        Navigator.pop(context);
      } else {
        Navigator.pop(context);
        ToastDialog.showErrorToast(context, "Saqlashda xatolik", 0);
      }
    } catch (e) {
      Navigator.pop(context);
      ToastDialog.showErrorToast(context, "Server xatosi", 0);
    }
  }
}

class _EditDialog extends StatelessWidget {
  final String productName;
  final TextEditingController controller;
  final VoidCallback onSave;

  const _EditDialog({
    required this.productName,
    required this.controller,
    required this.onSave,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Column(
        children: [
          SizedBox(height: 16.h),
          Text(productName, style: AppStyle.medium(Colors.white)),
          TextFiledWidget(
            autoFocus: true,
            keyboardType: true,
            hinText: "Qolgan soni",
            controller: controller,
          ),
          SizedBox(height: 8.h),
          ButtonWidget(text: "Yangilash", onTap: onSave),
          SizedBox(height: 34.h),
        ],
      ),
    );
  }
}