// lib/models/dunjia_result_model.dart
class DunjiaCellModel {
  final String palaceName;
  final String god;
  final String star;
  final String door;
  final String heavenStem;
  final String earthStem;
  final String yinStem;
  final String shiGan;
  final String kongWang;
  final String yiMa;
  final String yangRen;
  final String sanXing;
  final String ruMu;
  final String zhiShi;
  final String xunShou;
  final String guiCang;
  final String liuQin1;
  final String liuQin2;
  final String liuQin3;
  final String liuQin4;
  final String liuQinBottom;
  final String guangPu;
  final bool isXunShouPalace;
  final String wangShuai;
  final bool isZhiShiPalace;
  final bool? isTianLinPalace;
  final bool? isYiKongPalace;
  final bool? isYiMaPalace;
  final bool? isYangRenPalace;
  final bool? isSanXingPalace;
  final bool? isRuMuPalace; // 🌟 新增
  final String qiangRuo;
  final String
  guangPuL2; // 🌟 新增：天盤干光譜 (L2)
  final String
  guangPuL3; // 🌟 新增：地盤干光譜 (L3)
  final String guangPuR2; // 🌟 新增：引干光譜 (R2)

  DunjiaCellModel({
    required this.palaceName,
    required this.god,
    required this.star,
    required this.door,
    required this.heavenStem,
    required this.earthStem,
    required this.yinStem,
    required this.shiGan,
    required this.kongWang,
    required this.yiMa,
    required this.yangRen,
    required this.sanXing,
    required this.ruMu,
    required this.zhiShi,
    required this.xunShou,
    required this.guiCang,
    required this.liuQin1,
    required this.liuQin2,
    required this.liuQin3,
    required this.liuQin4,
    required this.liuQinBottom,
    required this.guangPu,
    required this.isXunShouPalace,
    required this.wangShuai,
    required this.isZhiShiPalace,
    this.isTianLinPalace,
    this.isYiKongPalace,
    this.isYiMaPalace,
    this.isYangRenPalace,
    this.isSanXingPalace,
    this.isRuMuPalace,
    required this.qiangRuo,
    required this.guangPuL2, // 🌟 新增
    required this.guangPuL3, // 🌟 新增
    required this.guangPuR2, // 🌟 新增
  });
}

class DunjiaResultModel {
  final String juName;
  final List<DunjiaCellModel> cells;

  DunjiaResultModel({
    required this.juName,
    required this.cells,
  });
}
