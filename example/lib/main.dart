// ignore_for_file: prefer_const_constructors

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mop/api.dart';
import 'dart:async';
import 'package:mop/mop.dart';
import 'package:mop_example/test_page.dart';
import 'package:mop_example/new_features_page.dart';
import 'package:mop_example/trace_test_page.dart';

void main() => runApp(MyApp());

const toAppMessageChannel = MethodChannel("com.message.flutter_to_app");
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

class MyApp extends StatefulWidget {
  @override
  _MyAppState createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final _qrcodeCtrl = TextEditingController();
  final _appIdCtrl = TextEditingController();
  final _apiServerCtrl =
      TextEditingController(text: 'https://api.finclip.com');

  @override
  void initState() {
    super.initState();

    Future.delayed(const Duration(seconds: 3), () {
         init();
    });
  }

  @override
  void dispose() {
    _qrcodeCtrl.dispose();
    _appIdCtrl.dispose();
    _apiServerCtrl.dispose();
    super.dispose();
  }

  // Platform messages are asynchronous, so we initialize in an async method.
  Future<void> init() async {

    //多服务器配置
    FinStoreConfig storeConfigA = FinStoreConfig(
      "22LyZEib0gLTQdU3MUauAfJ/xujwNfM6OvvEqQyH4igA",
      "703b9026be3d6bc5",
      "https://api.finclip.com",
      cryptType: "SM",
    );

    FinStoreConfig storeConfigB = FinStoreConfig(
      "22LyZEib0gLTQdU3MUauAfJ/xujwNfM6OvvEqQyH4igA",
      "703b9026be3d6bc5",
      "https://finchat-mop-b.finogeeks.club"
    );

    FinStoreConfig storeConfigC = FinStoreConfig(
      "22LyZEib0gLTQdU3MUauAfJ/xujwNfM6OvvEqQyH4igA",
      "703b9026be3d6bc5",
      "https://staging-private.finogeeks.club",
      cryptType: "SM",
    );

    FinStoreConfig storeConfigD = FinStoreConfig(
      "22LyZEib0gLTQdU3MUauAfJ/xujwNfM6OvvEqQyH4igA",
      "703b9026be3d6bc5",
      "https://www.finclip.com",
      cryptType: "SM",
    );

    List<FinStoreConfig> storeConfigs = [storeConfigA,storeConfigB,storeConfigC,storeConfigD];
    Config config = Config(storeConfigs);
    config.language = LanguageType.English;
    config.baseLoadingViewClass = "LoadingView";
    config.userId = "18607180143";
    config.channel = "finclip";
    config.phone = "1234567890";
    config.appletDebugMode = BOOLState.BOOLStateTrue;
    config.debug = true;
    config.logLevel =  LogLevel.LEVEL_VERBOSE;
    // 根据 AppId配置对应的灰度扩展参数
    // 优先按照 AppId 精准匹配，如果是 null或者没有配置 会取 Other
    // 特殊{}空对象，表示不要任何扩展参数
    config.grayAppletVersionConfigs = {
      "5f72e3559a6a7900019b5baa": {"a": "11", "b": "22"}, //官方小程序 2
      "5facb3a52dcbff00017469bd": {"a": "1", "b": "2"}, // 画图小程序 1
      "Other": {"a": "100", "b": "200"}
    };

    UIConfig uiconfig = UIConfig();
    uiconfig.isHideFavoriteMenu = false;
    uiconfig.isAlwaysShowBackInDefaultNavigationBar = false;
    uiconfig.isClearNavigationBarNavButtonBackground = false;
    uiconfig.isHideFeedbackAndComplaints = true;
    // uiconfig.isHideBackHome = true;
    // uiconfig.isHideForwardMenu = true;
    CapsuleConfig capsuleConfig = CapsuleConfig();
    // capsuleConfig.capsuleBgLightColor = 0x33ff00ee;
    capsuleConfig.capsuleCornerRadius = 16;
    // capsuleConfig.capsuleRightMargin = 25;
    uiconfig.capsuleConfig = capsuleConfig;
    uiconfig.appletText = "applet";
    uiconfig.loadingLayoutCls = "com.finogeeks.mop_example.CustomLoadingPage";
    uiconfig.autoAdaptDarkMode = true;

    // if (Platform.isIOS) {
    //   final res = await Mop.instance.initialize(
    //       '22LyZEib0gLTQdU3MUauATBwgfnTCJjdr7FCnywmAEM=', 'bdfd76cae24d4313',
    //       apiServer: 'https://api.finclip.com',
    //       apiPrefix: '/api/v1/mop',
    //       uiConfig: uiconfig,
    //       finStoreConfigs: storeConfigs);
    //   print(res);
    // } else if (Platform.isAndroid) {
    //   final res = await Mop.instance.initialize(
    //       '22LyZEib0gLTQdU3MUauATBwgfnTCJjdr7FCnywmAEM=', 'bdfd76cae24d4313',
    //       apiServer: 'https://api.finclip.com', apiPrefix: '/api/v1/mop');
    //   print(res);
    // }

    final res = await Mop.instance.initSDK(config, uiConfig: uiconfig);
    print(res);
    Mop.instance.registerAppletHandler(MyAppletHandler());

    // 注册 Trace 录制授权回调（可回溯功能）
    Mop.instance.registerTraceAuthorizationHandler((params) async {
      final appId = params['appId'] as String? ?? '';
      print('========== [Trace] 授权回调被触发 ==========');
      print('[Trace] 时间: ${DateTime.now()}');
      print('[Trace] 完整参数: $params');
      print('[Trace] appId: $appId');

      // 弹框等待用户确认（不使用直接返回的方式）
      final context = navigatorKey.currentContext;
      if (context == null) {
        print('[Trace] context 为空，默认拒绝');
        print('============================================');
        return {'allowed': false};
      }

      final bool? allowed = await showDialog<bool>(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => AlertDialog(
          title: const Text('埋点录制授权'),
          content: Text('是否允许小程序「$appId」进行埋点录制？\n\n开启后小程序将记录您的操作行为用于回放分析。'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('拒绝'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('允许'),
            ),
          ],
        ),
      );

      print('[Trace] 用户选择: ${allowed ?? false}');
      print('============================================');
      return {'allowed': allowed ?? false};
    });

    Mop.instance.registerExtensionApi('getUserProfile', getUserProfile);

    Mop.instance.registerExtensionApi('pushNativePage', pushNativePage);

    if (!mounted) return;
  }

