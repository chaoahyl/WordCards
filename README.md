# WordCards 单词卡

简体中文 | [English](README.en.md)

用 Objective-C + UIKit 写的背单词 App，最后加了一段 Swift（OC / Swift 混编）。界面全部用代码写，没有 storyboard 页面，最低支持 iOS 15，只支持 iPhone 竖屏。

- **卡组**：自带日常英语、旅行英语两组，每组 30 个词；列表右边的圆环显示这组词的熟悉程度。
- **单词网格**：按学习状态上色（新词、答错、有印象、认识、掌握），点一下翻面看意思；可以自己加卡片，长按编辑或删除。
- **学习**：点大卡片翻面，往右甩是认识，往左甩是不认识，也可以点按钮；一轮最多 20 张，答错的词下一轮先出来，已掌握的不再出现。
- **结果**：一轮学完显示认识几个、要再看看哪些词，可以生成一张图片分享。

学习进度保存在使用者设备的本地文件里，不上传任何数据。

## OC 里的几种写法在哪里看

| 内容 | 位置 | 做法 |
| --- | --- | --- |
| 代码建窗口 | `SceneDelegate.m` | 不用 storyboard，自己建 `UIWindow` 和导航控制器，`WCProgressStore` 在这里创建并传下去 |
| delegate | `Views/WCCardView.h` | `@protocol` 定义回调，`delegate` 属性用 `weak`；卡片飞出去以后通知学习页 |
| block 和循环引用 | `Controllers/WCStudyViewController.m` | block 属性用 `copy`，block 里用 `__weak typeof(self) weakSelf`；`dealloc` 里打日志，确认页面能释放 |
| 拖动手势 | `Views/WCCardView.m` | `UIPanGestureRecognizer` 跟着手指平移、旋转，松手时按距离和速度决定飞出去还是弹回来 |
| 本地保存 | `Models/WCProgressStore.m` | `NSSecureCoding` + `NSKeyedArchiver`，写文件用 `NSDataWritingAtomic`；文件坏了就改名留着，退回自带词表 |
| 进度圆环 | `Views/WCProgressRingView.m` | 两层 `CAShapeLayer`，改 `strokeEnd` |

## OC 和 Swift 怎么配合

| 方向 | 位置 | 做法 |
| --- | --- | --- |
| Swift 用 OC | `WordCards-Bridging-Header.h` | 桥接头文件里 import 的 OC 类，Swift 可以直接用；由构建设置 `SWIFT_OBJC_BRIDGING_HEADER` 指定 |
| OC 用 Swift | `Swift/ShareCardRenderer.swift` | 类继承 `NSObject`，用 `@objc(WCShareCardRenderer)`、`@objc(imageForSession:)` 起 OC 名字；OC 里 import 自动生成的 `WordCards-Swift.h` |

## 开发环境与个人配置

