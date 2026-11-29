import 'dart:io';

import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';
import 'package:pechat_pay/data/repository/auth.dart';
import 'package:pechat_pay/data/style/text_form_style.dart';
import 'package:pechat_pay/logon/tasks/tasks_cubit.dart';

import '../../../../data/style/text_style.dart';
import '../../../../data/style/validaor.dart';
import '../../../../data/theme/theme_class.dart';
import '../list_tile.dart';

enum _Layout { phone, smallTablet, tablet }

// ============================================================
// ASOSIY EKRAN
// ============================================================

class DriverAddEdit extends StatefulWidget {
  final String? driverName;
  final String? driverPhoneNumber;
  final String? licensePlate;
  final int? id;
  final String? unpaidPechatsCount;
  final String? unpaidPechatsSum;
  final File? image;

  const DriverAddEdit({
    super.key,
    this.driverName,
    this.driverPhoneNumber,
    this.licensePlate,
    this.id,
    this.unpaidPechatsSum,
    this.unpaidPechatsCount,
    this.image,
  });

  @override
  State<DriverAddEdit> createState() => _DriverAddEditState();
}

class _DriverAddEditState extends State<DriverAddEdit> {
  final formKey = GlobalKey<FormState>();
  final ImagePicker picker = ImagePicker();

  String? name;
  String? phone;
  String? carNumber;
  bool isLoadingShown = false;
  File? selectedImage;

  bool get isEdit => widget.driverName != null;

  _Layout get layout {
    final side = MediaQuery.sizeOf(context).shortestSide;
    if (side < 600) return _Layout.phone;
    if (side < 790) return _Layout.smallTablet;
    return _Layout.tablet;
  }

  @override
  void initState() {
    super.initState();
    selectedImage = widget.image;
  }

  void onNameSaved(String? value) {
    name = value?.trim();
  }

  void onPhoneSaved(String? value) {
    // "+998" prefiks sifatida alohida turibdi, shuning uchun qo'shib yuboramiz
    phone = '+998${(value ?? '').replaceAll(' ', '')}';
  }

  void onPlateSaved(String? value) {
    // "40 A777AA" -> "40A777AA"
    carNumber = (value ?? '').replaceAll(' ', '').toUpperCase();
  }

  Future<void> onTap() async {
    if (isLoadingShown) return;

    FocusScope.of(context).unfocus();

    if (!formKey.currentState!.validate()) return;
    formKey.currentState!.save();

    final oldPlate = (widget.licensePlate ?? '')
        .replaceAll(' ', '')
        .toUpperCase();
    final oldPhone = (widget.driverPhoneNumber ?? '').replaceAll(' ', '');

    final changed =
        !isEdit ||
        oldPlate != carNumber ||
        widget.driverName != name ||
        oldPhone != phone ||
        selectedImage != widget.image;

    // Hech narsa o'zgarmagan bo'lsa, jimgina turib qolmasdan ekrandan chiqamiz
    if (!changed) {
      Navigator.pop(context);
      return;
    }

    setState(() => isLoadingShown = true);

    try {
      final ok = await context.read<TasksCubit>().createUpdateDriver(
        name!,
        phone!,
        carNumber!,
        selectedImage,
        widget.id,
      );

      if (!mounted) return;

      if (ok) {
        Navigator.pop(context);
      }
    } catch (e) {
      debugPrint('Haydovchini saqlashda xatolik: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Xatolik yuz berdi. Qayta urinib ko'ring"),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => isLoadingShown = false);
      }
    }
  }

  Future<void> pickImage(ImageSource source) async {
    try {
      final XFile? picked = await picker.pickImage(
        source: source,
        imageQuality: 85,
      );

      if (picked == null || !mounted) return;

      setState(() {
        selectedImage = File(picked.path);
      });
    } catch (e) {
      debugPrint('Rasm tanlashda xatolik: $e');
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text("Rasmni olib bo'lmadi")));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final myTheme = Theme.of(context).extension<ThemeClass>()!;