  Future<Map<String, dynamic>> pushNativePage(dynamic params) async {
  print(params);
  Map<String, dynamic> result = {
    "userInfo":{
      "nickName" : "haley",
      "avatarUrl" : "https://www.finclip.com",
      "gender" : 1,
      "country" : "China",
      "province" : "Guangdong",
      "city" : "shenzhen",
    }
  };
  return Future.value(result);
}

  Future<Map<String, dynamic>> getUserProfile(dynamic params) async {
  Map<String, dynamic> result = {
    "userInfo":{
      "nickName" : "haley",
      "avatarUrl" : "https://www.finclip.com",
      "gender" : 1,
      "country" : "China",
      "province" : "Guangdong",
      "city" : "shenzhen",
    }
  };

  return Future.value(result);
}

  Widget _buildAppletItem(
      String appletId, String itemName, VoidCallback tapAction) {
    return GestureDetector(
      onTap: tapAction,
      child: Container(
        padding: EdgeInsets.only(left: 7, right: 7),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.all(Radius.circular(5)),
          gradient: LinearGradient(
            colors: const [Color(0xFF12767e), Color(0xFF0dabb8)],
            stops: const [0.0, 1.0],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Center(
          child: Text(
            itemName,
            style: TextStyle(color: Colors.white),
          ),
        ),
      ),
    );
  }

  Widget _buildAppletWidget(String appletId, String appletName, int index, Map<String, String>? startParams) {
    return Container(
      margin: EdgeInsets.only(left: 20, top: 30, right: 20),
      child: Column(
        children: [
          Text(
            appletName,
            style: TextStyle(
                fontSize: 18, fontWeight: FontWeight.w500, color: Colors.red),
          ),
          SizedBox(
            height: 10,
          ),
          Container(
            height: 100,
            child: GridView.count(
              crossAxisCount: 4,
              childAspectRatio: 2,
              crossAxisSpacing: 10,
              physics: ClampingScrollPhysics(), // 关闭弹性效果
              // physics: NeverScrollableScrollPhysics(),
              children: [
                _buildAppletItem(appletId, "open", () {
                  TranstionStyle style = TranstionStyle.TranstionStyleUp;
                  FCReLaunchMode mode = FCReLaunchMode.PARAMS_EXIST;
                  if (index == 1) {
                    mode = FCReLaunchMode.ONLY_PARAMS_DIFF;
                    style = TranstionStyle.TranstionStylePush;
                  } else if (index == 2) {
                    mode = FCReLaunchMode.ALWAYS;
                  } else if (index == 3) {
                    mode = FCReLaunchMode.NEVER;
                  }
                  
                  RemoteAppletRequest request = RemoteAppletRequest(
                    apiServer: 'https://api.finclip.com', 
                    appletId: appletId, 
                    transitionStyle: style,
                    reLaunchMode: mode,
                    startParams: startParams);
                  Mop.instance.startApplet(request);
                  // Flutter 里面没有多进程，所以很多时候最好是单进程开启小程序。不然很多注册的回调没有反应
                 // Mop.instance.qrcodeOpenApplet('https://staging-private.finogeeks.club/api/v1/mop/runtime/applet/-f-5c1a3cf5d84099f5--',isSingleProcess :true);

                }),
                _buildAppletItem(appletId, "finish", () {
                  Mop.instance.finishRunningApplet(appletId, true);
                }),
                _buildAppletItem(appletId, "remove", () {
                  Mop.instance.removeUsedApplet(appletId);
                }),
                _buildAppletItem(appletId, "finishAll", () {
                  Mop.instance.clearApplets();
                }),
              ],
            ),
          )
        ],
      ),
    );
  }

  // 5e637a18cbfae4000170fa7a
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: navigatorKey,
      home: Scaffold(
        appBar: AppBar(
          title: const Text('凡泰极客小程序 Flutter 插件'),
          actions: <Widget>[
            Builder(
              builder: (context) {
                return IconButton(
                  icon: Icon(Icons.more_horiz),
                  tooltip: 'More',
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => TestPage()),
                    );
                  },
                );
              },
            ),
            Builder(
              builder: (context) {
                return IconButton(
                  icon: Icon(Icons.new_releases),
                  tooltip: 'New Features',
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => NewFeaturesPage()),
                    );
                  },
                );
              },
            ),
            Builder(
              builder: (context) {
                return IconButton(
                  icon: Icon(Icons.fiber_manual_record),
                  tooltip: 'Trace Tests',
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => TraceTestPage()),
                    );
                  },
                );
              },
            ),
          ],
        ),
        body: ListView(
          children: <Widget>[
            // 二维码输入入口（默认单进程）
            Container(
              margin: EdgeInsets.only(left: 20, top: 20, right: 20),
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.green[50],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.green[200]!),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '二维码打开小程序（单进程）',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.green[800],
                    ),
                  ),
                  SizedBox(height: 8),
                  TextField(
                    controller: _apiServerCtrl,
                    decoration: InputDecoration(
                      hintText: '服务器地址',
                      border: OutlineInputBorder(),
                      contentPadding: EdgeInsets.symmetric(
                          vertical: 8, horizontal: 10),
                      isDense: true,
                    ),
                    style: TextStyle(fontSize: 13),
                  ),
                  SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _qrcodeCtrl,
                          decoration: InputDecoration(
                            hintText: '输入二维码 URL',
                            border: OutlineInputBorder(),
                            contentPadding: EdgeInsets.symmetric(
                                vertical: 8, horizontal: 10),
                            isDense: true,
                          ),
                          style: TextStyle(fontSize: 13),
                        ),
                      ),
                      SizedBox(width: 8),
                      ElevatedButton(
                        onPressed: () async {
                          final url = _qrcodeCtrl.text.trim();
                          if (url.isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('请输入二维码 URL')),
                            );
                            return;
                          }
                          try {
                            await Mop.instance.qrcodeOpenApplet(
                              url,
                              isSingleProcess: true,
                            );
                          } catch (e) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('打开失败: $e')),
                            );
                          }
                        },
                        child: Text('打开'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            // 小程序 ID 输入入口（默认单进程）
            Container(
              margin: EdgeInsets.only(left: 20, top: 8, right: 20),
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
                    '小程序 ID 打开（单进程）',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.blue[800],
                    ),
                  ),
                  SizedBox(height: 8),
                  TextField(
                    controller: _apiServerCtrl,
                    decoration: InputDecoration(
                      hintText: '服务器地址',
                      border: OutlineInputBorder(),
                      contentPadding: EdgeInsets.symmetric(
                          vertical: 8, horizontal: 10),
                      isDense: true,
                    ),
                    style: TextStyle(fontSize: 13),
                  ),
                  SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _appIdCtrl,
                          decoration: InputDecoration(
                            hintText: '输入小程序 AppId',
                            border: OutlineInputBorder(),
                            contentPadding: EdgeInsets.symmetric(
                                vertical: 8, horizontal: 10),
                            isDense: true,
                          ),
                          style: TextStyle(fontSize: 13),
                        ),
                      ),
                      SizedBox(width: 8),
                      ElevatedButton(
                        onPressed: () async {
                          final appId = _appIdCtrl.text.trim();
                          if (appId.isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('请输入小程序 AppId')),
                            );
                            return;
                          }
                          final apiServer = _apiServerCtrl.text.trim();
                          try {
                            final request = RemoteAppletRequest(
                              apiServer: apiServer,
                              appletId: appId,
                              isSingleProcess: true,
                            );
                            await Mop.instance.startApplet(request);
                          } catch (e) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('打开失败: $e')),
                            );
                          }
                        },
                        child: Text('打开'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            _buildAppletWidget("5facb3a52dcbff00017469bd", "画图小程序", 0, {'query':'ramdom='+context.hashCode.toString()}),
            _buildAppletWidget("5f72e3559a6a7900019b5baa", "官方小程序", 1, {'query':'key=value'}),
            _buildAppletWidget("5f17f457297b540001e06ebb", "api测试小程序", 2, null),
            _buildAppletWidget("61386f6484dd160001d3e1ab", "测试小程序", 3, {'query':'ramdom='+context.hashCode.toString()}),
            
          ],
        ),
      ),
    );
  }
}

