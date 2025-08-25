import 'dart:io';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';
import 'package:nserp/src/api/repository.dart';
import 'package:nserp/src/bloc/product_bloc.dart';
import 'package:nserp/src/dialog/bottom_dialog.dart';
import 'package:nserp/src/dialog/toast_dialog.dart';
import 'package:nserp/src/model/http_result.dart';
import 'package:nserp/src/model/product/product_model.dart';
import 'package:nserp/src/theme/app_fonts.dart';
import 'package:nserp/src/theme/app_theme.dart';
import 'package:nserp/src/utils/cache.dart';
import 'package:nserp/src/utils/rx_bus.dart';
import 'package:nserp/src/widget/button_widget.dart';
import 'package:nserp/src/widget/textfield_widget.dart';
import 'package:provider/provider.dart';
import 'package:path_provider/path_provider.dart';
import 'package:image/image.dart' as img;

class UpdateProductScreen extends StatefulWidget {
  final ProductResult data;
  const UpdateProductScreen({super.key, required this.data});

  @override
  State<UpdateProductScreen> createState() => _UpdateProductScreenState();
}

class _UpdateProductScreenState extends State<UpdateProductScreen> {
  final Repository _repository = Repository();
  TextEditingController controllerName = TextEditingController();
  TextEditingController controllerType = TextEditingController();
  TextEditingController controllerTypeId = TextEditingController();
  TextEditingController controllerQuantity = TextEditingController();
  TextEditingController controllerQuantityId = TextEditingController();
  TextEditingController controllerCompanyId = TextEditingController();
  TextEditingController controllerCompany = TextEditingController();
  TextEditingController controllerMinQty = TextEditingController();
  TextEditingController controllerBarcode = TextEditingController();
  File? _image =File("");
  final picker = ImagePicker();
  bool isLoading = false;
  bool isLoadingImg = false;
  @override
  void initState() {
    controllerName.text = widget.data.name;
    controllerType.text = widget.data.tipName;
    controllerTypeId.text = widget.data.idTip.toString();
    controllerQuantity.text = widget.data.edizName;
    controllerQuantityId.text = widget.data.idEdiz.toString();
    controllerCompanyId.text = widget.data.idFirma.toString();
    controllerCompany.text = widget.data.firmaName;
    controllerMinQty.text = widget.data.msoni.toString();
    rxBusListener();
    super.initState();
  }
  @override
  void dispose() {
    controllerName.dispose();
    controllerType.dispose();
    controllerTypeId.dispose();
    controllerQuantity.dispose();
    controllerQuantityId.dispose();
    controllerCompanyId.dispose();
    controllerCompany.dispose();
    controllerMinQty.dispose();
    controllerBarcode.dispose();
    _rxBusDispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ThemeProvider provider = Provider.of(context);
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Text("Mahsulot nomi qo'shish"),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextFiledWidget(hinText: "Mahsulot nomi", controller: controllerName),
            TextFiledWidget(
              hinText: "Mahsulot turi",
              controller: controllerType,
              enable: false,
              suffixIcon: Icons.keyboard_arrow_down_outlined,
              onTap: (){
                BottomDialog.showBottomProductFilterDialog(context, "turi");
              },
            ),
            TextFiledWidget(
              hinText: "O'lochov birligi",
              controller: controllerQuantity,
              enable: false,
              suffixIcon: Icons.keyboard_arrow_down_outlined,
              onTap: (){
                BottomDialog.showBottomProductFilterDialog(context, "ediz");
              },
            ),
            TextFiledWidget(
              hinText: "Ishalb chiqaruvchi firma",
              controller: controllerCompany,
              enable: false,
              suffixIcon: Icons.keyboard_arrow_down_outlined,
              onTap: (){
                BottomDialog.showBottomProductFilterDialog(context, "firma");
              },
            ),
            TextFiledWidget(
              hinText: "Minimal soni",
              controller: controllerMinQty,
              keyboardType: true,
            ),
            Padding(
              padding: EdgeInsets.only(left: 16.0.w, bottom: 8.h, top: 8.h),
              child: Text(
                "Mahsulot rasmi",
                style: AppStyle.bodyTex(provider.themeMode().textColor),
              ),
            ),
            Padding(
              padding: EdgeInsets.only(left: 16.w, right: 16.w),
              child: GestureDetector(
                onTap: () {
                  getImage(ImageSource.gallery);
                  // _showPicker(context);
                },
                child: DottedBorder(
                  color: Colors.grey,
                  borderType: BorderType.RRect,
                  strokeWidth: 1,
                  dashPattern: const [4, 5],
                  radius: const Radius.circular(10),
                  child: Card(
                    child: Container(
                      decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10)),
                      width: double.infinity,
                      height: 148.h,
                      child: isLoadingImg
                          ? const Center(child: CircularProgressIndicator())  // Show loading while image is being processed
                          : (_image!.path.isEmpty
                          ? CachedNetworkImage(
                        imageUrl: "${CacheService.getBaseUrl()}images/002/${widget.data.photo}",
                        placeholder: (context, url) =>
                        const Center(child: CircularProgressIndicator()),
                        fit: BoxFit.contain,
                        errorWidget: (context, url, error) => const Icon(Icons.error),
                      )
                          : Image.file(
                        _image!,
                        fit: BoxFit.cover,
                      )),
                    ),
                  ),
                ),
              ),
            ),
            // TextFiledWidget(
            //   hinText: "SHTIX raqam",
            //   controller: controllerBarcode,
            //   keyboardType: true,
            // ),
            SizedBox(
              height: 34.h,
            ),
            ButtonWidget(text: "Saqlash", onTap: _updateProduct,isLoad: isLoading,),
            SizedBox(
              height: 34.h,
            )
          ],
        ),
      ),
    );
  }
  void rxBusListener(){
    RxBus.register(tag: "turi",).listen((event) {
      controllerTypeId.text = event;
    });
    RxBus.register(tag: "turiName",).listen((event) {
      controllerType.text = event;
    });
    RxBus.register(tag: "ediz",).listen((event) {
      controllerQuantityId.text = event;
    });
    RxBus.register(tag: "edizName",).listen((event) {
      controllerQuantity.text = event;
    });
    RxBus.register(tag: "firma",).listen((event) {
      controllerCompanyId.text = event;
    });
    RxBus.register(tag: "firmaName",).listen((event) {
      controllerCompany.text = event;
    });
  }

  void _rxBusDispose() {
    RxBus.destroy(tag: "turi");
    RxBus.destroy(tag: "turiName");
    RxBus.destroy(tag: "ediz");
    RxBus.destroy(tag: "edizName");
    RxBus.destroy(tag: "firma");
    RxBus.destroy(tag: "firmaName");
  }

  Future getImage(ImageSource source) async {
    setState(() {
      isLoadingImg = true;
    });
    final pickedFile = await picker.pickImage(source: source);
    setState(() {
      if (pickedFile != null) {
        File imageFile = File(pickedFile.path);
        int sizeInBytes = imageFile.lengthSync();
        double sizeInMb = sizeInBytes / (1024 * 1024);
        if (sizeInMb > 1) {
          _compressImage(imageFile);
        } else {
          _image = imageFile;
        }
      } else {
        print('No image selected.');
      }
      isLoadingImg = false;  // Hide loading indicator
    });
  }

  Future<void> _compressImage(File imageFile) async {
    final tempDir = await getTemporaryDirectory();
    final path = tempDir.path;
    img.Image? image = img.decodeImage(imageFile.readAsBytesSync());
    img.Image compressedImage = img.copyResize(image!, width: 800);
    File compressedFile = File('$path/img_${DateTime.now().millisecondsSinceEpoch}.jpg')
      ..writeAsBytesSync(img.encodeJpg(compressedImage, quality: 85));
    int sizeInBytes = compressedFile.lengthSync();
    double sizeInMb = sizeInBytes / (1024 * 1024);
    if (sizeInMb > 1) {
      _compressImage(compressedFile);
    } else {
      setState(() {
        _image = compressedFile;
      });
    }
  }

  void _showPicker(context) {
    showModalBottomSheet(
        context: context,
        builder: (BuildContext bc) {
          return SafeArea(
            child: Wrap(
              alignment: WrapAlignment.center,
              children: <Widget>[
                ListTile(
                    leading: const Icon(Icons.photo_library),
                    title: const Text('Gallery'),
                    onTap: () {
                      getImage(ImageSource.gallery);
                      Navigator.of(context).pop();
                    }),
                TextButton(onPressed: (){
                  Navigator.pop(context);
                }, child: Text("Yopish",style: AppStyle.small(Colors.red),))
              ],
            ),
          );
        });
  }

  void _updateProduct()async {
    setState(() => isLoading = true);
    if (controllerName.text.isEmpty) {
      ToastDialog.showErrorToast(context, "Iltimos barcha maydonlarni to\'ldiring.",0);
      setState(() => isLoading = false);
      return;
    }else{
      Map<String, dynamic> data = {
        "ID":widget.data.id,
        "NAME":controllerName.text,
        "ID_TIP":controllerTypeId.text.isEmpty?-1:controllerTypeId.text,
        "ID_EDIZ":controllerQuantityId.text.isEmpty?-1:controllerQuantityId.text,
        "ID_FIRMA":controllerCompanyId.text.isEmpty?-1:controllerCompanyId.text,
        "VZ":0,
        "MSONI":controllerMinQty.text.isEmpty?0:controllerMinQty.text,
        "ST":1,
        "PRZ":0,
      };
      HttpResult httpResult = await _repository.updateProduct(data);
      if(httpResult.result["status"]){
        controllerName.clear();
        if(_image!.path.isNotEmpty){
          HttpResult imageResult = await _repository.postImage(_image!.path,widget.data.id.toString());
          if(imageResult.result["status"]){
            productBloc.clearProduct();
            setState(() => isLoading = false);
            Navigator.pop(context);
            ToastDialog.showSuccessToast(context, "Mahsulot qo'shildi");
          }else{
            setState(() => isLoading = false);
          }
        }else{
          productBloc.clearProduct();
          setState(() => isLoading = false);
          Navigator.pop(context);
          ToastDialog.showSuccessToast(context, "Mahsulot qo'shildi");
        }
      }
      else{
        setState(() => isLoading = false);
        ToastDialog.showErrorToast(context, httpResult.result["message"],0);
      }
    }
  }
}