    return PopScope(
      // Yuklanayotgan paytda orqaga qaytishni bloklaymiz
      canPop: !isLoadingShown,
      child: Stack(
        children: [
          Scaffold(
            appBar: AppBar(
              surfaceTintColor: Colors.transparent,
              scrolledUnderElevation: 0,
              elevation: 0,
              backgroundColor: myTheme.globalBackgroundColor,
              toolbarHeight: 70.h,
              title: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isEdit ? "Haydovchini tahrirlash" : "Haydovchi qo'shish",
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.style18.copyWith(
                      fontWeight: FontWeight.bold,
                      color: myTheme.text,
                    ),
                  ),
                  Text(
                    isEdit
                        ? "Haydovchi shaxsiy va avtomobil ma'lumotlarini yangilash"
                        : "PechatPay tizimiga yangi haydovchi ro'yxatdan o'tkazish",
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.style12.copyWith(
                      color: myTheme.text,
                      fontWeight: FontWeight.w100,
                    ),
                  ),
                ],
              ),
            ),
            body: SafeArea(
              child: Form(
                key: formKey,
                child: _DriverFormBody(
                  layout: layout,
                  image: selectedImage,
                  driverName: widget.driverName,
                  driverPhoneNumber: widget.driverPhoneNumber,
                  licensePlate: widget.licensePlate,
                  unpaidPechatsCount: widget.unpaidPechatsCount,
                  unpaidPechatsSum: widget.unpaidPechatsSum,
                  onTap: onTap,
                  onCamera: () => pickImage(ImageSource.camera),
                  onGallery: () => pickImage(ImageSource.gallery),
                  onRemove: () => setState(() => selectedImage = null),
                  onNameSaved: onNameSaved,
                  onPhoneSaved: onPhoneSaved,
                  onPlateSaved: onPlateSaved,
                ),
              ),
            ),
          ),
          if (isLoadingShown)
            Positioned.fill(
              child: ColoredBox(
                color: Colors.black87.withValues(alpha: 0.7),
                child: Center(
                  child: CircularProgressIndicator(color: myTheme.globalColor),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// ============================================================
// YORDAMCHI FUNKSIYALAR
// ============================================================

/// Serverdan kelgan maydon xatosini oladi (bo'lmasa null).
/// Misol: _serverError(state, (d) => d.name)
String? _serverError(TasksState state, dynamic Function(dynamic data) pick) {
  if (state is! TasksError) return null;
  final data = state.tokenErorrModel.data;
  if (data == null) return null;
  final list = pick(data) as List?;
  if (list == null || list.isEmpty) return null;
  return list.first.toString();
}

/// "+998901234567" -> "901234567" (qisqa/bo'sh raqamda ham yiqilmaydi)
String? _phoneForField(String? full) {
  if (full == null) return null;
  var digits = full.replaceAll(RegExp(r'\s'), '');
  if (digits.startsWith('+998')) {
    digits = digits.substring(4);
  } else if (digits.startsWith('998')) {
    digits = digits.substring(3);
  }
  return digits;
}

// ============================================================
// BITTA UMUMIY BODY (telefon / kichik planshet / planshet)
// ============================================================

class _DriverFormBody extends StatelessWidget {
  final _Layout layout;
  final File? image;
  final String? driverName;
  final String? driverPhoneNumber;
  final String? licensePlate;
  final String? unpaidPechatsCount;
  final String? unpaidPechatsSum;
  final VoidCallback onTap;
  final VoidCallback onCamera;
  final VoidCallback onGallery;
  final VoidCallback onRemove;
  final ValueChanged<String?> onNameSaved;
  final ValueChanged<String?> onPhoneSaved;
  final ValueChanged<String?> onPlateSaved;

  const _DriverFormBody({
    required this.layout,
    required this.image,
    required this.driverName,
    required this.driverPhoneNumber,
    required this.licensePlate,
    required this.unpaidPechatsCount,
    required this.unpaidPechatsSum,
    required this.onTap,
    required this.onCamera,
    required this.onGallery,
    required this.onRemove,
    required this.onNameSaved,
    required this.onPhoneSaved,
    required this.onPlateSaved,
  });

  @override
  Widget build(BuildContext context) {
    final myTheme = Theme.of(context).extension<ThemeClass>()!;

    return BlocBuilder<TasksCubit, TasksState>(
      builder: (context, state) {
        final identity = _IdentityCard(
          state: state,
          image: image,
          driverName: driverName,
          driverPhoneNumber: driverPhoneNumber,
          onCamera: onCamera,
          onGallery: onGallery,
          onRemove: onRemove,
          onNameSaved: onNameSaved,
          onPhoneSaved: onPhoneSaved,
        );

        final car = _CarCard(
          state: state,
          licensePlate: licensePlate,
          onPlateSaved: onPlateSaved,
        );

        return SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: EdgeInsets.symmetric(
            vertical: 16.h,
            horizontal: layout == _Layout.smallTablet ? 30.w : 16.w,
          ),
          child: Column(
            children: [
              if (layout == _Layout.tablet)
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(child: identity),
                      SizedBox(width: 16.w),
                      Expanded(child: car),
                    ],
                  ),
                )
              else ...[
                identity,
                SizedBox(height: 16.h),
                car,
              ],
              SizedBox(height: 16.h),
              _BalanceCard(
                driverName: driverName,
                unpaidPechatsCount: unpaidPechatsCount,
                unpaidPechatsSum: unpaidPechatsSum,
              ),
              SizedBox(height: 16.h),
              SizedBox(
                height: 48.h,
                width: double.infinity,
                child: ElevatedButton(
                  style: AppTextFormStyle.buttonStyleBorder(
                    background: myTheme.globalColor,
                    foreground: myTheme.textColor,
                  ),
                  onPressed: onTap,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Image.asset(
                        "assets/img_25.png",
                        width: 15.w,
                        color: myTheme.textColor,
                      ),
                      Text(
                        driverName == null
                            ? " Haydovchini saqlash"
                            : " O'zgarishlarni saqlash",
                        style: AppTextStyles.style14,
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 16.h),
              SizedBox(
                height: 48.h,
                width: double.infinity,
                child: ElevatedButton(
                  style: AppTextFormStyle.buttonStyleBorder(
                    button: true,
                    background: Colors.transparent,
                    foreground: myTheme.text,
                  ),
                  onPressed: () => Navigator.pop(context),
                  child: Text("Bekor qilish", style: AppTextStyles.style14),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ============================================================
// KICHIK QISMLAR
// ============================================================

class _Card extends StatelessWidget {
  final Widget child;

  const _Card({required this.child});

  @override
  Widget build(BuildContext context) {
    final myTheme = Theme.of(context).extension<ThemeClass>()!;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(vertical: 16.h, horizontal: 16.w),
      decoration: AppTextFormStyle.container(
        color: myTheme.textColor,
        shadow: true,
        borderColor: myTheme.unselctedColor.withValues(alpha: 0.5),
      ),
      child: child,
    );
  }
}

class _CardHeader extends StatelessWidget {
  final String asset;
  final String title;

  const _CardHeader({required this.asset, required this.title});

  @override
  Widget build(BuildContext context) {
    final myTheme = Theme.of(context).extension<ThemeClass>()!;

    return Row(
      children: [
        ContainerWidget(
          vertical: 40.h,
          horizontal: 38.w,
          assets: asset,
          assetsHorizontal: 20.w,
          assetsVertical: 20.h,
          assetsColor: myTheme.globalColor,
          boxDecoration: AppTextFormStyle.container(
            color: myTheme.globalColor.withValues(alpha: 0.09),
          ),
        ),
        SizedBox(width: 5.w),
        Expanded(
          child: Text(
            title,
            maxLines: 2,
            textAlign: TextAlign.start,
            style: AppTextStyles.style12.copyWith(color: myTheme.text),
          ),
        ),
      ],
    );
  }
}

class _Label extends StatelessWidget {
  final String text;

  const _Label(this.text);

  @override
  Widget build(BuildContext context) {
    final myTheme = Theme.of(context).extension<ThemeClass>()!;

    return Text(
      text,
      style: AppTextStyles.style13.copyWith(
        color: myTheme.text,
        fontWeight: FontWeight.bold,
      ),
    );
  }
}

/// Rasm ko'rinishi + doim ko'rinib turadigan "Kamera" va "Galereya" tugmalari
class _PhotoSection extends StatelessWidget {
  final File? image;
  final VoidCallback onCamera;
  final VoidCallback onGallery;
  final VoidCallback onRemove;

  const _PhotoSection({
    required this.image,
    required this.onCamera,
    required this.onGallery,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final myTheme = Theme.of(context).extension<ThemeClass>()!;

    Widget actionButton(
      IconData icon,
      String text,
      VoidCallback onPressed,
      Color color,
      String unText,
    ) {
      return Expanded(
        child: SizedBox(
          height: 50.h,
          child: ElevatedButton(
            style: AppTextFormStyle.buttonStyleBorder(
              background: myTheme.textColor,
              foreground: myTheme.text,
              button: false,
            ),
            onPressed: onPressed,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircleAvatar(
                  backgroundColor: color.withValues(alpha: 0.1),
                  radius: 20.r,
                  child: Icon(icon, size: 18.w, color: color),
                ),

                SizedBox(width: 6.w),
                Flexible(
                  child: Column(
                    mainAxisAlignment: .center,
                    crossAxisAlignment: .start,
                    children: [
                      Text(
                        text,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.style13.copyWith(
                          color: myTheme.text,
                        ),
                      ),
                      Text(
                        unText,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.style10
                            .copyWith(color: myTheme.text)
                            .copyWith(fontWeight: .w300),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Column(
      children: [
        // Rasm ko'rinishi (bosilmaydi)
        DottedBorder(
          options: RoundedRectDottedBorderOptions(
            color: myTheme.globalColor.withValues(alpha: 0.5),
            strokeWidth: 1.5,
            dashPattern: [5, 2],
            radius: Radius.circular(16.r),
          ),
          child: Container(
            alignment: Alignment.center,
            width: double.infinity,
            height: 120.h,
            decoration: AppTextFormStyle.container(
              color: myTheme.globalColor.withValues(alpha: 0.05),
            ),
            child: Column(
              mainAxisAlignment: .center,
              children: [
                image != null
                    ? CircleAvatar(
                        backgroundImage: FileImage(image!, scale: 1),
                        radius: 40.r,
                      )
                    : CircleAvatar(
                        backgroundColor: myTheme.globalColor.withValues(
                          alpha: 0.1,
                        ),
                        radius: 40.r,
                        child: Icon(
                          Icons.person_outline,
                          size: 35.w,
                          color: myTheme.globalColor,
                        ),
                      ),
                SizedBox(height: 5.h),
                Text(
                  "PNG,JPG(512 KB gacha)",
                  style: AppTextStyles.style10.copyWith(
                    color: myTheme.unselctedColor,
                  ),
                ),
              ],
            ),
          ),
        ),
        SizedBox(height: 10.h),
        Row(
          children: [
            actionButton(
              Icons.camera_alt_outlined,
              'Kamera',
              onCamera,
              myTheme.globalColor,
              "Suratga olish",
            ),
            SizedBox(width: 10.w),
            actionButton(
              Icons.photo_library_outlined,
              'Galereya',
              onGallery,
              myTheme.phonColor,
              "Tanlash",
            ),
          ],
        ),
      ],
    );
  }
}

class _IdentityCard extends StatelessWidget {
  final TasksState state;
  final File? image;
  final String? driverName;
  final String? driverPhoneNumber;
  final VoidCallback onCamera;
  final VoidCallback onGallery;
  final VoidCallback onRemove;
  final ValueChanged<String?> onNameSaved;
  final ValueChanged<String?> onPhoneSaved;

  const _IdentityCard({
    required this.state,
    required this.image,
    required this.driverName,
    required this.driverPhoneNumber,
    required this.onCamera,
    required this.onGallery,
    required this.onRemove,
    required this.onNameSaved,
    required this.onPhoneSaved,
  });

  @override
  Widget build(BuildContext context) {
    final myTheme = Theme.of(context).extension<ThemeClass>()!;

    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _CardHeader(
            asset: "assets/img_29.png",
            title: "HAYDOVCHI IDENTIFIKATORLARI",
          ),
          SizedBox(height: 10.h),
          const _Label("Haydovchi fotosurati"),
          SizedBox(height: 10.h),
          _PhotoSection(
            image: image,
            onCamera: onCamera,
            onGallery: onGallery,
            onRemove: onRemove,
          ),
          SizedBox(height: 10.h),
          const _Label("Haydovchi F.I.SH"),
          SizedBox(height: 5.h),
          TextFormField(
            initialValue: driverName,
            onSaved: onNameSaved,
            textCapitalization: TextCapitalization.words,
            style: AppTextStyles.style14.copyWith(color: myTheme.text),
            decoration: AppTextFormStyle.textFormFild(
              errorText: _serverError(state, (d) => d.name),
              color: myTheme.unselctedColor,
              text: "Masalan: Jasur Olimov",
              prefix: Padding(
                padding: EdgeInsets.only(left: 12.w, right: 8.w),
                child: Icon(
                  Icons.person_outline,
                  size: 20.w,
                  color: myTheme.unselctedColor,
                ),
              ),
            ),
            validator: (value) => AppValidator.driverName(value: value),
          ),
          SizedBox(height: 10.h),
          const _Label("Aloqa telefon raqami"),
          SizedBox(height: 5.h),
          TextFormField(
            initialValue: _phoneForField(driverPhoneNumber),
            onSaved: onPhoneSaved,
            textAlign: TextAlign.start,
            keyboardType: TextInputType.phone,
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[0-9 ]')),
              LengthLimitingTextInputFormatter(12), // "90 123 45 67"
            ],
            style: AppTextStyles.style14.copyWith(color: myTheme.text),
            decoration: AppTextFormStyle.textFormFild(
              errorText: _serverError(state, (d) => d.phone),
              color: myTheme.unselctedColor,
              text: "90 123 45 67",
              prefix: Padding(
                padding: EdgeInsets.only(left: 12.w, right: 8.w),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.phone_outlined,
                      size: 20.w,
                      color: myTheme.unselctedColor,
                    ),
                    SizedBox(width: 5.w),
                    Text(
                      "+998",
                      style: AppTextStyles.style14.copyWith(
                        color: myTheme.text,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            validator: (value) => AppValidator.phone(value: value),
          ),
        ],
      ),
    );
  }
}

class _CarCard extends StatelessWidget {
  final TasksState state;
  final String? licensePlate;
  final ValueChanged<String?> onPlateSaved;

  const _CarCard({
    required this.state,
    required this.licensePlate,
    required this.onPlateSaved,
  });

  @override
  Widget build(BuildContext context) {
    final myTheme = Theme.of(context).extension<ThemeClass>()!;

    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _CardHeader(
            asset: "assets/img_21.png",
            title: "AVTOMOBIL PARAMETRLARI",
          ),
          SizedBox(height: 10.h),
          const _Label("Avtomobil davlat raqami"),
          SizedBox(height: 5.h),
          Container(
            decoration: AppTextFormStyle.container(
              color: myTheme.text.withValues(alpha: 0.09),
            ),
            padding: EdgeInsets.symmetric(vertical: 6.h, horizontal: 6.w),
            child: Row(
              children: [
                Expanded(
                  child: TextFormField(
                    initialValue: AuthRepository.formatPlate(licensePlate),
                    keyboardType: TextInputType.visiblePassword,
                    textCapitalization: TextCapitalization.characters,
                    textAlign: TextAlign.center,
                    textAlignVertical: TextAlignVertical.center,
                    inputFormatters: [PlateFormatter()],
                    style: AppTextStyles.style14.copyWith(color: myTheme.text),
                    decoration: AppTextFormStyle.licensePlate(
                      color: myTheme.unselctedColor,
                      text: '40 A777AA',
                      errorText: _serverError(state, (d) => d.carNumber),
                    ),
                    validator: (value) =>
                        AppValidator.licensePlate(value: value),
                    onSaved: onPlateSaved,
                  ),
                ),
                SizedBox(width: 6.w),
                Container(
                  alignment: Alignment.center,
                  height: 37.h,
                  width: 60.w,
                  decoration: AppTextFormStyle.container(
                    borderColor: myTheme.text,
                    color: myTheme.textColor,
                  ),
                  child: Text(
                    "uz",
                    style: AppTextStyles.style16.copyWith(
                      color: myTheme.globalColor,
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 5.h),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.question_mark,
                size: 12.w,
                color: myTheme.unselctedColor,
              ),
              Expanded(
                child: Text(
                  "Tizimda avtomashinani tezkor qidirish va "
                  "identifikatsiya qilish uchun xizmat qiladi",
                  style: AppTextStyles.style12.copyWith(
                    color: myTheme.unselctedColor,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _BalanceCard extends StatelessWidget {
  final String? driverName;
  final String? unpaidPechatsCount;
  final String? unpaidPechatsSum;

  const _BalanceCard({
    required this.driverName,
    required this.unpaidPechatsCount,
    required this.unpaidPechatsSum,
  });

  @override
  Widget build(BuildContext context) {
    final myTheme = Theme.of(context).extension<ThemeClass>()!;
    final isNew = driverName == null;

    return _Card(
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 16.h, horizontal: 16.w),
        decoration: AppTextFormStyle.container(
          color: myTheme.globalColor.withValues(alpha: 0.03),
          borderColor: myTheme.globalColor.withValues(alpha: 0.4),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ContainerWidget(
              vertical: 40.h,
              horizontal: 38.w,
              assets: isNew ? "assets/img_30.png" : "assets/img_31.png",
              assetsHorizontal: 20.w,
              assetsVertical: 20.h,
              assetsColor: myTheme.globalColor,
              boxDecoration: AppTextFormStyle.container(
                color: myTheme.globalColor.withValues(alpha: 0.1),
              ),
            ),
            SizedBox(width: 5.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isNew
                        ? "Boshlang'ich balans: 0 ta muhr"
                        // null bo'lsa "null" chiqib ketmasligi uchun ?? ishlatildi
                        : "Joriy balans: ${unpaidPechatsCount ?? '0'} ta muhr "
                              "(${AuthRepository.formatSum(unpaidPechatsSum ?? '0')} so'm)",
                    style: AppTextStyles.style13.copyWith(
                      color: myTheme.globalColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    isNew
                        ? "Haydovchi qo'shilgandan so'ng, qidiruv "
                              "orqali unga har bir mijoz tashrifi "
                              "uchun zudlik bilan birinchi muhr "
                              "berishingiz mumkin."
                        : "Haydovchi ma'lumotlari yangilanganda "
                              "to'plangan muhrlar va operatsiyalar "
                              "tarixi saqlanib qoladi.",
                    style: AppTextStyles.style12.copyWith(color: myTheme.text),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================
// DAVLAT RAQAMI FORMATTERI: "40A777AA" -> "40 A777AA"
// ============================================================

class PlateFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    var raw = newValue.text
        .replaceAll(RegExp(r'[^a-zA-Z0-9]'), '')
        .toUpperCase();

    if (raw.length > 8) {
      raw = raw.substring(0, 8);
    }

    final head = raw.length >= 2 ? raw.substring(0, 2) : raw;

    if (!RegExp(r'^\d*$').hasMatch(head)) {
      return oldValue;
    }

    final text = raw.length <= 2
        ? raw
        : '${raw.substring(0, 2)} ${raw.substring(2)}';

    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}
