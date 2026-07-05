// lib/pages/home_page.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/dunjia_provider.dart';
import '../widgets/dunjia_single_cell.dart';
import '../widgets/location_selector.dart';
import '../services/astro_calculator_service.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<DunjiaProvider>();
    final bottomPadding = MediaQuery.of(context).padding.bottom;
    final screenWidth = MediaQuery.of(context).size.width;
    // 🌟 區分手機、平板、網頁
    final isWeb = screenWidth > 900; // 只有真正的大螢幕才視為網頁
    final isTablet = screenWidth > 600 && screenWidth <= 900;
    final maxWidth =
    isWeb ? 900.0 : (isTablet ? screenWidth - 32 : double.infinity);
    final gridWidth =
    isWeb ? 900.0 - 32 : (isTablet ? screenWidth - 32 : screenWidth - 32);
    final cellWidth = (gridWidth - 8) / 3;
    final cellHeight = cellWidth / 0.8;
    final gridHeight = cellHeight * 3 + 8;

    return Scaffold(
      appBar: AppBar(
        title: const Text('神雷遁甲'),
        centerTitle: true,
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        leading: IconButton(
          icon: const Icon(Icons.calendar_today),
          onPressed: () => _pickDate(context, provider),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.access_time),
            onPressed: () => _pickTime(context, provider),
          ),
        ],
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            16.0,
            16.0,
            16.0,
            16.0 + bottomPadding + 30.0,
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxWidth),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '1. 選擇地點',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                LocationSelector(
                  onLocationSelected: provider.onLocationSelected,
                ),
                const SizedBox(height: 24),
                const Text(
                  '2. 選擇時間',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),

                Card(
                  elevation: 2,
                  child: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        const Text(
                          '標準時間：',
                          style: TextStyle(fontWeight: FontWeight.w500),
                        ),
                        const SizedBox(width: 16),
                        Text(
                          provider.formatDateTime(provider.standardTime),
                          style: const TextStyle(
                            color: Colors.blue,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: provider.useCurrentTime,
                    icon: const Icon(Icons.access_time_filled, size: 20),
                    label: const Text('使用當前時間並重新排盤'),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      foregroundColor: Colors.blueAccent,
                      side: const BorderSide(
                        color: Colors.blueAccent,
                        width: 1.5,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 32),
                if (provider.isLoading)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.all(20.0),
                      child: Column(
                        children: [
                          CircularProgressIndicator(),
                          SizedBox(height: 10),
                          Text(
                            '正在推演天機...',
                            style: TextStyle(color: Colors.grey),
                          ),
                        ],
                      ),
                    ),
                  ),

                if (provider.result != null && !provider.isLoading) ...[
                  const Divider(),
                  const SizedBox(height: 16),
                  _buildResultCard(provider),
                ],

                const SizedBox(height: 32),
                const Divider(),
                const SizedBox(height: 16),
                const Text(
                  '3. 遁甲九宮格：',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),

                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.amber[50],
                    border: Border.all(color: Colors.amber),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    provider.currentJuName,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.brown,
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                if (provider.result != null && !provider.isLoading) ...[
                  _buildResultItem('農曆：', provider.result!.lunarDate),
                  _buildResultItem(
                    '四柱八字：',
                    provider.result!.fourPillars,
                    isHighlight: true,
                  ),
                  _buildResultItem(
                    '時柱旬空：',
                    _calculateShenShaInfo(provider.result!.fourPillars),
                    isHighlight: true,
                  ),
                  const SizedBox(height: 16),
                ],

                // 🌟 使用 LayoutBuilder 確保正確佈局
                LayoutBuilder(
                  builder: (context, constraints) {
                    final availableWidth = constraints.maxWidth;
                    final cellWidth = (availableWidth - 8) / 3;
                    final cellHeight = cellWidth / 0.8;
                    final totalHeight = cellHeight * 3 + 8;

                    return InteractiveViewer(
                      boundaryMargin: const EdgeInsets.all(20),
                      minScale: 0.5,
                      maxScale: 3.0,
                      child: SizedBox(
                        height: totalHeight,
                        child: GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 3,
                            childAspectRatio: 0.8,
                            crossAxisSpacing: 4,
                            mainAxisSpacing: 4,
                          ),
                          itemCount: 9,
                          itemBuilder: (context, index) {
                            return DunjiaSingleCell(
                              cell: provider.dunjiaCells[index],
                            );
                          },
                        ),
                      ),
                    );
                  },
                ),

                if (provider.result != null && !provider.isLoading) ...[
                  SizedBox(height: isTablet ? 12.0 : 20.0), // 🌟 平板減少間距
                  _buildPlanetDivinationList(provider.result!.fourPillars),
                ],

                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ========================================
  // 🌟 輔助方法（定義在類內部，build 方法之外）
  // ========================================

  Future<void> _pickDate(BuildContext context, DunjiaProvider provider) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: provider.standardTime,
      firstDate: DateTime(1900),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      final newTime = DateTime(
        picked.year,
        picked.month,
        picked.day,
        provider.standardTime.hour,
        provider.standardTime.minute,
      );
      provider.onTimeSelected(newTime);
    }
  }

  Future<void> _pickTime(BuildContext context, DunjiaProvider provider) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(provider.standardTime),
    );
    if (picked != null) {
      final newTime = DateTime(
        provider.standardTime.year,
        provider.standardTime.month,
        provider.standardTime.day,
        picked.hour,
        picked.minute,
      );
      provider.onTimeSelected(newTime);
    }
  }

  Widget _buildResultCard(DunjiaProvider provider) {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '計算結果：',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const Divider(),
            const SizedBox(height: 8),
            _buildResultItem(
              '1. 真太陽時：',
              provider.formatDateTime(provider.trueSolarTime),
            ),
            const SizedBox(height: 16),
            const Text(
              '2. 行星黃經與星座:',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: const [
                  Expanded(
                    flex: 2,
                    child: Text(
                      '行星',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                  Expanded(
                    flex: 3,
                    child: Text(
                      '  星座位置',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.blue,
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 2,
                    child: Text(
                      '黃經度數',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.grey,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            ...provider.result!.planetaryLongitudes.entries.map(
                  (e) {
                // 🌟 判斷是否逆行
                    bool isRetro = AstroCalculatorService.isRetrograde(
                        e.key,
                        provider.standardTime, // 直接傳入本地時間
                        provider.currentLocation?.longitude ?? 120.0 // 新增：傳入經度
                    );

                // 🌟 組合顯示文字，如果逆行就加上 "(逆)"
                String planetName = e.key;
                if (isRetro) {
                  planetName = '${e.key} (逆)';
                }

                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: Text(
                          planetName,
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 15,
                            // 🌟 逆行的行星用紅色顯示
                            color: isRetro ? Colors.redAccent : Colors.black,
                          ),
                        ),
                      ),
                      Expanded(
                        flex: 3,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            // 🌟 逆行時背景換成淡紅色
                            color: isRetro ? Colors.red.shade50 : Colors.blue.shade50,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            AstroCalculatorService.getZodiacSign(e.value),
                            style: TextStyle(
                              color: isRetro ? Colors.redAccent : Colors.blueAccent,
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        flex: 2,
                        child: Text(
                            '${e.value.toStringAsFixed(2)}°',
                            style: const TextStyle(color: Colors.grey, fontSize: 13)
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResultItem(
      String label,
      String value, {
        bool isHighlight = false,
      }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 15),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: isHighlight ? 16 : 14,
                fontWeight: isHighlight ? FontWeight.bold : FontWeight.normal,
                color: isHighlight ? Colors.red[700] : null,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _calculateShenShaInfo(String fourPillars) {
    List<String> pillars = fourPillars.split(' ');
    if (pillars.length < 4) return '';
    String timePillar = pillars[3];
    String dayPillar = pillars[2];
    String dayGan = dayPillar[0];
    String xunInfo = _getXunShouAndYi(timePillar);
    String kongWang = _getKongWang(timePillar);
    String yangRenZhi = _getYangRenZhiForDisplay(dayGan);
    String result = '$xunInfo 空$kongWang';
    if (yangRenZhi.isNotEmpty) result += ' 刃$yangRenZhi';
    return result;
  }

  String _getXunShouAndYi(String ganZhi) {
    const List<String> _sixtyJiaZi = [
      '甲子', '乙丑', '丙寅', '丁卯', '戊辰', '己巳', '庚午', '辛未', '壬申', '癸酉',
      '甲戌', '乙亥', '丙子', '丁丑', '戊寅', '己卯', '庚辰', '辛巳', '壬午', '癸未',
      '甲申', '乙酉', '丙戌', '丁亥', '戊子', '己丑', '庚寅', '辛卯', '壬辰', '癸巳',
      '甲午', '乙未', '丙申', '丁酉', '戊戌', '己亥', '庚子', '辛丑', '壬寅', '癸卯',
      '甲辰', '乙巳', '丙午', '丁未', '戊申', '己酉', '庚戌', '辛亥', '壬子', '癸丑',
      '甲寅', '乙卯', '丙辰', '丁巳', '戊午', '己未', '庚申', '辛酉', '壬戌', '癸亥',
    ];
    const List<String> _liuYi = ['戊', '己', '庚', '辛', '壬', '癸'];
    int idx = _sixtyJiaZi.indexOf(ganZhi);
    if (idx == -1) return '甲子戊';
    int xunIndex = (idx ~/ 10) * 10;
    String xunGanZhi = _sixtyJiaZi[xunIndex];
    String yi = _liuYi[xunIndex ~/ 10];
    return '$xunGanZhi$yi';
  }

  String _getKongWang(String ganZhi) {
    const List<String> _sixtyJiaZi = [
      '甲子', '乙丑', '丙寅', '丁卯', '戊辰', '己巳', '庚午', '辛未', '壬申', '癸酉',
      '甲戌', '乙亥', '丙子', '丁丑', '戊寅', '己卯', '庚辰', '辛巳', '壬午', '癸未',
      '甲申', '乙酉', '丙戌', '丁亥', '戊子', '己丑', '庚寅', '辛卯', '壬辰', '癸巳',
      '甲午', '乙未', '丙申', '丁酉', '戊戌', '己亥', '庚子', '辛丑', '壬寅', '癸卯',
      '甲辰', '乙巳', '丙午', '丁未', '戊申', '己酉', '庚戌', '辛亥', '壬子', '癸丑',
      '甲寅', '乙卯', '丙辰', '丁巳', '戊午', '己未', '庚申', '辛酉', '壬戌', '癸亥',
    ];
    const List<String> _branches = [
      '子', '丑', '寅', '卯', '辰', '巳', '午', '未', '申', '酉', '戌', '亥',
    ];
    int idx = _sixtyJiaZi.indexOf(ganZhi);
    if (idx == -1) return '戌亥';
    int xunIndex = (idx ~/ 10) * 10;
    String xunGanZhi = _sixtyJiaZi[xunIndex];
    String xunZhi = xunGanZhi[1];
    int zhiIdx = _branches.indexOf(xunZhi);
    String kw1 = _branches[(zhiIdx + 10) % 12];
    String kw2 = _branches[(zhiIdx + 11) % 12];
    return '$kw1$kw2';
  }

  String _getYangRenZhiForDisplay(String gan) {
    switch (gan) {
      case '甲':
        return '卯';
      case '丙':
        return '午';
      case '庚':
        return '酉';
      case '壬':
        return '子';
      default:
        return '';
    }
  }

  Widget _buildPlanetDivinationList(String fourPillars) {
    List<String> pillars = fourPillars.split(' ');
    if (pillars.length < 3) return const SizedBox.shrink();

    String dayPillar = pillars[2];
    String dayGan = dayPillar[0];
    String dayZhi = dayPillar.length > 1 ? dayPillar[1] : '子';

    const List<String> planets = [
      '太陽', '月亮', '水星', '金星', '火星',
      '木星', '土星', '天王', '海王', '冥王'
    ];

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Wrap(
        spacing: 12,
        runSpacing: 6,
        alignment: WrapAlignment.center,
        children: planets.map((planet) {
          String liuQin = _getPlanetLiuQin(planet, dayGan);
          String wangShuai = _getPlanetWangShuai(planet, dayZhi);
          return Text(
            '$planet$liuQin$wangShuai',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: _getWangShuaiColor(wangShuai),
            ),
          );
        }).toList(),
      ),
    );
  }

  Color _getWangShuaiColor(String wangShuai) {
    switch (wangShuai) {
      case '相':
        return Colors.red;
      case '旺':
        return Colors.orange;
      case '休':
        return Colors.blue;
      case '囚':
        return Colors.grey;
      case '死':
        return Colors.brown;
      default:
        return Colors.black87;
    }
  }

  String _getPlanetLiuQin(String planet, String dayGan) {
    int ganIndex;
    if (['甲', '乙'].contains(dayGan))
      ganIndex = 0;
    else if (['丙', '丁'].contains(dayGan))
      ganIndex = 1;
    else if (['戊', '己'].contains(dayGan))
      ganIndex = 2;
    else if (['庚', '辛'].contains(dayGan))
      ganIndex = 3;
    else
      ganIndex = 4;

    const Map<String, List<String>> table1 = {
      '太陽': ['父母', '兄弟', '子孫', '妻財', '官鬼'],
      '月亮': ['官鬼', '父母', '兄弟', '子孫', '妻財'],
      '水星': ['兄弟', '子孫', '妻財', '官鬼', '父母'],
      '金星': ['妻財', '官鬼', '父母', '兄弟', '子孫'],
      '火星': ['兄弟', '子孫', '妻財', '官鬼', '父母'],
      '木星': ['子孫', '妻財', '官鬼', '父母', '兄弟'],
      '土星': ['妻財', '官鬼', '父母', '兄弟', '子孫'],
      '天王': ['父母', '兄弟', '子孫', '妻財', '官鬼'],
      '海王': ['子孫', '妻財', '官鬼', '父母', '兄弟'],
      '冥王': ['官鬼', '父母', '兄弟', '子孫', '妻財'],
    };

    return table1[planet]?[ganIndex] ?? '';
  }

  String _getPlanetWangShuai(String planet, String dayZhi) {
    int zhiIndex;
    if (['亥', '子'].contains(dayZhi))
      zhiIndex = 0;
    else if (['寅', '卯'].contains(dayZhi))
      zhiIndex = 1;
    else if (['巳', '午'].contains(dayZhi))
      zhiIndex = 2;
    else if (['申', '酉'].contains(dayZhi))
      zhiIndex = 3;
    else
      zhiIndex = 4;

    const Map<String, List<String>> table2 = {
      '太陽': ['囚', '休', '旺', '死', '相'],
      '月亮': ['死', '囚', '休', '相', '旺'],
      '水星': ['休', '旺', '相', '囚', '死'],
      '金星': ['相', '死', '囚', '旺', '休'],
      '火星': ['休', '旺', '相', '囚', '死'],
      '木星': ['旺', '相', '死', '休', '囚'],
      '土星': ['相', '死', '囚', '旺', '休'],
      '天王': ['囚', '休', '旺', '死', '相'],
      '海王': ['旺', '相', '死', '休', '囚'],
      '冥王': ['死', '囚', '休', '相', '旺'],
    };

    return table2[planet]?[zhiIndex] ?? '';
  }
}