工程使用 [KXApp](https://www.kxapp.com/) 开发，用「iOS 应用（Objective-C · UIKit）」模板新建。阅读源码不需要填写作者的账号；构建、签名和真机运行时，使用者需要自行准备工具许可及适用的签名材料。

### 1. 安装工具

按 KXApp 官网说明安装工具，并完成自己的许可配置。根目录的 `buildServer.json` 和 `AGENTS.md` 由编辑器插件生成，已排除在 Git 之外；克隆项目后由自己的编辑器环境重新生成。

### 2. 配置应用标识与开发者团队

将示例复制为本机配置文件：

```powershell
Copy-Item Config/signing.example.json Config/signing.local.json
```

修改 `Config/signing.local.json` 中的 `com.example.wordcards` 和 `YOUR_TEAM_ID`，分别填写自己可用的 Bundle ID 和 Apple Developer Team ID。Debug、Release 两组配置都需要替换，并与自己的描述文件匹配。

```powershell
kxapp project settings dump WordCards.xcodeproj --ops Config/signing.local.json --json
kxapp project settings apply WordCards.xcodeproj --ops Config/signing.local.json --json
```

`dump --ops` 只预览不写入，`apply` 会更新本地工程文件。不要手动编辑 `project.pbxproj`。原项目标识 `so.phonegame.wordcards` 不能当成使用者自己的签名授权。

### 3. 准备自己的签名材料

在本机创建 `keychain/`，放入自己导出的 `.p12` 证书和匹配 Bundle ID 的 `.mobileprovision` 描述文件，再复制密码示例：

```powershell
New-Item -ItemType Directory -Path keychain -Force
Copy-Item Config/password.properties.example keychain/password.properties
```

编辑 `keychain/password.properties`，填写自己的证书文件名及密码。`keychain/`、本机签名配置、证书和私钥都已加入忽略规则，不要在仓库、Issue、截图或日志中公开。

### 4. 构建与真机运行

```powershell
kxapp build WordCards.xcodeproj --json --no-ipa
kxapp run WordCards.xcodeproj --json
```

真机运行需要使用者自己的已信任设备与开发签名。

## 代码组织

| 目录 | 职责 |
| --- | --- |
| `WordCards/Models` | 卡片 `WCCard`、卡组 `WCDeck`、一轮学习 `WCStudySession`、进度保存 `WCProgressStore` |
| `WordCards/Controllers` | 卡组列表、单词网格、学习页 |
| `WordCards/Views` | 网格格子、大卡片、进度圆环、状态的颜色和名字 |
| `WordCards/Swift` | 用 Swift 画的分享图 |
| `WordCards/Debug` | 真机自检，只在 Debug 版本里用 |
| `WordCards/Resources` | 自带词表 `Decks.plist` |

`WordCards` 是同步文件夹，新增的文件会自动纳入 target。

## 视频教程

这个项目配有视频系列「单词卡实战」（5 集），一步一步用 KXApp 从新建项目做到完成。第 1 集：

- B 站：<https://www.bilibili.com/video/BV1BaUSz5E4W>

仓库里是最终版本。跟着视频做的时候，可以按下表找到每一集新建或改动的文件。第 1 集要用的词表在 [WordCards/Resources/Decks.plist](WordCards/Resources/Decks.plist)。

| 集 | 内容 | 新建 | 改动 |
| --- | --- | --- | --- |
| 01 | 用 OC 模板新建项目，去掉 storyboard，做出卡组列表 | `Resources/Decks.plist`、`Models/WCCard`、`Models/WCDeck`、`Controllers/WCDeckListViewController` | `SceneDelegate.m` 用代码建窗口；`Info.plist` 删掉 `UISceneStoryboardFile`；工程设置改显示名、只留竖屏、只支持 iPhone、开发语言设成简体中文；强调色改成靛蓝；删掉 `ViewController` 和 `Main.storyboard` |
| 02 | 单词网格和能翻面的大卡片 | `Views/WCCardCell`、`Views/WCCardView`、`Controllers/WCDeckViewController`、`Controllers/WCStudyViewController` | `WCDeckListViewController.m` 点卡组进网格页 |
| 03 | 拖动手势，delegate 和 block | `Models/WCStudySession` | `WCCardView` 加 delegate、block 和拖动手势；`WCStudyViewController` 接上回调、弹出结果；`WCDeckViewController.m` 开始一轮学习 |
| 04 | 保存进度，答错的优先复习，真机自检 | `Models/WCProgressStore`、`Views/WCCardStyle`、`Views/WCProgressRingView`、`Debug/WCSelfTest` | `WCCard`、`WCDeck` 加熟悉程度和归档；`WCStudySession` 加学习顺序；`SceneDelegate.m` 创建并保存进度；三个页面改从 `WCProgressStore` 取数据，网格能加、改、删卡片；`WCCardCell` 按状态上色；`AppDelegate.m` 用启动参数打开自检 |
| 05 | OC 项目里加 Swift：分享图 | `Swift/ShareCardRenderer.swift`、`WordCards-Bridging-Header.h` | `WCStudyViewController.m` 加「分享结果」；构建设置加 `SWIFT_VERSION`、`SWIFT_OBJC_BRIDGING_HEADER`、Debug 的 `SWIFT_OPTIMIZATION_LEVEL` 和 `SWIFT_ACTIVE_COMPILATION_CONDITIONS` |

表里不带后缀的是 `.h` 和 `.m` 两个文件。

## 验证

Debug 版本带 18 项自检（卡片状态、学习顺序、归档、坏文件恢复、自带词表），用启动参数在真机上运行，结果打在日志里：

```bash
kxapp run WordCards.xcodeproj --args -WCSelfTest --wait-logs 4s --log-file selftest.jsonl
grep -o '\[selftest\][^"]*' selftest.jsonl
```

## 许可证

[MIT](LICENSE)