class MyAppletHandler extends AppletHandler {
  @override
  Future<void> appletDidOpen(String appId) async {
    print("appletDidOpen appId:$appId");
  }

  @override
  bool customCapsuleMoreButtonClick(String appId) {
    print("customCapsuleMoreButtonClick---");
    // toAppMessageChannel.invokeMethod("showCustomMoreView", {"appId": appId});
    return false;
  }

  @override
  void forwardApplet(Map<String, dynamic> appletInfo) {
    print("forwardApplet ---");
  }

  @override
  Future<List<CustomMenu>> getCustomMenus(String appId) {
    CustomMenu menu1 = CustomMenu('menu100', 'https://img1.baidu.com/it/u=2878938773,1765835171&fm=253&fmt=auto&app=138&f=JPEG?w=500&h=500', '百度图标', 'common');
    menu1.darkImage = 'https://img95.699pic.com/xsj/14/46/mh.jpg%21/fw/700/watermark/url/L3hzai93YXRlcl9kZXRhaWwyLnBuZw/align/southeast';
    
    CustomMenu menu2 = CustomMenu('menu101', 'minipro_list_collect', '工程图标', 'common');
    menu2.darkImage = 'minipro_list_service';

    List<CustomMenu> customMenus = [
      menu1,
      menu2,
      CustomMenu('ShareDingDing', 'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcSpvugSNLs9R7iopz_noeotAelvgzYj-74iCg&usqp=CAU', '谷歌图标', 'common'),
      // CustomMenu('WXShareAPPFriends', 'https://img1.baidu.com/it/u=2878938773,1765835171&fm=253&fmt=auto&app=138&f=JPEG?w=500&h=500', '微信好朋友', 'common'),
      // CustomMenu('WXShareAPPMoments', 'https://img2.baidu.com/it/u=3113705544,436318069&fm=253&fmt=auto&app=138&f=JPEG?w=500&h=500', '微信朋友圈', 'common'),

      // CustomMenu('WXShareAPPFriends', 'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcSpvugSNLs9R7iopz_noeotAelvgzYj-74iCg&usqp=CAU', '微信好朋友', 'common'),
      // CustomMenu('WXShareAPPMoments', 'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcR7cO4KB4e5-Ugdcq4pIyWunliH7LZRZzguKQ&usqp=CAU', '微信朋友圈', 'common'),
    ];
    return Future.value(customMenus);
  }

  @override
  Future<void> getMobileNumber(Function(dynamic params) callback) {
    // TODO: implement getMobileNumber
    Map<String, dynamic> result = {"phone": '18607180143',"other":'abc123'};
    print('getMobileNumber:' + result.toString());
    callback(result);
    return Future.value(null);
  }

  @override
  Future<Map<String, dynamic>> getUserInfo() {
    // TODO: implement getUserInfo
    Map<String, dynamic> result = {
    "userInfo":{
      "nickName" : "haley",
      "avatarUrl" : "https://www.finclip.com",
      "gender" : 1,
      "country" : "China",
      "province" : "Guangdong",
      "city" : "shenzhen",
    }
  };

  return Future.value(result);
  }

  // @override
  // Future<Map<String, dynamic>> getUserInfo() {
  //   // TODO: implement getUserInfo
  //   throw UnimplementedError();
  // }

  @override
  Future<void> onCustomMenuClick(String appId, String path, String menuId, String appInfo) {
    print('自定义菜单的点击 appId:$appId path: $path menuId:$menuId');
    // TODO: implement onCustomMenuClick
    throw UnimplementedError();
  }

}
