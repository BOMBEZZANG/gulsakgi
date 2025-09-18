import 'package:flutter/material.dart';
import 'dart:math' as math;

class MindMapApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mind Map',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: MindMapScreen(),
    );
  }
}

class MindMapScreen extends StatefulWidget {
  @override
  _MindMapScreenState createState() => _MindMapScreenState();
}

class _MindMapScreenState extends State<MindMapScreen> with TickerProviderStateMixin {
  double _scale = 1.0;
  Offset _offset = Offset.zero;
  late MindMapData _mindMapData;
  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    _mindMapData = MindMapData();
    _animationController = AnimationController(
      duration: Duration(milliseconds: 300),
      vsync: this,
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _toggleNode(String nodeId) {
    setState(() {
      _mindMapData.toggleNode(nodeId);
    });
    _animationController.forward(from: 0);
  }

  bool _isPointInNode(Offset point, MindMapNode node) {
    final nodeRect = Rect.fromCenter(
      center: node.position,
      width: node.width,
      height: node.height,
    );
    return nodeRect.contains(point);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('마인드맵'),
        backgroundColor: Colors.blue[600],
        actions: [
          IconButton(
            icon: Icon(Icons.zoom_in),
            onPressed: () {
              setState(() {
                _scale = (_scale * 1.2).clamp(0.05, 3.0);
              });
            },
          ),
          IconButton(
            icon: Icon(Icons.zoom_out),
            onPressed: () {
              setState(() {
                _scale = (_scale / 1.2).clamp(0.05, 3.0);
              });
            },
          ),
          IconButton(
            icon: Icon(Icons.center_focus_strong),
            onPressed: () {
              setState(() {
                _scale = 1.0;
                _offset = Offset.zero;
              });
            },
          ),
          IconButton(
            icon: Icon(Icons.unfold_more),
            onPressed: () {
              setState(() {
                _mindMapData.expandAll();
              });
            },
          ),
          IconButton(
            icon: Icon(Icons.unfold_less),
            onPressed: () {
              setState(() {
                _mindMapData.collapseAll();
              });
            },
          ),
        ],
      ),
      body: GestureDetector(
        onPanUpdate: (details) {
          setState(() {
            _offset += details.delta;
          });
        },
        onTapUp: (details) {
          final adjustedPosition = Offset(
            (details.localPosition.dx - _offset.dx) / _scale,
            (details.localPosition.dy - _offset.dy) / _scale,
          );
          
          for (final node in _mindMapData.getVisibleNodes()) {
            if (_isPointInNode(adjustedPosition, node)) {
              if (node.children.isNotEmpty && node.isExpandable) {
                _toggleNode(node.id);
              }
              break;
            }
          }
        },
        child: Container(
          width: double.infinity,
          height: double.infinity,
          color: Colors.grey[50],
          child: Transform(
            transform: Matrix4.identity()
              ..translate(_offset.dx, _offset.dy)
              ..scale(_scale),
            child: CustomPaint(
              painter: MindMapPainter(
                mindMapData: _mindMapData,
                onNodeTap: _toggleNode,
                animation: _animationController,
              ),
              size: Size.infinite,
            ),
          ),
        ),
      ),
    );
  }
}

class MindMapNode {
  final String id;
  final String text;
  final Color color;
  final Offset position;
  final List<MindMapNode> children;
  final double width;
  final double height;
  bool isExpanded;
  final bool isExpandable;

  MindMapNode({
    required this.id,
    required this.text,
    required this.color,
    required this.position,
    this.children = const [],
    this.width = 120,
    this.height = 40,
    this.isExpanded = true,
    this.isExpandable = true,
  });
}

class MindMapData {
  late Map<String, MindMapNode> _nodes;
  late MindMapNode _rootNode;

  MindMapData() {
    _initializeNodes();
  }

  Map<String, MindMapNode> get nodes => _nodes;
  MindMapNode get rootNode => _rootNode;

  void toggleNode(String nodeId) {
    if (_nodes.containsKey(nodeId) && _nodes[nodeId]!.isExpandable) {
      _nodes[nodeId]!.isExpanded = !_nodes[nodeId]!.isExpanded;
    }
  }

  void expandAll() {
    _nodes.values.forEach((node) {
      if (node.isExpandable) {
        node.isExpanded = true;
      }
    });
  }

  void collapseAll() {
    _nodes.values.forEach((node) {
      if (node.isExpandable && node.id != 'root') {
        node.isExpanded = false;
      }
    });
  }

  List<MindMapNode> getVisibleNodes() {
    List<MindMapNode> visibleNodes = [_rootNode];
    _addVisibleChildren(_rootNode, visibleNodes);
    return visibleNodes;
  }

  void _addVisibleChildren(MindMapNode parent, List<MindMapNode> visibleNodes) {
    if (parent.isExpanded) {
      for (final child in parent.children) {
        visibleNodes.add(child);
        _addVisibleChildren(child, visibleNodes);
      }
    }
  }

