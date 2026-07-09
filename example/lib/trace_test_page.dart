import 'package:flutter/material.dart';
import 'package:mop/mop.dart';

class TraceTestPage extends StatefulWidget {
  @override
  _TraceTestPageState createState() => _TraceTestPageState();
}

class _TraceTestPageState extends State<TraceTestPage> {
  final _apiServerCtrl = TextEditingController(text: 'https://staging-private.finogeeks.club');
  final _appIdCtrl =
      TextEditingController(text: '3287491904422661');
  final _filePathCtrl = TextEditingController();

  String _resultText = '';
  List<String> _fileList = [];

  void _showResult(String result) {
    setState(() {
      _resultText = result;
    });
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  void dispose() {
    _apiServerCtrl.dispose();
    _appIdCtrl.dispose();
    _filePathCtrl.dispose();
    super.dispose();
  }

  Widget _buildAuthorizationHint() {
    final isIOS = Theme.of(context).platform == TargetPlatform.iOS;
    final title = isIOS
        ? '🔍 验证方法：打开小程序触发录制后，观察是否弹出授权对话框'
        : '🔍 验证方法：打开小程序触发录制，运行：';
    final description = isIOS
        ? '看到“埋点录制授权”弹框，并可点击“允许”或“拒绝”，即表示小程序 '
            'ft.setTraceEnable 成功触发授权。'
        : '看到 "【SDK→TraceModule】requestUserAuthorization 被调用"'
            '即表示小程序 ft.setTraceEnable 成功触发授权。';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: 8),
        Text(
          title,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: Colors.blue[900],
          ),
        ),
        if (!isIOS)
          Container(
            margin: EdgeInsets.only(top: 4),
            padding: EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.black87,
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              'adb logcat -s TraceModule | grep -E "Trace|SDK|Flutter"',
              style: TextStyle(
                fontSize: 11,
                fontFamily: 'monospace',
                color: Colors.greenAccent,
              ),
            ),
          ),
        SizedBox(height: 4),
        Text(
          description,
          style: TextStyle(fontSize: 11, color: Colors.grey[600]),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('可回溯功能测试'),
      ),
      body: ListView(
        padding: EdgeInsets.all(16),
        children: [
          // ========== 区块 1：授权回调说明 ==========
          _buildSectionTitle('1. 授权回调说明'),
          Container(
            padding: EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.blue[50],
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.blue[200]!),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '✅ 授权回调已注册',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.blue[800],
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  '在 init() 中调用 registerTraceAuthorizationHandler 注册，'
                  '触发时会弹出授权弹框，等待用户点击"允许"或"拒绝"后返回结果。',
                  style: TextStyle(fontSize: 13, color: Colors.blue[700]),
                ),
                _buildAuthorizationHint(),
              ],
            ),
          ),

          Divider(),
          // ========== 区块 2：获取录制文件列表 ==========
          _buildSectionTitle('2. 获取录制文件列表'),
          _buildTextField(_apiServerCtrl, 'apiServer'),
          SizedBox(height: 8),
          _buildTextField(_appIdCtrl, 'appId'),
          SizedBox(height: 8),
          ElevatedButton.icon(
            icon: Icon(Icons.list),
            label: Text('获取录制文件列表'),
            onPressed: () async {
              final apiServer = _apiServerCtrl.text.trim();
              final appId = _appIdCtrl.text.trim();
              if (apiServer.isEmpty || appId.isEmpty) {
                _showSnackBar('请填写 apiServer 和 appId');
                return;
              }
              try {
                final result = await Mop.instance
                    .getAppletTraceLogs(apiServer, appId);
                if (result['success'] == true) {
                  final data = result['data'] as Map?;
                  final list = data?['list'] as List? ?? [];
                  setState(() {
                    _fileList = list.cast<String>();
                  });
                  if (_fileList.isEmpty) {
                    _showResult('暂无录制文件');
                  } else {
                    final sb = StringBuffer();
                    sb.writeln('共 ${_fileList.length} 个录制文件:\n');
                    for (var i = 0; i < _fileList.length; i++) {
                      sb.writeln('${i + 1}. ${_fileList[i]}');
                    }
                    _showResult(sb.toString());
                  }
                } else {
                  _showResult('获取失败：${result['retMsg']}');
                }
              } catch (e) {
                _showResult('获取失败：$e');
              }
            },
          ),
          if (_fileList.isNotEmpty)
            Container(
              margin: EdgeInsets.only(top: 8),
              padding: EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '点击文件路径自动填入下方输入框：',
                    style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                  ),
                  ..._fileList.map((path) => GestureDetector(
                        onTap: () {
                          _filePathCtrl.text = path;
                          _showSnackBar('已填入文件路径');
                        },
                        child: Padding(
                          padding: EdgeInsets.symmetric(vertical: 4),
                          child: Text(
                            path,
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.blue[700],
                              decoration: TextDecoration.underline,
                            ),
                          ),
                        ),
                      )),
                ],
              ),
            ),

          Divider(),
          // ========== 区块 3：删除指定录制文件 ==========
          _buildSectionTitle('3. 删除指定录制文件'),
          _buildTextField(_filePathCtrl, 'filePath'),
          SizedBox(height: 8),
          ElevatedButton.icon(
            icon: Icon(Icons.delete_outline),
            label: Text('删除该文件'),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
            onPressed: () async {
              final filePath = _filePathCtrl.text.trim();
              if (filePath.isEmpty) {
                _showSnackBar('请填写文件路径（可从上方列表点击填入）');
                return;
              }
              try {
                final success =
                    await Mop.instance.deleteAppletTraceLogFile(filePath);
                if (success) {
                  _showResult('✅ 文件已删除:\n$filePath');
                  // 从本地列表中移除
                  setState(() {
                    _fileList.remove(filePath);
                    _filePathCtrl.clear();
                  });
                } else {
                  _showResult('❌ 删除失败');
                }
              } catch (e) {
                _showResult('删除失败：$e');
              }
            },
          ),

          Divider(),
          // ========== 区块 4：删除所有录制文件 ==========
          _buildSectionTitle('4. 删除所有录制文件'),
          ElevatedButton.icon(
            icon: Icon(Icons.delete_forever),
            label: Text('删除所有录制文件'),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () {
              showDialog(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: Text('确认删除'),
                  content: Text('确定要删除所有录制文件吗？此操作不可恢复。'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(ctx),
                      child: Text('取消'),
                    ),
                    TextButton(
                      onPressed: () async {
                        Navigator.pop(ctx);
                        try {
                          final result = await Mop.instance
                              .deleteAllAppletTraceLogFiles();
                          if (result['success'] == true) {
                            setState(() {
                              _fileList.clear();
                              _filePathCtrl.clear();
                            });
                            _showResult('✅ 所有录制文件已删除');
                          } else {
                            _showResult('❌ 删除失败：${result['retMsg']}');
                          }
                        } catch (e) {
                          _showResult('删除失败：$e');
                        }
                      },
                      child: Text('确认删除', style: TextStyle(color: Colors.red)),
                    ),
                  ],
                ),
              );
            },
          ),

          Divider(),
          // ========== 区块 5：上传录制文件 ==========
          _buildSectionTitle('5. 上传录制文件'),
          _buildTextField(_apiServerCtrl, 'apiServer'),
          SizedBox(height: 8),
          _buildTextField(_appIdCtrl, 'appId'),
          SizedBox(height: 8),
          _buildTextField(_filePathCtrl, 'filePath'),
          SizedBox(height: 8),
          ElevatedButton.icon(
            icon: Icon(Icons.cloud_upload),
            label: Text('上传到后台'),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
            onPressed: () async {
              final apiServer = _apiServerCtrl.text.trim();
              final appId = _appIdCtrl.text.trim();
              final filePath = _filePathCtrl.text.trim();
              if (apiServer.isEmpty || appId.isEmpty || filePath.isEmpty) {
                _showSnackBar('请填写所有字段');
                return;
              }
              try {
                final result = await Mop.instance.reportAppletTraceLog(
                    apiServer, appId, filePath);
                if (result['success'] == true) {
                  _showResult('✅ 上传成功:\n$filePath');
                } else {
                  _showResult('❌ 上传失败：${result['retMsg']}');
                }
              } catch (e) {
                _showResult('上传失败：$e');
              }
            },
          ),

          Divider(),
          // ========== 区块 6：一键测试流程 ==========
          _buildSectionTitle('6. 一键测试流程'),
          Container(
            padding: EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.amber[50],
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.amber[300]!),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '按顺序执行：获取文件列表 → 上传第一个文件',
                  style: TextStyle(fontSize: 12, color: Colors.amber[900]),
                ),
                SizedBox(height: 4),
                Text(
                  '⚠️ 不执行删除操作，避免误删数据',
                  style: TextStyle(
                      fontSize: 11,
                      color: Colors.red[400],
                      fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
          SizedBox(height: 8),
          ElevatedButton.icon(
            icon: Icon(Icons.play_arrow),
            label: Text('一键跑流程'),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.deepPurple),
            onPressed: () async {
              final apiServer = _apiServerCtrl.text.trim();
              final appId = _appIdCtrl.text.trim();
              if (apiServer.isEmpty || appId.isEmpty) {
                _showSnackBar('请填写 apiServer 和 appId');
                return;
              }

              final sb = StringBuffer();
              sb.writeln('===== 一键测试流程 =====\n');

              // Step 1: 获取文件列表
              sb.writeln('[1/2] 获取录制文件列表...');
              try {
                final result =
                    await Mop.instance.getAppletTraceLogs(apiServer, appId);
                if (result['success'] == true) {
                  final data = result['data'] as Map?;
                  final list = data?['list'] as List? ?? [];
                  setState(() {
                    _fileList = list.cast<String>();
                  });
                  if (_fileList.isEmpty) {
                    sb.writeln('⚠️ 暂无录制文件，流程结束。');
                    sb.writeln('请先打开小程序并触发录制后重试。');
                    _showResult(sb.toString());
                    return;
                  }
                  sb.writeln('✅ 获取成功，共 ${_fileList.length} 个文件\n');
                } else {
                  sb.writeln('❌ 获取失败：${result['retMsg']}\n流程终止');
                  _showResult(sb.toString());
                  return;
                }
              } catch (e) {
                sb.writeln('❌ 获取失败：$e\n流程终止');
                _showResult(sb.toString());
                return;
              }

              // Step 2: 上传第一个文件
              final firstFile = _fileList.first;
              sb.writeln('[2/2] 上传文件: $firstFile...');
              try {
                final result = await Mop.instance
                    .reportAppletTraceLog(apiServer, appId, firstFile);
                if (result['success'] == true) {
                  sb.writeln('✅ 上传成功！');
                } else {
                  sb.writeln('❌ 上传失败：${result['retMsg']}');
                }
              } catch (e) {
                sb.writeln('❌ 上传失败：$e');
              }

              sb.writeln('\n===== 流程结束 =====');
              _showResult(sb.toString());
            },
          ),

          Divider(),
          // ========== 执行结果展示区 ==========
          _buildSectionTitle('执行结果'),
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.grey[200],
              borderRadius: BorderRadius.circular(8),
            ),
            child: SelectableText(
              _resultText.isEmpty ? '暂无结果' : _resultText,
              style: TextStyle(fontSize: 12, fontFamily: 'monospace'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 8),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: Colors.blue,
        ),
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String hintText) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(
        hintText: hintText,
        labelText: hintText,
        border: OutlineInputBorder(),
        contentPadding: EdgeInsets.symmetric(vertical: 10, horizontal: 12),
        isDense: true,
      ),
      style: TextStyle(fontSize: 14),
    );
  }
}
