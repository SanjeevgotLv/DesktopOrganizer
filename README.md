# 桌面文件整理小工具

这是一个 Windows PowerShell 小工具，用来把桌面上的文件按类型整理到 `Desktop-Organized` 文件夹中。

支持分类包括：

- Word 文档
- Excel 表格
- PowerPoint 演示
- PDF
- 快捷方式
- 图片、视频、音频
- 压缩包
- 文本与代码
- 安装包
- 文件夹
- 其他文件

## 使用方式

双击 `Run-DesktopOrganizer.bat`，按提示选择：

1. 只预览，不移动文件
2. 整理桌面文件
3. 整理桌面文件和文件夹

也可以在 PowerShell 中运行：

```powershell
powershell -ExecutionPolicy Bypass -File .\DesktopOrganizer.ps1
```

确认预览后正式整理：

```powershell
powershell -ExecutionPolicy Bypass -File .\DesktopOrganizer.ps1 -Execute
```

连同桌面文件夹一起整理：

```powershell
powershell -ExecutionPolicy Bypass -File .\DesktopOrganizer.ps1 -Execute -IncludeFolders
```

## 说明

- 默认会先预览，不会移动任何文件。
- 整理后的文件会放在桌面的 `Desktop-Organized` 文件夹里。
- 如果重名，会自动加上 `(1)`、`(2)` 之类的编号。
- 每次正式整理都会生成一份 CSV 整理记录。