  void _initializeNodes() {
    _nodes = {};
    

    final unnamed_node_486_4 = MindMapNode(
      id: 'unnamed_node_486_4',
      text: '연료장치',
      color: Colors.amber[500]!,
      position: Offset(1050.0, 302.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_486_4'] = unnamed_node_486_4;

    final unnamed_node_9535_5 = MindMapNode(
      id: 'unnamed_node_9535_5',
      text: '냉각장치',
      color: Colors.cyan[500]!,
      position: Offset(1050.0, 357.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_9535_5'] = unnamed_node_9535_5;

    final unnamed_node_5476_6 = MindMapNode(
      id: 'unnamed_node_5476_6',
      text: '오일팬',
      color: Colors.cyan[500]!,
      position: Offset(1050.0, 412.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_5476_6'] = unnamed_node_5476_6;

    final unnamed_node_4648_7 = MindMapNode(
      id: 'unnamed_node_4648_7',
      text: '크랭크축',
      color: Colors.pink[500]!,
      position: Offset(1050.0, 467.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_4648_7'] = unnamed_node_4648_7;

    final unnamed_node_2076_8 = MindMapNode(
      id: 'unnamed_node_2076_8',
      text: '피스톤링',
      color: Colors.red[500]!,
      position: Offset(1050.0, 522.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_2076_8'] = unnamed_node_2076_8;

    final unnamed_node_1121_9 = MindMapNode(
      id: 'unnamed_node_1121_9',
      text: '공기청정기',
      color: Colors.red[500]!,
      position: Offset(1050.0, 577.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_1121_9'] = unnamed_node_1121_9;

    final unnamed_node_9912_10 = MindMapNode(
      id: 'unnamed_node_9912_10',
      text: '과급기',
      color: Colors.blue[500]!,
      position: Offset(1050.0, 632.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_9912_10'] = unnamed_node_9912_10;

    final unnamed_node_6985_11 = MindMapNode(
      id: 'unnamed_node_6985_11',
      text: '인젝터',
      color: Colors.blue[500]!,
      position: Offset(1050.0, 687.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_6985_11'] = unnamed_node_6985_11;

    final unnamed_node_9174_12 = MindMapNode(
      id: 'unnamed_node_9174_12',
      text: '노즐',
      color: Colors.brown[500]!,
      position: Offset(1050.0, 742.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_9174_12'] = unnamed_node_9174_12;

    final unnamed_node_7852_3 = MindMapNode(
      id: 'unnamed_node_7852_3',
      text: '구성품',
      color: Colors.indigo[400]!,
      position: Offset(700.0, 247.5),
      width: 100.0,
      height: 45.0,
      children: [unnamed_node_486_4, unnamed_node_9535_5, unnamed_node_5476_6, unnamed_node_4648_7, unnamed_node_2076_8, unnamed_node_1121_9, unnamed_node_9912_10, unnamed_node_6985_11, unnamed_node_9174_12],
      isExpandable: true,
    );
    _nodes['unnamed_node_7852_3'] = unnamed_node_7852_3;

    final unnamed_node_1581_14 = MindMapNode(
      id: 'unnamed_node_1581_14',
      text: '프라이밍펌프',
      color: Colors.grey[500]!,
      position: Offset(1050.0, 857.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_1581_14'] = unnamed_node_1581_14;

    final unnamed_node_3322_15 = MindMapNode(
      id: 'unnamed_node_3322_15',
      text: '공기배출',
      color: Colors.grey[500]!,
      position: Offset(1050.0, 912.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_3322_15'] = unnamed_node_3322_15;

    final unnamed_node_1786_16 = MindMapNode(
      id: 'unnamed_node_1786_16',
      text: '세탄가',
      color: Colors.green[500]!,
      position: Offset(1050.0, 967.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_1786_16'] = unnamed_node_1786_16;

    final unnamed_node_4286_17 = MindMapNode(
      id: 'unnamed_node_4286_17',
      text: '경유',
      color: Colors.orange[500]!,
      position: Offset(1050.0, 1022.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_4286_17'] = unnamed_node_4286_17;

    final unnamed_node_3815_18 = MindMapNode(
      id: 'unnamed_node_3815_18',
      text: '연료탱크',
      color: Colors.orange[500]!,
      position: Offset(1050.0, 1077.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_3815_18'] = unnamed_node_3815_18;

    final unnamed_node_5667_19 = MindMapNode(
      id: 'unnamed_node_5667_19',
      text: '분사펌프',
      color: Colors.purple[500]!,
      position: Offset(1050.0, 1132.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_5667_19'] = unnamed_node_5667_19;

    final unnamed_node_4258_13 = MindMapNode(
      id: 'unnamed_node_4258_13',
      text: '연료',
      color: Colors.blue[400]!,
      position: Offset(700.0, 802.5),
      width: 100.0,
      height: 45.0,
      children: [unnamed_node_1581_14, unnamed_node_3322_15, unnamed_node_1786_16, unnamed_node_4286_17, unnamed_node_3815_18, unnamed_node_5667_19],
      isExpandable: true,
    );
    _nodes['unnamed_node_4258_13'] = unnamed_node_4258_13;

    final unnamed_node_7780_21 = MindMapNode(
      id: 'unnamed_node_7780_21',
      text: '사용처',
      color: Colors.teal[500]!,
      position: Offset(1050.0, 1247.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_7780_21'] = unnamed_node_7780_21;

    final unnamed_node_6989_22 = MindMapNode(
      id: 'unnamed_node_6989_22',
      text: '점검',
      color: Colors.teal[500]!,
      position: Offset(1050.0, 1302.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_6989_22'] = unnamed_node_6989_22;

    final unnamed_node_2903_23 = MindMapNode(
      id: 'unnamed_node_2903_23',
      text: '점도',
      color: Colors.indigo[500]!,
      position: Offset(1050.0, 1357.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_2903_23'] = unnamed_node_2903_23;

    final unnamed_node_4075_24 = MindMapNode(
      id: 'unnamed_node_4075_24',
      text: '압력',
      color: Colors.indigo[500]!,
      position: Offset(1050.0, 1412.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_4075_24'] = unnamed_node_4075_24;

    final unnamed_node_5035_25 = MindMapNode(
      id: 'unnamed_node_5035_25',
      text: '소비',
      color: Colors.amber[500]!,
      position: Offset(1050.0, 1467.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_5035_25'] = unnamed_node_5035_25;

    final unnamed_node_9361_26 = MindMapNode(
      id: 'unnamed_node_9361_26',
      text: '색상',
      color: Colors.cyan[500]!,
      position: Offset(1050.0, 1522.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_9361_26'] = unnamed_node_9361_26;

    final unnamed_node_5028_27 = MindMapNode(
      id: 'unnamed_node_5028_27',
      text: '여과기',
      color: Colors.cyan[500]!,
      position: Offset(1050.0, 1577.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_5028_27'] = unnamed_node_5028_27;

    final unnamed_node_7391_20 = MindMapNode(
      id: 'unnamed_node_7391_20',
      text: '윤활',
      color: Colors.orange[400]!,
      position: Offset(700.0, 1192.5),
      width: 100.0,
      height: 45.0,
      children: [unnamed_node_7780_21, unnamed_node_6989_22, unnamed_node_2903_23, unnamed_node_4075_24, unnamed_node_5035_25, unnamed_node_9361_26, unnamed_node_5028_27],
      isExpandable: true,
    );
    _nodes['unnamed_node_7391_20'] = unnamed_node_7391_20;

    final unnamed_node_1802_29 = MindMapNode(
      id: 'unnamed_node_1802_29',
      text: '동파',
      color: Colors.pink[500]!,
      position: Offset(1050.0, 1692.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_1802_29'] = unnamed_node_1802_29;

    final unnamed_node_9471_30 = MindMapNode(
      id: 'unnamed_node_9471_30',
      text: '라디에이터캡',
      color: Colors.red[500]!,
      position: Offset(1050.0, 1747.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_9471_30'] = unnamed_node_9471_30;

    final unnamed_node_6787_31 = MindMapNode(
      id: 'unnamed_node_6787_31',
      text: '과열',
      color: Colors.red[500]!,
      position: Offset(1050.0, 1802.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_6787_31'] = unnamed_node_6787_31;

    final unnamed_node_3348_32 = MindMapNode(
      id: 'unnamed_node_3348_32',
      text: '순환',
      color: Colors.blue[500]!,
      position: Offset(1050.0, 1857.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_3348_32'] = unnamed_node_3348_32;

    final unnamed_node_4366_33 = MindMapNode(
      id: 'unnamed_node_4366_33',
      text: '수온조절기',
      color: Colors.blue[500]!,
      position: Offset(1050.0, 1912.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_4366_33'] = unnamed_node_4366_33;

    final unnamed_node_1073_34 = MindMapNode(
      id: 'unnamed_node_1073_34',
      text: '전동팬',
      color: Colors.brown[500]!,
      position: Offset(1050.0, 1967.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_1073_34'] = unnamed_node_1073_34;

    final unnamed_node_1849_28 = MindMapNode(
      id: 'unnamed_node_1849_28',
      text: '냉각',
      color: Colors.cyan[400]!,
      position: Offset(700.0, 1637.5),
      width: 100.0,
      height: 45.0,
      children: [unnamed_node_1802_29, unnamed_node_9471_30, unnamed_node_6787_31, unnamed_node_3348_32, unnamed_node_4366_33, unnamed_node_1073_34],
      isExpandable: true,
    );
    _nodes['unnamed_node_1849_28'] = unnamed_node_1849_28;

    final unnamed_node_2154_36 = MindMapNode(
      id: 'unnamed_node_2154_36',
      text: '배기가스',
      color: Colors.grey[500]!,
      position: Offset(1050.0, 2082.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_2154_36'] = unnamed_node_2154_36;

    final unnamed_node_5340_37 = MindMapNode(
      id: 'unnamed_node_5340_37',
      text: '출력',
      color: Colors.green[500]!,
      position: Offset(1050.0, 2137.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_5340_37'] = unnamed_node_5340_37;

    final unnamed_node_9351_38 = MindMapNode(
      id: 'unnamed_node_9351_38',
      text: '시동',
      color: Colors.green[500]!,
      position: Offset(1050.0, 2192.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_9351_38'] = unnamed_node_9351_38;

    final unnamed_node_5879_39 = MindMapNode(
      id: 'unnamed_node_5879_39',
      text: '진동',
      color: Colors.orange[500]!,
      position: Offset(1050.0, 2247.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_5879_39'] = unnamed_node_5879_39;

    final rpm_40 = MindMapNode(
      id: 'rpm_40',
      text: 'RPM',
      color: Colors.orange[500]!,
      position: Offset(1050.0, 2302.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['rpm_40'] = rpm_40;

    final unnamed_node_317_41 = MindMapNode(
      id: 'unnamed_node_317_41',
      text: '실화',
      color: Colors.purple[500]!,
      position: Offset(1050.0, 2357.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_317_41'] = unnamed_node_317_41;

    final unnamed_node_1312_42 = MindMapNode(
      id: 'unnamed_node_1312_42',
      text: '압축착화',
      color: Colors.purple[500]!,
      position: Offset(1050.0, 2412.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_1312_42'] = unnamed_node_1312_42;

    final unnamed_node_1854_43 = MindMapNode(
      id: 'unnamed_node_1854_43',
      text: '직접분사식',
      color: Colors.teal[500]!,
      position: Offset(1050.0, 2467.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_1854_43'] = unnamed_node_1854_43;

    final unnamed_node_446_44 = MindMapNode(
      id: 'unnamed_node_446_44',
      text: '노킹',
      color: Colors.indigo[500]!,
      position: Offset(1050.0, 2522.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_446_44'] = unnamed_node_446_44;

    final unnamed_node_264_45 = MindMapNode(
      id: 'unnamed_node_264_45',
      text: '열효율',
      color: Colors.indigo[500]!,
      position: Offset(1050.0, 2577.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_264_45'] = unnamed_node_264_45;

    final unnamed_node_8856_46 = MindMapNode(
      id: 'unnamed_node_8856_46',
      text: '피스톤슬랩',
      color: Colors.amber[500]!,
      position: Offset(1050.0, 2632.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_8856_46'] = unnamed_node_8856_46;

    final unnamed_node_6684_47 = MindMapNode(
      id: 'unnamed_node_6684_47',
      text: '감압장치',
      color: Colors.amber[500]!,
      position: Offset(1050.0, 2687.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_6684_47'] = unnamed_node_6684_47;

    final unnamed_node_65_48 = MindMapNode(
      id: 'unnamed_node_65_48',
      text: '예열플러그',
      color: Colors.cyan[500]!,
      position: Offset(1050.0, 2742.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_65_48'] = unnamed_node_65_48;

    final unnamed_node_5257_35 = MindMapNode(
      id: 'unnamed_node_5257_35',
      text: '성능및상태',
      color: Colors.brown[400]!,
      position: Offset(700.0, 2027.5),
      width: 100.0,
      height: 45.0,
      children: [unnamed_node_2154_36, unnamed_node_5340_37, unnamed_node_9351_38, unnamed_node_5879_39, rpm_40, unnamed_node_317_41, unnamed_node_1312_42, unnamed_node_1854_43, unnamed_node_446_44, unnamed_node_264_45, unnamed_node_8856_46, unnamed_node_6684_47, unnamed_node_65_48],
      isExpandable: true,
    );
    _nodes['unnamed_node_5257_35'] = unnamed_node_5257_35;

    final unnamed_node_5463_2 = MindMapNode(
      id: 'unnamed_node_5463_2',
      text: '기관',
      color: Colors.purple[300]!,
      position: Offset(400.0, 187.5),
      width: 100.0,
      height: 45.0,
      children: [unnamed_node_7852_3, unnamed_node_4258_13, unnamed_node_7391_20, unnamed_node_1849_28, unnamed_node_5257_35],
      isExpandable: true,
    );
    _nodes['unnamed_node_5463_2'] = unnamed_node_5463_2;

    final unnamed_node_2905_51 = MindMapNode(
      id: 'unnamed_node_2905_51',
      text: '방전및충전',
      color: Colors.red[500]!,
      position: Offset(1050.0, 2922.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_2905_51'] = unnamed_node_2905_51;

    final unnamed_node_8765_52 = MindMapNode(
      id: 'unnamed_node_8765_52',
      text: '전해액',
      color: Colors.red[500]!,
      position: Offset(1050.0, 2977.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_8765_52'] = unnamed_node_8765_52;

    final unnamed_node_8015_53 = MindMapNode(
      id: 'unnamed_node_8015_53',
      text: '연결순서',
      color: Colors.blue[500]!,
      position: Offset(1050.0, 3032.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_8015_53'] = unnamed_node_8015_53;

    final unnamed_node_9434_54 = MindMapNode(
      id: 'unnamed_node_9434_54',
      text: '용량단위',
      color: Colors.blue[500]!,
      position: Offset(1050.0, 3087.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_9434_54'] = unnamed_node_9434_54;

    final unnamed_node_6061_55 = MindMapNode(
      id: 'unnamed_node_6061_55',
      text: '자기방전',
      color: Colors.brown[500]!,
      position: Offset(1050.0, 3142.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_6061_55'] = unnamed_node_6061_55;

    final unnamed_node_362_56 = MindMapNode(
      id: 'unnamed_node_362_56',
      text: '빙점',
      color: Colors.brown[500]!,
      position: Offset(1050.0, 3197.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_362_56'] = unnamed_node_362_56;

    final mf_57 = MindMapNode(
      id: 'mf_57',
      text: 'MF타입',
      color: Colors.grey[500]!,
      position: Offset(1050.0, 3252.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['mf_57'] = mf_57;

    final unnamed_node_6977_50 = MindMapNode(
      id: 'unnamed_node_6977_50',
      text: '축전지',
      color: Colors.cyan[400]!,
      position: Offset(700.0, 2867.5),
      width: 100.0,
      height: 45.0,
      children: [unnamed_node_2905_51, unnamed_node_8765_52, unnamed_node_8015_53, unnamed_node_9434_54, unnamed_node_6061_55, unnamed_node_362_56, mf_57],
      isExpandable: true,
    );
    _nodes['unnamed_node_6977_50'] = unnamed_node_6977_50;

    final ac_59 = MindMapNode(
      id: 'ac_59',
      text: 'AC발전기',
      color: Colors.green[500]!,
      position: Offset(1050.0, 3367.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['ac_59'] = ac_59;

    final unnamed_node_4577_60 = MindMapNode(
      id: 'unnamed_node_4577_60',
      text: '다이오드',
      color: Colors.orange[500]!,
      position: Offset(1050.0, 3422.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_4577_60'] = unnamed_node_4577_60;

    final unnamed_node_9508_61 = MindMapNode(
      id: 'unnamed_node_9508_61',
      text: '회전체',
      color: Colors.orange[500]!,
      position: Offset(1050.0, 3477.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_9508_61'] = unnamed_node_9508_61;

    final unnamed_node_3200_58 = MindMapNode(
      id: 'unnamed_node_3200_58',
      text: '발전기',
      color: Colors.brown[400]!,
      position: Offset(700.0, 3312.5),
      width: 100.0,
      height: 45.0,
      children: [ac_59, unnamed_node_4577_60, unnamed_node_9508_61],
      isExpandable: true,
    );
    _nodes['unnamed_node_3200_58'] = unnamed_node_3200_58;

    final unnamed_node_1266_63 = MindMapNode(
      id: 'unnamed_node_1266_63',
      text: '회전저하',
      color: Colors.purple[500]!,
      position: Offset(1050.0, 3592.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_1266_63'] = unnamed_node_1266_63;

    final unnamed_node_2337_64 = MindMapNode(
      id: 'unnamed_node_2337_64',
      text: '회전력시험',
      color: Colors.teal[500]!,
      position: Offset(1050.0, 3647.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_2337_64'] = unnamed_node_2337_64;

    final unnamed_node_8299_65 = MindMapNode(
      id: 'unnamed_node_8299_65',
      text: '피니언',
      color: Colors.teal[500]!,
      position: Offset(1050.0, 3702.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_8299_65'] = unnamed_node_8299_65;

    final unnamed_node_5439_66 = MindMapNode(
      id: 'unnamed_node_5439_66',
      text: '브러시',
      color: Colors.indigo[500]!,
      position: Offset(1050.0, 3757.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_5439_66'] = unnamed_node_5439_66;

    final unnamed_node_9109_67 = MindMapNode(
      id: 'unnamed_node_9109_67',
      text: '마그넷스위치',
      color: Colors.indigo[500]!,
      position: Offset(1050.0, 3812.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_9109_67'] = unnamed_node_9109_67;

    final unnamed_node_6645_62 = MindMapNode(
      id: 'unnamed_node_6645_62',
      text: '기동전동기',
      color: Colors.orange[400]!,
      position: Offset(700.0, 3537.5),
      width: 100.0,
      height: 45.0,
      children: [unnamed_node_1266_63, unnamed_node_2337_64, unnamed_node_8299_65, unnamed_node_5439_66, unnamed_node_9109_67],
      isExpandable: true,
    );
    _nodes['unnamed_node_6645_62'] = unnamed_node_6645_62;

    final unnamed_node_6223_69 = MindMapNode(
      id: 'unnamed_node_6223_69',
      text: '퓨즈',
      color: Colors.cyan[500]!,
      position: Offset(1050.0, 3927.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_6223_69'] = unnamed_node_6223_69;

    final unnamed_node_2951_70 = MindMapNode(
      id: 'unnamed_node_2951_70',
      text: '전조등회로',
      color: Colors.cyan[500]!,
      position: Offset(1050.0, 3982.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_2951_70'] = unnamed_node_2951_70;

    final unnamed_node_9992_71 = MindMapNode(
      id: 'unnamed_node_9992_71',
      text: '전압전류저항',
      color: Colors.pink[500]!,
      position: Offset(1050.0, 4037.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_9992_71'] = unnamed_node_9992_71;

    final unnamed_node_5_72 = MindMapNode(
      id: 'unnamed_node_5_72',
      text: '방향지시등',
      color: Colors.pink[500]!,
      position: Offset(1050.0, 4092.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_5_72'] = unnamed_node_5_72;

    final unnamed_node_5608_73 = MindMapNode(
      id: 'unnamed_node_5608_73',
      text: '와이퍼',
      color: Colors.red[500]!,
      position: Offset(1050.0, 4147.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_5608_73'] = unnamed_node_5608_73;

    final v_3_74 = MindMapNode(
      id: 'v_3_74',
      text: '전류3대작용',
      color: Colors.red[500]!,
      position: Offset(1050.0, 4202.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['v_3_74'] = v_3_74;

    final unnamed_node_1845_68 = MindMapNode(
      id: 'unnamed_node_1845_68',
      text: '회로및부품',
      color: Colors.indigo[400]!,
      position: Offset(700.0, 3872.5),
      width: 100.0,
      height: 45.0,
      children: [unnamed_node_6223_69, unnamed_node_2951_70, unnamed_node_9992_71, unnamed_node_5_72, unnamed_node_5608_73, v_3_74],
      isExpandable: true,
    );
    _nodes['unnamed_node_1845_68'] = unnamed_node_1845_68;

    final unnamed_node_2383_49 = MindMapNode(
      id: 'unnamed_node_2383_49',
      text: '전기장치',
      color: Colors.indigo[300]!,
      position: Offset(400.0, 2807.5),
      width: 100.0,
      height: 45.0,
      children: [unnamed_node_6977_50, unnamed_node_3200_58, unnamed_node_6645_62, unnamed_node_1845_68],
      isExpandable: true,
    );
    _nodes['unnamed_node_2383_49'] = unnamed_node_2383_49;

    final unnamed_node_1290_77 = MindMapNode(
      id: 'unnamed_node_1290_77',
      text: '펌프',
      color: Colors.brown[500]!,
      position: Offset(1050.0, 4382.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_1290_77'] = unnamed_node_1290_77;

    final unnamed_node_5764_78 = MindMapNode(
      id: 'unnamed_node_5764_78',
      text: '모터',
      color: Colors.grey[500]!,
      position: Offset(1050.0, 4437.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_5764_78'] = unnamed_node_5764_78;

    final unnamed_node_6286_79 = MindMapNode(
      id: 'unnamed_node_6286_79',
      text: '실린더',
      color: Colors.grey[500]!,
      position: Offset(1050.0, 4492.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_6286_79'] = unnamed_node_6286_79;

    final unnamed_node_7066_80 = MindMapNode(
      id: 'unnamed_node_7066_80',
      text: '밸브',
      color: Colors.green[500]!,
      position: Offset(1050.0, 4547.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_7066_80'] = unnamed_node_7066_80;

    final unnamed_node_6261_81 = MindMapNode(
      id: 'unnamed_node_6261_81',
      text: '오일탱크',
      color: Colors.green[500]!,
      position: Offset(1050.0, 4602.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_6261_81'] = unnamed_node_6261_81;

    final unnamed_node_4251_82 = MindMapNode(
      id: 'unnamed_node_4251_82',
      text: '액추에이터',
      color: Colors.orange[500]!,
      position: Offset(1050.0, 4657.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_4251_82'] = unnamed_node_4251_82;

    final unnamed_node_721_83 = MindMapNode(
      id: 'unnamed_node_721_83',
      text: '어큐뮬레이터',
      color: Colors.orange[500]!,
      position: Offset(1050.0, 4712.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_721_83'] = unnamed_node_721_83;

    final unnamed_node_2320_84 = MindMapNode(
      id: 'unnamed_node_2320_84',
      text: '호스',
      color: Colors.purple[500]!,
      position: Offset(1050.0, 4767.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_2320_84'] = unnamed_node_2320_84;

    final unnamed_node_8084_85 = MindMapNode(
      id: 'unnamed_node_8084_85',
      text: '필터',
      color: Colors.teal[500]!,
      position: Offset(1050.0, 4822.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_8084_85'] = unnamed_node_8084_85;

    final unnamed_node_2223_86 = MindMapNode(
      id: 'unnamed_node_2223_86',
      text: '압력스위치',
      color: Colors.teal[500]!,
      position: Offset(1050.0, 4877.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_2223_86'] = unnamed_node_2223_86;

    final unnamed_node_7852_76 = MindMapNode(
      id: 'unnamed_node_7852_76',
      text: '구성품',
      color: Colors.blue[400]!,
      position: Offset(700.0, 4327.5),
      width: 100.0,
      height: 45.0,
      children: [unnamed_node_1290_77, unnamed_node_5764_78, unnamed_node_6286_79, unnamed_node_7066_80, unnamed_node_6261_81, unnamed_node_4251_82, unnamed_node_721_83, unnamed_node_2320_84, unnamed_node_8084_85, unnamed_node_2223_86],
      isExpandable: true,
    );
    _nodes['unnamed_node_7852_76'] = unnamed_node_7852_76;

    final unnamed_node_2903_88 = MindMapNode(
      id: 'unnamed_node_2903_88',
      text: '점도',
      color: Colors.indigo[500]!,
      position: Offset(1050.0, 4992.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_2903_88'] = unnamed_node_2903_88;

    final unnamed_node_8636_89 = MindMapNode(
      id: 'unnamed_node_8636_89',
      text: '점검사항',
      color: Colors.amber[500]!,
      position: Offset(1050.0, 5047.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_8636_89'] = unnamed_node_8636_89;

    final unnamed_node_2673_90 = MindMapNode(
      id: 'unnamed_node_2673_90',
      text: '과열원인',
      color: Colors.amber[500]!,
      position: Offset(1050.0, 5102.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_2673_90'] = unnamed_node_2673_90;

    final unnamed_node_8638_91 = MindMapNode(
      id: 'unnamed_node_8638_91',
      text: '수분',
      color: Colors.cyan[500]!,
      position: Offset(1050.0, 5157.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_8638_91'] = unnamed_node_8638_91;

    final unnamed_node_6373_92 = MindMapNode(
      id: 'unnamed_node_6373_92',
      text: '첨가제',
      color: Colors.cyan[500]!,
      position: Offset(1050.0, 5212.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_6373_92'] = unnamed_node_6373_92;

    final unnamed_node_3719_93 = MindMapNode(
      id: 'unnamed_node_3719_93',
      text: '혼합',
      color: Colors.pink[500]!,
      position: Offset(1050.0, 5267.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_3719_93'] = unnamed_node_3719_93;

    final unnamed_node_8345_94 = MindMapNode(
      id: 'unnamed_node_8345_94',
      text: '정상작동온도',
      color: Colors.red[500]!,
      position: Offset(1050.0, 5322.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_8345_94'] = unnamed_node_8345_94;

    final unnamed_node_7290_87 = MindMapNode(
      id: 'unnamed_node_7290_87',
      text: '유압유',
      color: Colors.teal[400]!,
      position: Offset(700.0, 4937.5),
      width: 100.0,
      height: 45.0,
      children: [unnamed_node_2903_88, unnamed_node_8636_89, unnamed_node_2673_90, unnamed_node_8638_91, unnamed_node_6373_92, unnamed_node_3719_93, unnamed_node_8345_94],
      isExpandable: true,
    );
    _nodes['unnamed_node_7290_87'] = unnamed_node_7290_87;

    final unnamed_node_2893_96 = MindMapNode(
      id: 'unnamed_node_2893_96',
      text: '압력제어',
      color: Colors.blue[500]!,
      position: Offset(1050.0, 5437.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_2893_96'] = unnamed_node_2893_96;

    final unnamed_node_6000_97 = MindMapNode(
      id: 'unnamed_node_6000_97',
      text: '방향제어',
      color: Colors.blue[500]!,
      position: Offset(1050.0, 5492.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_6000_97'] = unnamed_node_6000_97;

    final unnamed_node_289_98 = MindMapNode(
      id: 'unnamed_node_289_98',
      text: '유량제어',
      color: Colors.brown[500]!,
      position: Offset(1050.0, 5547.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_289_98'] = unnamed_node_289_98;

    final unnamed_node_7579_99 = MindMapNode(
      id: 'unnamed_node_7579_99',
      text: '속도제어',
      color: Colors.brown[500]!,
      position: Offset(1050.0, 5602.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_7579_99'] = unnamed_node_7579_99;

    final unnamed_node_5386_100 = MindMapNode(
      id: 'unnamed_node_5386_100',
      text: '밸브작동방식',
      color: Colors.grey[500]!,
      position: Offset(1050.0, 5657.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_5386_100'] = unnamed_node_5386_100;

    final unnamed_node_1513_95 = MindMapNode(
      id: 'unnamed_node_1513_95',
      text: '제어',
      color: Colors.pink[400]!,
      position: Offset(700.0, 5382.5),
      width: 100.0,
      height: 45.0,
      children: [unnamed_node_2893_96, unnamed_node_6000_97, unnamed_node_289_98, unnamed_node_7579_99, unnamed_node_5386_100],
      isExpandable: true,
    );
    _nodes['unnamed_node_1513_95'] = unnamed_node_1513_95;

    final unnamed_node_9703_102 = MindMapNode(
      id: 'unnamed_node_9703_102',
      text: '파스칼원리',
      color: Colors.green[500]!,
      position: Offset(1050.0, 5772.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_9703_102'] = unnamed_node_9703_102;

    final unnamed_node_6607_103 = MindMapNode(
      id: 'unnamed_node_6607_103',
      text: '공동현상',
      color: Colors.orange[500]!,
      position: Offset(1050.0, 5827.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_6607_103'] = unnamed_node_6607_103;

    final unnamed_node_7025_104 = MindMapNode(
      id: 'unnamed_node_7025_104',
      text: '숨돌리기현상',
      color: Colors.orange[500]!,
      position: Offset(1050.0, 5882.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_7025_104'] = unnamed_node_7025_104;

    final unnamed_node_1911_105 = MindMapNode(
      id: 'unnamed_node_1911_105',
      text: '유량',
      color: Colors.purple[500]!,
      position: Offset(1050.0, 5937.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_1911_105'] = unnamed_node_1911_105;

    final unnamed_node_1413_106 = MindMapNode(
      id: 'unnamed_node_1413_106',
      text: '오일흐름',
      color: Colors.purple[500]!,
      position: Offset(1050.0, 5992.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_1413_106'] = unnamed_node_1413_106;

    final unnamed_node_7127_107 = MindMapNode(
      id: 'unnamed_node_7127_107',
      text: '압력단위',
      color: Colors.teal[500]!,
      position: Offset(1050.0, 6047.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_7127_107'] = unnamed_node_7127_107;

    final unnamed_node_2865_108 = MindMapNode(
      id: 'unnamed_node_2865_108',
      text: '서지압',
      color: Colors.teal[500]!,
      position: Offset(1050.0, 6102.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_2865_108'] = unnamed_node_2865_108;

    final unnamed_node_8521_109 = MindMapNode(
      id: 'unnamed_node_8521_109',
      text: '플러싱',
      color: Colors.indigo[500]!,
      position: Offset(1050.0, 6157.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_8521_109'] = unnamed_node_8521_109;

    final unnamed_node_3962_110 = MindMapNode(
      id: 'unnamed_node_3962_110',
      text: '무부하밸브',
      color: Colors.indigo[500]!,
      position: Offset(1050.0, 6212.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_3962_110'] = unnamed_node_3962_110;

    final unnamed_node_8542_111 = MindMapNode(
      id: 'unnamed_node_8542_111',
      text: '체크밸브',
      color: Colors.amber[500]!,
      position: Offset(1050.0, 6267.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_8542_111'] = unnamed_node_8542_111;

    final unnamed_node_6666_112 = MindMapNode(
      id: 'unnamed_node_6666_112',
      text: '릴리프밸브',
      color: Colors.cyan[500]!,
      position: Offset(1050.0, 6322.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_6666_112'] = unnamed_node_6666_112;

    final unnamed_node_7717_113 = MindMapNode(
      id: 'unnamed_node_7717_113',
      text: '카운터밸런스밸브',
      color: Colors.cyan[500]!,
      position: Offset(1050.0, 6377.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_7717_113'] = unnamed_node_7717_113;

    final unnamed_node_7304_114 = MindMapNode(
      id: 'unnamed_node_7304_114',
      text: '시퀸스밸브',
      color: Colors.pink[500]!,
      position: Offset(1050.0, 6432.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_7304_114'] = unnamed_node_7304_114;

    final unnamed_node_4359_115 = MindMapNode(
      id: 'unnamed_node_4359_115',
      text: '리듀싱밸브',
      color: Colors.pink[500]!,
      position: Offset(1050.0, 6487.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_4359_115'] = unnamed_node_4359_115;

    final unnamed_node_4166_101 = MindMapNode(
      id: 'unnamed_node_4166_101',
      text: '작동원리',
      color: Colors.brown[400]!,
      position: Offset(700.0, 5717.5),
      width: 100.0,
      height: 45.0,
      children: [unnamed_node_9703_102, unnamed_node_6607_103, unnamed_node_7025_104, unnamed_node_1911_105, unnamed_node_1413_106, unnamed_node_7127_107, unnamed_node_2865_108, unnamed_node_8521_109, unnamed_node_3962_110, unnamed_node_8542_111, unnamed_node_6666_112, unnamed_node_7717_113, unnamed_node_7304_114, unnamed_node_4359_115],
      isExpandable: true,
    );
    _nodes['unnamed_node_4166_101'] = unnamed_node_4166_101;

    final unnamed_node_8426_75 = MindMapNode(
      id: 'unnamed_node_8426_75',
      text: '유압장치',
      color: Colors.pink[300]!,
      position: Offset(400.0, 4267.5),
      width: 100.0,
      height: 45.0,
      children: [unnamed_node_7852_76, unnamed_node_7290_87, unnamed_node_1513_95, unnamed_node_4166_101],
      isExpandable: true,
    );
    _nodes['unnamed_node_8426_75'] = unnamed_node_8426_75;

    final unnamed_node_4472_118 = MindMapNode(
      id: 'unnamed_node_4472_118',
      text: '페달유격',
      color: Colors.blue[500]!,
      position: Offset(1050.0, 6667.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_4472_118'] = unnamed_node_4472_118;

    final unnamed_node_291_119 = MindMapNode(
      id: 'unnamed_node_291_119',
      text: '디스크마모',
      color: Colors.brown[500]!,
      position: Offset(1050.0, 6722.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_291_119'] = unnamed_node_291_119;

    final unnamed_node_2375_120 = MindMapNode(
      id: 'unnamed_node_2375_120',
      text: '미끄러짐',
      color: Colors.brown[500]!,
      position: Offset(1050.0, 6777.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_2375_120'] = unnamed_node_2375_120;

    final unnamed_node_3508_121 = MindMapNode(
      id: 'unnamed_node_3508_121',
      text: '압력판',
      color: Colors.grey[500]!,
      position: Offset(1050.0, 6832.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_3508_121'] = unnamed_node_3508_121;

    final unnamed_node_2911_122 = MindMapNode(
      id: 'unnamed_node_2911_122',
      text: '스프링',
      color: Colors.grey[500]!,
      position: Offset(1050.0, 6887.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_2911_122'] = unnamed_node_2911_122;

    final unnamed_node_5001_123 = MindMapNode(
      id: 'unnamed_node_5001_123',
      text: '차단불량',
      color: Colors.green[500]!,
      position: Offset(1050.0, 6942.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_5001_123'] = unnamed_node_5001_123;

    final unnamed_node_9520_117 = MindMapNode(
      id: 'unnamed_node_9520_117',
      text: '클러치',
      color: Colors.pink[400]!,
      position: Offset(700.0, 6612.5),
      width: 100.0,
      height: 45.0,
      children: [unnamed_node_4472_118, unnamed_node_291_119, unnamed_node_2375_120, unnamed_node_3508_121, unnamed_node_2911_122, unnamed_node_5001_123],
      isExpandable: true,
    );
    _nodes['unnamed_node_9520_117'] = unnamed_node_9520_117;

    final unnamed_node_8293_125 = MindMapNode(
      id: 'unnamed_node_8293_125',
      text: '토크컨버터',
      color: Colors.orange[500]!,
      position: Offset(1050.0, 7057.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_8293_125'] = unnamed_node_8293_125;

    final unnamed_node_1357_126 = MindMapNode(
      id: 'unnamed_node_1357_126',
      text: '유니버설조인트',
      color: Colors.orange[500]!,
      position: Offset(1050.0, 7112.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_1357_126'] = unnamed_node_1357_126;

    final unnamed_node_2530_127 = MindMapNode(
      id: 'unnamed_node_2530_127',
      text: '슬립이음',
      color: Colors.purple[500]!,
      position: Offset(1050.0, 7167.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_2530_127'] = unnamed_node_2530_127;

    final unnamed_node_90_128 = MindMapNode(
      id: 'unnamed_node_90_128',
      text: '종감속장치',
      color: Colors.teal[500]!,
      position: Offset(1050.0, 7222.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_90_128'] = unnamed_node_90_128;

    final unnamed_node_654_129 = MindMapNode(
      id: 'unnamed_node_654_129',
      text: '오일',
      color: Colors.teal[500]!,
      position: Offset(1050.0, 7277.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_654_129'] = unnamed_node_654_129;

    final unnamed_node_5303_124 = MindMapNode(
      id: 'unnamed_node_5303_124',
      text: '변속기',
      color: Colors.grey[400]!,
      position: Offset(700.0, 7002.5),
      width: 100.0,
      height: 45.0,
      children: [unnamed_node_8293_125, unnamed_node_1357_126, unnamed_node_2530_127, unnamed_node_90_128, unnamed_node_654_129],
      isExpandable: true,
    );
    _nodes['unnamed_node_5303_124'] = unnamed_node_5303_124;

    final unnamed_node_5796_116 = MindMapNode(
      id: 'unnamed_node_5796_116',
      text: '동력전달장치',
      color: Colors.cyan[300]!,
      position: Offset(400.0, 6552.5),
      width: 100.0,
      height: 45.0,
      children: [unnamed_node_9520_117, unnamed_node_5303_124],
      isExpandable: true,
    );
    _nodes['unnamed_node_5796_116'] = unnamed_node_5796_116;

    final unnamed_node_5863_132 = MindMapNode(
      id: 'unnamed_node_5863_132',
      text: '크롤러타입',
      color: Colors.amber[500]!,
      position: Offset(1050.0, 7457.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_5863_132'] = unnamed_node_5863_132;

    final unnamed_node_6136_133 = MindMapNode(
      id: 'unnamed_node_6136_133',
      text: '주행동력',
      color: Colors.amber[500]!,
      position: Offset(1050.0, 7512.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_6136_133'] = unnamed_node_6136_133;

    final unnamed_node_2975_134 = MindMapNode(
      id: 'unnamed_node_2975_134',
      text: '트랙장력',
      color: Colors.cyan[500]!,
      position: Offset(1050.0, 7567.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_2975_134'] = unnamed_node_2975_134;

    final unnamed_node_2032_135 = MindMapNode(
      id: 'unnamed_node_2032_135',
      text: '트랙이탈',
      color: Colors.pink[500]!,
      position: Offset(1050.0, 7622.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_2032_135'] = unnamed_node_2032_135;

    final unnamed_node_5684_136 = MindMapNode(
      id: 'unnamed_node_5684_136',
      text: '측면절삭',
      color: Colors.pink[500]!,
      position: Offset(1050.0, 7677.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_5684_136'] = unnamed_node_5684_136;

    final unnamed_node_2350_137 = MindMapNode(
      id: 'unnamed_node_2350_137',
      text: '아웃트리거',
      color: Colors.red[500]!,
      position: Offset(1050.0, 7732.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_2350_137'] = unnamed_node_2350_137;

    final unnamed_node_3170_138 = MindMapNode(
      id: 'unnamed_node_3170_138',
      text: '스윙',
      color: Colors.red[500]!,
      position: Offset(1050.0, 7787.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_3170_138'] = unnamed_node_3170_138;

    final unnamed_node_6546_139 = MindMapNode(
      id: 'unnamed_node_6546_139',
      text: '붐암각도',
      color: Colors.blue[500]!,
      position: Offset(1050.0, 7842.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_6546_139'] = unnamed_node_6546_139;

    final unnamed_node_5797_140 = MindMapNode(
      id: 'unnamed_node_5797_140',
      text: '아워미터',
      color: Colors.blue[500]!,
      position: Offset(1050.0, 7897.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_5797_140'] = unnamed_node_5797_140;

    final unnamed_node_8933_141 = MindMapNode(
      id: 'unnamed_node_8933_141',
      text: '하부추진체',
      color: Colors.brown[500]!,
      position: Offset(1050.0, 7952.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_8933_141'] = unnamed_node_8933_141;

    final unnamed_node_65_142 = MindMapNode(
      id: 'unnamed_node_65_142',
      text: '조종레버',
      color: Colors.brown[500]!,
      position: Offset(1050.0, 8007.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_65_142'] = unnamed_node_65_142;

    final unnamed_node_9908_143 = MindMapNode(
      id: 'unnamed_node_9908_143',
      text: '피벗회전',
      color: Colors.grey[500]!,
      position: Offset(1050.0, 8062.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_9908_143'] = unnamed_node_9908_143;

    final unnamed_node_7305_144 = MindMapNode(
      id: 'unnamed_node_7305_144',
      text: '상차방법',
      color: Colors.grey[500]!,
      position: Offset(1050.0, 8117.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_7305_144'] = unnamed_node_7305_144;

    final unnamed_node_2553_131 = MindMapNode(
      id: 'unnamed_node_2553_131',
      text: '굴삭기',
      color: Colors.teal[400]!,
      position: Offset(700.0, 7402.5),
      width: 100.0,
      height: 45.0,
      children: [unnamed_node_5863_132, unnamed_node_6136_133, unnamed_node_2975_134, unnamed_node_2032_135, unnamed_node_5684_136, unnamed_node_2350_137, unnamed_node_3170_138, unnamed_node_6546_139, unnamed_node_5797_140, unnamed_node_8933_141, unnamed_node_65_142, unnamed_node_9908_143, unnamed_node_7305_144],
      isExpandable: true,
    );
    _nodes['unnamed_node_2553_131'] = unnamed_node_2553_131;

    final unnamed_node_580_146 = MindMapNode(
      id: 'unnamed_node_580_146',
      text: '핸들떨림',
      color: Colors.orange[500]!,
      position: Offset(1050.0, 8232.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_580_146'] = unnamed_node_580_146;

    final unnamed_node_9089_147 = MindMapNode(
      id: 'unnamed_node_9089_147',
      text: '포크위치',
      color: Colors.orange[500]!,
      position: Offset(1050.0, 8287.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_9089_147'] = unnamed_node_9089_147;

    final unnamed_node_5704_148 = MindMapNode(
      id: 'unnamed_node_5704_148',
      text: '카운터웨이트',
      color: Colors.purple[500]!,
      position: Offset(1050.0, 8342.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_5704_148'] = unnamed_node_5704_148;

    final unnamed_node_6274_149 = MindMapNode(
      id: 'unnamed_node_6274_149',
      text: '운전작업',
      color: Colors.purple[500]!,
      position: Offset(1050.0, 8397.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_6274_149'] = unnamed_node_6274_149;

    final unnamed_node_3737_150 = MindMapNode(
      id: 'unnamed_node_3737_150',
      text: '틸트장치',
      color: Colors.teal[500]!,
      position: Offset(1050.0, 8452.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_3737_150'] = unnamed_node_3737_150;

    final unnamed_node_880_151 = MindMapNode(
      id: 'unnamed_node_880_151',
      text: '인칭조절장치',
      color: Colors.teal[500]!,
      position: Offset(1050.0, 8507.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_880_151'] = unnamed_node_880_151;

    final unnamed_node_4798_152 = MindMapNode(
      id: 'unnamed_node_4798_152',
      text: '조향바퀴얼라이먼트',
      color: Colors.indigo[500]!,
      position: Offset(1050.0, 8562.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_4798_152'] = unnamed_node_4798_152;

    final unnamed_node_2418_153 = MindMapNode(
      id: 'unnamed_node_2418_153',
      text: '리프트실린더',
      color: Colors.indigo[500]!,
      position: Offset(1050.0, 8617.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_2418_153'] = unnamed_node_2418_153;

    final unnamed_node_1210_154 = MindMapNode(
      id: 'unnamed_node_1210_154',
      text: '조향장치원리',
      color: Colors.amber[500]!,
      position: Offset(1050.0, 8672.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_1210_154'] = unnamed_node_1210_154;

    final unnamed_node_138_145 = MindMapNode(
      id: 'unnamed_node_138_145',
      text: '지게차',
      color: Colors.grey[400]!,
      position: Offset(700.0, 8177.5),
      width: 100.0,
      height: 45.0,
      children: [unnamed_node_580_146, unnamed_node_9089_147, unnamed_node_5704_148, unnamed_node_6274_149, unnamed_node_3737_150, unnamed_node_880_151, unnamed_node_4798_152, unnamed_node_2418_153, unnamed_node_1210_154],
      isExpandable: true,
    );
    _nodes['unnamed_node_138_145'] = unnamed_node_138_145;

    final unnamed_node_3226_156 = MindMapNode(
      id: 'unnamed_node_3226_156',
      text: '토사깎기',
      color: Colors.cyan[500]!,
      position: Offset(1050.0, 8787.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_3226_156'] = unnamed_node_3226_156;

    final unnamed_node_1950_157 = MindMapNode(
      id: 'unnamed_node_1950_157',
      text: '그레이딩',
      color: Colors.pink[500]!,
      position: Offset(1050.0, 8842.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_1950_157'] = unnamed_node_1950_157;

    final unnamed_node_6743_158 = MindMapNode(
      id: 'unnamed_node_6743_158',
      text: '버킷간격',
      color: Colors.pink[500]!,
      position: Offset(1050.0, 8897.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_6743_158'] = unnamed_node_6743_158;

    final unnamed_node_7330_159 = MindMapNode(
      id: 'unnamed_node_7330_159',
      text: '습지수중작업',
      color: Colors.red[500]!,
      position: Offset(1050.0, 8952.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_7330_159'] = unnamed_node_7330_159;

    final unnamed_node_7305_160 = MindMapNode(
      id: 'unnamed_node_7305_160',
      text: '상차방법',
      color: Colors.red[500]!,
      position: Offset(1050.0, 9007.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_7305_160'] = unnamed_node_7305_160;

    final unnamed_node_3291_161 = MindMapNode(
      id: 'unnamed_node_3291_161',
      text: '동력전달순서',
      color: Colors.blue[500]!,
      position: Offset(1050.0, 9062.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_3291_161'] = unnamed_node_3291_161;

    final unnamed_node_4232_155 = MindMapNode(
      id: 'unnamed_node_4232_155',
      text: '로더',
      color: Colors.amber[400]!,
      position: Offset(700.0, 8732.5),
      width: 100.0,
      height: 45.0,
      children: [unnamed_node_3226_156, unnamed_node_1950_157, unnamed_node_6743_158, unnamed_node_7330_159, unnamed_node_7305_160, unnamed_node_3291_161],
      isExpandable: true,
    );
    _nodes['unnamed_node_4232_155'] = unnamed_node_4232_155;

    final unnamed_node_2398_163 = MindMapNode(
      id: 'unnamed_node_2398_163',
      text: '붐하강',
      color: Colors.brown[500]!,
      position: Offset(1050.0, 9177.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_2398_163'] = unnamed_node_2398_163;

    final unnamed_node_5738_164 = MindMapNode(
      id: 'unnamed_node_5738_164',
      text: '작업용도',
      color: Colors.grey[500]!,
      position: Offset(1050.0, 9232.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_5738_164'] = unnamed_node_5738_164;

    final unnamed_node_5991_165 = MindMapNode(
      id: 'unnamed_node_5991_165',
      text: '안전수칙',
      color: Colors.grey[500]!,
      position: Offset(1050.0, 9287.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_5991_165'] = unnamed_node_5991_165;

    final unnamed_node_3816_166 = MindMapNode(
      id: 'unnamed_node_3816_166',
      text: '와이어로프',
      color: Colors.green[500]!,
      position: Offset(1050.0, 9342.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_3816_166'] = unnamed_node_3816_166;

    final unnamed_node_8163_167 = MindMapNode(
      id: 'unnamed_node_8163_167',
      text: '붐길이각도',
      color: Colors.green[500]!,
      position: Offset(1050.0, 9397.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_8163_167'] = unnamed_node_8163_167;

    final unnamed_node_8076_168 = MindMapNode(
      id: 'unnamed_node_8076_168',
      text: '파일드라이버',
      color: Colors.orange[500]!,
      position: Offset(1050.0, 9452.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_8076_168'] = unnamed_node_8076_168;

    final unnamed_node_506_169 = MindMapNode(
      id: 'unnamed_node_506_169',
      text: '지브전도방지',
      color: Colors.orange[500]!,
      position: Offset(1050.0, 9507.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_506_169'] = unnamed_node_506_169;

    final unnamed_node_5025_170 = MindMapNode(
      id: 'unnamed_node_5025_170',
      text: '최대작업반지름',
      color: Colors.purple[500]!,
      position: Offset(1050.0, 9562.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_5025_170'] = unnamed_node_5025_170;

    final unnamed_node_5593_171 = MindMapNode(
      id: 'unnamed_node_5593_171',
      text: '드래그라인',
      color: Colors.purple[500]!,
      position: Offset(1050.0, 9617.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_5593_171'] = unnamed_node_5593_171;

    final unnamed_node_7258_172 = MindMapNode(
      id: 'unnamed_node_7258_172',
      text: '클램셀',
      color: Colors.teal[500]!,
      position: Offset(1050.0, 9672.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_7258_172'] = unnamed_node_7258_172;

    final unnamed_node_5098_162 = MindMapNode(
      id: 'unnamed_node_5098_162',
      text: '기중기',
      color: Colors.blue[400]!,
      position: Offset(700.0, 9122.5),
      width: 100.0,
      height: 45.0,
      children: [unnamed_node_2398_163, unnamed_node_5738_164, unnamed_node_5991_165, unnamed_node_3816_166, unnamed_node_8163_167, unnamed_node_8076_168, unnamed_node_506_169, unnamed_node_5025_170, unnamed_node_5593_171, unnamed_node_7258_172],
      isExpandable: true,
    );
    _nodes['unnamed_node_5098_162'] = unnamed_node_5098_162;

    final unnamed_node_7317_174 = MindMapNode(
      id: 'unnamed_node_7317_174',
      text: '전륜경사장치',
      color: Colors.indigo[500]!,
      position: Offset(1050.0, 9787.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_7317_174'] = unnamed_node_7317_174;

    final unnamed_node_1932_175 = MindMapNode(
      id: 'unnamed_node_1932_175',
      text: '시어핀',
      color: Colors.amber[500]!,
      position: Offset(1050.0, 9842.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_1932_175'] = unnamed_node_1932_175;

    final unnamed_node_8877_176 = MindMapNode(
      id: 'unnamed_node_8877_176',
      text: '리닝각도',
      color: Colors.amber[500]!,
      position: Offset(1050.0, 9897.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_8877_176'] = unnamed_node_8877_176;

    final unnamed_node_871_177 = MindMapNode(
      id: 'unnamed_node_871_177',
      text: '완충기능',
      color: Colors.cyan[500]!,
      position: Offset(1050.0, 9952.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_871_177'] = unnamed_node_871_177;

    final unnamed_node_1300_173 = MindMapNode(
      id: 'unnamed_node_1300_173',
      text: '모터그레이더',
      color: Colors.teal[400]!,
      position: Offset(700.0, 9732.5),
      width: 100.0,
      height: 45.0,
      children: [unnamed_node_7317_174, unnamed_node_1932_175, unnamed_node_8877_176, unnamed_node_871_177],
      isExpandable: true,
    );
    _nodes['unnamed_node_1300_173'] = unnamed_node_1300_173;

    final unnamed_node_2268_179 = MindMapNode(
      id: 'unnamed_node_2268_179',
      text: '저압타이어표시',
      color: Colors.pink[500]!,
      position: Offset(1050.0, 10067.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_2268_179'] = unnamed_node_2268_179;

    final unnamed_node_694_180 = MindMapNode(
      id: 'unnamed_node_694_180',
      text: '공기압',
      color: Colors.red[500]!,
      position: Offset(1050.0, 10122.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_694_180'] = unnamed_node_694_180;

    final unnamed_node_5842_181 = MindMapNode(
      id: 'unnamed_node_5842_181',
      text: '림',
      color: Colors.red[500]!,
      position: Offset(1050.0, 10177.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_5842_181'] = unnamed_node_5842_181;

    final unnamed_node_3410_182 = MindMapNode(
      id: 'unnamed_node_3410_182',
      text: '트레드',
      color: Colors.blue[500]!,
      position: Offset(1050.0, 10232.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_3410_182'] = unnamed_node_3410_182;

    final unnamed_node_7494_178 = MindMapNode(
      id: 'unnamed_node_7494_178',
      text: '타이어',
      color: Colors.amber[400]!,
      position: Offset(700.0, 10012.5),
      width: 100.0,
      height: 45.0,
      children: [unnamed_node_2268_179, unnamed_node_694_180, unnamed_node_5842_181, unnamed_node_3410_182],
      isExpandable: true,
    );
    _nodes['unnamed_node_7494_178'] = unnamed_node_7494_178;

    final unnamed_node_4639_184 = MindMapNode(
      id: 'unnamed_node_4639_184',
      text: '베이퍼록',
      color: Colors.brown[500]!,
      position: Offset(1050.0, 10347.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_4639_184'] = unnamed_node_4639_184;

    final unnamed_node_4056_185 = MindMapNode(
      id: 'unnamed_node_4056_185',
      text: '페이드현상',
      color: Colors.brown[500]!,
      position: Offset(1050.0, 10402.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_4056_185'] = unnamed_node_4056_185;

    final unnamed_node_2461_186 = MindMapNode(
      id: 'unnamed_node_2461_186',
      text: '잔압유지',
      color: Colors.grey[500]!,
      position: Offset(1050.0, 10457.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_2461_186'] = unnamed_node_2461_186;

    final unnamed_node_8058_183 = MindMapNode(
      id: 'unnamed_node_8058_183',
      text: '브레이크',
      color: Colors.red[400]!,
      position: Offset(700.0, 10292.5),
      width: 100.0,
      height: 45.0,
      children: [unnamed_node_4639_184, unnamed_node_4056_185, unnamed_node_2461_186],
      isExpandable: true,
    );
    _nodes['unnamed_node_8058_183'] = unnamed_node_8058_183;

    final unnamed_node_1344_130 = MindMapNode(
      id: 'unnamed_node_1344_130',
      text: '작업및주행장치',
      color: Colors.purple[300]!,
      position: Offset(400.0, 7342.5),
      width: 100.0,
      height: 45.0,
      children: [unnamed_node_2553_131, unnamed_node_138_145, unnamed_node_4232_155, unnamed_node_5098_162, unnamed_node_1300_173, unnamed_node_7494_178, unnamed_node_8058_183],
      isExpandable: true,
    );
    _nodes['unnamed_node_1344_130'] = unnamed_node_1344_130;

    final unnamed_node_2152_189 = MindMapNode(
      id: 'unnamed_node_2152_189',
      text: '추락위험',
      color: Colors.orange[500]!,
      position: Offset(1050.0, 10637.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_2152_189'] = unnamed_node_2152_189;

    final unnamed_node_4049_190 = MindMapNode(
      id: 'unnamed_node_4049_190',
      text: '작업현장준수',
      color: Colors.orange[500]!,
      position: Offset(1050.0, 10692.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_4049_190'] = unnamed_node_4049_190;

    final unnamed_node_7732_191 = MindMapNode(
      id: 'unnamed_node_7732_191',
      text: '계기판점검',
      color: Colors.purple[500]!,
      position: Offset(1050.0, 10747.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_7732_191'] = unnamed_node_7732_191;

    final unnamed_node_13_192 = MindMapNode(
      id: 'unnamed_node_13_192',
      text: '작업복장',
      color: Colors.purple[500]!,
      position: Offset(1050.0, 10802.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_13_192'] = unnamed_node_13_192;

    final unnamed_node_5991_193 = MindMapNode(
      id: 'unnamed_node_5991_193',
      text: '안전수칙',
      color: Colors.teal[500]!,
      position: Offset(1050.0, 10857.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_5991_193'] = unnamed_node_5991_193;

    final unnamed_node_3683_194 = MindMapNode(
      id: 'unnamed_node_3683_194',
      text: '중량물운반',
      color: Colors.teal[500]!,
      position: Offset(1050.0, 10912.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_3683_194'] = unnamed_node_3683_194;

    final unnamed_node_4160_195 = MindMapNode(
      id: 'unnamed_node_4160_195',
      text: '안전표지',
      color: Colors.indigo[500]!,
      position: Offset(1050.0, 10967.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_4160_195'] = unnamed_node_4160_195;

    final unnamed_node_2238_196 = MindMapNode(
      id: 'unnamed_node_2238_196',
      text: '전기기구취급',
      color: Colors.amber[500]!,
      position: Offset(1050.0, 11022.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_2238_196'] = unnamed_node_2238_196;

    final unnamed_node_2425_197 = MindMapNode(
      id: 'unnamed_node_2425_197',
      text: '용접작업',
      color: Colors.amber[500]!,
      position: Offset(1050.0, 11077.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_2425_197'] = unnamed_node_2425_197;

    final unnamed_node_1940_198 = MindMapNode(
      id: 'unnamed_node_1940_198',
      text: '재해원인',
      color: Colors.cyan[500]!,
      position: Offset(1050.0, 11132.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_1940_198'] = unnamed_node_1940_198;

    final unnamed_node_2335_199 = MindMapNode(
      id: 'unnamed_node_2335_199',
      text: '보호구',
      color: Colors.cyan[500]!,
      position: Offset(1050.0, 11187.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_2335_199'] = unnamed_node_2335_199;

    final unnamed_node_4516_200 = MindMapNode(
      id: 'unnamed_node_4516_200',
      text: '일산화탄소',
      color: Colors.pink[500]!,
      position: Offset(1050.0, 11242.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_4516_200'] = unnamed_node_4516_200;

    final unnamed_node_4965_201 = MindMapNode(
      id: 'unnamed_node_4965_201',
      text: '흡연',
      color: Colors.pink[500]!,
      position: Offset(1050.0, 11297.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_4965_201'] = unnamed_node_4965_201;

    final unnamed_node_9966_202 = MindMapNode(
      id: 'unnamed_node_9966_202',
      text: '공동작업',
      color: Colors.red[500]!,
      position: Offset(1050.0, 11352.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_9966_202'] = unnamed_node_9966_202;

    final unnamed_node_9778_203 = MindMapNode(
      id: 'unnamed_node_9778_203',
      text: '작업표준',
      color: Colors.red[500]!,
      position: Offset(1050.0, 11407.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_9778_203'] = unnamed_node_9778_203;

    final unnamed_node_3066_204 = MindMapNode(
      id: 'unnamed_node_3066_204',
      text: '안전점검',
      color: Colors.blue[500]!,
      position: Offset(1050.0, 11462.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_3066_204'] = unnamed_node_3066_204;

    final unnamed_node_6307_188 = MindMapNode(
      id: 'unnamed_node_6307_188',
      text: '작업안전',
      color: Colors.grey[400]!,
      position: Offset(700.0, 10582.5),
      width: 100.0,
      height: 45.0,
      children: [unnamed_node_2152_189, unnamed_node_4049_190, unnamed_node_7732_191, unnamed_node_13_192, unnamed_node_5991_193, unnamed_node_3683_194, unnamed_node_4160_195, unnamed_node_2238_196, unnamed_node_2425_197, unnamed_node_1940_198, unnamed_node_2335_199, unnamed_node_4516_200, unnamed_node_4965_201, unnamed_node_9966_202, unnamed_node_9778_203, unnamed_node_3066_204],
      isExpandable: true,
    );
    _nodes['unnamed_node_6307_188'] = unnamed_node_6307_188;

    final unnamed_node_2926_206 = MindMapNode(
      id: 'unnamed_node_2926_206',
      text: '렌치',
      color: Colors.brown[500]!,
      position: Offset(1050.0, 11577.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_2926_206'] = unnamed_node_2926_206;

    final unnamed_node_937_207 = MindMapNode(
      id: 'unnamed_node_937_207',
      text: '해머',
      color: Colors.grey[500]!,
      position: Offset(1050.0, 11632.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_937_207'] = unnamed_node_937_207;

    final unnamed_node_8583_208 = MindMapNode(
      id: 'unnamed_node_8583_208',
      text: '공구보관',
      color: Colors.grey[500]!,
      position: Offset(1050.0, 11687.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_8583_208'] = unnamed_node_8583_208;

    final unnamed_node_9930_209 = MindMapNode(
      id: 'unnamed_node_9930_209',
      text: '드라이버',
      color: Colors.green[500]!,
      position: Offset(1050.0, 11742.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_9930_209'] = unnamed_node_9930_209;

    final unnamed_node_8814_210 = MindMapNode(
      id: 'unnamed_node_8814_210',
      text: '줄',
      color: Colors.green[500]!,
      position: Offset(1050.0, 11797.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_8814_210'] = unnamed_node_8814_210;

    final unnamed_node_6304_211 = MindMapNode(
      id: 'unnamed_node_6304_211',
      text: '드릴',
      color: Colors.orange[500]!,
      position: Offset(1050.0, 11852.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_6304_211'] = unnamed_node_6304_211;

    final unnamed_node_2157_205 = MindMapNode(
      id: 'unnamed_node_2157_205',
      text: '도구사용',
      color: Colors.blue[400]!,
      position: Offset(700.0, 11522.5),
      width: 100.0,
      height: 45.0,
      children: [unnamed_node_2926_206, unnamed_node_937_207, unnamed_node_8583_208, unnamed_node_9930_209, unnamed_node_8814_210, unnamed_node_6304_211],
      isExpandable: true,
    );
    _nodes['unnamed_node_2157_205'] = unnamed_node_2157_205;

    final unnamed_node_2653_213 = MindMapNode(
      id: 'unnamed_node_2653_213',
      text: '화재분류',
      color: Colors.purple[500]!,
      position: Offset(1050.0, 11967.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_2653_213'] = unnamed_node_2653_213;

    final unnamed_node_5198_214 = MindMapNode(
      id: 'unnamed_node_5198_214',
      text: '소화방법',
      color: Colors.teal[500]!,
      position: Offset(1050.0, 12022.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_5198_214'] = unnamed_node_5198_214;

    final unnamed_node_2731_215 = MindMapNode(
      id: 'unnamed_node_2731_215',
      text: '가연물',
      color: Colors.teal[500]!,
      position: Offset(1050.0, 12077.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_2731_215'] = unnamed_node_2731_215;

    final unnamed_node_4559_216 = MindMapNode(
      id: 'unnamed_node_4559_216',
      text: '방화대책',
      color: Colors.indigo[500]!,
      position: Offset(1050.0, 12132.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_4559_216'] = unnamed_node_4559_216;

    final unnamed_node_756_212 = MindMapNode(
      id: 'unnamed_node_756_212',
      text: '화재안전',
      color: Colors.green[400]!,
      position: Offset(700.0, 11912.5),
      width: 100.0,
      height: 45.0,
      children: [unnamed_node_2653_213, unnamed_node_5198_214, unnamed_node_2731_215, unnamed_node_4559_216],
      isExpandable: true,
    );
    _nodes['unnamed_node_756_212'] = unnamed_node_756_212;

    final lng_218 = MindMapNode(
      id: 'lng_218',
      text: 'LNG',
      color: Colors.amber[500]!,
      position: Offset(1050.0, 12247.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['lng_218'] = lng_218;

    final unnamed_node_1334_219 = MindMapNode(
      id: 'unnamed_node_1334_219',
      text: '누출검사',
      color: Colors.amber[500]!,
      position: Offset(1050.0, 12302.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_1334_219'] = unnamed_node_1334_219;

    final unnamed_node_1421_220 = MindMapNode(
      id: 'unnamed_node_1421_220',
      text: '배관매설심도',
      color: Colors.cyan[500]!,
      position: Offset(1050.0, 12357.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_1421_220'] = unnamed_node_1421_220;

    final unnamed_node_7156_221 = MindMapNode(
      id: 'unnamed_node_7156_221',
      text: '배관표면색상',
      color: Colors.cyan[500]!,
      position: Offset(1050.0, 12412.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_7156_221'] = unnamed_node_7156_221;

    final unnamed_node_9324_222 = MindMapNode(
      id: 'unnamed_node_9324_222',
      text: '굴착작업',
      color: Colors.pink[500]!,
      position: Offset(1050.0, 12467.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_9324_222'] = unnamed_node_9324_222;

    final unnamed_node_3773_223 = MindMapNode(
      id: 'unnamed_node_3773_223',
      text: '보호관',
      color: Colors.red[500]!,
      position: Offset(1050.0, 12522.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_3773_223'] = unnamed_node_3773_223;

    final unnamed_node_909_224 = MindMapNode(
      id: 'unnamed_node_909_224',
      text: '이격거리',
      color: Colors.red[500]!,
      position: Offset(1050.0, 12577.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_909_224'] = unnamed_node_909_224;

    final unnamed_node_7288_225 = MindMapNode(
      id: 'unnamed_node_7288_225',
      text: '배관손상',
      color: Colors.blue[500]!,
      position: Offset(1050.0, 12632.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_7288_225'] = unnamed_node_7288_225;

    final unnamed_node_8254_226 = MindMapNode(
      id: 'unnamed_node_8254_226',
      text: '용기색상',
      color: Colors.blue[500]!,
      position: Offset(1050.0, 12687.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_8254_226'] = unnamed_node_8254_226;

    final unnamed_node_2663_217 = MindMapNode(
      id: 'unnamed_node_2663_217',
      text: '가스안전',
      color: Colors.teal[400]!,
      position: Offset(700.0, 12192.5),
      width: 100.0,
      height: 45.0,
      children: [lng_218, unnamed_node_1334_219, unnamed_node_1421_220, unnamed_node_7156_221, unnamed_node_9324_222, unnamed_node_3773_223, unnamed_node_909_224, unnamed_node_7288_225, unnamed_node_8254_226],
      isExpandable: true,
    );
    _nodes['unnamed_node_2663_217'] = unnamed_node_2663_217;

    final unnamed_node_480_228 = MindMapNode(
      id: 'unnamed_node_480_228',
      text: '고전압',
      color: Colors.brown[500]!,
      position: Offset(1050.0, 12802.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_480_228'] = unnamed_node_480_228;

    final unnamed_node_7197_229 = MindMapNode(
      id: 'unnamed_node_7197_229',
      text: '전선로위험판단',
      color: Colors.grey[500]!,
      position: Offset(1050.0, 12857.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_7197_229'] = unnamed_node_7197_229;

    final unnamed_node_8381_230 = MindMapNode(
      id: 'unnamed_node_8381_230',
      text: '전력케이블',
      color: Colors.grey[500]!,
      position: Offset(1050.0, 12912.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_8381_230'] = unnamed_node_8381_230;

    final unnamed_node_2742_231 = MindMapNode(
      id: 'unnamed_node_2742_231',
      text: '감전위험',
      color: Colors.green[500]!,
      position: Offset(1050.0, 12967.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_2742_231'] = unnamed_node_2742_231;

    final unnamed_node_6564_232 = MindMapNode(
      id: 'unnamed_node_6564_232',
      text: '접지설비',
      color: Colors.orange[500]!,
      position: Offset(1050.0, 13022.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_6564_232'] = unnamed_node_6564_232;

    final unnamed_node_8533_233 = MindMapNode(
      id: 'unnamed_node_8533_233',
      text: '송전선로',
      color: Colors.orange[500]!,
      position: Offset(1050.0, 13077.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_8533_233'] = unnamed_node_8533_233;

    final unnamed_node_310_234 = MindMapNode(
      id: 'unnamed_node_310_234',
      text: '배전선로',
      color: Colors.purple[500]!,
      position: Offset(1050.0, 13132.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_310_234'] = unnamed_node_310_234;

    final unnamed_node_909_235 = MindMapNode(
      id: 'unnamed_node_909_235',
      text: '이격거리',
      color: Colors.purple[500]!,
      position: Offset(1050.0, 13187.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_909_235'] = unnamed_node_909_235;

    final unnamed_node_4296_236 = MindMapNode(
      id: 'unnamed_node_4296_236',
      text: '차단기',
      color: Colors.teal[500]!,
      position: Offset(1050.0, 13242.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_4296_236'] = unnamed_node_4296_236;

    final unnamed_node_820_237 = MindMapNode(
      id: 'unnamed_node_820_237',
      text: '주상변압기',
      color: Colors.teal[500]!,
      position: Offset(1050.0, 13297.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_820_237'] = unnamed_node_820_237;

    final unnamed_node_2560_227 = MindMapNode(
      id: 'unnamed_node_2560_227',
      text: '전기안전',
      color: Colors.blue[400]!,
      position: Offset(700.0, 12747.5),
      width: 100.0,
      height: 45.0,
      children: [unnamed_node_480_228, unnamed_node_7197_229, unnamed_node_8381_230, unnamed_node_2742_231, unnamed_node_6564_232, unnamed_node_8533_233, unnamed_node_310_234, unnamed_node_909_235, unnamed_node_4296_236, unnamed_node_820_237],
      isExpandable: true,
    );
    _nodes['unnamed_node_2560_227'] = unnamed_node_2560_227;

    final unnamed_node_6033_239 = MindMapNode(
      id: 'unnamed_node_6033_239',
      text: '용접눈이상',
      color: Colors.indigo[500]!,
      position: Offset(1050.0, 13412.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_6033_239'] = unnamed_node_6033_239;

    final unnamed_node_7531_240 = MindMapNode(
      id: 'unnamed_node_7531_240',
      text: '산알칼리눈접촉',
      color: Colors.amber[500]!,
      position: Offset(1050.0, 13467.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_7531_240'] = unnamed_node_7531_240;

    final unnamed_node_84_241 = MindMapNode(
      id: 'unnamed_node_84_241',
      text: '환자상태확인',
      color: Colors.cyan[500]!,
      position: Offset(1050.0, 13522.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_84_241'] = unnamed_node_84_241;

    final unnamed_node_3719_238 = MindMapNode(
      id: 'unnamed_node_3719_238',
      text: '응급처치',
      color: Colors.teal[400]!,
      position: Offset(700.0, 13357.5),
      width: 100.0,
      height: 45.0,
      children: [unnamed_node_6033_239, unnamed_node_7531_240, unnamed_node_84_241],
      isExpandable: true,
    );
    _nodes['unnamed_node_3719_238'] = unnamed_node_3719_238;

    final unnamed_node_6814_187 = MindMapNode(
      id: 'unnamed_node_6814_187',
      text: '안전관리',
      color: Colors.brown[300]!,
      position: Offset(400.0, 10522.5),
      width: 100.0,
      height: 45.0,
      children: [unnamed_node_6307_188, unnamed_node_2157_205, unnamed_node_756_212, unnamed_node_2663_217, unnamed_node_2560_227, unnamed_node_3719_238],
      isExpandable: true,
    );
    _nodes['unnamed_node_6814_187'] = unnamed_node_6814_187;

    final unnamed_node_3680_244 = MindMapNode(
      id: 'unnamed_node_3680_244',
      text: '등록신청서류',
      color: Colors.pink[500]!,
      position: Offset(1050.0, 13702.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_3680_244'] = unnamed_node_3680_244;

    final unnamed_node_5753_245 = MindMapNode(
      id: 'unnamed_node_5753_245',
      text: '정기검사',
      color: Colors.red[500]!,
      position: Offset(1050.0, 13757.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_5753_245'] = unnamed_node_5753_245;

    final unnamed_node_2170_246 = MindMapNode(
      id: 'unnamed_node_2170_246',
      text: '검사연기',
      color: Colors.red[500]!,
      position: Offset(1050.0, 13812.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_2170_246'] = unnamed_node_2170_246;

    final unnamed_node_4087_247 = MindMapNode(
      id: 'unnamed_node_4087_247',
      text: '신규등록',
      color: Colors.blue[500]!,
      position: Offset(1050.0, 13867.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_4087_247'] = unnamed_node_4087_247;

    final unnamed_node_6636_248 = MindMapNode(
      id: 'unnamed_node_6636_248',
      text: '구조변경',
      color: Colors.brown[500]!,
      position: Offset(1050.0, 13922.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_6636_248'] = unnamed_node_6636_248;

    final unnamed_node_6261_249 = MindMapNode(
      id: 'unnamed_node_6261_249',
      text: '검사대행자',
      color: Colors.brown[500]!,
      position: Offset(1050.0, 13977.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_6261_249'] = unnamed_node_6261_249;

    final unnamed_node_9715_250 = MindMapNode(
      id: 'unnamed_node_9715_250',
      text: '검사종류',
      color: Colors.grey[500]!,
      position: Offset(1050.0, 14032.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_9715_250'] = unnamed_node_9715_250;

    final unnamed_node_11_251 = MindMapNode(
      id: 'unnamed_node_11_251',
      text: '등록이전',
      color: Colors.grey[500]!,
      position: Offset(1050.0, 14087.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_11_251'] = unnamed_node_11_251;

    final unnamed_node_6154_252 = MindMapNode(
      id: 'unnamed_node_6154_252',
      text: '도난',
      color: Colors.green[500]!,
      position: Offset(1050.0, 14142.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_6154_252'] = unnamed_node_6154_252;

    final unnamed_node_5090_253 = MindMapNode(
      id: 'unnamed_node_5090_253',
      text: '사후관리',
      color: Colors.green[500]!,
      position: Offset(1050.0, 14197.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_5090_253'] = unnamed_node_5090_253;

    final unnamed_node_9960_243 = MindMapNode(
      id: 'unnamed_node_9960_243',
      text: '등록및검사',
      color: Colors.cyan[400]!,
      position: Offset(700.0, 13647.5),
      width: 100.0,
      height: 45.0,
      children: [unnamed_node_3680_244, unnamed_node_5753_245, unnamed_node_2170_246, unnamed_node_4087_247, unnamed_node_6636_248, unnamed_node_6261_249, unnamed_node_9715_250, unnamed_node_11_251, unnamed_node_6154_252, unnamed_node_5090_253],
      isExpandable: true,
    );
    _nodes['unnamed_node_9960_243'] = unnamed_node_9960_243;

    final unnamed_node_9070_255 = MindMapNode(
      id: 'unnamed_node_9070_255',
      text: '취소정지사유',
      color: Colors.orange[500]!,
      position: Offset(1050.0, 14312.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_9070_255'] = unnamed_node_9070_255;

    final unnamed_node_1039_256 = MindMapNode(
      id: 'unnamed_node_1039_256',
      text: '무면허조종',
      color: Colors.purple[500]!,
      position: Offset(1050.0, 14367.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_1039_256'] = unnamed_node_1039_256;

    final unnamed_node_1852_257 = MindMapNode(
      id: 'unnamed_node_1852_257',
      text: '효력정지기간',
      color: Colors.teal[500]!,
      position: Offset(1050.0, 14422.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_1852_257'] = unnamed_node_1852_257;

    final unnamed_node_3679_258 = MindMapNode(
      id: 'unnamed_node_3679_258',
      text: '벌점',
      color: Colors.teal[500]!,
      position: Offset(1050.0, 14477.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_3679_258'] = unnamed_node_3679_258;

    final v_1_259 = MindMapNode(
      id: 'v_1_259',
      text: '제1종운전면허',
      color: Colors.indigo[500]!,
      position: Offset(1050.0, 14532.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['v_1_259'] = v_1_259;

    final unnamed_node_5608_260 = MindMapNode(
      id: 'unnamed_node_5608_260',
      text: '운전가능기계',
      color: Colors.indigo[500]!,
      position: Offset(1050.0, 14587.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_5608_260'] = unnamed_node_5608_260;

    final unnamed_node_3545_261 = MindMapNode(
      id: 'unnamed_node_3545_261',
      text: '과태료',
      color: Colors.amber[500]!,
      position: Offset(1050.0, 14642.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_3545_261'] = unnamed_node_3545_261;

    final unnamed_node_4706_262 = MindMapNode(
      id: 'unnamed_node_4706_262',
      text: '벌금',
      color: Colors.amber[500]!,
      position: Offset(1050.0, 14697.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_4706_262'] = unnamed_node_4706_262;

    final unnamed_node_9957_263 = MindMapNode(
      id: 'unnamed_node_9957_263',
      text: '실습시간',
      color: Colors.cyan[500]!,
      position: Offset(1050.0, 14752.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_9957_263'] = unnamed_node_9957_263;

    final unnamed_node_6349_254 = MindMapNode(
      id: 'unnamed_node_6349_254',
      text: '면허및벌칙',
      color: Colors.green[400]!,
      position: Offset(700.0, 14257.5),
      width: 100.0,
      height: 45.0,
      children: [unnamed_node_9070_255, unnamed_node_1039_256, unnamed_node_1852_257, unnamed_node_3679_258, v_1_259, unnamed_node_5608_260, unnamed_node_3545_261, unnamed_node_4706_262, unnamed_node_9957_263],
      isExpandable: true,
    );
    _nodes['unnamed_node_6349_254'] = unnamed_node_6349_254;

    final unnamed_node_5666_265 = MindMapNode(
      id: 'unnamed_node_5666_265',
      text: '서행일시정지',
      color: Colors.pink[500]!,
      position: Offset(1050.0, 14867.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_5666_265'] = unnamed_node_5666_265;

    final unnamed_node_5916_266 = MindMapNode(
      id: 'unnamed_node_5916_266',
      text: '철길건널목',
      color: Colors.red[500]!,
      position: Offset(1050.0, 14922.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_5916_266'] = unnamed_node_5916_266;

    final unnamed_node_3253_267 = MindMapNode(
      id: 'unnamed_node_3253_267',
      text: '신호',
      color: Colors.red[500]!,
      position: Offset(1050.0, 14977.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_3253_267'] = unnamed_node_3253_267;

    final unnamed_node_5097_268 = MindMapNode(
      id: 'unnamed_node_5097_268',
      text: '차의신호',
      color: Colors.blue[500]!,
      position: Offset(1050.0, 15032.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_5097_268'] = unnamed_node_5097_268;

    final unnamed_node_9917_269 = MindMapNode(
      id: 'unnamed_node_9917_269',
      text: '차마통행우선순위',
      color: Colors.blue[500]!,
      position: Offset(1050.0, 15087.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_9917_269'] = unnamed_node_9917_269;

    final unnamed_node_9705_270 = MindMapNode(
      id: 'unnamed_node_9705_270',
      text: '도로정의',
      color: Colors.brown[500]!,
      position: Offset(1050.0, 15142.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_9705_270'] = unnamed_node_9705_270;

    final unnamed_node_6613_271 = MindMapNode(
      id: 'unnamed_node_6613_271',
      text: '도로주행',
      color: Colors.brown[500]!,
      position: Offset(1050.0, 15197.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_6613_271'] = unnamed_node_6613_271;

    final unnamed_node_1731_272 = MindMapNode(
      id: 'unnamed_node_1731_272',
      text: '정차주차금지',
      color: Colors.grey[500]!,
      position: Offset(1050.0, 15252.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_1731_272'] = unnamed_node_1731_272;

    final unnamed_node_6238_273 = MindMapNode(
      id: 'unnamed_node_6238_273',
      text: '최고속도감속',
      color: Colors.grey[500]!,
      position: Offset(1050.0, 15307.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_6238_273'] = unnamed_node_6238_273;

    final unnamed_node_8102_274 = MindMapNode(
      id: 'unnamed_node_8102_274',
      text: '진로변경',
      color: Colors.green[500]!,
      position: Offset(1050.0, 15362.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_8102_274'] = unnamed_node_8102_274;

    final unnamed_node_3750_275 = MindMapNode(
      id: 'unnamed_node_3750_275',
      text: '안전거리',
      color: Colors.green[500]!,
      position: Offset(1050.0, 15417.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_3750_275'] = unnamed_node_3750_275;

    final unnamed_node_839_276 = MindMapNode(
      id: 'unnamed_node_839_276',
      text: '적재허가',
      color: Colors.orange[500]!,
      position: Offset(1050.0, 15472.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_839_276'] = unnamed_node_839_276;

    final unnamed_node_4543_277 = MindMapNode(
      id: 'unnamed_node_4543_277',
      text: '음주운전',
      color: Colors.purple[500]!,
      position: Offset(1050.0, 15527.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_4543_277'] = unnamed_node_4543_277;

    final unnamed_node_6144_278 = MindMapNode(
      id: 'unnamed_node_6144_278',
      text: '등화',
      color: Colors.purple[500]!,
      position: Offset(1050.0, 15582.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_6144_278'] = unnamed_node_6144_278;

    final unnamed_node_5209_279 = MindMapNode(
      id: 'unnamed_node_5209_279',
      text: '안전띠',
      color: Colors.teal[500]!,
      position: Offset(1050.0, 15637.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_5209_279'] = unnamed_node_5209_279;

    final unnamed_node_8093_280 = MindMapNode(
      id: 'unnamed_node_8093_280',
      text: '차로통행',
      color: Colors.teal[500]!,
      position: Offset(1050.0, 15692.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_8093_280'] = unnamed_node_8093_280;

    final unnamed_node_957_281 = MindMapNode(
      id: 'unnamed_node_957_281',
      text: '교통사고조치',
      color: Colors.indigo[500]!,
      position: Offset(1050.0, 15747.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_957_281'] = unnamed_node_957_281;

    final unnamed_node_8928_282 = MindMapNode(
      id: 'unnamed_node_8928_282',
      text: '임시운행',
      color: Colors.indigo[500]!,
      position: Offset(1050.0, 15802.5),
      width: 100.0,
      height: 45.0,
      children: [],
      isExpandable: false,
    );
    _nodes['unnamed_node_8928_282'] = unnamed_node_8928_282;

    final unnamed_node_9746_264 = MindMapNode(
      id: 'unnamed_node_9746_264',
      text: '도로교통법',
      color: Colors.amber[400]!,
      position: Offset(700.0, 14812.5),
      width: 100.0,
      height: 45.0,
      children: [unnamed_node_5666_265, unnamed_node_5916_266, unnamed_node_3253_267, unnamed_node_5097_268, unnamed_node_9917_269, unnamed_node_9705_270, unnamed_node_6613_271, unnamed_node_1731_272, unnamed_node_6238_273, unnamed_node_8102_274, unnamed_node_3750_275, unnamed_node_839_276, unnamed_node_4543_277, unnamed_node_6144_278, unnamed_node_5209_279, unnamed_node_8093_280, unnamed_node_957_281, unnamed_node_8928_282],
      isExpandable: true,
    );
    _nodes['unnamed_node_9746_264'] = unnamed_node_9746_264;

    final unnamed_node_899_242 = MindMapNode(
      id: 'unnamed_node_899_242',
      text: '건설기계법규',
      color: Colors.indigo[300]!,
      position: Offset(400.0, 13587.5),
      width: 100.0,
      height: 45.0,
      children: [unnamed_node_9960_243, unnamed_node_6349_254, unnamed_node_9746_264],
      isExpandable: true,
    );
    _nodes['unnamed_node_899_242'] = unnamed_node_899_242;

    final unnamed_node_1057_1 = MindMapNode(
      id: 'unnamed_node_1057_1',
      text: '굴삭기운전기능사',
      color: Colors.orange[200]!,
      position: Offset(150.0, 122.5),
      width: 100.0,
      height: 45.0,
      children: [unnamed_node_5463_2, unnamed_node_2383_49, unnamed_node_8426_75, unnamed_node_5796_116, unnamed_node_1344_130, unnamed_node_6814_187, unnamed_node_899_242],
      isExpandable: true,
    );
    _nodes['unnamed_node_1057_1'] = unnamed_node_1057_1;
    _rootNode = _nodes['unnamed_node_1057_1']!;
  }
}

class MindMapPainter extends CustomPainter {
  final MindMapData mindMapData;
  final Function(String) onNodeTap;
  final Animation<double> animation;

  MindMapPainter({
    required this.mindMapData,
    required this.onNodeTap,
    required this.animation,
  }) : super(repaint: animation);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke;

    final textPainter = TextPainter(
      textDirection: TextDirection.ltr,
      textAlign: TextAlign.center,
    );

    final visibleNodes = mindMapData.getVisibleNodes();

    // 연결선 그리기
    _drawConnections(canvas, paint, visibleNodes);
    
    // 노드 그리기
    _drawNodes(canvas, textPainter, visibleNodes, size);
  }

  void _drawConnections(Canvas canvas, Paint paint, List<MindMapNode> visibleNodes) {
    paint.color = Colors.grey[400]!;
    paint.strokeWidth = 2.0;

    for (final node in visibleNodes) {
      if (node.isExpanded) {
        for (final child in node.children) {
          if (visibleNodes.contains(child)) {
            _drawCurvedLine(canvas, paint, node.position, child.position);
          }
        }
      }
    }
  }

  void _drawCurvedLine(Canvas canvas, Paint paint, Offset start, Offset end) {
    final path = Path();
    path.moveTo(start.dx, start.dy);
    
    final controlPoint1 = Offset(
      start.dx + (end.dx - start.dx) * 0.5,
      start.dy,
    );
    final controlPoint2 = Offset(
      start.dx + (end.dx - start.dx) * 0.5,
      end.dy,
    );
    
    path.cubicTo(
      controlPoint1.dx, controlPoint1.dy,
      controlPoint2.dx, controlPoint2.dy,
      end.dx, end.dy,
    );
    
    canvas.drawPath(path, paint);
  }

  void _drawNodes(Canvas canvas, TextPainter textPainter, List<MindMapNode> visibleNodes, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.fill;

    for (final node in visibleNodes) {
      _drawNode(canvas, textPainter, paint, node, size);
    }
  }

  void _drawNode(Canvas canvas, TextPainter textPainter, Paint paint, MindMapNode node, Size size) {
    // 노드 배경 그리기
    paint.color = node.color;
    final rect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: node.position, width: node.width, height: node.height),
      Radius.circular(20),
    );
    canvas.drawRRect(rect, paint);

    // 테두리 그리기
    paint.style = PaintingStyle.stroke;
    paint.color = node.color.withOpacity(0.8);
    paint.strokeWidth = 2;
    canvas.drawRRect(rect, paint);
    paint.style = PaintingStyle.fill;

    // 확장/축소 아이콘 그리기 (하위 노드가 있는 경우)
    if (node.children.isNotEmpty && node.isExpandable) {
      _drawExpandIcon(canvas, paint, node);
    }

    // 텍스트 그리기
    textPainter.text = TextSpan(
      text: node.text,
      style: TextStyle(
        color: Colors.black87,
        fontSize: node.text.length > 8 ? 11 : 12,
        fontWeight: FontWeight.w600,
      ),
    );
    textPainter.layout(maxWidth: node.width - 10);
    
    final textOffset = Offset(
      node.position.dx - textPainter.width / 2,
      node.position.dy - textPainter.height / 2,
    );
    textPainter.paint(canvas, textOffset);
  }

  void _drawExpandIcon(Canvas canvas, Paint paint, MindMapNode node) {
    paint.color = Colors.white;
    paint.style = PaintingStyle.fill;
    
    final iconSize = 16.0;
    final iconCenter = Offset(
      node.position.dx + node.width / 2 - iconSize / 2,
      node.position.dy - node.height / 2 + iconSize / 2,
    );
    
    canvas.drawCircle(iconCenter, iconSize / 2, paint);
    
    paint.color = Colors.grey[600]!;
    paint.style = PaintingStyle.stroke;
    paint.strokeWidth = 1;
    canvas.drawCircle(iconCenter, iconSize / 2, paint);
    
    paint.color = Colors.grey[700]!;
    paint.strokeWidth = 2;
    
    canvas.drawLine(
      Offset(iconCenter.dx - 4, iconCenter.dy),
      Offset(iconCenter.dx + 4, iconCenter.dy),
      paint,
    );
    
    if (!node.isExpanded) {
      canvas.drawLine(
        Offset(iconCenter.dx, iconCenter.dy - 4),
        Offset(iconCenter.dx, iconCenter.dy + 4),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
