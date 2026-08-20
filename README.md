# 听书阅读器（iOS）

一个纯本地 SwiftUI 电子书阅读器 MVP，支持：

- 从“文件”导入 `.txt`
- 自动保存书架与阅读进度
- 调整字号、行距和日间/夜间主题
- 使用 iOS 系统语音朗读，支持播放、暂停、继续、停止和语速调整
- 删除书籍

## 在 Xcode 中运行

1. 在 Mac 上打开 Xcode，选择 **Create New Project → iOS → App**。
2. Product Name 填 `AudioBookReader`，Interface 选 `SwiftUI`，Language 选 `Swift`，最低系统建议 iOS 17。
3. 删除 Xcode 自动生成的 Swift 文件，把本目录 `AudioBookReader` 文件夹拖入项目，并勾选 **Copy items if needed** 和你的 App target。
4. 在 Signing & Capabilities 中选择你自己的 Team，然后连接 iPhone 运行。

这是个人本地应用，不需要服务器、数据库账号或联网权限。


