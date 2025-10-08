# 🎉 Birthday - iOS 生日管理应用

[中文版本](#中文版本) | [English Version](#english-version)

---

## 中文版本

一款简洁优雅的 iOS 生日提醒应用，采用 SwiftUI 构建，帮助您管理重要的生日和纪念日。

### 截图

[![Simulator-Screenshot-i-Phone-16-2025-10-08-at-14-11-06.png](https://i.postimg.cc/52vT8TQn/Simulator-Screenshot-i-Phone-16-2025-10-08-at-14-11-06.png)](https://postimg.cc/VJfK87RC)

[![Simulator-Screenshot-i-Phone-16-2025-10-08-at-14-11-34.png](https://i.postimg.cc/SKkTCshN/Simulator-Screenshot-i-Phone-16-2025-10-08-at-14-11-34.png)](https://postimg.cc/75tnyqhp)

[![Simulator-Screenshot-i-Phone-16-2025-10-08-at-14-11-44.png](https://i.postimg.cc/NfQkdnnV/Simulator-Screenshot-i-Phone-16-2025-10-08-at-14-11-44.png)](https://postimg.cc/5jkz0sbq)

[![Simulator-Screenshot-i-Phone-16-2025-10-08-at-14-11-56.png](https://i.postimg.cc/XJw98Kkj/Simulator-Screenshot-i-Phone-16-2025-10-08-at-14-11-56.png)](https://postimg.cc/Q9dBNTzw)

[![Simulator-Screenshot-i-Phone-16-2025-10-08-at-14-12-11.png](https://i.postimg.cc/VvKrGKSg/Simulator-Screenshot-i-Phone-16-2025-10-08-at-14-12-11.png)](https://postimg.cc/CnfxdHsn)


### ✨ 核心功能

#### 📅 生日管理
- 添加、编辑、删除生日事件
- 支持农历和公历日期
- 个性化通知设置（提前1-30天提醒）
- 自定义通知时间和声音

#### 📆 日历视图
- 交互式月历显示
- 生日事件标记和统计
- 流畅的动画效果
- 支持周一/周日开始

#### 📱 iOS 小组件
- 生日倒数日小组件
- 即将到来的生日提醒
- 多种尺寸支持（小、中、大）
- 实时更新和深色模式适配

#### ⏰ 倒数日功能
- 纪念日、倒数日、截止日期三种类型
- 实时天数计算
- 简洁的列表展示

#### 🔍 历史探索
- "历史上的今天"功能
- 支持中英文内容切换
- 历史事件、名人诞生等分类
- 可选择任意日期查看

#### ⚙️ 智能设置
- 通知权限管理
- 主题和外观设置
- 数据导入导出
- 多语言支持

### 🏗️ 技术架构

- **框架**: SwiftUI + MVVM + WidgetKit
- **数据**: JSON 持久化 + UserDefaults
- **通知**: UserNotifications 框架
- **小组件**: WidgetKit + Timeline Provider
- **布局**: 自定义响应式布局管理器
- **API**: Wikimedia API（历史数据）

### 📂 项目结构

```
Birthday/
├── Birthday/
│   └── Features/
│       ├── Calendar/      # 日历和生日管理
│       ├── Countdown/     # 倒数日功能
│       ├── Explore/       # 历史探索
│       ├── Home/          # 主页和搜索
│       └── Settings/      # 设置和配置
├── BirthdayWidgets/       # iOS 小组件
├── Utils/                 # 工具类和管理器
└── Assets.xcassets/       # 资源文件
```

### 🚀 快速开始

#### 系统要求
- iOS 15.0+
- Xcode 14.0+
- Swift 5.7+

#### 安装运行
1. 克隆项目：`git clone [repository-url]`
2. 用 Xcode 打开 `Birthday.xcodeproj`
3. 构建并运行

#### 首次使用
1. 授予通知权限
2. 添加第一个生日
3. 配置提醒设置
4. 添加桌面小组件

### 📱 主要特性

- ✅ 生日事件管理和编辑
- ✅ 智能通知系统（层级优先级）
- ✅ 日历视图和统计面板
- ✅ iOS 小组件支持
- ✅ 倒数日和纪念日管理
- ✅ 历史上的今天（多语言）
- ✅ 响应式设计和主题切换
- ✅ 数据导入导出功能

---

## English Version

An elegant and intuitive iOS birthday reminder app built with SwiftUI to help you manage important birthdays and anniversaries.

### Screenshots

[![Simulator-Screenshot-i-Phone-16-2025-10-08-at-14-11-06.png](https://i.postimg.cc/52vT8TQn/Simulator-Screenshot-i-Phone-16-2025-10-08-at-14-11-06.png)](https://postimg.cc/VJfK87RC)

[![Simulator-Screenshot-i-Phone-16-2025-10-08-at-14-11-34.png](https://i.postimg.cc/SKkTCshN/Simulator-Screenshot-i-Phone-16-2025-10-08-at-14-11-34.png)](https://postimg.cc/75tnyqhp)

[![Simulator-Screenshot-i-Phone-16-2025-10-08-at-14-11-44.png](https://i.postimg.cc/NfQkdnnV/Simulator-Screenshot-i-Phone-16-2025-10-08-at-14-11-44.png)](https://postimg.cc/5jkz0sbq)

[![Simulator-Screenshot-i-Phone-16-2025-10-08-at-14-11-56.png](https://i.postimg.cc/XJw98Kkj/Simulator-Screenshot-i-Phone-16-2025-10-08-at-14-11-56.png)](https://postimg.cc/Q9dBNTzw)

[![Simulator-Screenshot-i-Phone-16-2025-10-08-at-14-12-11.png](https://i.postimg.cc/VvKrGKSg/Simulator-Screenshot-i-Phone-16-2025-10-08-at-14-12-11.png)](https://postimg.cc/CnfxdHsn)

### ✨ Core Features

#### 📅 Birthday Management
- Add, edit, and delete birthday events
- Support for lunar and Gregorian calendars
- Personalized notification settings (1-30 days advance)
- Custom notification time and sound

#### 📆 Calendar View
- Interactive monthly calendar display
- Birthday event markers and statistics
- Smooth animation effects
- Monday/Sunday start options

#### 📱 iOS Widgets
- Birthday countdown widgets
- Upcoming birthday reminders
- Multiple size support (small, medium, large)
- Real-time updates and dark mode adaptation

#### ⏰ Countdown Features
- Three types: anniversaries, countdowns, deadlines
- Real-time day calculations
- Clean list display

#### 🔍 Historical Exploration
- "On This Day in History" feature
- Chinese/English content switching
- Categories: events, births, deaths, holidays
- Select any date to explore

#### ⚙️ Smart Settings
- Notification permission management
- Theme and appearance settings
- Data import/export
- Multi-language support

### 🏗️ Technical Architecture

- **Framework**: SwiftUI + MVVM + WidgetKit
- **Data**: JSON persistence + UserDefaults
- **Notifications**: UserNotifications framework
- **Widgets**: WidgetKit + Timeline Provider
- **Layout**: Custom responsive layout manager
- **API**: Wikimedia API (historical data)

### 📂 Project Structure

```
Birthday/
├── Birthday/
│   └── Features/
│       ├── Calendar/      # Calendar and birthday management
│       ├── Countdown/     # Countdown functionality
│       ├── Explore/       # Historical exploration
│       ├── Home/          # Home and search
│       └── Settings/      # Settings and configuration
├── BirthdayWidgets/       # iOS Widgets
├── Utils/                 # Utilities and managers
└── Assets.xcassets/       # Resource files
```

### 🚀 Getting Started

#### Requirements
- iOS 15.0+
- Xcode 14.0+
- Swift 5.7+

#### Installation
1. Clone the project: `git clone [repository-url]`
2. Open `Birthday.xcodeproj` in Xcode
3. Build and run

#### First Use
1. Grant notification permissions
2. Add your first birthday
3. Configure reminder settings
4. Add home screen widgets

### 📱 Key Features

- ✅ Birthday event management and editing
- ✅ Smart notification system (layered priority)
- ✅ Calendar view and statistics panel
- ✅ iOS Widget support
- ✅ Countdown and anniversary management
- ✅ On This Day in History (multilingual)
- ✅ Responsive design and theme switching
- ✅ Data import/export functionality

### 📄 License

MIT License - See [LICENSE](LICENSE) file for details

---

*Built with ❤️ using SwiftUI*
