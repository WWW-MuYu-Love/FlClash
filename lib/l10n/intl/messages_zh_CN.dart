// DO NOT EDIT. This is code generated via package:intl/generate_localized.dart
// This is a library that provides messages for a zh_CN locale. All the
// messages from the main program should be duplicated here with the same
// function name.

// Ignore issues from commonly used lints in this file.
// ignore_for_file:unnecessary_brace_in_string_interps, unnecessary_new
// ignore_for_file:prefer_single_quotes,comment_references, directives_ordering
// ignore_for_file:annotate_overrides,prefer_generic_function_type_aliases
// ignore_for_file:unused_import, file_names, avoid_escaping_inner_quotes
// ignore_for_file:unnecessary_string_interpolations, unnecessary_string_escapes

import 'package:intl/intl.dart';
import 'package:intl/message_lookup_by_library.dart';

final messages = new MessageLookup();

typedef String MessageIfAbsent(String messageStr, List<dynamic> args);

class MessageLookup extends MessageLookupByLibrary {
  String get localeName => 'zh_CN';

  static String m0(count) => "已选 ${count}";

  static String m1(name) => "已将 ${name} 添加到本地代理";

  static String m2(name) => "本地代理中已有 ${name}";

  static String m3(count, skipped) => "将添加 ${count} 项，跳过 ${skipped} 项已存在";

  static String m4(detail) => "清除数据失败：${detail}";

  static String m5(count) =>
      "关闭全部 ${count} 条活动连接？正在使用它们的应用会自行重连，进行中的下载或通话可能中断。";

  static String m6(count) => "将筛出 ${count} 条连接";

  static String m7(field) => "当前连接里的${field}";

  static String m8(number) => "第 ${number} 条";

  static String m9(method) => "核心没有返回 ${method} 的结果";

  static String m10(code) =>
      "Windows 拒绝运行 FlClashCore.exe（错误 ${code}）。智能应用控制、AppLocker 等应用控制策略会拦截未签名程序，请在该策略中放行 FlClash 或关闭策略后重试。";

  static String m11(method) => "核心没有响应 ${method}";

  static String m12(method) => "${method} 调用超时";

  static String m13(method) => "核心未连接：${method}";

  static String m14(method) => "无法向核心发送 ${method}";

  static String m15(reason) => "应用与核心的连接已断开：${reason}";

  static String m16(name) =>
      "应用连续两次未能完成启动。为打断崩溃循环，已取消选中配置 ${name}，并跳过本次自动配置，你可以随时重新选中它。";

  static String m17(url) => "是否要通过 ${url} 创建配置？";

  static String m18(count, label) =>
      "${Intl.plural(count, other: '自定义配置不支持子规则，已丢弃 ${label} 条 SUB-RULE 规则')}";

  static String m19(message) => "内核无法解析该代理：${message}";

  static String m20(proxy, target) =>
      "${proxy} 经 ${target} 拨号，而 ${target} 又会回到 ${proxy}，形成环路";

  static String m21(name) => "名称 ${name} 已被其他代理或策略组使用";

  static String m22(path) => "策略组之间存在循环引用：${path}";

  static String m23(name) => "空组兜底只能是代理，${name} 不存在或是策略组";

  static String m24(name, message) => "${name}不是有效的正则：${message}";

  static String m25(name) => "拨号代理 ${name} 不存在";

  static String m26(names) => "以下代理集不存在：${names}";

  static String m27(names) => "以下代理或策略不存在：${names}";

  static String m28(name) => "${name} 是内置策略名，不能在此使用";

  static String m29(count) => "${count} 项存在问题，应用配置可能失败";

  static String m30(count) => "${count} 天前";

  static String m31(count) => "${count} 天前";

  static String m32(label) => "确定删除选中的${label}吗？";

  static String m33(label) => "确定删除当前${label}吗？";

  static String m34(label) => "${label}详情";

  static String m35(name) => "经 ${name} 拨号会绕回使用它的代理，连接已中止";

  static String m36(count) => "将筛出 ${count} 次查询";

  static String m37(field) => "当前查询里的${field}";

  static String m38(initiator) => "${initiator}发起";

  static String m39(label) => "${label}不能为空";

  static String m40(label) => "${label}当前已存在";

  static String m41(reason) => "扩展核心未收到配置：${reason}";

  static String m42(count) => "${count} 项失败，点击查看";

  static String m43(label, message) => "${label}：${message}";

  static String m44(name) => "${name} 已是最新版本";

  static String m45(detail) => "地理数据库更新失败：${detail}";

  static String m46(name) => "${name} 已更新";

  static String m47(count) => "${count} 个";

  static String m48(count) => "${count} 超时";

  static String m49(action) => "已被“${action}”使用，保存后将移到这里";

  static String m50(modifiers) => "至少包含 ${modifiers} 中的一个";

  static String m51(count) => "${count} 小时前";

  static String m52(count) => "${count} 小时前";

  static String m53(encoding) => "无法解码 ${encoding}，显示的是传输时的原始数据。";

  static String m54(count) => "将筛出 ${count} 个请求";

  static String m55(field) => "当前请求里的${field}";

  static String m56(count) => "${count} 个 HTTP 请求";

  static String m57(invalid, total) => "${total} 条中 ${invalid} 条无效";

  static String m58(target) => "${target} 是一个无效的策略";

  static String m59(proxyName) => "${proxyName} 是一个无效的代理";

  static String m60(providerName) => "${providerName} 是一个无效的代理集";

  static String m61(ruleSet) => "${ruleSet} 不是有效的规则集";

  static String m62(subRule) => "${subRule} 是一个无效的SUB_RULE";

  static String m63(count) => "${count} 项";

  static String m64(request) => "最近一次 ${request}";

  static String m65(line, message) => "第 ${line} 行：${message}";

  static String m66(index, count) => "第 ${index} 项，共 ${count} 项";

  static String m67(appName) =>
      "1. 打开 系统设置 > 隐私与安全性\n2. 选择 定位服务\n3. 在右侧列表中找到并勾选 ${appName}\n\n完成设置后，返回应用即可正常使用。感谢您的配合。";

  static String m68(label, max) => "${label}最多${max}个字符";

  static String m69(size) => "已释放 ${size}";

  static String m70(count) => "${count} 分钟前";

  static String m71(count) => "${count} 分钟前";

  static String m72(fileName) =>
      "已将 ${fileName} 保存到“下载”。请在系统设置的“安全 › 加密与凭据 › 安装证书 › CA 证书”中安装。";

  static String m73(command) =>
      "Chrome 和 Firefox 使用自己的证书库，需要 certutil：${command}";

  static String m74(values) => "添加 ${values}";

  static String m75(values) => "在前面添加 ${values}";

  static String m76(values) => "替换为 ${values}";

  static String m77(module) => "已被模块 ${module} 覆盖";

  static String m78(addresses) =>
      "它只为这些客户端解密：${addresses}。开启 TUN 时，本机应用经 TUN 地址连入 FlClash，可能因此不再解密。";

  static String m79(host) =>
      "要把 ${host} 加入主机名列表吗？之后 FlClash 能读取发往它的内容，包括 Cookie 和密码。";

  static String m80(host) => "要把 -${host} 加到主机名列表顶部吗？之后不再解密该主机。";

  static String m81(modules) => "来自模块：${modules}";

  static String m82(size) => "文件大于 ${size} MB";

  static String m83(size) => "解压后超过 ${size} MB，显示压缩数据";

  static String m84(stores) => "尚未加入：${stores}";

  static String m85(requirement) => "模块要求 ${requirement}，本设备不满足，可能无法按预期工作。";

  static String m86(name) => "${name} 的脚本有变化，已关闭";

  static String m87(system) => "为 ${system} 编写，部分行可能不适用于本设备。";

  static String m88(name) => "${name} 的更新带来了你未同意过的脚本或网络改动";

  static String m89(count) =>
      "${Intl.plural(count, other: '${count} 个模块的更新带来了你未同意过的脚本或网络改动')}";

  static String m90(name) => "无法移除旧证书 ${name}，请自行从信任的根证书中移除。";

  static String m91(name) =>
      "旧证书 ${name} 仍在系统信任的证书中。请在 root 管理器中允许 FlClash 使用 root 后重新生成，或在其中移除“FlClash MITM CA”模块并重启。";

  static String m92(name) =>
      "请在系统设置的“安全 › 加密与凭据 › 信任的凭据 › 用户”中移除旧证书 ${name}，再安装新证书。";

  static String m93(name) =>
      "Android 不允许应用移除用户证书。请在“安全 › 加密与凭据 › 信任的凭据 › 用户”中移除 ${name}。";

  static String m94(section) => "不支持 [${section}] 段";

  static String m95(hosts) => "开启后，将不再校验下列主机的服务器证书，冒充这些服务器的连接不会被发现：${hosts}";

  static String m96(stores) => "已安装但未信任：${stores}";

  static String m97(value, port) => "混合端口不能是 ${value}，已恢复为 ${port}";

  static String m98(count) => "${count} 个月前";

  static String m99(count) => "${count} 个月前";

  static String m100(code) => "服务器拒绝访问（HTTP ${code}），链接可能已过期或凭据有误";

  static String m101(code) => "服务器拒绝了请求（HTTP ${code}）";

  static String m102(code) => "该地址下没有内容（HTTP ${code}），请确认链接是否正确";

  static String m103(detail) => "网络请求失败：${detail}";

  static String m104(code) => "服务器出现问题（HTTP ${code}），请稍后再试";

  static String m105(label) => "暂无${label}";

  static String m106(label, min, max) => "${label}必须在 ${min} 到 ${max} 之间";

  static String m107(label) => "${label}必须为数字";

  static String m108(label) => "${label} 必须在 1024 到 49151 之间";

  static String m109(port) => "端口 ${port}";

  static String m110(uid) => "UID ${uid}";

  static String m111(days) => "剩余 ${days} 天";

  static String m112(date, days) => "${date} 到期，剩余 ${days} 天";

  static String m113(time) => "更新于 ${time}";

  static String m114(label, profiles) =>
      "${label} 仍被 ${profiles} 使用，删除后这些配置会异常。确定删除吗？";

  static String m115(count, label) =>
      "${Intl.plural(count, other: '${label} 个代理')}";

  static String m116(name, count) => "${name} 等 ${count} 个代理";

  static String m117(removed) =>
      "以下代理将被删除：${removed}。改了名字的行按新代理处理，自定义配置中对被删除代理的引用会标为缺失。确定应用吗？";

  static String m118(removed, added) =>
      "以下代理将被删除：${removed}。以下代理将新增：${added}。改了名字的行按新代理处理，自定义配置中对被删除代理的引用会标为缺失。确定应用吗？";

  static String m119(label) =>
      "${label} 仍被当前配置的规则、策略组、拨号代理、DNS 或 NTP 引用，删除后这些引用会失效。确定删除吗？";

  static String m120(count, label) =>
      "${Intl.plural(count, other: '${label} 个策略组')}";

  static String m121(count, label) =>
      "${Intl.plural(count, other: '${label} 条规则')}";

  static String m122(appName) => "${appName}（安全模式）";

  static String m123(count) => "${count} 秒";

  static String m124(count) => "${count} 项生效";

  static String m125(count) => "${count} 项异常";

  static String m126(count) => "${count} 项设置";

  static String m127(link) => "无法从 ${link} 中读取代理";

  static String m128(label) => "${label}只能是一项";

  static String m129(path) => "核心写入了数据目录之外的文件：${path}";

  static String m130(value) => "峰值 ${value}";

  static String m131(count) => "${count} 次";

  static String m132(value) => "累计 ${value}";

  static String m133(transport) => "${transport} 请求头";

  static String m134(detail) => "扩展启动失败：${detail}";

  static String m135(detail) => "隧道启动失败：${detail}";

  static String m136(detail) => "隧道未能连接：${detail}";

  static String m137(label) => "${label}必须为URL";

  static String m138(date) => "有效期至 ${date}";

  static String m139(count) => "${count} 年前";

  static String m140(count) => "${count} 年前";

