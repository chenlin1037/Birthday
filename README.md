# 🎉 Birthday - iOS Birthday Reminder App

[中文版本](#中文版本) | [English Version](#english-version)

---

## English Version

### 📱 Overview

**Birthday** is a beautifully designed iOS app that helps you never forget important birthdays again. Built with SwiftUI and featuring a modern, intuitive interface, this app combines powerful functionality with elegant design.

### ✨ Key Features

#### 🎯 Core Functionality
- **Birthday Management**: Add, edit, and delete birthday events with ease
- **Smart Calendar View**: Interactive calendar with event indicators and smooth animations
- **Intelligent Notifications**: Customizable reminders with advance notifications (1-30 days)
- **Advanced Search**: Fuzzy search with Pinyin support and search history
- **Data Export**: Export your birthday data in TXT or CSV formats

#### 🎨 User Experience
- **Adaptive Layout**: Responsive design that works perfectly across all iPhone models
- **Dark/Light Mode**: Full support for system appearance preferences
- **Smooth Animations**: Fluid Spring animations and haptic feedback
- **Accessibility**: Complete VoiceOver support and accessibility features

#### 🔧 Smart Features
- **Real-time Countdown**: Live birthday countdown with automatic updates
- **Quick Filters**: Filter by "This Month", "Upcoming", "Past Birthdays"
- **Custom Notification Times**: Set specific times for birthday reminders
- **Sound Control**: Toggle notification sounds on/off
- **Search History**: Smart search suggestions based on your history

### 🏗️ Technical Architecture

#### **Tech Stack**
- **Frontend**: SwiftUI with MVVM architecture
- **Data Storage**: JSON file-based persistence + UserDefaults
- **Notifications**: UserNotifications framework
- **Localization**: String Catalog for internationalization
- **Layout**: Custom AdaptiveLayoutManager for responsive design

#### **Key Components**
- `BirthdayModel.swift` - Core data model and JSON persistence
- `NotificationManager.swift` - Smart notification system
- `AdaptiveLayoutManager.swift` - Responsive layout management
- `SearchManager.swift` - Advanced search functionality
- `BirthdayCalculator.swift` - Birthday calculation utilities

### 📂 Project Structure

```
Birthday/
├── Features/
│   ├── Calendar/          # Calendar views and models
│   │   ├── Models/        # Data models
│   │   └── Views/         # Calendar UI components
│   ├── Home/              # Home screen and search
│   │   ├── Managers/      # Search management
│   │   └── Views/         # Home UI components
│   └── Settings/          # Settings and preferences
│       └── Views/         # Settings UI components
├── Utils/                 # Utility classes and helpers
│   ├── AdaptiveManager/   # Responsive layout system
│   ├── BirthdayCalculator.swift
│   └── EventDataManager.swift
└── Assets.xcassets/       # App icons and images
```

### 🚀 Getting Started

#### **Requirements**
- iOS 15.0+
- Xcode 14.0+
- Swift 5.7+

#### **Installation**
1. Clone the repository:
   ```bash
   git clone https://github.com/yourusername/Birthday.git
   ```
2. Open `Birthday.xcodeproj` in Xcode
3. Build and run the project on your device or simulator

#### **First Launch**
1. Grant notification permissions when prompted
2. Add your first birthday event
3. Configure notification settings in Settings tab
4. Enjoy never forgetting birthdays again!

### 📱 Screenshots

*Screenshots will be added here*

### 🔮 Roadmap

#### **Phase 1 (Completed)**
- ✅ Core birthday management
- ✅ Calendar view with animations
- ✅ Smart notification system
- ✅ Advanced search functionality
- ✅ Data export capabilities

#### **Phase 2 (Planned)**
- 🔄 iOS Widgets support
- 🔄 Lunar calendar integration
- 🔄 Birthday statistics dashboard
- 🔄 Enhanced sharing features

#### **Phase 3 (Future)**
- 🔄 AI-powered gift suggestions
- 🔄 Cross-platform synchronization
- 🔄 Social features and group management

### 🤝 Contributing

We welcome contributions! Please feel free to submit issues, feature requests, or pull requests.

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit your changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

### 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

### 🙏 Acknowledgments

- Built with ❤️ using SwiftUI
- Icons and design inspiration from Apple's Human Interface Guidelines
- Special thanks to the iOS development community

---

## 中文版本

### 📱 应用简介

**Birthday** 是一款精美设计的 iOS 生日提醒应用，帮助您再也不会忘记重要的生日。采用 SwiftUI 构建，拥有现代直观的界面，将强大的功能与优雅的设计完美结合。

### ✨ 核心特性

#### 🎯 核心功能
- **生日管理**: 轻松添加、编辑和删除生日事件
- **智能日历视图**: 交互式日历，带有事件指示器和流畅动画
- **智能通知**: 可自定义的提醒，支持提前通知（1-30天）
- **高级搜索**: 支持拼音的模糊搜索和搜索历史
- **数据导出**: 支持 TXT 或 CSV 格式导出生日数据

#### 🎨 用户体验
- **自适应布局**: 响应式设计，完美适配所有 iPhone 机型
- **深色/浅色模式**: 完全支持系统外观偏好设置
- **流畅动画**: 流畅的 Spring 动画和触觉反馈
- **无障碍功能**: 完整的 VoiceOver 支持和无障碍特性

#### 🔧 智能特性
- **实时倒计时**: 生日倒计时实时更新
- **快速筛选**: 按"本月"、"即将到来"、"已过生日"筛选
- **自定义通知时间**: 为生日提醒设置特定时间
- **声音控制**: 开启/关闭通知声音
- **搜索历史**: 基于历史记录的智能搜索建议

### 🏗️ 技术架构

#### **技术栈**
- **前端**: SwiftUI + MVVM 架构
- **数据存储**: JSON 文件持久化 + UserDefaults
- **通知系统**: UserNotifications 框架
- **国际化**: String Catalog 多语言支持
- **布局**: 自定义 AdaptiveLayoutManager 响应式设计

#### **核心组件**
- `BirthdayModel.swift` - 核心数据模型和 JSON 持久化
- `NotificationManager.swift` - 智能通知系统
- `AdaptiveLayoutManager.swift` - 响应式布局管理
- `SearchManager.swift` - 高级搜索功能
- `BirthdayCalculator.swift` - 生日计算工具

### 📂 项目结构

```
Birthday/
├── Features/
│   ├── Calendar/          # 日历视图和模型
│   │   ├── Models/        # 数据模型
│   │   └── Views/         # 日历 UI 组件
│   ├── Home/              # 主屏幕和搜索
│   │   ├── Managers/      # 搜索管理
│   │   └── Views/         # 主屏幕 UI 组件
│   └── Settings/          # 设置和偏好
│       └── Views/         # 设置 UI 组件
├── Utils/                 # 工具类和辅助函数
│   ├── AdaptiveManager/   # 响应式布局系统
│   ├── BirthdayCalculator.swift
│   └── EventDataManager.swift
└── Assets.xcassets/       # 应用图标和图像
```

### 🚀 快速开始

#### **系统要求**
- iOS 15.0+
- Xcode 14.0+
- Swift 5.7+

#### **安装步骤**
1. 克隆仓库：
   ```bash
   git clone https://github.com/yourusername/Birthday.git
   ```
2. 在 Xcode 中打开 `Birthday.xcodeproj`
3. 在设备或模拟器上构建并运行项目

#### **首次使用**
1. 在提示时授予通知权限
2. 添加您的第一个生日事件
3. 在设置选项卡中配置通知设置
4. 享受再也不会忘记生日的体验！

### 📱 应用截图

*截图将在此处添加*

### 🔮 开发路线图

#### **第一阶段（已完成）**
- ✅ 核心生日管理功能
- ✅ 带动画的日历视图
- ✅ 智能通知系统
- ✅ 高级搜索功能
- ✅ 数据导出能力

#### **第二阶段（计划中）**
- 🔄 iOS 小组件支持
- 🔄 农历集成
- 🔄 生日统计面板
- 🔄 增强的分享功能

#### **第三阶段（未来）**
- 🔄 AI 驱动的礼物建议
- 🔄 跨平台同步
- 🔄 社交功能和群组管理

### 🤝 贡献

我们欢迎贡献！请随时提交问题、功能请求或拉取请求。

1. Fork 仓库
2. 创建您的功能分支 (`git checkout -b feature/AmazingFeature`)
3. 提交您的更改 (`git commit -m 'Add some AmazingFeature'`)
4. 推送到分支 (`git push origin feature/AmazingFeature`)
5. 打开拉取请求

### 📄 许可证

本项目采用 MIT 许可证 - 详情请参阅 [LICENSE](LICENSE) 文件。

### 🙏 致谢

- 使用 SwiftUI 用 ❤️ 构建
- 图标和设计灵感来自 Apple 人机界面指南
- 特别感谢 iOS 开发社区

---

## 📊 App Store Information

### **App Store Description (English)**
Never forget another birthday with Birthday - the most elegant and powerful birthday reminder app for iOS. Featuring a beautiful calendar interface, smart notifications, and advanced search capabilities, Birthday makes managing important dates effortless and enjoyable.

### **App Store Description (中文)**
使用 Birthday 再也不会忘记任何生日 - iOS 上最优雅和强大的生日提醒应用。拥有精美的日历界面、智能通知和高级搜索功能，Birthday 让管理重要日期变得轻松愉快。

### **Keywords**
Birthday, Reminder, Calendar, Notifications, Events, SwiftUI, iOS

### **关键词**
生日, 提醒, 日历, 通知, 事件, SwiftUI, iOS

---

*Last Updated: September 29, 2025*
*Version: 1.0*
