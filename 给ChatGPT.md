你负责把这个 iOS 项目编译出来，请按顺序做：
1. 把压缩包里的所有文件（含隐藏目录 .github）原样上传到一个 GitHub 公开仓库的根目录。
2. 在 Actions 运行 build。不要改成 .swiftpm（不支持小组件扩展）。
3. 编译失败就把完整的 error 行发给我（我转给 Claude）。改动代码前先告诉我。
4. 成功后告诉我怎么下载产物 SnowballMenu（里面是未签名 IPA）。
5. 音效：从 github.com/Mojang/bedrock-samples 的 Releases 下载 full 包，按 sound_definitions.json 找 random.click 和 random.bow，转成 click.wav、throw.wav 单独发给我。
   不要把这些原版音效上传到仓库。