  final messages = _notInlinedMessages(_notInlinedMessages);
  static Map<String, Function> _notInlinedMessages(_) => <String, Function>{
    "about": MessageLookupByLibrary.simpleMessage("关于"),
    "accessControl": MessageLookupByLibrary.simpleMessage("访问控制"),
    "accessControlAllowDesc": MessageLookupByLibrary.simpleMessage(
      "只允许选中应用进入VPN",
    ),
    "accessControlDisabledDesc": MessageLookupByLibrary.simpleMessage(
      "应用访问控制已关闭",
    ),
    "accessControlNotAllowDesc": MessageLookupByLibrary.simpleMessage(
      "选中应用将会被排除在VPN之外",
    ),
    "accessControlSelectedCount": m0,
    "account": MessageLookupByLibrary.simpleMessage("账号"),
    "action": MessageLookupByLibrary.simpleMessage("操作"),
    "actionDelayTest": MessageLookupByLibrary.simpleMessage("测试全部延迟"),
    "actionDirectMode": MessageLookupByLibrary.simpleMessage("直连模式"),
    "actionGlobalMode": MessageLookupByLibrary.simpleMessage("全局模式"),
    "actionMode": MessageLookupByLibrary.simpleMessage("切换模式"),
    "actionProxy": MessageLookupByLibrary.simpleMessage("系统代理"),
    "actionRuleMode": MessageLookupByLibrary.simpleMessage("规则模式"),
    "actionStart": MessageLookupByLibrary.simpleMessage("启动/停止"),
    "actionTun": MessageLookupByLibrary.simpleMessage("虚拟网卡"),
    "actionUpdateProfiles": MessageLookupByLibrary.simpleMessage("更新全部配置"),
    "actionView": MessageLookupByLibrary.simpleMessage("显示/隐藏"),
    "add": MessageLookupByLibrary.simpleMessage("添加"),
    "addCondition": MessageLookupByLibrary.simpleMessage("添加条件"),
    "addCustomProxy": MessageLookupByLibrary.simpleMessage("添加代理"),
    "addFilters": MessageLookupByLibrary.simpleMessage("添加筛选"),
    "addNodes": MessageLookupByLibrary.simpleMessage("添加节点"),
    "addOverrideEntry": MessageLookupByLibrary.simpleMessage("添加覆写项"),
    "addProfile": MessageLookupByLibrary.simpleMessage("添加配置"),
    "addProxyGroup": MessageLookupByLibrary.simpleMessage("添加策略组"),
    "addRule": MessageLookupByLibrary.simpleMessage("添加规则"),
    "addSettingEntry": MessageLookupByLibrary.simpleMessage("添加设置项"),
    "addSsid": MessageLookupByLibrary.simpleMessage("添加SSID"),
    "addToLocalProxies": MessageLookupByLibrary.simpleMessage("添加到本地代理"),
    "addedRules": MessageLookupByLibrary.simpleMessage("附加规则"),
    "addedRulesAfterScript": MessageLookupByLibrary.simpleMessage(
      "在脚本之后插入，排在配置规则前面",
    ),
    "addedToLocalProxies": m1,
    "additionalParameters": MessageLookupByLibrary.simpleMessage("附加参数"),
    "additionalPrefix": MessageLookupByLibrary.simpleMessage("名称前缀"),
    "additionalSuffix": MessageLookupByLibrary.simpleMessage("名称后缀"),
    "address": MessageLookupByLibrary.simpleMessage("地址"),
    "addressTip": MessageLookupByLibrary.simpleMessage("请输入有效的WebDAV地址"),
    "advancedConfig": MessageLookupByLibrary.simpleMessage("进阶配置"),
    "ageEncryptedProfile": MessageLookupByLibrary.simpleMessage("配置已加密"),
    "ageSecretKey": MessageLookupByLibrary.simpleMessage("age 私钥"),
    "ageSecretKeyRequiredTip": MessageLookupByLibrary.simpleMessage(
      "该配置已用 age 加密，需要 age 私钥才能解密",
    ),
    "agree": MessageLookupByLibrary.simpleMessage("同意"),
    "allReferencedProxies": MessageLookupByLibrary.simpleMessage("全部被引用的代理"),
    "allReferencedProxyProviders": MessageLookupByLibrary.simpleMessage(
      "全部被引用的代理集",
    ),
    "allowBypass": MessageLookupByLibrary.simpleMessage("允许应用绕过VPN"),
    "allowLan": MessageLookupByLibrary.simpleMessage("局域网代理"),
    "allowedIps": MessageLookupByLibrary.simpleMessage("允许的 IP"),
    "alreadyInLocalProxies": m2,
    "alwaysFindProcess": MessageLookupByLibrary.simpleMessage("始终查找进程"),
    "answers": MessageLookupByLibrary.simpleMessage("应答"),
    "app": MessageLookupByLibrary.simpleMessage("应用"),
    "appAccessControl": MessageLookupByLibrary.simpleMessage("应用访问控制"),
    "appIconDesign": MessageLookupByLibrary.simpleMessage("应用图标设计"),
    "appProxiesEmpty": MessageLookupByLibrary.simpleMessage("暂无本地代理"),
    "appendSystemDns": MessageLookupByLibrary.simpleMessage("追加系统DNS"),
    "applied": MessageLookupByLibrary.simpleMessage("已应用"),
    "applyNow": MessageLookupByLibrary.simpleMessage("立即应用"),
    "arguments": MessageLookupByLibrary.simpleMessage("参数"),
    "authentication": MessageLookupByLibrary.simpleMessage("认证"),
    "authenticationSystemProxyDesc": MessageLookupByLibrary.simpleMessage(
      "认证启用时，系统代理不生效。",
    ),
    "authorize": MessageLookupByLibrary.simpleMessage("授权"),
    "authorized": MessageLookupByLibrary.simpleMessage("已授权"),
    "auto": MessageLookupByLibrary.simpleMessage("自动"),
    "autoCheckUpdate": MessageLookupByLibrary.simpleMessage("自动检查更新"),
    "autoCloseConnections": MessageLookupByLibrary.simpleMessage("自动关闭连接"),
    "autoInclude": MessageLookupByLibrary.simpleMessage("自动包含"),
    "autoLaunch": MessageLookupByLibrary.simpleMessage("自启动"),
    "autoRun": MessageLookupByLibrary.simpleMessage("自动运行"),
    "autoRunDesc": MessageLookupByLibrary.simpleMessage("自动运行会在打开应用时启动代理。"),
    "autoUpdate": MessageLookupByLibrary.simpleMessage("自动更新"),
    "autoUpdateInterval": MessageLookupByLibrary.simpleMessage("自动更新间隔"),
    "back": MessageLookupByLibrary.simpleMessage("返回"),
    "backgroundBlur": MessageLookupByLibrary.simpleMessage("背景模糊"),
    "backup": MessageLookupByLibrary.simpleMessage("备份"),
    "backupAndRestore": MessageLookupByLibrary.simpleMessage("备份与恢复"),
    "backupFromNewerVersion": MessageLookupByLibrary.simpleMessage(
      "该备份来自更高版本的应用，请先更新应用再恢复",
    ),
    "backupSuccess": MessageLookupByLibrary.simpleMessage("备份成功"),
    "basicInfo": MessageLookupByLibrary.simpleMessage("基础信息"),
    "basicStrategy": MessageLookupByLibrary.simpleMessage("基础策略"),
    "batchImport": MessageLookupByLibrary.simpleMessage("批量导入"),
    "batchLineInputTip": MessageLookupByLibrary.simpleMessage("每行一项"),
    "batchLinkInputTip": MessageLookupByLibrary.simpleMessage("每行一个链接"),
    "batchPreviewTip": m3,
    "batchUrlInputTip": MessageLookupByLibrary.simpleMessage("每行一个URL"),
    "binaryData": MessageLookupByLibrary.simpleMessage("二进制数据"),
    "bind": MessageLookupByLibrary.simpleMessage("绑定"),
    "blacklistMode": MessageLookupByLibrary.simpleMessage("黑名单模式"),
    "blockQuic": MessageLookupByLibrary.simpleMessage("阻止 QUIC"),
    "bodyRewrite": MessageLookupByLibrary.simpleMessage("Body 重写"),
    "brightness": MessageLookupByLibrary.simpleMessage("亮度"),
    "bypassDomain": MessageLookupByLibrary.simpleMessage("排除域名"),
    "bypassDomainDesc": MessageLookupByLibrary.simpleMessage(
      "排除域名仅在系统代理启用时生效。",
    ),
    "bypassLocalWindowsOnly": MessageLookupByLibrary.simpleMessage(
      "仅 Windows：不带点的内网主机名",
    ),
    "bypassPrivateRoute": MessageLookupByLibrary.simpleMessage("绕过私有路由地址"),
    "cache": MessageLookupByLibrary.simpleMessage("缓存"),
    "cacheAlgorithm": MessageLookupByLibrary.simpleMessage("缓存算法"),
    "cacheCorrupt": MessageLookupByLibrary.simpleMessage("缓存已损坏，是否清空？"),
    "cacheMaxSize": MessageLookupByLibrary.simpleMessage("缓存大小"),
    "cameraPermissionDesc": MessageLookupByLibrary.simpleMessage(
      "请在系统设置中允许访问相机以扫描二维码，或从相册选择二维码图片。",
    ),
    "cameraPermissionRequired": MessageLookupByLibrary.simpleMessage("需要相机权限"),
    "cameraUnavailable": MessageLookupByLibrary.simpleMessage("相机不可用"),
    "cancel": MessageLookupByLibrary.simpleMessage("取消"),
    "cancelSelectAll": MessageLookupByLibrary.simpleMessage("取消全选"),
    "cannotSave": MessageLookupByLibrary.simpleMessage("无法保存"),
    "certificate": MessageLookupByLibrary.simpleMessage("证书"),
    "changeProxyFailedTip": MessageLookupByLibrary.simpleMessage(
      "切换代理失败，已恢复上一次的选择",
    ),
    "changelogBreaking": MessageLookupByLibrary.simpleMessage("重大变更"),
    "changelogFeatures": MessageLookupByLibrary.simpleMessage("新功能"),
    "changelogFixes": MessageLookupByLibrary.simpleMessage("问题修复"),
    "changelogPerformance": MessageLookupByLibrary.simpleMessage("性能优化"),
    "changelogReverts": MessageLookupByLibrary.simpleMessage("已回滚"),
    "checkCertificate": MessageLookupByLibrary.simpleMessage("校验 TLS 证书"),
    "checkCertificateDesc": MessageLookupByLibrary.simpleMessage(
      "关闭证书校验后，订阅和备份可能遭中间人攻击。",
    ),
    "checkUpdate": MessageLookupByLibrary.simpleMessage("检查更新"),
    "checkUpdateError": MessageLookupByLibrary.simpleMessage("当前应用已经是最新版了"),
    "cipher": MessageLookupByLibrary.simpleMessage("加密方式"),
    "clearAll": MessageLookupByLibrary.simpleMessage("清除全部"),
    "clearData": MessageLookupByLibrary.simpleMessage("清除数据"),
    "clearDataAndExitTip": MessageLookupByLibrary.simpleMessage(
      "将删除所有配置、设置和本地数据，随后关闭应用。重新打开即可从头开始。",
    ),
    "clearDataFailed": m4,
    "clearDnsCache": MessageLookupByLibrary.simpleMessage("清除DNS缓存"),
    "clearDnsCacheFailed": MessageLookupByLibrary.simpleMessage("清除DNS缓存失败"),
    "clearSearch": MessageLookupByLibrary.simpleMessage("清除搜索"),
    "clientFingerprint": MessageLookupByLibrary.simpleMessage("客户端指纹"),
    "clientSourceAddress": MessageLookupByLibrary.simpleMessage("客户端地址"),
    "clipboardExport": MessageLookupByLibrary.simpleMessage("导出剪贴板"),
    "clipboardImport": MessageLookupByLibrary.simpleMessage("剪贴板导入"),
    "clipboardNoPackageNames": MessageLookupByLibrary.simpleMessage(
      "剪贴板中没有有效的包名",
    ),
    "clipboardWriteFailed": MessageLookupByLibrary.simpleMessage(
      "无法复制到剪贴板，所选内容可能过大",
    ),
    "close": MessageLookupByLibrary.simpleMessage("关闭"),
    "closeActiveConnections": MessageLookupByLibrary.simpleMessage("关闭全部活动连接"),
    "closeActiveConnectionsTip": m5,
    "closeConnection": MessageLookupByLibrary.simpleMessage("关闭连接"),
    "closeConnections": MessageLookupByLibrary.simpleMessage("关闭连接"),
    "closeConnectionsFailedTip": MessageLookupByLibrary.simpleMessage(
      "无法关闭连接，隧道控制器不可达",
    ),
    "closingTime": MessageLookupByLibrary.simpleMessage("关闭时间"),
    "color": MessageLookupByLibrary.simpleMessage("颜色"),
    "colorStyle": MessageLookupByLibrary.simpleMessage("配色风格"),
    "columns": MessageLookupByLibrary.simpleMessage("列数"),
    "compact": MessageLookupByLibrary.simpleMessage("紧凑"),
    "compatible": MessageLookupByLibrary.simpleMessage("兼容模式"),
    "condition": MessageLookupByLibrary.simpleMessage("条件"),
    "conditionContains": MessageLookupByLibrary.simpleMessage("包含"),
    "conditionEquals": MessageLookupByLibrary.simpleMessage("等于"),
    "conditionField": MessageLookupByLibrary.simpleMessage("字段"),
    "conditionNotContains": MessageLookupByLibrary.simpleMessage("不包含"),
    "conditionNotEquals": MessageLookupByLibrary.simpleMessage("不等于"),
    "conditionOr": MessageLookupByLibrary.simpleMessage("或"),
    "conditionRows": MessageLookupByLibrary.simpleMessage("同一行满足其一，各行都要满足"),
    "conditionShows": m6,
    "conditionTip": MessageLookupByLibrary.simpleMessage(
      "同一字段的条件满足其一即可，不同字段的都要满足。搜索框里也能这样写：host:github.com -app:slack",
    ),
    "conditionValuesIn": m7,
    "confirm": MessageLookupByLibrary.simpleMessage("确定"),
    "confirmClearAllData": MessageLookupByLibrary.simpleMessage("确定要清除所有数据？"),
    "confirmDeleteProxyGroup": MessageLookupByLibrary.simpleMessage(
      "确定要删除当前策略组吗？",
    ),
    "confirmExitWindow": MessageLookupByLibrary.simpleMessage("确定要退出当前窗口吗？"),
    "confirmForceCrashCore": MessageLookupByLibrary.simpleMessage("确定要强制崩溃核心？"),
    "congestionControl": MessageLookupByLibrary.simpleMessage("拥塞控制"),
    "congestionController": MessageLookupByLibrary.simpleMessage("TCP 拥塞控制"),
    "congestionControllerDesc": MessageLookupByLibrary.simpleMessage(
      "TCP 拥塞控制仅在 mips 栈生效。",
    ),
    "connected": MessageLookupByLibrary.simpleMessage("已连接"),
    "connecting": MessageLookupByLibrary.simpleMessage("连接中…"),
    "connection": MessageLookupByLibrary.simpleMessage("连接"),
    "connectionClosed": MessageLookupByLibrary.simpleMessage("已关闭"),
    "connectionEndCore": MessageLookupByLibrary.simpleMessage("被核心关闭"),
    "connectionEndFinished": MessageLookupByLibrary.simpleMessage("已结束"),
    "connectionEndLocal": MessageLookupByLibrary.simpleMessage("本地关闭"),
    "connectionEndRemote": MessageLookupByLibrary.simpleMessage("对端关闭"),
    "connectionEndReset": MessageLookupByLibrary.simpleMessage("被重置"),
    "connectionInfo": MessageLookupByLibrary.simpleMessage("信息"),
    "connectionPath": MessageLookupByLibrary.simpleMessage("链路"),
    "connectionRuleGlobal": MessageLookupByLibrary.simpleMessage("全局模式"),
    "connectionRuleIndex": m8,
    "connectionRuleNone": MessageLookupByLibrary.simpleMessage("未经规则"),
    "connectionStats": MessageLookupByLibrary.simpleMessage("连接统计"),
    "connectionStatsDesc": MessageLookupByLibrary.simpleMessage(
      "实时连接、最近请求、DNS查询",
    ),
    "connections": MessageLookupByLibrary.simpleMessage("连接"),
    "connectionsActive": MessageLookupByLibrary.simpleMessage("活动"),
    "connectionsAll": MessageLookupByLibrary.simpleMessage("全部"),
    "connectionsDecrypted": MessageLookupByLibrary.simpleMessage("已解密"),
    "connectionsFailed": MessageLookupByLibrary.simpleMessage("失败"),
    "connectivity": MessageLookupByLibrary.simpleMessage("连通性："),
    "content": MessageLookupByLibrary.simpleMessage("内容"),
    "contentKind": MessageLookupByLibrary.simpleMessage("类型"),
    "contentNotEmpty": MessageLookupByLibrary.simpleMessage("内容不能为空"),
    "controlGlobalAddedRules": MessageLookupByLibrary.simpleMessage("控制全局附加规则"),
    "copy": MessageLookupByLibrary.simpleMessage("复制"),
    "copyAnswers": MessageLookupByLibrary.simpleMessage("复制应答"),
    "copyAsBase64": MessageLookupByLibrary.simpleMessage("复制为 Base64"),
    "copyAsCurl": MessageLookupByLibrary.simpleMessage("复制为 cURL"),
    "copyDestination": MessageLookupByLibrary.simpleMessage("复制目标地址"),
    "copyDomain": MessageLookupByLibrary.simpleMessage("复制域名"),
    "copyEnvVar": MessageLookupByLibrary.simpleMessage("复制环境变量"),
    "copyHost": MessageLookupByLibrary.simpleMessage("复制主机"),
    "copyLink": MessageLookupByLibrary.simpleMessage("复制链接"),
    "copyRequest": MessageLookupByLibrary.simpleMessage("复制请求"),
    "copyResponse": MessageLookupByLibrary.simpleMessage("复制响应"),
    "copyResponseBody": MessageLookupByLibrary.simpleMessage("复制响应体"),
    "copySuccess": MessageLookupByLibrary.simpleMessage("复制成功"),
    "copySummary": MessageLookupByLibrary.simpleMessage("复制摘要"),
    "core": MessageLookupByLibrary.simpleMessage("内核"),
    "coreAnsweredNothing": m9,
    "coreBlockedByPolicyTip": m10,
    "coreBlockedBySmartAppControlTip": MessageLookupByLibrary.simpleMessage(
      "Windows 智能应用控制拦截了未签名的 FlClashCore.exe。请打开 Windows 安全中心 → 应用和浏览器控制 → 智能应用控制设置，选择「关闭」后重新启动 FlClash。智能应用控制关闭后无法再开启，除非重装 Windows。",
    ),
    "coreDidNotAnswer": m11,
    "coreEmptyResult": MessageLookupByLibrary.simpleMessage("核心没有返回结果"),
    "coreLifecycleClosed": MessageLookupByLibrary.simpleMessage("核心已关闭"),
    "coreLifecycleError": MessageLookupByLibrary.simpleMessage("核心生命周期异常"),
    "coreMethodTimedOut": m12,
    "coreNoResponse": MessageLookupByLibrary.simpleMessage("核心没有响应"),
    "coreNotConnected": m13,
    "corePeerPidMismatch": MessageLookupByLibrary.simpleMessage("对端进程不匹配"),
    "coreProcessCleanupFailed": MessageLookupByLibrary.simpleMessage("进程清理失败"),
    "coreProcessExitUnconfirmed": MessageLookupByLibrary.simpleMessage(
      "进程退出未确认",
    ),
    "coreRpcClientClosed": MessageLookupByLibrary.simpleMessage("核心连接已关闭"),
    "coreRunning": MessageLookupByLibrary.simpleMessage("核心运行中"),
    "coreRunningDesc": MessageLookupByLibrary.simpleMessage("应用已连接到核心"),
    "coreSendFailed": m14,
    "coreSessionMismatch": MessageLookupByLibrary.simpleMessage("会话不匹配"),
    "coreSpillOutsideDirectory": MessageLookupByLibrary.simpleMessage(
      "核心写入了数据目录之外的文件",
    ),
    "coreStartFailed": MessageLookupByLibrary.simpleMessage("核心启动失败"),
    "coreStarting": MessageLookupByLibrary.simpleMessage("正在启动核心"),
    "coreStartingDesc": MessageLookupByLibrary.simpleMessage("正在连接核心"),
    "coreStatus": MessageLookupByLibrary.simpleMessage("核心状态"),
    "coreStopFailed": MessageLookupByLibrary.simpleMessage("核心停止失败"),
    "coreStopped": MessageLookupByLibrary.simpleMessage("核心已停止"),
    "coreStoppedDesc": MessageLookupByLibrary.simpleMessage("应用与核心的连接已断开"),
    "coreStoppedWithReason": m15,
    "coreTransportDisconnected": MessageLookupByLibrary.simpleMessage(
      "核心连接已断开",
    ),
    "coreTransportFailed": MessageLookupByLibrary.simpleMessage("核心连接失败"),
    "coreUnavailable": MessageLookupByLibrary.simpleMessage("核心未连接"),
    "coreUnexpectedDisconnect": MessageLookupByLibrary.simpleMessage(
      "核心连接意外断开",
    ),
    "country": MessageLookupByLibrary.simpleMessage("区域"),
    "crashDetected": MessageLookupByLibrary.simpleMessage("检测到崩溃"),
    "crashDetectedTip": m16,
    "crashTest": MessageLookupByLibrary.simpleMessage("崩溃测试"),
    "create": MessageLookupByLibrary.simpleMessage("创建"),
    "createProfileFromUrlTip": m17,
    "creationTime": MessageLookupByLibrary.simpleMessage("创建时间"),
    "currentOutboundDesc": MessageLookupByLibrary.simpleMessage("含启动键，不可移除"),
    "custom": MessageLookupByLibrary.simpleMessage("自定义"),
    "customColor": MessageLookupByLibrary.simpleMessage("自定义颜色"),
    "customExit": MessageLookupByLibrary.simpleMessage("自定义出口"),
    "customImportDroppedSubRules": m18,
    "customIssueCoreRejected": m19,
    "customIssueDialerLoop": m20,
    "customIssueDuplicateName": m21,
    "customIssueEmptyName": MessageLookupByLibrary.simpleMessage("名称为空"),
    "customIssueGroupLoop": m22,
    "customIssueInvalidEmptyFallback": m23,
    "customIssueInvalidFilter": m24,
    "customIssueMissingDialer": m25,
    "customIssueMissingProviders": m26,
    "customIssueMissingProxies": m27,
    "customIssueNoProxySource": MessageLookupByLibrary.simpleMessage(
      "未选择任何代理或代理集，内核会拒绝该策略组",
    ),
    "customIssueReservedName": m28,
    "customIssuesSummary": m29,
    "customProfile": MessageLookupByLibrary.simpleMessage("自定义"),
    "customResources": MessageLookupByLibrary.simpleMessage("自定义"),
    "cut": MessageLookupByLibrary.simpleMessage("剪切"),
    "dark": MessageLookupByLibrary.simpleMessage("深色"),
    "dashboard": MessageLookupByLibrary.simpleMessage("仪表盘"),
    "dashboardAddableSection": MessageLookupByLibrary.simpleMessage("可添加"),
    "databaseWriteFailedTip": MessageLookupByLibrary.simpleMessage(
      "保存更改失败，已回滚",
    ),
    "daysAgo": m30,
    "daysAgoShort": m31,
    "decryptUntrusted": MessageLookupByLibrary.simpleMessage("本机未信任时也解密"),
    "decryption": MessageLookupByLibrary.simpleMessage("解密"),
    "defaultNameserverDesc": MessageLookupByLibrary.simpleMessage(
      "用于解析其他 DNS 服务器的域名，只能填写 IP 地址。",
    ),
    "defaultSelected": MessageLookupByLibrary.simpleMessage("默认选中"),
    "defaultText": MessageLookupByLibrary.simpleMessage("默认"),
    "definitionNotMap": MessageLookupByLibrary.simpleMessage(
      "配置必须是包含 name 和 type 的 YAML 映射",
    ),
    "delay": MessageLookupByLibrary.simpleMessage("延迟"),
    "delayFailed": MessageLookupByLibrary.simpleMessage("失败"),
    "delayTest": MessageLookupByLibrary.simpleMessage("延迟测试"),
    "delayTestTimeout": MessageLookupByLibrary.simpleMessage("延迟测试超时"),
    "delete": MessageLookupByLibrary.simpleMessage("删除"),
    "deleteMultipTip": m32,
    "deleteTip": m33,
    "desc": MessageLookupByLibrary.simpleMessage(
      "基于ClashMeta的多平台代理客户端，简单易用，开源无广告。",
    ),
    "destination": MessageLookupByLibrary.simpleMessage("目标地址"),
    "destinationGeoIP": MessageLookupByLibrary.simpleMessage("目标地理定位"),
    "destinationIPASN": MessageLookupByLibrary.simpleMessage("目标IP ASN"),
    "details": m34,
    "detectionTip": MessageLookupByLibrary.simpleMessage("依赖第三方api，仅供参考"),
    "developerMode": MessageLookupByLibrary.simpleMessage("开发者模式"),
    "developerModeEnableTip": MessageLookupByLibrary.simpleMessage("开发者模式已启用。"),
    "dialerProxy": MessageLookupByLibrary.simpleMessage("拨号代理"),
    "dialerProxyLoopStopped": m35,
    "dialog": MessageLookupByLibrary.simpleMessage("对话框"),
    "direct": MessageLookupByLibrary.simpleMessage("直连"),
    "directNameserverDesc": MessageLookupByLibrary.simpleMessage(
      "用于解析直连连接的域名。",
    ),
    "disableIcmpForwarding": MessageLookupByLibrary.simpleMessage("禁用ICMP转发"),
    "disableIcmpForwardingDesc": MessageLookupByLibrary.simpleMessage(
      "禁用 ICMP 转发后，ping 不再显示真实延迟。",
    ),
    "disableKeepAlive": MessageLookupByLibrary.simpleMessage("禁用 TCP 保持活动"),
    "disableUDP": MessageLookupByLibrary.simpleMessage("禁用UDP"),
    "disabled": MessageLookupByLibrary.simpleMessage("已关闭"),
    "discardChanges": MessageLookupByLibrary.simpleMessage("是否放弃更改？"),
    "disclaimer": MessageLookupByLibrary.simpleMessage("免责声明"),
    "disclaimerAcceptContent": MessageLookupByLibrary.simpleMessage(
      "本声明是对软件性质、风险与责任的说明，不是 GPL-3.0 之外的附加条款，也不限制该协议授予你的运行、复制、修改和分发等任何权利；两者不一致时，以 GPL-3.0 为准。",
    ),
    "disclaimerAcceptTitle": MessageLookupByLibrary.simpleMessage("与开源协议的关系"),
    "disclaimerAcknowledgeLabel": MessageLookupByLibrary.simpleMessage(
      "我已阅读并理解此声明",
    ),
    "disclaimerAcknowledgeTip": MessageLookupByLibrary.simpleMessage(
      "为确认你已知悉，请阅读以下声明并勾选下方选项：",
    ),
    "disclaimerAcknowledgeTitle": MessageLookupByLibrary.simpleMessage("确认声明"),
    "disclaimerChangesContent": MessageLookupByLibrary.simpleMessage(
      "本声明可能随版本更新而修订，以每个版本附带的内容为准。",
    ),
    "disclaimerChangesTitle": MessageLookupByLibrary.simpleMessage("声明变更"),
    "disclaimerDesc": MessageLookupByLibrary.simpleMessage(
      "在使用 FlClash（以下简称“本软件”）前，请仔细阅读并充分理解本声明。点击“同意”表示你已阅读并理解以下内容；如不想继续，可点击“退出”。",
    ),
    "disclaimerLiabilityContent": MessageLookupByLibrary.simpleMessage(
      "在适用法律允许的最大范围内，开发者及所有贡献者均不对因使用或无法使用本软件而产生的任何直接、间接、偶然、特殊、惩罚性或后果性损害承担责任，包括但不限于数据丢失、设备损坏、网络异常、业务中断、利润损失或因此引起的任何法律纠纷，即使已被告知发生此类损害的可能性。",
    ),
    "disclaimerLiabilityTitle": MessageLookupByLibrary.simpleMessage("责任限制"),
    "disclaimerLicenseContent": MessageLookupByLibrary.simpleMessage(
      "本软件以 GPL-3.0 协议开源，你可以依该协议运行、研究、修改和分发本软件；分发本软件或其修改版本时，须同样以 GPL-3.0 协议提供源代码并保留原有的版权声明。\n\n本软件包含的第三方组件（包括 Clash.Meta 内核）分别遵循其各自的开源协议。基于本软件修改或分发的版本所产生的任何问题，与原作者无关。",
    ),
    "disclaimerLicenseTitle": MessageLookupByLibrary.simpleMessage("开源协议"),
    "disclaimerNoServiceStatement": MessageLookupByLibrary.simpleMessage(
      "本软件自身不提供任何代理服务器、节点、订阅、机场或网络接入服务，也不与任何此类服务的提供者存在合作、代理或担保关系。",
    ),
    "disclaimerPrivacyContent": MessageLookupByLibrary.simpleMessage(
      "本软件不会收集或上传你的订阅地址、节点信息、配置内容、访问的网站、连接记录、流量内容和日志，这些数据仅保存在你的设备本地，开发者无法获取。\n\n本软件只会在你使用相应功能时访问外部网络，例如更新订阅时访问你提供的订阅地址、检查更新时访问 GitHub。\n\n本软件在所有平台上均未集成任何数据统计或崩溃上报服务。",
    ),
    "disclaimerPrivacyTitle": MessageLookupByLibrary.simpleMessage("数据收集与隐私"),
    "disclaimerResponsibilityContent": MessageLookupByLibrary.simpleMessage(
      "你应自行确认使用本软件在你所在国家或地区是合法的，并对使用本软件的全部行为及其后果独立承担法律责任。\n\n你导入的订阅、节点与配置由你自行选择和判断，其来源是否合法、内容是否安全、服务是否稳定，均由你与相关提供者自行负责。",
    ),
    "disclaimerResponsibilityTitle": MessageLookupByLibrary.simpleMessage(
      "用户责任",
    ),
    "disclaimerRestateHint": MessageLookupByLibrary.simpleMessage("在此输入上述声明"),
    "disclaimerRestateMismatch": MessageLookupByLibrary.simpleMessage(
      "与声明内容不一致",
    ),
    "disclaimerRestateTip": MessageLookupByLibrary.simpleMessage(
      "为确认你已知悉，请在下方输入框中完整复述以下声明：",
    ),
    "disclaimerRestateTitle": MessageLookupByLibrary.simpleMessage("复述声明"),
    "disclaimerSoftwareContent": MessageLookupByLibrary.simpleMessage(
      "本软件是基于 Clash.Meta（mihomo）内核的开源网络代理客户端，仅提供配置管理、规则分流与流量转发等本地工具功能。",
    ),
    "disclaimerSoftwareTitle": MessageLookupByLibrary.simpleMessage("软件性质"),
    "disclaimerThirdPartyContent": MessageLookupByLibrary.simpleMessage(
      "订阅链接、配置文件、规则集、脚本、外部资源及外部链接均由第三方提供，开发者无法也不会对其合法性、准确性、安全性和可用性进行审查或担保。\n\n因使用第三方内容导致的数据泄露、财产损失、账号封禁或其他任何损失，由你与第三方自行解决，开发者不承担任何责任。",
    ),
    "disclaimerThirdPartyTitle": MessageLookupByLibrary.simpleMessage("第三方内容"),
    "disclaimerUsageContent": MessageLookupByLibrary.simpleMessage(
      "任何人基于本软件开展的商业活动，包括付费分发、捆绑销售或作为商业服务的组成部分，均与本软件的开发者无关，开发者不为其提供背书、支持或担保。\n\n你须自行遵守所在国家或地区的法律法规，因违法使用本软件产生的后果由你自行承担。",
    ),
    "disclaimerUsageTitle": MessageLookupByLibrary.simpleMessage("使用说明"),
    "disclaimerWarrantyContent": MessageLookupByLibrary.simpleMessage(
      "本软件按“现状”和“可用”的原则提供，不附带任何明示或默示的担保，包括但不限于适销性、特定用途适用性、不侵权以及持续可用、无错误、无安全漏洞的担保。\n\n开发者不保证本软件能满足你的需求，也不保证本软件的运行不会中断或不会出现错误。",
    ),
    "disclaimerWarrantyTitle": MessageLookupByLibrary.simpleMessage("无担保声明"),
    "disconnect": MessageLookupByLibrary.simpleMessage("断开"),
    "disconnected": MessageLookupByLibrary.simpleMessage("已断开"),
    "discoverNewVersion": MessageLookupByLibrary.simpleMessage("发现新版本"),
    "dnsBlockedByRule": MessageLookupByLibrary.simpleMessage("被规则拦截"),
    "dnsCacheCleared": MessageLookupByLibrary.simpleMessage("DNS缓存已清除"),
    "dnsConditionShows": m36,
    "dnsConditionTip": MessageLookupByLibrary.simpleMessage(
      "同一字段的条件满足其一即可，不同字段的都要满足。",
    ),
    "dnsConditionValuesIn": m37,
    "dnsFromHosts": MessageLookupByLibrary.simpleMessage("来自 hosts"),
    "dnsHijackDesc": MessageLookupByLibrary.simpleMessage(
      "未添加时劫持所有发往 53 端口的 DNS 请求（any:53）。",
    ),
    "dnsHijackList": MessageLookupByLibrary.simpleMessage("DNS劫持列表"),
    "dnsHijacking": MessageLookupByLibrary.simpleMessage("DNS劫持"),
    "dnsMode": MessageLookupByLibrary.simpleMessage("DNS模式"),
    "dnsNoSuchDomain": MessageLookupByLibrary.simpleMessage("域名不存在"),
    "dnsOverrideDesc": MessageLookupByLibrary.simpleMessage(
      "添加的项覆写 URL 和文件配置的 DNS。",
    ),
    "dnsQueries": MessageLookupByLibrary.simpleMessage("DNS查询"),
    "dnsQueryAskedBy": m38,
    "dnsQueryFields": MessageLookupByLibrary.simpleMessage("查询"),
    "dnsRefused": MessageLookupByLibrary.simpleMessage("上游拒绝了查询"),
    "dnsServerFailure": MessageLookupByLibrary.simpleMessage("上游出错"),
    "dnsTimedOut": MessageLookupByLibrary.simpleMessage("查询超时"),
    "docked": MessageLookupByLibrary.simpleMessage("固定"),
    "domain": MessageLookupByLibrary.simpleMessage("域名"),
    "done": MessageLookupByLibrary.simpleMessage("完成"),
    "download": MessageLookupByLibrary.simpleMessage("下载"),
    "downloadBandwidth": MessageLookupByLibrary.simpleMessage("下行带宽"),
    "downloadingUpdate": MessageLookupByLibrary.simpleMessage("正在下载更新"),
    "duration": MessageLookupByLibrary.simpleMessage("时长"),
    "edit": MessageLookupByLibrary.simpleMessage("编辑"),
    "editCondition": MessageLookupByLibrary.simpleMessage("编辑条件"),
    "editDashboard": MessageLookupByLibrary.simpleMessage("编辑仪表盘"),
    "editGlobalRules": MessageLookupByLibrary.simpleMessage("编辑全局规则"),
    "editProxy": MessageLookupByLibrary.simpleMessage("编辑代理"),
    "editProxyGroup": MessageLookupByLibrary.simpleMessage("编辑策略组"),
    "editRule": MessageLookupByLibrary.simpleMessage("编辑规则"),
    "editSsid": MessageLookupByLibrary.simpleMessage("编辑SSID"),
    "editorUnavailable": MessageLookupByLibrary.simpleMessage("编辑器不可用"),
    "elapsed": MessageLookupByLibrary.simpleMessage("耗时"),
    "emptyFallback": MessageLookupByLibrary.simpleMessage("空组兜底"),
    "emptyTip": m39,
    "en": MessageLookupByLibrary.simpleMessage("英语"),
    "enabled": MessageLookupByLibrary.simpleMessage("已开启"),
    "endpointIndependentNat": MessageLookupByLibrary.simpleMessage("端点无关 NAT"),
    "enforceRoutes": MessageLookupByLibrary.simpleMessage("强制路由"),
    "entries": MessageLookupByLibrary.simpleMessage("个条目"),
    "error": MessageLookupByLibrary.simpleMessage("错误"),
    "errorDetails": MessageLookupByLibrary.simpleMessage("错误详情"),
    "es": MessageLookupByLibrary.simpleMessage("西班牙语"),
    "exclude": MessageLookupByLibrary.simpleMessage("从最近任务中隐藏"),
    "excludeAPNs": MessageLookupByLibrary.simpleMessage("排除 APN"),
    "excludeCellularServices": MessageLookupByLibrary.simpleMessage("排除蜂窝服务"),
    "excludeDeviceCommunication": MessageLookupByLibrary.simpleMessage(
      "排除设备间通信",
    ),
    "excludeDstPort": MessageLookupByLibrary.simpleMessage("排除目标端口"),
    "excludeFilter": MessageLookupByLibrary.simpleMessage("排除筛选"),
    "excludeInterface": MessageLookupByLibrary.simpleMessage("排除网卡"),
    "excludeLocalNetworks": MessageLookupByLibrary.simpleMessage("排除本地网络"),
    "excludeSrcPort": MessageLookupByLibrary.simpleMessage("排除源端口"),
    "excludeSsids": MessageLookupByLibrary.simpleMessage("排除SSIDs"),
    "excludeSsidsDesc": MessageLookupByLibrary.simpleMessage(
      "连接到被排除 SSID 的 Wi-Fi 时，将会自动切换应用运行状态。",
    ),
    "excludeUid": MessageLookupByLibrary.simpleMessage("排除用户 ID"),
    "existsTip": m40,
    "exit": MessageLookupByLibrary.simpleMessage("退出"),
    "exitDefault": MessageLookupByLibrary.simpleMessage("默认"),
    "exitFullScreen": MessageLookupByLibrary.simpleMessage("退出全屏"),
    "exitNodes": MessageLookupByLibrary.simpleMessage("出口节点"),
    "expectedStatus": MessageLookupByLibrary.simpleMessage("预期状态"),
    "expireTime": MessageLookupByLibrary.simpleMessage("到期时间"),
    "exportCertificate": MessageLookupByLibrary.simpleMessage("导出证书"),
    "exportFile": MessageLookupByLibrary.simpleMessage("导出文件"),
    "exportHar": MessageLookupByLibrary.simpleMessage("导出 HAR"),
    "exportLogs": MessageLookupByLibrary.simpleMessage("导出日志"),
    "exportSuccess": MessageLookupByLibrary.simpleMessage("导出成功"),
    "extend": MessageLookupByLibrary.simpleMessage("扩展"),
    "extendScript": MessageLookupByLibrary.simpleMessage("扩展脚本"),
    "extensionConfigFailed": m41,
    "extensionConfigNotReceived": MessageLookupByLibrary.simpleMessage(
      "扩展核心未收到配置",
    ),
    "extensionCore": MessageLookupByLibrary.simpleMessage("扩展内核"),
    "externalController": MessageLookupByLibrary.simpleMessage("外部控制器"),
    "externalControllerDesc": MessageLookupByLibrary.simpleMessage(
      "外部控制器监听 9090 端口。",
    ),
    "externalControllerSecret": MessageLookupByLibrary.simpleMessage("外部控制器密钥"),
    "externalControllerSecretMismatch": MessageLookupByLibrary.simpleMessage(
      "控制器 secret 不同步，重启隧道可重新同步",
    ),
    "externalControllerSyncFailed": MessageLookupByLibrary.simpleMessage(
      "未能同步到隧道，该设置可能未生效",
    ),
    "externalLink": MessageLookupByLibrary.simpleMessage("外部链接"),
    "extraLarge": MessageLookupByLibrary.simpleMessage("超大"),
    "fade": MessageLookupByLibrary.simpleMessage("淡入"),
    "failedCount": m42,
    "failedItem": m43,
    "failureDns": MessageLookupByLibrary.simpleMessage("DNS 解析失败"),
    "failureHandshake": MessageLookupByLibrary.simpleMessage("握手失败"),
    "failureOther": MessageLookupByLibrary.simpleMessage("其他错误"),
    "failureRefused": MessageLookupByLibrary.simpleMessage("连接被拒绝"),
    "failureUnreachable": MessageLookupByLibrary.simpleMessage("不可达"),
    "fakeIpMapping": MessageLookupByLibrary.simpleMessage("fake-ip 映射"),
    "fakeipFilter": MessageLookupByLibrary.simpleMessage("Fake-IP过滤"),
    "fakeipFilterDesc": MessageLookupByLibrary.simpleMessage(
      "这些域名不使用 Fake-IP，返回真实 IP；过滤模式为 whitelist 时则只有它们使用 Fake-IP。",
    ),
    "fakeipFilterMode": MessageLookupByLibrary.simpleMessage("Fake-IP过滤模式"),
    "fakeipRange": MessageLookupByLibrary.simpleMessage("Fake-IP范围"),
    "fakeipRange6": MessageLookupByLibrary.simpleMessage("Fake-IP范围（IPv6）"),
    "fakeipTtl": MessageLookupByLibrary.simpleMessage("Fake-IP TTL"),
    "fallbackDesc": MessageLookupByLibrary.simpleMessage(
      "Nameserver 的结果被 Fallback 过滤判定为污染时，改用这些服务器的结果。",
    ),
    "fallbackFilter": MessageLookupByLibrary.simpleMessage("Fallback过滤"),
    "fallbackFilterDomainDesc": MessageLookupByLibrary.simpleMessage(
      "这些域名直接使用 Fallback 解析。",
    ),
    "fallbackFilterGeositeDesc": MessageLookupByLibrary.simpleMessage(
      "属于这些 GeoSite 分类的域名直接使用 Fallback 解析。",
    ),
    "fallbackFilterIpcidrDesc": MessageLookupByLibrary.simpleMessage(
      "Nameserver 返回这些网段内的 IP 时，改用 Fallback 的结果。",
    ),
    "file": MessageLookupByLibrary.simpleMessage("文件"),
    "fileIsUpdate": MessageLookupByLibrary.simpleMessage("文件有修改，是否保存修改"),
    "filter": MessageLookupByLibrary.simpleMessage("筛选"),
    "filters": MessageLookupByLibrary.simpleMessage("筛选"),
    "findProcessMode": MessageLookupByLibrary.simpleMessage("查找进程"),
    "floating": MessageLookupByLibrary.simpleMessage("悬浮"),
    "followSystem": MessageLookupByLibrary.simpleMessage("跟随系统"),
    "fontFamily": MessageLookupByLibrary.simpleMessage("字体"),
    "fontSize": MessageLookupByLibrary.simpleMessage("大小"),
    "forceDnsMapping": MessageLookupByLibrary.simpleMessage("强制DNS映射"),
    "forceDnsMappingDesc": MessageLookupByLibrary.simpleMessage(
      "强制 DNS 映射对通过 DNS 映射得到域名的连接也进行嗅探。",
    ),
    "forceDomain": MessageLookupByLibrary.simpleMessage("强制嗅探域名"),
    "forceDomainDesc": MessageLookupByLibrary.simpleMessage(
      "强制嗅探域名中的域名同样会被嗅探，其余已有域名的连接不嗅探。",
    ),
    "forceRestartCore": MessageLookupByLibrary.simpleMessage("强制重启"),
    "forceRestartCoreAsk": MessageLookupByLibrary.simpleMessage("强制重启核心？"),
    "forceRestartCoreAskDesc": MessageLookupByLibrary.simpleMessage(
      "进行中的连接会断开",
    ),
    "forceRestartCoreTip": MessageLookupByLibrary.simpleMessage("您确定要强制重启核心吗？"),
    "fr": MessageLookupByLibrary.simpleMessage("法语"),
    "general": MessageLookupByLibrary.simpleMessage("常规"),
    "generalOverrideDesc": MessageLookupByLibrary.simpleMessage(
      "添加的项覆写所有配置的对应设置。",
    ),
    "generateCertificate": MessageLookupByLibrary.simpleMessage("生成证书"),
    "geoResources": MessageLookupByLibrary.simpleMessage("Geo"),
    "geoSkipped": m44,
    "geoUpdateFailed": m45,
    "geoUpdated": m46,
    "geodataLoader": MessageLookupByLibrary.simpleMessage("Geo低内存模式"),
    "global": MessageLookupByLibrary.simpleMessage("全局"),
    "go": MessageLookupByLibrary.simpleMessage("前往"),
    "goDownload": MessageLookupByLibrary.simpleMessage("前往下载"),
    "goToConfigureAddedRules": MessageLookupByLibrary.simpleMessage("前往配置附加规则"),
    "goToConfigureScript": MessageLookupByLibrary.simpleMessage("前往配置脚本"),
    "grid": MessageLookupByLibrary.simpleMessage("网格"),
    "groupBy": MessageLookupByLibrary.simpleMessage("分类"),
    "groupCount": m47,
    "groupCountUnit": MessageLookupByLibrary.simpleMessage("个"),
    "groupTimeoutCount": m48,
    "handshake": MessageLookupByLibrary.simpleMessage("握手"),
    "hasCacheChange": MessageLookupByLibrary.simpleMessage("是否缓存修改"),
    "hashByInUser": MessageLookupByLibrary.simpleMessage("按入站用户哈希"),
    "headerRewrite": MessageLookupByLibrary.simpleMessage("Header 重写"),
    "healthCheck": MessageLookupByLibrary.simpleMessage("健康检查"),
    "helperCorruptTip": MessageLookupByLibrary.simpleMessage(
      "Helper 服务不可用，无法启用 TUN 模式，请重新安装 FlClash。",
    ),
    "hex": MessageLookupByLibrary.simpleMessage("十六进制"),
    "hideFromList": MessageLookupByLibrary.simpleMessage("从列表中隐藏"),
    "hideIp": MessageLookupByLibrary.simpleMessage("隐藏 IP"),
    "hidePassword": MessageLookupByLibrary.simpleMessage("隐藏密码"),
    "hideThisHost": MessageLookupByLibrary.simpleMessage("隐藏此主机"),
    "hideTimeoutProxies": MessageLookupByLibrary.simpleMessage("隐藏超时代理"),
    "hopInterval": MessageLookupByLibrary.simpleMessage("跳跃间隔"),
    "host": MessageLookupByLibrary.simpleMessage("主机"),
    "hostname": MessageLookupByLibrary.simpleMessage("主机名"),
    "hosts": MessageLookupByLibrary.simpleMessage("主机映射"),
    "hotkeyConflictWith": m49,
    "hotkeyDesc": MessageLookupByLibrary.simpleMessage(
      "全局快捷键在窗口隐藏时依然生效，点击操作即可录制组合键。",
    ),
    "hotkeyManagement": MessageLookupByLibrary.simpleMessage("快捷键管理"),
    "hotkeyNeedsModifier": m50,
    "hotkeyNotSet": MessageLookupByLibrary.simpleMessage("未设置"),
    "hotkeyUnavailable": MessageLookupByLibrary.simpleMessage(
      "未能注册，可能已被其他应用占用",
    ),
    "hours": MessageLookupByLibrary.simpleMessage("小时"),
    "hoursAgo": m51,
    "hoursAgoShort": m52,
    "http2": MessageLookupByLibrary.simpleMessage("HTTP/2"),
    "httpAnswerRedirect": MessageLookupByLibrary.simpleMessage("重定向"),
    "httpAnswerReject": MessageLookupByLibrary.simpleMessage("拒绝"),
    "httpAnswerScript": MessageLookupByLibrary.simpleMessage("脚本响应"),
    "httpBodyImage": MessageLookupByLibrary.simpleMessage("图片"),
    "httpBodyNotKept": MessageLookupByLibrary.simpleMessage("内存紧张时未记录这段内容。"),
    "httpBodyProtobufGuess": MessageLookupByLibrary.simpleMessage(
      "按 Protobuf 解析，没有 .proto：只有字段编号，类型是推测的。",
    ),
    "httpBodyText": MessageLookupByLibrary.simpleMessage("文本"),
    "httpBodyTruncated": MessageLookupByLibrary.simpleMessage("只记录了这段内容的开头部分。"),
    "httpBodyUndecoded": m53,
    "httpCapture": MessageLookupByLibrary.simpleMessage("抓包"),
    "httpCaptureDesc": MessageLookupByLibrary.simpleMessage(
      "记录“主机名”中列出的主机的请求，在连接详情中查看。记录只保存在内存中。",
    ),
    "httpCaptureLimit": MessageLookupByLibrary.simpleMessage("最多记录条数"),
    "httpCaptureLimitDesc": MessageLookupByLibrary.simpleMessage(
      "达到此条数后，先丢弃最早的记录。",
    ),
    "httpCaptureMemoryOnly": MessageLookupByLibrary.simpleMessage("仅保存在内存中"),
    "httpCaptureNoHosts": MessageLookupByLibrary.simpleMessage(
      "在“主机名”中添加主机后才会记录。",
    ),
    "httpCaptureOff": MessageLookupByLibrary.simpleMessage("抓包未开启"),
    "httpConditionShows": m54,
    "httpConditionTip": MessageLookupByLibrary.simpleMessage(
      "同一字段的条件满足其一即可，不同字段的都要满足。",
    ),
    "httpConditionValuesIn": m55,
    "httpExportPrivate": MessageLookupByLibrary.simpleMessage(
      "请求里可能有 Cookie、令牌、密码和表单内容，分享前请确认内容和对象。",
    ),
    "httpExportPrivateTitle": MessageLookupByLibrary.simpleMessage("包含隐私信息"),
    "httpReceiving": MessageLookupByLibrary.simpleMessage("接收"),
    "httpRequestCleared": MessageLookupByLibrary.simpleMessage("这条请求的记录已清除"),
    "httpRequestCount": m56,
    "httpRequests": MessageLookupByLibrary.simpleMessage("HTTP 请求"),
    "httpRequestsMissing": MessageLookupByLibrary.simpleMessage(
      "抓包开启前发出或已被清除的请求不在列表中。",
    ),
    "httpRequestsReadFailed": MessageLookupByLibrary.simpleMessage("无法读取请求"),
    "httpRewritten": MessageLookupByLibrary.simpleMessage("已改写"),
    "httpTiming": MessageLookupByLibrary.simpleMessage("耗时"),
    "httpWaiting": MessageLookupByLibrary.simpleMessage("等待响应"),
    "httpsDecryption": MessageLookupByLibrary.simpleMessage("HTTPS 解密"),
    "hue": MessageLookupByLibrary.simpleMessage("色相"),
    "icon": MessageLookupByLibrary.simpleMessage("图标"),
    "iconRecords": MessageLookupByLibrary.simpleMessage("图标记录"),
    "iconSets": MessageLookupByLibrary.simpleMessage("图标集"),
    "iconSetsEmptyTip": MessageLookupByLibrary.simpleMessage(
      "暂无图标集，可在「自定义配置资源 → 图标集」中添加",
    ),
    "iconStyle": MessageLookupByLibrary.simpleMessage("图标样式"),
    "iconStyleFilled": MessageLookupByLibrary.simpleMessage("色块"),
    "iconStyleHidden": MessageLookupByLibrary.simpleMessage("隐藏"),
    "iconStylePlain": MessageLookupByLibrary.simpleMessage("纯图标"),
    "iconUrl": MessageLookupByLibrary.simpleMessage("图标链接"),
    "icons": MessageLookupByLibrary.simpleMessage("卡片"),
    "ignoreBatteryOptimization": MessageLookupByLibrary.simpleMessage("忽略电池优化"),
    "import": MessageLookupByLibrary.simpleMessage("导入"),
    "importConfigInvalid": MessageLookupByLibrary.simpleMessage("此文件不是可导入的配置"),
    "importConfigReplaceTip": MessageLookupByLibrary.simpleMessage(
      "导入会替换此配置现有的策略组、规则和设置",
    ),
    "importFile": MessageLookupByLibrary.simpleMessage("通过文件导入"),
    "importFromLink": MessageLookupByLibrary.simpleMessage("从链接导入"),
    "importUrl": MessageLookupByLibrary.simpleMessage("通过URL导入"),
    "inProgress": MessageLookupByLibrary.simpleMessage("进行中"),
    "inbound": MessageLookupByLibrary.simpleMessage("入站"),
    "includeAllNetworks": MessageLookupByLibrary.simpleMessage("包含所有网络"),
    "includeInterface": MessageLookupByLibrary.simpleMessage("包含网卡"),
    "includeInterfaceDesc": MessageLookupByLibrary.simpleMessage(
      "设置后排除网卡不再生效。",
    ),
    "includeUid": MessageLookupByLibrary.simpleMessage("包含用户 ID"),
    "infiniteTime": MessageLookupByLibrary.simpleMessage("长期有效"),
    "init": MessageLookupByLibrary.simpleMessage("初始化"),
    "initFailed": MessageLookupByLibrary.simpleMessage("启动失败"),
    "initFailedTip": MessageLookupByLibrary.simpleMessage(
      "FlClash 启动时出错，无法继续运行。可以复制错误详情用于反馈；如果问题反复出现，清除数据后通常可以重新启动。",
    ),
    "initiator": MessageLookupByLibrary.simpleMessage("发起方"),
    "initiatorShort": MessageLookupByLibrary.simpleMessage("发起"),
    "inputExitName": MessageLookupByLibrary.simpleMessage("输入出口名称"),
    "inputProxyGroupName": MessageLookupByLibrary.simpleMessage("输入策略组名称"),
    "inputRuleContent": MessageLookupByLibrary.simpleMessage("输入规则内容"),
    "installCertificate": MessageLookupByLibrary.simpleMessage("安装到系统"),
    "installCertificateSuccess": MessageLookupByLibrary.simpleMessage("证书已安装"),
    "installUpdate": MessageLookupByLibrary.simpleMessage("安装更新"),
    "installedAppsPermissionDeniedMessage":
        MessageLookupByLibrary.simpleMessage(
          "读取应用列表权限已被拒绝，无法获取已安装的应用。请前往系统设置手动开启。",
        ),
    "installedAppsPermissionDesc": MessageLookupByLibrary.simpleMessage(
      "当前系统在授权前不会提供已安装的应用列表，授权后即可配置分应用代理。",
    ),
    "installedAppsPermissionRequired": MessageLookupByLibrary.simpleMessage(
      "需要读取应用列表权限",
    ),
    "installedFonts": MessageLookupByLibrary.simpleMessage("已安装字体"),
    "intelligentSelected": MessageLookupByLibrary.simpleMessage("智能选择"),
    "interfaceName": MessageLookupByLibrary.simpleMessage("网卡名称"),
    "interfaceNameMode": MessageLookupByLibrary.simpleMessage("出站网卡"),
    "interfaceNameModeClear": MessageLookupByLibrary.simpleMessage("清空"),
    "interfaceNameModeCustom": MessageLookupByLibrary.simpleMessage("自定义"),
    "interfaceNameModeFollow": MessageLookupByLibrary.simpleMessage("跟随配置"),
    "internet": MessageLookupByLibrary.simpleMessage("互联网"),
    "interval": MessageLookupByLibrary.simpleMessage("间隔"),
    "intranetIP": MessageLookupByLibrary.simpleMessage("内网 IP"),
    "invalidBackupFile": MessageLookupByLibrary.simpleMessage("无效备份文件"),
    "invalidCidrContent": MessageLookupByLibrary.simpleMessage(
      "请输入 CIDR 格式的 IP 段，如 192.168.0.0/16",
    ),
    "invalidDscpContent": MessageLookupByLibrary.simpleMessage(
      "DSCP 标记不能超过 63",
    ),
    "invalidHostContent": MessageLookupByLibrary.simpleMessage("请输入域名或 IP 地址"),
    "invalidIconSet": MessageLookupByLibrary.simpleMessage("不是有效的图标集"),
    "invalidLinkTip": MessageLookupByLibrary.simpleMessage("不是有效的订阅链接或代理分享链接"),
    "invalidListenContent": MessageLookupByLibrary.simpleMessage(
      "请输入地址和端口，如 0.0.0.0:1053",
    ),
    "invalidNetworkContent": MessageLookupByLibrary.simpleMessage(
      "仅支持 tcp 或 udp",
    ),
    "invalidOfCount": m57,
    "invalidPolicy": m58,
    "invalidPortRangeContent": MessageLookupByLibrary.simpleMessage(
      "请输入端口或范围，如 443 或 8000-9000",
    ),
    "invalidProfileQrcode": MessageLookupByLibrary.simpleMessage(
      "该二维码不包含配置文件链接",
    ),
    "invalidProxy": m59,
    "invalidProxyProvider": m60,
    "invalidRangeContent": MessageLookupByLibrary.simpleMessage(
      "请输入数字或范围，如 80 或 8000-9000，多个用 / 分隔",
    ),
    "invalidRuleSet": m61,
    "invalidSubRule": m62,
    "ipAddress": MessageLookupByLibrary.simpleMessage("IP 地址"),
    "ipAsn": MessageLookupByLibrary.simpleMessage("ASN"),
    "ipFlagAbuser": MessageLookupByLibrary.simpleMessage("滥用记录"),
    "ipFlagProxy": MessageLookupByLibrary.simpleMessage("代理"),
    "ipFlagTor": MessageLookupByLibrary.simpleMessage("Tor"),
    "ipFlagVpn": MessageLookupByLibrary.simpleMessage("VPN"),
    "ipFlags": MessageLookupByLibrary.simpleMessage("命中标记"),
    "ipOrganization": MessageLookupByLibrary.simpleMessage("组织"),
    "ipQualityFailed": MessageLookupByLibrary.simpleMessage("类型查询失败"),
    "ipQualityGood": MessageLookupByLibrary.simpleMessage("优"),
    "ipQualityLevel": MessageLookupByLibrary.simpleMessage("等级"),
    "ipQualityNormal": MessageLookupByLibrary.simpleMessage("普通"),
    "ipQualityRetry": MessageLookupByLibrary.simpleMessage("重新查询"),
    "ipQualityRisky": MessageLookupByLibrary.simpleMessage("风险"),
    "ipQualityShort": MessageLookupByLibrary.simpleMessage("质量"),
    "ipQualitySource": MessageLookupByLibrary.simpleMessage("采用来源"),
    "ipQualitySources": MessageLookupByLibrary.simpleMessage("各来源"),
    "ipSourceIpMismatch": MessageLookupByLibrary.simpleMessage("出站 IP 不一致"),
    "ipSourceNoType": MessageLookupByLibrary.simpleMessage("无法判定类型"),
    "ipSourceRateLimited": MessageLookupByLibrary.simpleMessage("限流"),
    "ipType": MessageLookupByLibrary.simpleMessage("类型"),
    "ipTypeBusiness": MessageLookupByLibrary.simpleMessage("商业"),
    "ipTypeHosting": MessageLookupByLibrary.simpleMessage("机房"),
    "ipTypeMobile": MessageLookupByLibrary.simpleMessage("移动网络"),
    "ipTypeResidential": MessageLookupByLibrary.simpleMessage("住宅"),
    "ipTypeUnknown": MessageLookupByLibrary.simpleMessage("类型未知"),
    "ipVersion": MessageLookupByLibrary.simpleMessage("IP 版本"),
    "ipv6Desc": MessageLookupByLibrary.simpleMessage("开启 IPv6 后才会接收 IPv6 流量。"),
    "ipv6Timeout": MessageLookupByLibrary.simpleMessage("IPv6超时（毫秒）"),
    "itemsCount": m63,
    "ja": MessageLookupByLibrary.simpleMessage("日语"),
    "justNow": MessageLookupByLibrary.simpleMessage("刚刚"),
    "keepAliveIdle": MessageLookupByLibrary.simpleMessage("TCP 保持活动空闲时间"),
    "keepAliveIntervalDesc": MessageLookupByLibrary.simpleMessage("TCP保持活动间隔"),
    "key": MessageLookupByLibrary.simpleMessage("键"),
    "ko": MessageLookupByLibrary.simpleMessage("韩语"),
    "label": MessageLookupByLibrary.simpleMessage("标签"),
    "language": MessageLookupByLibrary.simpleMessage("语言"),
    "large": MessageLookupByLibrary.simpleMessage("大"),
    "lastUpdated": MessageLookupByLibrary.simpleMessage("上次更新"),
    "latestHttpRequest": m64,
    "launchInterrupted": MessageLookupByLibrary.simpleMessage("启动未完成"),
    "launchInterruptedTip": MessageLookupByLibrary.simpleMessage(
      "应用上次在启动过程中意外退出。已跳过本次自动配置，你可以手动启动重试。",
    ),
    "layout": MessageLookupByLibrary.simpleMessage("布局"),
    "light": MessageLookupByLibrary.simpleMessage("浅色"),
    "lineIssueTip": m65,
    "lineWrap": MessageLookupByLibrary.simpleMessage("自动换行"),
    "link": MessageLookupByLibrary.simpleMessage("链接"),
    "liquidGlass": MessageLookupByLibrary.simpleMessage("液态玻璃"),
    "list": MessageLookupByLibrary.simpleMessage("列表"),
    "listen": MessageLookupByLibrary.simpleMessage("监听"),
    "listenRoutingMark": MessageLookupByLibrary.simpleMessage("监听路由标记"),
    "listenRoutingMarkDesc": MessageLookupByLibrary.simpleMessage(
      "监听路由标记仅在 Linux 生效。",
    ),
    "liveConnections": MessageLookupByLibrary.simpleMessage("实时连接"),
    "liveStatus": MessageLookupByLibrary.simpleMessage("实时状态"),
    "liveStatusPosition": m66,
    "liveStatusTest": MessageLookupByLibrary.simpleMessage("实时状态卡片测试"),
    "loadBalance": MessageLookupByLibrary.simpleMessage("负载均衡"),
    "loading": MessageLookupByLibrary.simpleMessage("加载中…"),
    "local": MessageLookupByLibrary.simpleMessage("本地"),
    "localImage": MessageLookupByLibrary.simpleMessage("本地图片"),
    "localNetworkDeniedTip": MessageLookupByLibrary.simpleMessage(
      "本地网络权限被拒绝：已改用 gvisor 栈，局域网无法访问。",
    ),
    "localProxies": MessageLookupByLibrary.simpleMessage("本地代理"),
    "locationPermission": MessageLookupByLibrary.simpleMessage("位置权限"),
    "locationPermissionDeniedMessage": MessageLookupByLibrary.simpleMessage(
      "位置权限已被拒绝，无法获取当前 Wi-Fi 名称。请前往系统设置手动开启位置权限。",
    ),
    "locationPermissionDesc": MessageLookupByLibrary.simpleMessage(
      "根据系统要求，获取Wi-Fi名称需要您授予位置权限。Android 上请选择“始终允许”，否则应用在后台时无法获取 Wi-Fi 名称。",
    ),
    "locationPermissionGuide": m67,
    "locationPermissionRequired": MessageLookupByLibrary.simpleMessage(
      "需要位置权限",
    ),
    "log": MessageLookupByLibrary.simpleMessage("日志"),
    "logLevel": MessageLookupByLibrary.simpleMessage("日志等级"),
    "logcat": MessageLookupByLibrary.simpleMessage("日志捕获"),
    "logcatDesc": MessageLookupByLibrary.simpleMessage("关闭日志捕获会隐藏日志入口。"),
    "logs": MessageLookupByLibrary.simpleMessage("日志"),
    "logsAndDiagnostics": MessageLookupByLibrary.simpleMessage("日志与诊断"),
    "logsTest": MessageLookupByLibrary.simpleMessage("日志测试"),
    "loopback": MessageLookupByLibrary.simpleMessage("UWP 回环解锁"),
    "loopbackDevice": MessageLookupByLibrary.simpleMessage("回环 10.7.0.1"),
    "loose": MessageLookupByLibrary.simpleMessage("宽松"),
    "mapLocal": MessageLookupByLibrary.simpleMessage("本地映射"),
    "matchCase": MessageLookupByLibrary.simpleMessage("区分大小写"),
    "matchSourceIp": MessageLookupByLibrary.simpleMessage("匹配来源IP"),
    "matchTarget": MessageLookupByLibrary.simpleMessage("MATCH-TARGET"),
    "matchedRules": MessageLookupByLibrary.simpleMessage("命中的规则"),
    "maxFailedTimes": MessageLookupByLibrary.simpleMessage("最大失败次数"),
    "maxLengthTip": m68,
    "maximize": MessageLookupByLibrary.simpleMessage("最大化"),
    "memoryAppResident": MessageLookupByLibrary.simpleMessage("常驻内存"),
    "memoryAppShared": MessageLookupByLibrary.simpleMessage("应用及共享"),
    "memoryCoreHeapIdle": MessageLookupByLibrary.simpleMessage("堆内存空闲"),
    "memoryCoreHeapInuse": MessageLookupByLibrary.simpleMessage("堆内存使用中"),
    "memoryCoreNotRunning": MessageLookupByLibrary.simpleMessage("内核未运行"),
    "memoryCoreRuntime": MessageLookupByLibrary.simpleMessage("运行时开销"),
    "memoryCoreStack": MessageLookupByLibrary.simpleMessage("协程栈"),
    "memoryEstimateDesc": MessageLookupByLibrary.simpleMessage(
      "基于进程常驻内存估算，可能与系统显示的数值不同。",
    ),
    "memoryEstimateSharedDesc": MessageLookupByLibrary.simpleMessage(
      "内核与应用运行在同一进程，内核部分按运行时统计估算，其余计入应用及共享内存。",
    ),
    "memoryInfo": MessageLookupByLibrary.simpleMessage("内存信息"),
    "memoryInfoDesc": MessageLookupByLibrary.simpleMessage("应用与内核占用的内存"),
    "memoryReleased": MessageLookupByLibrary.simpleMessage("内存已释放"),
    "memoryReleasedSize": m69,
    "messageTest": MessageLookupByLibrary.simpleMessage("消息测试"),
    "messageTestTip": MessageLookupByLibrary.simpleMessage("这是一条消息。"),
    "method": MessageLookupByLibrary.simpleMessage("方法"),
    "minimize": MessageLookupByLibrary.simpleMessage("最小化"),
    "minimizeOnExit": MessageLookupByLibrary.simpleMessage("退出时最小化"),
    "minutes": MessageLookupByLibrary.simpleMessage("分钟"),
    "minutesAgo": m70,
    "minutesAgoShort": m71,
    "mitm": MessageLookupByLibrary.simpleMessage("MITM"),
    "mitmAddLocalFile": MessageLookupByLibrary.simpleMessage("添加本地文件"),
    "mitmAddMapLocalRule": MessageLookupByLibrary.simpleMessage("添加本地映射规则"),
    "mitmAddRejectRule": MessageLookupByLibrary.simpleMessage("添加拒绝规则"),
    "mitmAndroidRootDesc": MessageLookupByLibrary.simpleMessage(
      "未 root 时只解密信任用户证书的应用。",
    ),
    "mitmAttachments": MessageLookupByLibrary.simpleMessage("附件"),
    "mitmAttachmentsDesc": MessageLookupByLibrary.simpleMessage(
      "行内按文件名引用附件，如 script-path=a.js。",
    ),
    "mitmCannotRemove": MessageLookupByLibrary.simpleMessage("无法移除"),
    "mitmCertificateAndroidReadyTip": MessageLookupByLibrary.simpleMessage(
      "只有信任用户证书的应用（多为浏览器）会被解密。",
    ),
    "mitmCertificateExportTip": MessageLookupByLibrary.simpleMessage(
      "导出后在要解密的设备上信任此证书。",
    ),
    "mitmCertificateLinuxTip": MessageLookupByLibrary.simpleMessage(
      "Flatpak 版浏览器需要手动导入导出的证书。",
    ),
    "mitmCertificateRefused": MessageLookupByLibrary.simpleMessage("客户端拒绝了证书"),
    "mitmCertificateSavedTip": m72,
    "mitmCertutilMissing": m73,
    "mitmChangeAppend": m74,
    "mitmChangeInsert": m75,
    "mitmChangeOverridesYours": MessageLookupByLibrary.simpleMessage("会盖过你的设置"),
    "mitmChangeReplace": m76,
    "mitmChangeReplacedBy": m77,
    "mitmClientRefusedCertificate": MessageLookupByLibrary.simpleMessage(
      "客户端拒绝了证书。请安装证书；如果应用固定了证书，请排除此主机。",
    ),
    "mitmClientSourceRisk": m78,
    "mitmClientSourceTunTip": MessageLookupByLibrary.simpleMessage(
      "开启 TUN 时，需包含 TUN 地址才能解密本机应用。",
    ),
    "mitmDecryptHost": MessageLookupByLibrary.simpleMessage("解密此主机"),
    "mitmDecryptHostTip": m79,
    "mitmEnableTip": MessageLookupByLibrary.simpleMessage(
      "开启后，FlClash 能读取发往被解密主机的全部内容，包括 Cookie 和密码。请只为需要改写的主机开启。",
    ),
    "mitmExcludeHost": MessageLookupByLibrary.simpleMessage("排除解密"),
    "mitmExcludeHostTip": m80,
    "mitmExcluded": MessageLookupByLibrary.simpleMessage("排除"),
    "mitmExitModules": m81,
    "mitmFileTooLarge": m82,
    "mitmGrpcOverLimit": m83,
    "mitmHostnameDesc": MessageLookupByLibrary.simpleMessage(
      "以 - 开头表示排除，第一条匹配的生效。",
    ),
    "mitmIgnoredLines": MessageLookupByLibrary.simpleMessage("忽略的行"),
    "mitmInstallSystemCaTip": MessageLookupByLibrary.simpleMessage(
      "检测到 root，证书将以 Magisk、KernelSU 或 APatch 模块“FlClash MITM CA”加入系统信任的根证书。之后本机所有应用都会信任它，持有其私钥的人可以解密本机的 HTTPS 流量。如需撤销，可重新生成证书，或在 root 管理器中移除该模块并重启。若拒绝 root 授权，将改为安装用户证书。",
    ),
    "mitmInstallUserCaTip": MessageLookupByLibrary.simpleMessage(
      "未检测到 root，证书只能安装为用户证书。只有信任用户证书的应用（多为浏览器）会被解密，其他应用访问列出的主机会失败，请不要列出它们的主机。Android 11 起需在系统设置中手动完成安装。",
    ),
    "mitmIosSafariTrustSteps": MessageLookupByLibrary.simpleMessage(
      "已在 Safari 中打开证书下载，点「允许」后前往「设置」顶部的「已下载描述文件」安装，再到「设置 → 通用 → 关于本机 → 证书信任设置」打开完全信任。下载后 8 分钟内不安装会被系统删除。",
    ),
    "mitmIosTrustSteps": MessageLookupByLibrary.simpleMessage(
      "在「文件」中打开证书安装后，前往「设置 → 通用 → 关于本机 → 证书信任设置」启用完全信任。",
    ),
    "mitmMissingStores": m84,
    "mitmModule": MessageLookupByLibrary.simpleMessage("模块"),
    "mitmModuleInvalid": MessageLookupByLibrary.simpleMessage(
      "这不是 Surge 模块、Loon 插件、Quantumult X 片段或 Stash 覆写",
    ),
    "mitmModuleRequirementTip": m85,
    "mitmModuleRiskTitle": MessageLookupByLibrary.simpleMessage("启用此模块？"),
    "mitmModuleRulesDesc": MessageLookupByLibrary.simpleMessage("先于配置自身的规则匹配。"),
    "mitmModuleScriptsChanged": m86,
    "mitmModuleSystemTip": m87,
    "mitmModuleTurnedOffDesc": m88,
    "mitmModuleUnreadableRisk": MessageLookupByLibrary.simpleMessage(
      "无法读取模块文件，不清楚它会改动什么。只在信任其来源时开启。",
    ),
    "mitmModules": MessageLookupByLibrary.simpleMessage("模块"),
    "mitmModulesTurnedOff": MessageLookupByLibrary.simpleMessage("模块已关闭"),
    "mitmModulesTurnedOffDesc": m89,
    "mitmNetworkChanges": MessageLookupByLibrary.simpleMessage("网络设置"),
    "mitmNetworkRisk": MessageLookupByLibrary.simpleMessage("启用时会覆盖下列网络设置。"),
    "mitmNewModule": MessageLookupByLibrary.simpleMessage("新建模块"),
    "mitmOldCertificateLeftTip": m90,
    "mitmOldSystemCertificateLeftTip": m91,
    "mitmRemoveInSettings": MessageLookupByLibrary.simpleMessage("在系统设置中移除"),
    "mitmRemoveIosProfileTip": MessageLookupByLibrary.simpleMessage(
      "旧的描述文件仍在「设置 → VPN 与设备管理」里。请在那里手动移除，重启隧道后，再安装并信任新证书。",
    ),
    "mitmRemoveOldCertificateTip": m92,
    "mitmRemoveSystemCertificateTip": MessageLookupByLibrary.simpleMessage(
      "证书由 root 模块“FlClash MITM CA”加入系统。请在 root 管理器中允许 FlClash 使用 root 后再试，或在其中移除该模块并重启手机。",
    ),
    "mitmRemoveUserCertificateTip": m93,
    "mitmRequestRulesDesc": MessageLookupByLibrary.simpleMessage(
      "URL-REGEX 和 USER-AGENT 规则改作 URL 重写，HTTPS 只对主机名中的主机生效。",
    ),
    "mitmRestartTunnel": MessageLookupByLibrary.simpleMessage("重启隧道"),
    "mitmRestartTunnelTip": MessageLookupByLibrary.simpleMessage(
      "MITM 的改动需重启隧道后生效。",
    ),
    "mitmRootPendingReboot": MessageLookupByLibrary.simpleMessage(
      "证书将在重启手机后生效。",
    ),
    "mitmRootUntilReboot": MessageLookupByLibrary.simpleMessage(
      "未找到可保留证书的 Magisk、KernelSU 或 APatch，重启手机后需要重新安装。",
    ),
    "mitmRoutingRules": MessageLookupByLibrary.simpleMessage("分流规则"),
    "mitmRuleCopiedForStash": MessageLookupByLibrary.simpleMessage(
      "这个模块是 Stash 覆写，规则已复制，请手动添加。",
    ),
    "mitmRunScript": MessageLookupByLibrary.simpleMessage("立即运行"),
    "mitmScriptCron": MessageLookupByLibrary.simpleMessage("定时"),
    "mitmScriptEvent": MessageLookupByLibrary.simpleMessage("事件"),
    "mitmScriptGeneric": MessageLookupByLibrary.simpleMessage("通用"),
    "mitmScriptNoOutput": MessageLookupByLibrary.simpleMessage("脚本已运行完毕，没有输出"),
    "mitmScriptRisk": MessageLookupByLibrary.simpleMessage(
      "它的脚本能读取并修改所匹配主机的流量，包括 Cookie 和令牌，还能自行发送请求。只在信任其来源时开启。开启后，它之后的更新会直接生效。",
    ),
    "mitmScriptRiskTitle": MessageLookupByLibrary.simpleMessage("运行此模块的脚本？"),
    "mitmSkipAppOnly": MessageLookupByLibrary.simpleMessage(
      "这是原 App 独有的功能，FlClash 没有对应项",
    ),
    "mitmSkipConditional": MessageLookupByLibrary.simpleMessage("不支持条件重写"),
    "mitmSkipDeviceRule": MessageLookupByLibrary.simpleMessage(
      "这类规则依赖 FlClash 读不到的设备或网络信息",
    ),
    "mitmSkipDisabled": MessageLookupByLibrary.simpleMessage("已被参数关闭"),
    "mitmSkipEvent": MessageLookupByLibrary.simpleMessage("不支持此事件"),
    "mitmSkipFinalRule": MessageLookupByLibrary.simpleMessage(
      "模块的规则排在最前面，兜底规则会盖住后面的所有规则",
    ),
    "mitmSkipHttpRulePolicy": MessageLookupByLibrary.simpleMessage(
      "URL-REGEX 和 USER-AGENT 规则只能用 REJECT 类策略",
    ),
    "mitmSkipJq": MessageLookupByLibrary.simpleMessage("不支持 jq 重写"),
    "mitmSkipJsonBody": MessageLookupByLibrary.simpleMessage("不支持 JSON 正文重写"),
    "mitmSkipManagedCa": MessageLookupByLibrary.simpleMessage(
      "CA 证书由 FlClash 管理，模块不能更改",
    ),
    "mitmSkipNotDownloaded": MessageLookupByLibrary.simpleMessage("其文件尚未下载"),
    "mitmSkipPolicy": MessageLookupByLibrary.simpleMessage(
      "只支持 DIRECT 和 REJECT 策略",
    ),
    "mitmSkipProxies": MessageLookupByLibrary.simpleMessage("模块不能修改节点和策略组"),
    "mitmSkipRawHeader": MessageLookupByLibrary.simpleMessage(
      "不支持把全部标头作为一段文本改写",
    ),
    "mitmSkipReflect": MessageLookupByLibrary.simpleMessage(
      "FlClash 不能把数据包原路弹回",
    ),
    "mitmSkipRelativeData": MessageLookupByLibrary.simpleMessage(
      "此行引用的文件不是附件，请改用 URL 或添加为附件",
    ),
    "mitmSkipRequirement": MessageLookupByLibrary.simpleMessage(
      "这一行的使用条件在本设备上不满足",
    ),
    "mitmSkipRule": MessageLookupByLibrary.simpleMessage("不支持此规则类型"),
    "mitmSkipScriptType": MessageLookupByLibrary.simpleMessage("不支持此类脚本"),
    "mitmSkipSection": m94,
    "mitmSkipSetting": MessageLookupByLibrary.simpleMessage("不支持此设置"),
    "mitmSkipSkipVerifyAll": MessageLookupByLibrary.simpleMessage(
      "不会对全部主机关闭证书校验",
    ),
    "mitmSkipUnreadable": MessageLookupByLibrary.simpleMessage("无法识别此行"),
    "mitmSkipVerifyRisk": m95,
    "mitmSystemStoreFailed": MessageLookupByLibrary.simpleMessage(
      "无法把证书加入系统信任的根证书",
    ),
    "mitmSystemStoreRemoveFailed": MessageLookupByLibrary.simpleMessage(
      "无法把证书从系统信任的根证书中移除",
    ),
    "mitmTrustChecking": MessageLookupByLibrary.simpleMessage("正在检查…"),
    "mitmTrustNotInstalled": MessageLookupByLibrary.simpleMessage("未安装"),
    "mitmTrustReady": MessageLookupByLibrary.simpleMessage("已信任"),
    "mitmTrustUntrusted": MessageLookupByLibrary.simpleMessage("未完全信任"),
    "mitmUntrustedStores": m96,
    "mixedPort": MessageLookupByLibrary.simpleMessage("混合端口"),
    "mixedPortReset": m97,
    "mode": MessageLookupByLibrary.simpleMessage("模式"),
    "monochromeIcon": MessageLookupByLibrary.simpleMessage("单色图标"),
    "monochromeScheme": MessageLookupByLibrary.simpleMessage("单色"),
    "monthsAgo": m98,
    "monthsAgoShort": m99,
    "more": MessageLookupByLibrary.simpleMessage("更多"),
    "name": MessageLookupByLibrary.simpleMessage("名称"),
    "nameserverDesc": MessageLookupByLibrary.simpleMessage(
      "默认使用的 DNS 服务器，如 223.5.5.5、tls://1.1.1.1、https://dns.google/dns-query。",
    ),
    "nameserverPolicyDesc": MessageLookupByLibrary.simpleMessage(
      "匹配的域名改用此处指定的 DNS 服务器，优先于 Nameserver 和 Fallback。",
    ),
    "navigationBarStyle": MessageLookupByLibrary.simpleMessage("底栏"),
    "network": MessageLookupByLibrary.simpleMessage("网络"),
    "networkAccessDeniedError": m100,
    "networkBadResponseError": m101,
    "networkCancelledError": MessageLookupByLibrary.simpleMessage("请求已取消"),
    "networkConnectionError": MessageLookupByLibrary.simpleMessage(
      "无法连接到服务器，请检查网络连接或代理设置",
    ),
    "networkHostLookupError": MessageLookupByLibrary.simpleMessage(
      "无法解析服务器地址，请确认链接正确且 DNS 可用",
    ),
    "networkName": MessageLookupByLibrary.simpleMessage("网络名称"),
    "networkNotFoundError": m102,
    "networkRateLimitedError": MessageLookupByLibrary.simpleMessage(
      "请求过于频繁（HTTP 429），请稍后再试",
    ),
    "networkRequestFailed": m103,
    "networkSecret": MessageLookupByLibrary.simpleMessage("网络密码"),
    "networkServerError": m104,
    "networkSpeed": MessageLookupByLibrary.simpleMessage("网络速度"),
    "networkTakeover": MessageLookupByLibrary.simpleMessage("网络接管"),
    "networkTimeoutError": MessageLookupByLibrary.simpleMessage(
      "请求超时，请检查网络或代理后重试",
    ),
    "networkTlsError": MessageLookupByLibrary.simpleMessage(
      "安全连接失败，服务器证书可能无效，或连接被拦截",
    ),
    "networkType": MessageLookupByLibrary.simpleMessage("网络类型"),
    "nextMatch": MessageLookupByLibrary.simpleMessage("下一个匹配"),
    "no": MessageLookupByLibrary.simpleMessage("否"),
    "noActiveConnections": MessageLookupByLibrary.simpleMessage("暂无活动连接"),
    "noCachedDnsQueries": MessageLookupByLibrary.simpleMessage("暂无命中缓存的DNS查询"),
    "noData": MessageLookupByLibrary.simpleMessage("暂无数据"),
    "noFailedConnections": MessageLookupByLibrary.simpleMessage("暂无失败的连接"),
    "noFailedDnsQueries": MessageLookupByLibrary.simpleMessage("暂无失败的DNS查询"),
    "noFailedHttpRequests": MessageLookupByLibrary.simpleMessage(
      "暂无失败的 HTTP 请求",
    ),
    "noHttpRequests": MessageLookupByLibrary.simpleMessage("还没有请求"),
    "noHttpRequestsHint": MessageLookupByLibrary.simpleMessage(
      "这条连接已经解密，上面的 HTTP 请求会出现在这里",
    ),
    "noInfo": MessageLookupByLibrary.simpleMessage("暂无信息"),
    "noLongerRemind": MessageLookupByLibrary.simpleMessage("不再提示"),
    "noNetwork": MessageLookupByLibrary.simpleMessage("无网络"),
    "noNetworkApp": MessageLookupByLibrary.simpleMessage("无网络应用"),
    "noResolve": MessageLookupByLibrary.simpleMessage("不解析IP"),
    "noResolveHostname": MessageLookupByLibrary.simpleMessage("不解析主机名"),
    "noRewrittenHttpRequests": MessageLookupByLibrary.simpleMessage(
      "暂无改写过的 HTTP 请求",
    ),
    "noSearchResults": MessageLookupByLibrary.simpleMessage("没有匹配的结果"),
    "nodes": MessageLookupByLibrary.simpleMessage("节点"),
    "nonTextProviderFile": MessageLookupByLibrary.simpleMessage("该外部资源不是文本文件"),
    "none": MessageLookupByLibrary.simpleMessage("无"),
    "notRunning": MessageLookupByLibrary.simpleMessage("未运行"),
    "notSelectedTip": MessageLookupByLibrary.simpleMessage("当前代理组无法选中"),
    "now": MessageLookupByLibrary.simpleMessage("现在"),
    "ntpInterval": MessageLookupByLibrary.simpleMessage("同步间隔（分钟）"),
    "nullProfileDesc": MessageLookupByLibrary.simpleMessage("添加一个配置文件后即可开始使用"),
    "nullTip": m105,
    "numberRangeTip": m106,
    "numberTip": m107,
    "obfs": MessageLookupByLibrary.simpleMessage("混淆"),
    "obfsHost": MessageLookupByLibrary.simpleMessage("混淆主机"),
    "obfsMode": MessageLookupByLibrary.simpleMessage("混淆模式"),
    "obfsParam": MessageLookupByLibrary.simpleMessage("混淆参数"),
    "obfsPassword": MessageLookupByLibrary.simpleMessage("混淆密码"),
    "onDemand": MessageLookupByLibrary.simpleMessage("按需运行"),
    "onlyStatisticsProxy": MessageLookupByLibrary.simpleMessage("仅统计代理流量"),
    "onlyThisApp": MessageLookupByLibrary.simpleMessage("只看此应用"),
    "onlyThisDomain": MessageLookupByLibrary.simpleMessage("只看此域名"),
    "openSettings": MessageLookupByLibrary.simpleMessage("打开设置"),
    "optional": MessageLookupByLibrary.simpleMessage("可选"),
    "options": MessageLookupByLibrary.simpleMessage("选项"),
    "originalUrl": MessageLookupByLibrary.simpleMessage("原 URL"),
    "other": MessageLookupByLibrary.simpleMessage("其他"),
    "otherContributors": MessageLookupByLibrary.simpleMessage("其他贡献者"),
    "outbound": MessageLookupByLibrary.simpleMessage("出站"),
    "outboundExit": MessageLookupByLibrary.simpleMessage("出口"),
    "outboundIp": MessageLookupByLibrary.simpleMessage("出站 IP"),
    "outboundMode": MessageLookupByLibrary.simpleMessage("出站模式"),
    "overrideDestination": MessageLookupByLibrary.simpleMessage("覆盖目标地址"),
    "overrideEntries": MessageLookupByLibrary.simpleMessage("覆写项"),
    "overview": MessageLookupByLibrary.simpleMessage("概览"),
    "owningConnection": MessageLookupByLibrary.simpleMessage("所属连接"),
    "pacMode": MessageLookupByLibrary.simpleMessage("PAC 模式"),
    "pacScript": MessageLookupByLibrary.simpleMessage("PAC 脚本"),
    "parsePureIp": MessageLookupByLibrary.simpleMessage("解析纯IP"),
    "password": MessageLookupByLibrary.simpleMessage("密码"),
    "paste": MessageLookupByLibrary.simpleMessage("粘贴"),
    "peers": MessageLookupByLibrary.simpleMessage("初始节点"),
    "pickFromAlbum": MessageLookupByLibrary.simpleMessage("从相册选择"),
    "pinWindow": MessageLookupByLibrary.simpleMessage("窗口置顶"),
    "pleaseBindWebDAV": MessageLookupByLibrary.simpleMessage("请绑定WebDAV"),
    "pleaseEnterScriptName": MessageLookupByLibrary.simpleMessage("请输入脚本名称"),
    "pleaseUploadValidQrcode": MessageLookupByLibrary.simpleMessage(
      "请上传有效的二维码",
    ),
    "plugin": MessageLookupByLibrary.simpleMessage("插件"),
    "pluginCipher": MessageLookupByLibrary.simpleMessage("插件加密方式"),
    "pluginHost": MessageLookupByLibrary.simpleMessage("插件主机"),
    "pluginMode": MessageLookupByLibrary.simpleMessage("插件模式"),
    "pluginPassword": MessageLookupByLibrary.simpleMessage("插件密码"),
    "pluginPath": MessageLookupByLibrary.simpleMessage("插件路径"),
    "pluginUsername": MessageLookupByLibrary.simpleMessage("插件用户名"),
    "port": MessageLookupByLibrary.simpleMessage("端口"),
    "portConflictTip": MessageLookupByLibrary.simpleMessage("请输入不同的端口"),
    "portHopping": MessageLookupByLibrary.simpleMessage("端口跳跃"),
    "portTip": m108,
    "portValue": m109,
    "ports": MessageLookupByLibrary.simpleMessage("端口"),
    "preSharedKey": MessageLookupByLibrary.simpleMessage("预共享密钥"),
    "preferred": MessageLookupByLibrary.simpleMessage("首选"),
    "prerequisites": MessageLookupByLibrary.simpleMessage("前置条件"),
    "pressKeyboard": MessageLookupByLibrary.simpleMessage("请按下组合键"),
    "preview": MessageLookupByLibrary.simpleMessage("预览"),
    "previousMatch": MessageLookupByLibrary.simpleMessage("上一个匹配"),
    "privateKey": MessageLookupByLibrary.simpleMessage("私钥"),
    "privateKeyPassphrase": MessageLookupByLibrary.simpleMessage("私钥密码"),
    "process": MessageLookupByLibrary.simpleMessage("进程"),
    "processPath": MessageLookupByLibrary.simpleMessage("进程路径"),
    "processUid": m110,
    "profile": MessageLookupByLibrary.simpleMessage("配置"),
    "profileAppliedRestartTip": MessageLookupByLibrary.simpleMessage(
      "配置已应用，点击重启隧道后生效。",
    ),
    "profileAutoUpdateIntervalInvalidValidationDesc":
        MessageLookupByLibrary.simpleMessage("请输入有效间隔时间格式"),
    "profileAutoUpdateIntervalNullValidationDesc":
        MessageLookupByLibrary.simpleMessage("请输入自动更新间隔时间"),
    "profileDaysLeft": m111,
    "profileExpiresIn": m112,
    "profileHasUpdate": MessageLookupByLibrary.simpleMessage(
      "配置文件已经修改，是否关闭自动更新？",
    ),
    "profileNameNullValidationDesc": MessageLookupByLibrary.simpleMessage(
      "请输入配置名称",
    ),
    "profileSettingsDesc": MessageLookupByLibrary.simpleMessage(
      "仅作用于当前配置，未添加的项使用默认值。",
    ),
    "profileTunSettingsDesc": MessageLookupByLibrary.simpleMessage(
      "仅作用于当前配置，优先于网络设置中的覆写项。",
    ),
    "profileUpdatedAt": m113,
    "profileUrlInvalidValidationDesc": MessageLookupByLibrary.simpleMessage(
      "请输入有效配置URL",
    ),
    "profileUrlNullValidationDesc": MessageLookupByLibrary.simpleMessage(
      "请输入配置URL",
    ),
    "profiles": MessageLookupByLibrary.simpleMessage("配置"),
    "profilesSort": MessageLookupByLibrary.simpleMessage("配置排序"),
    "project": MessageLookupByLibrary.simpleMessage("项目"),
    "protocol": MessageLookupByLibrary.simpleMessage("协议"),
    "protocolParam": MessageLookupByLibrary.simpleMessage("协议参数"),
    "protocolVersion": MessageLookupByLibrary.simpleMessage("协议版本"),
    "providerInUse": m114,
    "providerUrlTip": MessageLookupByLibrary.simpleMessage("仅支持远程资源"),
    "providers": MessageLookupByLibrary.simpleMessage("外部资源"),
    "proxies": MessageLookupByLibrary.simpleMessage("代理"),
    "proxiesCount": m115,
    "proxiesProfileLabel": m116,
    "proxiesRemovedTip": m117,
    "proxiesReplacedTip": m118,
    "proxyChains": MessageLookupByLibrary.simpleMessage("代理链"),
    "proxyFolderAll": MessageLookupByLibrary.simpleMessage("全部"),
    "proxyFolderLeafNodes": MessageLookupByLibrary.simpleMessage("节点"),
    "proxyFolderNodes": MessageLookupByLibrary.simpleMessage("节点组"),
    "proxyFolderStrategy": MessageLookupByLibrary.simpleMessage("策略组"),
    "proxyGroup": MessageLookupByLibrary.simpleMessage("策略组"),
    "proxyGroupEmpty": MessageLookupByLibrary.simpleMessage("策略组为空"),
    "proxyGroupInUse": m119,
    "proxyGroupsAfterStart": MessageLookupByLibrary.simpleMessage(
      "启动后在这里显示策略组",
    ),
    "proxyGroupsCount": m120,
    "proxyNode": MessageLookupByLibrary.simpleMessage("节点"),
    "proxyProviders": MessageLookupByLibrary.simpleMessage("代理集"),
    "proxyServerNameserverDesc": MessageLookupByLibrary.simpleMessage(
      "仅用于解析代理服务器的域名。",
    ),
    "proxyServerNameserverPolicyDesc": MessageLookupByLibrary.simpleMessage(
      "匹配的代理服务器域名改用此处指定的 DNS 服务器，优先于 Proxy Server Nameserver。",
    ),
    "proxyType": MessageLookupByLibrary.simpleMessage("代理类型"),
    "pruneCache": MessageLookupByLibrary.simpleMessage("修剪缓存"),
    "publicKey": MessageLookupByLibrary.simpleMessage("公钥"),
    "pureBlack": MessageLookupByLibrary.simpleMessage("纯黑"),
    "pureBlackMode": MessageLookupByLibrary.simpleMessage("纯黑模式"),
    "qrcode": MessageLookupByLibrary.simpleMessage("二维码"),
    "qrcodeDesc": MessageLookupByLibrary.simpleMessage("扫描二维码获取配置文件"),
    "qrcodeTooLongTip": MessageLookupByLibrary.simpleMessage(
      "链接过长，无法生成二维码，请改用“复制链接”。",
    ),
    "quickActions": MessageLookupByLibrary.simpleMessage("快捷操作"),
    "quickEdit": MessageLookupByLibrary.simpleMessage("快速编辑"),
    "recentRequests": MessageLookupByLibrary.simpleMessage("最近请求"),
    "recommendedIcons": MessageLookupByLibrary.simpleMessage("推荐"),
    "recordType": MessageLookupByLibrary.simpleMessage("记录类型"),
    "recvMsgX": MessageLookupByLibrary.simpleMessage("批量接收"),
    "redirPort": MessageLookupByLibrary.simpleMessage("Redir端口"),
    "redo": MessageLookupByLibrary.simpleMessage("重做"),
    "regenerateCertificate": MessageLookupByLibrary.simpleMessage("重新生成证书"),
    "regenerateCertificateTip": MessageLookupByLibrary.simpleMessage(
      "新证书会替换当前证书，FlClash 会尽量把当前证书从本机信任的根证书中移除。信任当前证书的其他设备都需要安装新证书。",
    ),
    "regex": MessageLookupByLibrary.simpleMessage("正则"),
    "regexReplace": MessageLookupByLibrary.simpleMessage("正则替换"),
    "relatedConnections": MessageLookupByLibrary.simpleMessage("相关的连接"),
    "releaseMemory": MessageLookupByLibrary.simpleMessage("释放内存"),
    "releaseMemoryFailed": MessageLookupByLibrary.simpleMessage("释放内存失败"),
    "remote": MessageLookupByLibrary.simpleMessage("远程"),
    "remoteDestination": MessageLookupByLibrary.simpleMessage("远程目标"),
    "remoteDnsResolve": MessageLookupByLibrary.simpleMessage("远程 DNS 解析"),
    "remove": MessageLookupByLibrary.simpleMessage("移除"),
    "removeCertificate": MessageLookupByLibrary.simpleMessage("移除证书"),
    "removeCertificateSuccess": MessageLookupByLibrary.simpleMessage("已移除证书"),
    "rename": MessageLookupByLibrary.simpleMessage("重命名"),
    "replace": MessageLookupByLibrary.simpleMessage("替换"),
    "replaceAll": MessageLookupByLibrary.simpleMessage("全部替换"),
    "request": MessageLookupByLibrary.simpleMessage("请求"),
    "requestBody": MessageLookupByLibrary.simpleMessage("请求体"),
    "requestBodyMock": MessageLookupByLibrary.simpleMessage("请求体替换"),
    "requestBodyReadFailed": MessageLookupByLibrary.simpleMessage("无法读取请求体"),
    "requestHeaders": MessageLookupByLibrary.simpleMessage("请求头"),
    "requestPath": MessageLookupByLibrary.simpleMessage("路径"),
    "requests": MessageLookupByLibrary.simpleMessage("请求"),
    "requestsAndUpdates": MessageLookupByLibrary.simpleMessage("请求与更新"),
    "required": MessageLookupByLibrary.simpleMessage("必填"),
    "reset": MessageLookupByLibrary.simpleMessage("重置"),
    "resetPageChangesTip": MessageLookupByLibrary.simpleMessage(
      "当前页面存在更改，确定重置吗？",
    ),
    "resetTip": MessageLookupByLibrary.simpleMessage("确定要重置吗？"),
    "resourceUpdateInterval": MessageLookupByLibrary.simpleMessage("自动更新间隔"),
    "resourceUpdateIntervalTip": MessageLookupByLibrary.simpleMessage(
      "自动更新间隔必须大于0",
    ),
    "resources": MessageLookupByLibrary.simpleMessage("资源"),
    "respectRules": MessageLookupByLibrary.simpleMessage("遵守规则"),
    "respectRulesDesc": MessageLookupByLibrary.simpleMessage(
      "遵守规则需配置 Proxy Server Nameserver。",
    ),
    "response": MessageLookupByLibrary.simpleMessage("响应"),
    "responseBody": MessageLookupByLibrary.simpleMessage("响应体"),
    "responseBodyReadFailed": MessageLookupByLibrary.simpleMessage("无法读取响应体"),
    "responseCode": MessageLookupByLibrary.simpleMessage("响应码"),
    "responseHeaders": MessageLookupByLibrary.simpleMessage("响应头"),
    "restart": MessageLookupByLibrary.simpleMessage("重启"),
    "restartCore": MessageLookupByLibrary.simpleMessage("重启核心"),
    "restartCoreTip": MessageLookupByLibrary.simpleMessage("您确定要重启核心吗？"),
    "restore": MessageLookupByLibrary.simpleMessage("恢复"),
    "restoreAllData": MessageLookupByLibrary.simpleMessage("恢复所有数据"),
    "restoreOnlyConfig": MessageLookupByLibrary.simpleMessage("仅恢复配置文件"),
    "restoreStrategy": MessageLookupByLibrary.simpleMessage("恢复策略"),
    "restoreStrategyCompatible": MessageLookupByLibrary.simpleMessage("兼容"),
    "restoreStrategyOverride": MessageLookupByLibrary.simpleMessage("覆盖"),
    "restoreSuccess": MessageLookupByLibrary.simpleMessage("恢复成功"),
    "result": MessageLookupByLibrary.simpleMessage("结果"),
    "retry": MessageLookupByLibrary.simpleMessage("重试"),
    "root": MessageLookupByLibrary.simpleMessage("Root"),
    "routeAddress": MessageLookupByLibrary.simpleMessage("路由地址"),
    "routeExcludeAddress": MessageLookupByLibrary.simpleMessage("排除路由地址"),
    "routingMark": MessageLookupByLibrary.simpleMessage("路由标记"),
    "ru": MessageLookupByLibrary.simpleMessage("俄语"),
    "rule": MessageLookupByLibrary.simpleMessage("规则"),
    "ruleActionAndDesc": MessageLookupByLibrary.simpleMessage("逻辑规则 AND"),
    "ruleActionDomainDesc": MessageLookupByLibrary.simpleMessage("匹配完整域名"),
    "ruleActionDomainKeywordDesc": MessageLookupByLibrary.simpleMessage(
      "匹配域名关键字",
    ),
    "ruleActionDomainRegexDesc": MessageLookupByLibrary.simpleMessage(
      "使用域名正则表达式匹配",
    ),
    "ruleActionDomainSuffixDesc": MessageLookupByLibrary.simpleMessage(
      "匹配域名后缀",
    ),
    "ruleActionDomainWildcardDesc": MessageLookupByLibrary.simpleMessage(
      "通配符匹配，仅支持*和?通配符",
    ),
    "ruleActionDscpDesc": MessageLookupByLibrary.simpleMessage(
      "匹配DSCP标记（仅限 tproxy udp 入站）",
    ),
    "ruleActionDstPortDesc": MessageLookupByLibrary.simpleMessage("匹配请求目标端口范围"),
    "ruleActionGeoipDesc": MessageLookupByLibrary.simpleMessage("匹配 IP 所属国家代码"),
    "ruleActionGeositeDesc": MessageLookupByLibrary.simpleMessage(
      "匹配 Geosite 内的域名",
    ),
    "ruleActionInNameDesc": MessageLookupByLibrary.simpleMessage("匹配入站名称"),
    "ruleActionInPortDesc": MessageLookupByLibrary.simpleMessage("匹配入站端口"),
    "ruleActionInTypeDesc": MessageLookupByLibrary.simpleMessage("匹配入站类型"),
    "ruleActionInUserDesc": MessageLookupByLibrary.simpleMessage(
      "匹配入站用户名，支持使用 / 分隔多个用户名",
    ),
    "ruleActionIpAsnDesc": MessageLookupByLibrary.simpleMessage("匹配 IP 所属 ASN"),
    "ruleActionIpCidr6Desc": MessageLookupByLibrary.simpleMessage(
      "匹配 IP 地址范围，IP-CIDR6 只是一个别名",
    ),
    "ruleActionIpCidrDesc": MessageLookupByLibrary.simpleMessage("匹配 IP 地址范围"),
    "ruleActionIpSuffixDesc": MessageLookupByLibrary.simpleMessage(
      "匹配 IP 后缀范围",
    ),
    "ruleActionMatchDesc": MessageLookupByLibrary.simpleMessage("匹配所有请求，无需条件"),
    "ruleActionNetworkDesc": MessageLookupByLibrary.simpleMessage("匹配TCP或者UDP"),
    "ruleActionNotDesc": MessageLookupByLibrary.simpleMessage("逻辑规则 NOT"),
    "ruleActionOrDesc": MessageLookupByLibrary.simpleMessage("逻辑规则 OR"),
    "ruleActionProcessNameDesc": MessageLookupByLibrary.simpleMessage(
      "使用进程匹配，在Android平台可以匹配包名",
    ),
    "ruleActionProcessNameRegexDesc": MessageLookupByLibrary.simpleMessage(
      "使用进程名称正则表达式匹配，在Android平台可以匹配包名",
    ),
    "ruleActionProcessNameWildcardDesc": MessageLookupByLibrary.simpleMessage(
      "使用进程名称通配符匹配，仅支持*和?通配符",
    ),
    "ruleActionProcessPathDesc": MessageLookupByLibrary.simpleMessage(
      "使用完整进程路径匹配",
    ),
    "ruleActionProcessPathRegexDesc": MessageLookupByLibrary.simpleMessage(
      "使用进程路径正则表达式匹配",
    ),
    "ruleActionProcessPathWildcardDesc": MessageLookupByLibrary.simpleMessage(
      "使用进程路径通配符匹配，仅支持*和?通配符",
    ),
    "ruleActionRematchNameDesc": MessageLookupByLibrary.simpleMessage(
      "匹配重匹配名称，多个名称用/分隔",
    ),
    "ruleActionRuleSetDesc": MessageLookupByLibrary.simpleMessage(
      "引用规则集合，需配置rule-providers",
    ),
    "ruleActionSrcGeoipDesc": MessageLookupByLibrary.simpleMessage(
      "匹配来源 IP 所属国家代码",
    ),
    "ruleActionSrcIpAsnDesc": MessageLookupByLibrary.simpleMessage(
      "匹配来源 IP 所属 ASN",
    ),
    "ruleActionSrcIpCidrDesc": MessageLookupByLibrary.simpleMessage(
      "匹配来源 IP 地址范围",
    ),
    "ruleActionSrcIpSuffixDesc": MessageLookupByLibrary.simpleMessage(
      "匹配来源 IP 后缀范围",
    ),
    "ruleActionSrcPortDesc": MessageLookupByLibrary.simpleMessage("匹配请求来源端口范围"),
    "ruleActionSubRuleDesc": MessageLookupByLibrary.simpleMessage(
      "匹配至子规则，需要注意括号的使用",
    ),
    "ruleActionUidDesc": MessageLookupByLibrary.simpleMessage(
      "匹配 Linux USER ID",
    ),
    "ruleEmpty": MessageLookupByLibrary.simpleMessage("规则为空"),
    "ruleListInvalid": MessageLookupByLibrary.simpleMessage(
      "规则必须是 YAML 列表，每项一条规则，例如 - DOMAIN,example.com,DIRECT",
    ),
    "rulePresetBittorrentDirect": MessageLookupByLibrary.simpleMessage(
      "BT 下载直连",
    ),
    "rulePresetBlockDot": MessageLookupByLibrary.simpleMessage(
      "屏蔽 DNS over TLS",
    ),
    "rulePresetBlockLoopback": MessageLookupByLibrary.simpleMessage("防止代理回环"),
    "rulePresetBlockQuic": MessageLookupByLibrary.simpleMessage("屏蔽 QUIC"),
    "rulePresetBlockStun": MessageLookupByLibrary.simpleMessage("屏蔽 STUN"),
    "rulePresetLanDirect": MessageLookupByLibrary.simpleMessage("局域网直连"),
    "rulePresetSystemServicesDirect": MessageLookupByLibrary.simpleMessage(
      "Apple 与 Microsoft 直连",
    ),
    "ruleProviders": MessageLookupByLibrary.simpleMessage("规则集"),
    "ruleSet": MessageLookupByLibrary.simpleMessage("规则集"),
    "ruleSetEmptyTip": MessageLookupByLibrary.simpleMessage("规则集中没有可用的条目"),
    "ruleSetInvalidTip": MessageLookupByLibrary.simpleMessage("无法读取该 mrs 文件"),
    "ruleSetMixedTip": MessageLookupByLibrary.simpleMessage(
      "规则集同时包含域名和 IP 段，无法判断类型",
    ),
    "ruleTarget": MessageLookupByLibrary.simpleMessage("规则目标"),
    "ruleTextInvalid": MessageLookupByLibrary.simpleMessage(
      "规则必须以受支持的类型开头，例如 DOMAIN,example.com,DIRECT",
    ),
    "rules": MessageLookupByLibrary.simpleMessage("规则"),
    "rulesCount": m121,
    "runTime": MessageLookupByLibrary.simpleMessage("运行时长"),
    "running": MessageLookupByLibrary.simpleMessage("运行中"),
    "runtimeConfig": MessageLookupByLibrary.simpleMessage("运行时配置"),
    "safeMode": MessageLookupByLibrary.simpleMessage("安全模式"),
    "safeModeAppTitle": m122,
    "saturation": MessageLookupByLibrary.simpleMessage("饱和度"),
    "save": MessageLookupByLibrary.simpleMessage("保存"),
    "saveChanges": MessageLookupByLibrary.simpleMessage("是否保存更改？"),
    "script": MessageLookupByLibrary.simpleMessage("脚本"),
    "scriptDidNotReturnConfig": MessageLookupByLibrary.simpleMessage(
      "脚本没有返回配置对象",
    ),
    "scriptFailed": MessageLookupByLibrary.simpleMessage("脚本运行失败"),
    "scrollToSelected": MessageLookupByLibrary.simpleMessage("滚动到已选"),
    "search": MessageLookupByLibrary.simpleMessage("搜索"),
    "seconds": MessageLookupByLibrary.simpleMessage("秒"),
    "secondsCount": m123,
    "secretKey": MessageLookupByLibrary.simpleMessage("密钥"),
    "sectionsInEffect": m124,
    "select": MessageLookupByLibrary.simpleMessage("选中"),
    "selectAll": MessageLookupByLibrary.simpleMessage("全选"),
    "selectConnection": MessageLookupByLibrary.simpleMessage("选择一条连接"),
    "selectConnectionHint": MessageLookupByLibrary.simpleMessage(
      "这里会显示它的时间线、HTTP 请求和连接信息",
    ),
    "selectDnsQuery": MessageLookupByLibrary.simpleMessage("选择一次查询"),
    "selectDnsQueryHint": MessageLookupByLibrary.simpleMessage(
      "这里会显示它的应答、上游，以及相关的连接",
    ),
    "selectHttpRequest": MessageLookupByLibrary.simpleMessage("选择一个请求"),
    "selectHttpRequestHint": MessageLookupByLibrary.simpleMessage(
      "这里会显示它的请求、响应和耗时",
    ),
    "selectRuleSet": MessageLookupByLibrary.simpleMessage("请选择规则集"),
    "selectSplitStrategy": MessageLookupByLibrary.simpleMessage("请选择分流策略"),
    "send": MessageLookupByLibrary.simpleMessage("发送"),
    "sendFromPhone": MessageLookupByLibrary.simpleMessage("从手机发送"),
    "sendFromPhoneConfirmTitle": MessageLookupByLibrary.simpleMessage(
      "导入手机发来的链接？",
    ),
    "sendFromPhoneNoNetwork": MessageLookupByLibrary.simpleMessage(
      "这台设备没有连接局域网",
    ),
    "sendFromPhonePageHint": MessageLookupByLibrary.simpleMessage(
      "订阅链接或代理分享链接",
    ),
    "sendFromPhonePageSent": MessageLookupByLibrary.simpleMessage(
      "已发送，请在另一台设备上确认导入。",
    ),
    "sendFromPhonePageTitle": MessageLookupByLibrary.simpleMessage(
      "把链接发送到 FlClash",
    ),
    "sendFromPhonePermissionDenied": MessageLookupByLibrary.simpleMessage(
      "从手机接收链接需要「附近的设备」权限，FlClash 才能访问局域网。请在应用设置中开启。",
    ),
    "sendFromPhoneTip": MessageLookupByLibrary.simpleMessage(
      "用手机相机扫描二维码，在打开的页面里粘贴链接。两台设备需要连在同一个网络。",
    ),
    "sendMsgX": MessageLookupByLibrary.simpleMessage("批量发送"),
    "server": MessageLookupByLibrary.simpleMessage("服务器"),
    "serviceAbnormalCount": m125,
    "serviceAllAvailable": MessageLookupByLibrary.simpleMessage("全部可用"),
    "serviceAvailable": MessageLookupByLibrary.simpleMessage("可用"),
    "serviceBlocked": MessageLookupByLibrary.simpleMessage("已被封禁"),
    "serviceCheckAll": MessageLookupByLibrary.simpleMessage("全部检测"),
    "serviceComingSoon": MessageLookupByLibrary.simpleMessage("即将上线"),
    "serviceDidNotStart": MessageLookupByLibrary.simpleMessage("服务未能启动"),
    "serviceDidNotStop": MessageLookupByLibrary.simpleMessage("服务未能停止"),
    "serviceDisallowedIsp": MessageLookupByLibrary.simpleMessage("不允许的 ISP"),
    "serviceFailed": MessageLookupByLibrary.simpleMessage("检测失败"),
    "serviceManage": MessageLookupByLibrary.simpleMessage("管理服务"),
    "serviceOriginalsOnly": MessageLookupByLibrary.simpleMessage("仅限自制内容"),
    "servicePending": MessageLookupByLibrary.simpleMessage("待检测"),
    "serviceRestricted": MessageLookupByLibrary.simpleMessage("访问受限"),
    "serviceShownOnDashboard": MessageLookupByLibrary.simpleMessage("显示在仪表盘"),
    "serviceStatus": MessageLookupByLibrary.simpleMessage("服务状态"),
    "serviceUnavailable": MessageLookupByLibrary.simpleMessage("不可用"),
    "serviceUnsupportedRegion": MessageLookupByLibrary.simpleMessage("地区不支持"),
    "settingEntries": MessageLookupByLibrary.simpleMessage("设置项"),
    "settings": MessageLookupByLibrary.simpleMessage("设置"),
    "settingsCount": m126,
    "shareLinkUnreadable": m127,
    "shareLinksInvalid": MessageLookupByLibrary.simpleMessage("无法从链接中读取代理"),
    "shareQrcodeTip": MessageLookupByLibrary.simpleMessage(
      "在另一台设备上用 FlClash 扫码即可导入此配置。",
    ),
    "show": MessageLookupByLibrary.simpleMessage("显示"),
    "showEnvBanner": MessageLookupByLibrary.simpleMessage("显示环境水印"),
    "showLess": MessageLookupByLibrary.simpleMessage("收起"),
    "showMore": MessageLookupByLibrary.simpleMessage("展开"),
    "showNotificationStopAction": MessageLookupByLibrary.simpleMessage(
      "通知栏显示停止按钮",
    ),
    "showPassword": MessageLookupByLibrary.simpleMessage("显示密码"),
    "sidebar": MessageLookupByLibrary.simpleMessage("侧边栏"),
    "silentLaunch": MessageLookupByLibrary.simpleMessage("静默启动"),
    "singleImport": MessageLookupByLibrary.simpleMessage("单条导入"),
    "singleShareLinkOnly": MessageLookupByLibrary.simpleMessage(
      "这里只能填写一条链接，多条请在列表的快速编辑中填写",
    ),
    "singleValueTip": m128,
    "size": MessageLookupByLibrary.simpleMessage("尺寸"),
    "skipCertVerify": MessageLookupByLibrary.simpleMessage("跳过证书验证"),
    "skipDomain": MessageLookupByLibrary.simpleMessage("跳过域名"),
    "skipDstAddress": MessageLookupByLibrary.simpleMessage("跳过目标地址"),
    "skipServerCertVerify": MessageLookupByLibrary.simpleMessage("跳过服务器证书验证"),
    "skipSrcAddress": MessageLookupByLibrary.simpleMessage("跳过来源地址"),
    "skipVerifyHostname": MessageLookupByLibrary.simpleMessage("不校验证书的主机"),
    "slide": MessageLookupByLibrary.simpleMessage("滑动"),
    "sliders": MessageLookupByLibrary.simpleMessage("滑块"),
    "sniffProtocols": MessageLookupByLibrary.simpleMessage("协议"),
    "sniffer": MessageLookupByLibrary.simpleMessage("域名嗅探"),
    "socksPort": MessageLookupByLibrary.simpleMessage("Socks端口"),
    "softStyle": MessageLookupByLibrary.simpleMessage("柔和"),
    "sort": MessageLookupByLibrary.simpleMessage("排序"),
    "source": MessageLookupByLibrary.simpleMessage("来源"),
    "sourceIp": MessageLookupByLibrary.simpleMessage("源IP"),
    "specialProxy": MessageLookupByLibrary.simpleMessage("特殊代理"),
    "specialRules": MessageLookupByLibrary.simpleMessage("特殊规则"),
    "spectrum": MessageLookupByLibrary.simpleMessage("光谱"),
    "speed": MessageLookupByLibrary.simpleMessage("速度"),
    "speedStatistics": MessageLookupByLibrary.simpleMessage("网速统计"),
    "spillOutsideDirectory": m129,
    "splitStrategy": MessageLookupByLibrary.simpleMessage("分流策略"),
    "splitStrategyNotEmpty": MessageLookupByLibrary.simpleMessage("分流策略不能为空"),
    "ssidsEmpty": MessageLookupByLibrary.simpleMessage("SSIDs为空"),
    "stackMode": MessageLookupByLibrary.simpleMessage("栈模式"),
    "stackTrace": MessageLookupByLibrary.simpleMessage("堆栈信息"),
    "standard": MessageLookupByLibrary.simpleMessage("标准"),
    "start": MessageLookupByLibrary.simpleMessage("启动"),
    "startFromScratch": MessageLookupByLibrary.simpleMessage("从零开始"),
    "startVpn": MessageLookupByLibrary.simpleMessage("正在启动VPN…"),
    "startupAndBackground": MessageLookupByLibrary.simpleMessage("启动与后台"),
    "status": MessageLookupByLibrary.simpleMessage("状态"),
    "statusCode": MessageLookupByLibrary.simpleMessage("状态码"),
    "statusDesc": MessageLookupByLibrary.simpleMessage("关闭 DNS 后将使用系统 DNS。"),
    "stop": MessageLookupByLibrary.simpleMessage("暂停"),
    "stopDownload": MessageLookupByLibrary.simpleMessage("停止"),
    "stopUpdateDownloadDesc": MessageLookupByLibrary.simpleMessage(
      "已下载的部分会被删除",
    ),
    "stopUpdateDownloadTip": MessageLookupByLibrary.simpleMessage("要停止下载更新吗？"),
    "stopVpn": MessageLookupByLibrary.simpleMessage("正在停止VPN…"),
    "strategy": MessageLookupByLibrary.simpleMessage("策略"),
    "strictRoute": MessageLookupByLibrary.simpleMessage("严格路由"),
    "strictRouteDesc": MessageLookupByLibrary.simpleMessage(
      "关闭 IPv6 时，严格路由会阻断本机的 IPv6 连接。",
    ),
    "style": MessageLookupByLibrary.simpleMessage("风格"),
    "submit": MessageLookupByLibrary.simpleMessage("提交"),
    "subscriptionInfo": MessageLookupByLibrary.simpleMessage("订阅信息"),
    "sudoPasswordTitle": MessageLookupByLibrary.simpleMessage("输入 sudo 密码"),
    "suspended": MessageLookupByLibrary.simpleMessage("挂起中…"),
    "switchProfile": MessageLookupByLibrary.simpleMessage("切换配置"),
    "sync": MessageLookupByLibrary.simpleMessage("同步"),
    "system": MessageLookupByLibrary.simpleMessage("系统"),
    "systemApp": MessageLookupByLibrary.simpleMessage("系统应用"),
    "systemProxy": MessageLookupByLibrary.simpleMessage("系统代理"),
    "tab": MessageLookupByLibrary.simpleMessage("标签页"),
    "tabAnimation": MessageLookupByLibrary.simpleMessage("选项卡动画"),
    "tapIconToRetry": MessageLookupByLibrary.simpleMessage("点击图标重试"),
    "tapToAuthorize": MessageLookupByLibrary.simpleMessage("点击授权"),
    "target": MessageLookupByLibrary.simpleMessage("目标"),
    "tcpConcurrent": MessageLookupByLibrary.simpleMessage("TCP并发"),
    "testInterval": MessageLookupByLibrary.simpleMessage("测试间隔"),
    "testUrl": MessageLookupByLibrary.simpleMessage("测速链接"),
    "testWhenUsed": MessageLookupByLibrary.simpleMessage("使用时测试"),
    "textScale": MessageLookupByLibrary.simpleMessage("文本缩放"),
    "textScalePreview": MessageLookupByLibrary.simpleMessage("应用内的文字将以这个大小显示"),
    "theme": MessageLookupByLibrary.simpleMessage("主题"),
    "themeColor": MessageLookupByLibrary.simpleMessage("主题色彩"),
    "themeMode": MessageLookupByLibrary.simpleMessage("主题模式"),
    "tight": MessageLookupByLibrary.simpleMessage("紧凑"),
    "time": MessageLookupByLibrary.simpleMessage("时间"),
    "timeToFirstByte": MessageLookupByLibrary.simpleMessage("首字节耗时"),
    "timeline": MessageLookupByLibrary.simpleMessage("时间线"),
    "timeout": MessageLookupByLibrary.simpleMessage("超时"),
    "tintedStyle": MessageLookupByLibrary.simpleMessage("氛围"),
    "tip": MessageLookupByLibrary.simpleMessage("提示"),
    "toggle": MessageLookupByLibrary.simpleMessage("切换"),
    "tolerance": MessageLookupByLibrary.simpleMessage("容差"),
    "tools": MessageLookupByLibrary.simpleMessage("工具"),
    "torch": MessageLookupByLibrary.simpleMessage("手电筒"),
    "total": MessageLookupByLibrary.simpleMessage("总计"),
    "totalDownload": MessageLookupByLibrary.simpleMessage("下载总量"),
    "totalTraffic": MessageLookupByLibrary.simpleMessage("总流量"),
    "totalUpload": MessageLookupByLibrary.simpleMessage("上传总量"),
    "tproxyPort": MessageLookupByLibrary.simpleMessage("Tproxy端口"),
    "traffic": MessageLookupByLibrary.simpleMessage("流量"),
    "trafficPeak": m130,
    "trafficStatistics": MessageLookupByLibrary.simpleMessage("流量统计"),
    "trafficStatisticsClear": MessageLookupByLibrary.simpleMessage("清除统计数据"),
    "trafficStatisticsClearConfirm": MessageLookupByLibrary.simpleMessage(
      "清除后，过去 90 天的流量记录和累计运行时间将被删除，且无法恢复。",
    ),
    "trafficStatisticsDay": MessageLookupByLibrary.simpleMessage("日"),
    "trafficStatisticsDesc": MessageLookupByLibrary.simpleMessage(
      "按日、周、月查看规则、域名和节点的流量",
    ),
    "trafficStatisticsHits": m131,
    "trafficStatisticsMonth": MessageLookupByLibrary.simpleMessage("月"),
    "trafficStatisticsNext": MessageLookupByLibrary.simpleMessage("下一个"),
    "trafficStatisticsNoData": MessageLookupByLibrary.simpleMessage(
      "还没有记录到流量。保持隧道开启，等一些连接结束后再来看。",
    ),
    "trafficStatisticsOverview": MessageLookupByLibrary.simpleMessage("流量概括"),
    "trafficStatisticsPrevious": MessageLookupByLibrary.simpleMessage("上一个"),
    "trafficStatisticsProxy": MessageLookupByLibrary.simpleMessage("代理"),
    "trafficStatisticsRankings": MessageLookupByLibrary.simpleMessage("流量排行"),
    "trafficStatisticsRefresh": MessageLookupByLibrary.simpleMessage("刷新"),
    "trafficStatisticsRuleHits": MessageLookupByLibrary.simpleMessage("规则命中"),
    "trafficStatisticsToday": MessageLookupByLibrary.simpleMessage("今天"),
    "trafficStatisticsTrend": MessageLookupByLibrary.simpleMessage("流量趋势"),
    "trafficStatisticsUptime": MessageLookupByLibrary.simpleMessage("累计运行"),
    "trafficStatisticsWeek": MessageLookupByLibrary.simpleMessage("周"),
    "trafficTotal": m132,
    "trafficUsage": MessageLookupByLibrary.simpleMessage("流量统计"),
    "transport": MessageLookupByLibrary.simpleMessage("传输协议"),
    "transportHeaders": m133,
    "trustCertificate": MessageLookupByLibrary.simpleMessage("信任证书"),
    "tun": MessageLookupByLibrary.simpleMessage("虚拟网卡"),
    "tunAuthorizationFailed": MessageLookupByLibrary.simpleMessage(
      "虚拟网卡授权失败，已关闭。",
    ),
    "tunDesc": MessageLookupByLibrary.simpleMessage("虚拟网卡仅在管理员模式生效。"),
    "tunOverrideDesc": MessageLookupByLibrary.simpleMessage(
      "添加的项覆写所有配置的设置，自定义配置自己的项优先。",
    ),
    "tunnelStartConfigDisabled": MessageLookupByLibrary.simpleMessage(
      "VPN 配置未开启，请在“设置”中允许 FlClash 的 VPN",
    ),
    "tunnelStartConfigInvalid": MessageLookupByLibrary.simpleMessage(
      "VPN 配置无效或已过期，请重新开启 VPN",
    ),
    "tunnelStartExtensionFailed": m134,
    "tunnelStartFailed": MessageLookupByLibrary.simpleMessage("隧道启动失败"),
    "tunnelStartFailedDetail": m135,
    "tunnelStartNotStarted": MessageLookupByLibrary.simpleMessage("隧道未能连接"),
    "tunnelStartNotStartedDetail": m136,
    "turnOff": MessageLookupByLibrary.simpleMessage("关闭"),
    "turnOn": MessageLookupByLibrary.simpleMessage("开启"),
    "udpRelayMode": MessageLookupByLibrary.simpleMessage("UDP 中继模式"),
    "udpTimeout": MessageLookupByLibrary.simpleMessage("UDP 超时"),
    "udpTimeoutDesc": MessageLookupByLibrary.simpleMessage(
      "UDP 超时以秒为单位，仅在 gvisor、system 和 mixed 栈生效。",
    ),
    "ultra": MessageLookupByLibrary.simpleMessage("极致"),
    "undo": MessageLookupByLibrary.simpleMessage("撤销"),
    "unifiedDelay": MessageLookupByLibrary.simpleMessage("统一延迟"),
    "unknown": MessageLookupByLibrary.simpleMessage("未知"),
    "unknownNetworkError": MessageLookupByLibrary.simpleMessage("未知网络错误"),
    "unmaximize": MessageLookupByLibrary.simpleMessage("向下还原"),
    "unnamed": MessageLookupByLibrary.simpleMessage("未命名"),
    "unpinWindow": MessageLookupByLibrary.simpleMessage("取消置顶"),
    "update": MessageLookupByLibrary.simpleMessage("更新"),
    "updateChannel": MessageLookupByLibrary.simpleMessage("更新渠道"),
    "updateChannelPre": MessageLookupByLibrary.simpleMessage("预览版"),
    "updateChannelStable": MessageLookupByLibrary.simpleMessage("正式版"),
    "updateDownloadFailed": MessageLookupByLibrary.simpleMessage("无法下载更新。"),
    "updateDownloadStarted": MessageLookupByLibrary.simpleMessage(
      "已开始下载更新，可在首页查看进度",
    ),
    "updateDownloadTest": MessageLookupByLibrary.simpleMessage("更新下载测试"),
    "updateFailed": MessageLookupByLibrary.simpleMessage("更新失败"),
    "updateFileMissing": MessageLookupByLibrary.simpleMessage(
      "未找到更新文件，请在发布页手动下载。",
    ),
    "updateInstallFailed": MessageLookupByLibrary.simpleMessage(
      "无法安装更新，可以前往发布页手动下载。",
    ),
    "updateNotVerified": MessageLookupByLibrary.simpleMessage("下载的更新未通过校验。"),
    "updateReady": MessageLookupByLibrary.simpleMessage("更新已就绪"),
    "updateReadyTip": MessageLookupByLibrary.simpleMessage("更新已下载，点击安装"),
    "updateRestartTip": MessageLookupByLibrary.simpleMessage(
      "FlClash 将关闭以安装更新，完成后自动重新打开。",
    ),
    "upload": MessageLookupByLibrary.simpleMessage("上传"),
    "uploadBandwidth": MessageLookupByLibrary.simpleMessage("上行带宽"),
    "upstream": MessageLookupByLibrary.simpleMessage("上游"),
    "url": MessageLookupByLibrary.simpleMessage("URL"),
    "urlRewrite": MessageLookupByLibrary.simpleMessage("URL 重写"),
    "urlTip": m137,
    "useHosts": MessageLookupByLibrary.simpleMessage("使用Hosts"),
    "useSystemHosts": MessageLookupByLibrary.simpleMessage("使用系统Hosts"),
    "usedShort": MessageLookupByLibrary.simpleMessage("已用"),
    "usedTraffic": MessageLookupByLibrary.simpleMessage("已用流量"),
    "userAgent": MessageLookupByLibrary.simpleMessage("用户代理"),
    "username": MessageLookupByLibrary.simpleMessage("用户名"),
    "validUntil": m138,
    "value": MessageLookupByLibrary.simpleMessage("值"),
    "view": MessageLookupByLibrary.simpleMessage("查看"),
    "viewAll": MessageLookupByLibrary.simpleMessage("查看全部"),
    "viewHttp": MessageLookupByLibrary.simpleMessage("查看 HTTP"),
    "virtualIpv4": MessageLookupByLibrary.simpleMessage("虚拟 IPv4"),
    "vividStyle": MessageLookupByLibrary.simpleMessage("鲜明"),
    "vpnConfigChangeDetected": MessageLookupByLibrary.simpleMessage(
      "VPN 相关配置已改动，点击重启",
    ),
    "vpnPermissionNotGranted": MessageLookupByLibrary.simpleMessage(
      "未获得 VPN 权限，VPN 没有启动。其他应用设为始终开启的 VPN 时也会如此。",
    ),
    "vpnServiceStartFailed": MessageLookupByLibrary.simpleMessage(
      "VPN 服务无法启动。",
    ),
    "webDAVConfiguration": MessageLookupByLibrary.simpleMessage("WebDAV配置"),
    "whitelistMode": MessageLookupByLibrary.simpleMessage("白名单模式"),
    "writeToSystem": MessageLookupByLibrary.simpleMessage("写入系统"),
    "writeToSystemDesc": MessageLookupByLibrary.simpleMessage(
      "写入系统在 Android 上不生效。",
    ),
    "yearsAgo": m139,
    "yearsAgoShort": m140,
    "yes": MessageLookupByLibrary.simpleMessage("是"),
    "zhCN": MessageLookupByLibrary.simpleMessage("中文简体"),
  };
}
