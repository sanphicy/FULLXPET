# 硬编码中英文字符串提取清单（国际化 i18n）

> 本文档由扫描 `lib/` 目录生成，供审核。审核通过后再按文件逐一替换，并逐步展示 Diff。
> 命名规范：沿用 arb 现有 **camelCase**；带变量用 `{var}` 占位（如 `{name}`、`{count}`）。
> 文案取值：基准模板 `app_zh.arb`，英文同步写入 `app_en.arb`。

## 一、背景与替换策略

- 本地化类：`S`（`l10n.yaml` 的 `output-class: S`）
- UI 层：`S.of(context)!`
- 非 UI 层（ViewModel / Repository / Provider / 工具类）：`locator<LocaleProvider>().l10n`
  - 项目已有先例：`device_provider.dart` 的 `S get _s`、`auth_repository.dart` 的 `_tokenParseErrorMsg`、`litter_box_viewmodel.dart` 的 `S get _s`
- 复用现有 key：语义一致时直接复用，不再新增。
- 非翻译项（不纳入提取）：品牌名 `FULLX PET` / `FULLXPET` / `FULLXPet` / `PETLUX AI Feeder`、URL、邮箱、`debugPrint` 日志、后端数据默认值（`+86`、`CN`、`Asia/Shanghai`、`Unknown Device` 等）。

---

## 二、需提取清单（按文件）

### 1. common/widgets/privacy_bottom_sheet.dart
| 原文 | 建议 key | 备注 |
|---|---|---|
| 服务协议与隐私政策 | `privacySheetTitle` | |
| 欢迎来到 FULLX PET！\n\n在使用我们的服务前，请仔细阅读并同意 | `privacyWelcome` | |
| 《用户协议》 | 复用 `userAgreement` | |
| 和 | 复用 `andText` | |
| 《隐私政策》 | 复用 `privacyPolicy` | |
| 。我们将严格保护您的个人信息安全。 | `privacySuffix` | |
| 用户协议 | `userAgreementTitle` | webview 标题（不带书名号） |
| 隐私政策 | `privacyPolicyTitle` | webview 标题（不带书名号） |
| 不同意 | `disagree` | |
| 同意并继续 | `agreeAndContinue` | |

### 2. common/widgets/web_view_page.dart
| 原文 | 建议 key | 备注 |
|---|---|---|
| 页面加载失败，请检查网络 | `webViewLoadFailed` | |
| 重新加载 | `reload` | 多处复用（health/feedback/webview） |

### 3. features/auth/viewmodels/login_view_model.dart
| 原文 | 建议 key | 备注 |
|---|---|---|
| 账号或密码不能为空 | `accountPasswordNotEmpty` | setError 提示 |

### 4. features/auth/viewmodels/register_view_model.dart
| 原文 | 建议 key | 备注 |
|---|---|---|
| 账号不能为空 | `accountNotEmpty` | |
| 请填写完整信息 | 复用 `emptyAccountOrPassword` | |

### 5. features/auth/viewmodels/forgot_password_view_model.dart
| 原文 | 建议 key | 备注 |
|---|---|---|
| 账号不能为空 | 复用 `accountNotEmpty` | |
| 请填写完整信息 | 复用 `emptyAccountOrPassword` | |

### 6. core/network/api_exception.dart
| 原文 | 建议 key | 备注 |
|---|---|---|
| 网络连接超时，请稍后重试 | `networkTimeout` | 用 `locator<LocaleProvider>().l10n` |
| 登录已过期，请重新登录 | `sessionExpired` | |
| 暂无权限访问 | `noPermission` | |
| 服务器开小差了 ({statusCode}) | `serverError` | 参数化 |
| 网络未连接，请检查网络设置 | `networkUnavailable` | |
| 请求已取消 | `requestCancelled` | |
| 网络请求异常，请稍后重试 | `networkRequestFailed` | |
| 数据解析异常 | `dataParseError` | |
| 未知错误 | `unknownError` | |

### 7. core/network/api_client.dart
| 原文 | 建议 key | 备注 |
|---|---|---|
| 请求失败 | `requestFailed` | 拦截器兜底文案 |

### 8. core/services/region_service.dart
| 原文 | 建议 key | 备注 |
|---|---|---|
| 中国 / United States / 中国香港 | （数据类，建议保留或后续接入后端 locale） | 兜底国家列表，非 UI 标签 |

### 9. features/device/device_provider.dart
| 原文 | 建议 key | 备注 |
|---|---|---|
| 全部 | `categoryAll` | |
| 全部型号 | `subProductAll` | |
| 今日进食 {times} 次 | `todayFeedTimes` | 参数化 |
| 猫脸识别 | `feederModeFaceAi` | 与 FeederMode 枚举统一 |
| 红外模式 | `feederModeInfrared` | |
| 定时+敞开 | `feederModeTimerOpen` | |
| 敞开模式 | `feederModeOpen` | |
| 今日 {times} 次 | `todayTimesCount` | 参数化 |
| 余砂 {weight} | `remainingLitter` | 参数化 |
| 便仓 {grams}g | `wasteBinGrams` | 参数化 |
| 定时模式 | `modeTimerLabel` | 与 `timerMode`（含换行）区分 |
| 手动模式 | `modeManualLabel` | 与 `manualMode` 区分 |
| 自动模式 | `modeAutoLabel` | 与 `autoMode` 区分 |

### 10. features/device/device_list/device_card.dart
| 原文 | 建议 key | 备注 |
|---|---|---|
| FULLXPET | 非翻译（品牌） | 设备名兜底 |

### 11. features/device/device_list/device_list_page.dart
| 原文 | 建议 key | 备注 |
|---|---|---|
| 快速筛选设备分类 | `quickFilterTitle` | |
| 选择下方类目直达对应设备 | `quickFilterSubtitle` | |
| {count}台 | `deviceUnit` | 参数化 |
| 暂未绑定智能设备，点击右上角 "+" 添加 | `noDeviceBoundEmpty` | |
| 早上好 | `greetingMorning` | 问候语（原为双语分支） |
| 中午好 | `greetingNoon` | |
| 下午好 | `greetingAfternoon` | |
| 晚上好 | `greetingEvening` | |
| Good morning | （随 greeting* 覆盖） | 英文由 arb 提供 |
| Good afternoon | （随 greeting* 覆盖） | |
| Good evening | （随 greeting* 覆盖） | |
| User | `defaultUserName` | 占位名（可选） |

### 12. features/device/widgets/device_detail_app_bar.dart
| 原文 | 建议 key | 备注 |
|---|---|---|
| 复制成功 | `copySuccess` | |
| FULLXPET | 非翻译（品牌） | |

### 13. features/device/widgets/device_setting_scaffold.dart
| 原文 | 建议 key | 备注 |
|---|---|---|
| 基础与网络配置 | `basicNetworkConfig` | |
| MCU 固件 | `mcuFirmware` | |
| 模组固件 | `moduleFirmware` | |
| 设备固件 | `deviceFirmware` | |
| 发现新版本 {version} | `newVersionFound` | 参数化 |
| 修复已知问题并优化设备运行稳定性。 | `otaReleaseNoteFallback` | |
| 更新内容： | `updateContentLabel` | |

### 14. features/device/device_add/device_add_provider.dart
| 原文 | 建议 key | 备注 |
|---|---|---|
| 蓝牙断开，请返回列表重新配对 | `bleDisconnected` | kBleDisconnectedPrompt |
| 手机蓝牙已关闭，请开启蓝牙后重试 | `bleTurnedOff` | setError |
| 重连失败，请确认设备已开机并靠近手机 | `reconnectFailed` | setError |
| 配网异常或超时 | `provisionErrorOrTimeout` | |
| 未获取蓝牙权限 | `bluetoothPermissionDenied` | setError |
| 请确保已开启蓝牙 | `enableBluetooth` | setError |
| 扫描失败 | `scanFailed` | setError |
| Unknown Device | 非翻译（后端值） | 列表展示兜底名 |
| Wi-Fi 或密码不能为空 | `wifiOrPasswordEmpty` | setError |
| 获取云端配置失败 | `cloudConfigFailed` | setError |
| 绑定设备超时或失败，请重试 | `bindTimeout` | |
| 未匹配到有效的产品ID，无法绑定设备 | `bindNoProductId` | |
| 绑定设备失败，请重试 | `bindFailed` | |
| Wi-Fi 密码错误或信号极弱 | `wifiPasswordError` | |
| 网络连接中断 | `networkInterrupted` | |
| （其余 _addLog 诊断日志，如 蓝牙重连成功/设备开始连接/…） | （可选）`provisionLog*` | 展示在配网诊断日志面板，建议后续单独处理 |

### 15. features/device/device_add/pages/device_add_search_page.dart
| 原文 | 建议 key | 备注 |
|---|---|---|
| 确认设备已接通电源并处于开机状态 | `deviceHelpStep1` | |
| 按设备说明书操作，确认设备已进入配网模式 | `deviceHelpStep2` | |
| 确认手机蓝牙已开启，并将手机靠近设备 1 米内 | `deviceHelpStep3` | |
| 找不到设备？ | `cantFindDevice` | |
| 我知道了 | 复用 `iUnderstand` | |
| 重新扫描 | `rescan` | |
| 添加设备 | 复用 `addDevice` | |
| 已发现 {count} 台附近设备，点击添加 | `discoveredNearbyDevices` | 参数化 |
| 已发现 {count} 台设备，点击上方重新扫描 | `discoveredDevicesRescan` | 参数化 |
| 扫描已停止，点击上方重新扫描 | `scanStoppedRescan` | |
| 请开启手机蓝牙并授予蓝牙权限后重试 | `enableBluetoothPermission` | |
| 请将设备通电并靠近手机 | `powerOnDeviceNearby` | |
| 暂未发现附近设备 | `noNearbyDevice` | |
| 重新检测 | `redetect` | |

### 16. features/device/device_add/widgets/device_add_filter_sheet.dart
| 原文 | 建议 key | 备注 |
|---|---|---|
| 搜索与配网设置 | `searchProvisionSettings` | |
| 过滤未知设备 | `filterUnknownDevices` | |
| 隐藏没有名称的蓝牙设备 | `filterUnknownSubtitle` | |
| 自动获取周围 Wi-Fi | `autoFetchWifi` | |
| 关闭后不向设备下发扫描指令，配网时将自动读取手机当前连接的 Wi-Fi | `autoFetchWifiSubtitle` | |
| 精确过滤 | `preciseFilter` | |
| 多个名称用逗号隔开，如: FULLXPET, junvine | `filterHint` | |
| 保存并重新搜索 | `saveAndRescan` | |

### 17. features/device/device_add/widgets/device_provision_sheet.dart
| 原文 | 建议 key | 备注 |
|---|---|---|
| 中断配网？ | `abortProvisionTitle` | |
| 正在为设备配置网络，现在退出将中断本次配网流程。 | `abortProvisionContent` | |
| 继续配网 | `continueProvision` | |
| 确定退出 | `confirmExit` | |
| 返回重新选择 | `backToReselect` | |
| 正在重连设备... | `reconnectingDevice` | |
| 正在连接设备... | `connectingDevice` | |
| 点击重连设备 | `tapToReconnect` | |
| 重新配置 | `reconfigure` | |
| 选择并输入家庭 Wi-Fi 密码 | `selectEnterWifiPassword` | |
| 切换 | `switchWifi` | |
| 已自动填充上次保存的密码 | `autoFilledPassword` | |
| 记住此 Wi-Fi 密码 | `rememberWifiPassword` | |
| 请输入 Wi-Fi 名称和密码 | `enterWifiNamePassword` | |
| 请保持手机靠近设备 | `keepPhoneNearDevice` | |
| 添加成功 | `addSuccess` | |
| 进入设备 | `enterDevice` | |
| 完成 | 复用 `done` | |

### 18. features/device/device_add/widgets/provision_diagnostic_log_sheet.dart
| 原文 | 建议 key | 备注 |
|---|---|---|
| 配网原始日志（{count}） | `provisionLogTitle` | 参数化 |
| 已复制全部原始日志 | `logCopied` | |
| 复制 | `copy` | |
| 清空 | `clear` | |
| 暂无日志 | `emptyLogs` | |

### 19. features/device/device_add/widgets/wifi_picker_sheet.dart
| 原文 | 建议 key | 备注 |
|---|---|---|
| 选择附近 Wi-Fi | `selectNearbyWifi` | |

### 20. features/device/products/litter_box/viewmodels/litter_box_viewmodel.dart
| 原文 | 建议 key | 备注 |
|---|---|---|
| 已暂停 | `paused` | |
| 运行中 | `running` | |
| 勿扰时段: {range} | `dndPeriod` | 参数化 |
| 自动延迟: {minutes}分钟 | `autoDelayMinutesText` | 参数化 |
| 定时清理: 已设{count}组 | `timerCleanGroups` | 参数化 |
| 仅手动触发清理 | `manualOnlyClean` | |

### 21. features/device/products/litter_box/widgets/litter_box_manage_scaffold.dart
| 原文 | 建议 key | 备注 |
|---|---|---|
| 猫咪进入 | `catEntryLog` | |
| 卡扣已扣紧 | `buckleFastened` | |
| 卡扣未扣紧 | `buckleLoose` | |
| 加载更多 | `loadMore` | 多处复用 |
| 已显示今日全部动态 | `allLogsShown` | |
| 上午 | `am` | 时间后缀 |
| 下午 | `pm` | 时间后缀 |

### 22. features/device/products/litter_box/widgets/litter_box_hero_card.dart
| 原文 | 建议 key | 备注 |
|---|---|---|
| 净味中 | `deodorizing` | |
| 卡扣状态 | `buckleStatus` | |
| 已扣紧 | 复用 `buckleFastened` | |
| 未扣紧 | 复用 `buckleLoose` | |

### 23. features/device/products/litter_box/widgets/litter_box_control_panel.dart
| 原文 | 建议 key | 备注 |
|---|---|---|
| 工作模式 | `workMode` | 与喂食器复用 |
| 净味开 | `deodorizeOn` | |
| 已锁定 | `locked` | |

### 24. features/device/products/litter_box/widgets/litter_box_setting_view.dart
| 原文 | 建议 key | 备注 |
|---|---|---|
| 等离子除臭模式 | `plasmaDeodorizeMode` | |
| 常开模式 | `alwaysOnMode` | 与 plasma_schedule_sheet 复用 |
| 循环模式 | `cycleMode` | 与 plasma_schedule_sheet 复用 |
| 已设 {count} 组 | `timerGroupsSet` | 参数化 |

### 25. features/device/products/litter_box/widgets/litter_box_weighing_card.dart
| 原文 | 建议 key | 备注 |
|---|---|---|
| 偏少 | `litterLow` | |
| 偏多 | `litterHigh` | |
| 适宜 | `litterNormal` | |
| 设备重量 | `deviceWeight` | |
| 盆内余砂 | `litterRemaining` | |
| 集便仓 | `wasteBin` | |
| g | `gramUnit` | 单位 |

### 26. features/device/products/litter_box/widgets/plasma_schedule_sheet.dart
| 原文 | 建议 key | 备注 |
|---|---|---|
| 等离子工作模式 | `plasmaWorkMode` | |
| 确定 | 复用 `confirm` | |
| 常开模式 | 复用 `alwaysOnMode` | |
| 开启后持续工作，直到手动关闭 | `alwaysOnSubtitle` | |
| 循环模式 | 复用 `cycleMode` | |
| 运行指定时间后自动休眠，循环往复 | `cycleSubtitle` | |
| 精细调节 (精确到秒) | `fineTuneSeconds` | |
| 运行工作 | `runTime` | |
| 停歇休眠 | `restTime` | |
| 单次启闭低于30秒可能会加速除臭模块损耗 | `shortCycleWarning` | |
| {n} 分 | `minuteUnit` | 单位（分） |
| {n} 秒 | 复用 `secondsUnit` | 单位（秒） |

### 27. features/device/products/feeder/models/feeder_thing_model.dart
| 原文 | 建议 key | 备注 |
|---|---|---|
| 猫脸识别 / 红外模式 / 敞开模式 | `feederModeFaceAi` / `feederModeInfrared` / `feederModeOpen` | FeederMode 枚举改为 getLocalizedLabel(S) |

### 28. features/device/products/feeder/pages/feeder_manager_page.dart
| 原文 | 建议 key | 备注 |
|---|---|---|
| 推拉杆 | `pushRod` | |
| 已推出 | `pushedOut` | |
| 已收回 | `retracted` | |
| 仅敞开模式下支持手动推拉 | `manualPushOnlyInOpenMode` | |
| 童锁保护 | `childLockProtection` | |
| 开启后物理按键锁定，防止误触 | `childLockSubtitle` | |

### 29. features/device/products/feeder/pages/feeder_setting_page.dart
| 原文 | 建议 key | 备注 |
|---|---|---|
| 定时模式提示 | `timerModeNoticeTitle` | |
| 定时仅在敞开模式下生效，开启定时将同时为您开启敞开模式，是否继续？ | `timerModeNoticeContent` | |
| 取消 | 复用 `cancel` | |
| 同意并开启 | `agreeAndEnable` | |
| 已开启定时与敞开模式 | `timerOpenModeEnabled` | |
| 画面设置 | `videoSettings` | |
| 画面翻转 | `videoFlip` | |
| 时间水印 | `timeWatermark` | |
| 定时模式 | `timerModeLabel` | 与 `timerMode`（含换行）区分 |
| 已开启 · 点击配置时间段 | `timerEnabledHint` | |
| 仅在敞开模式下生效 | `timerOnlyOpenMode` | |
| 定时出粮时间段 | `feedingTimerRange` | 与 feeder_timer_sheet 复用 |
| 未设置 | `notSet` | |
| 呼唤录音 | `callRecording` | 与 feeder_audio_page 复用 |

### 30. features/device/products/feeder/pages/feeder_audio_page.dart
| 原文 | 建议 key | 备注 |
|---|---|---|
| 删除录音 | `deleteRecording` | |
| 确定要删除「{name}」吗？删除指令将同步下发至喂食器。 | `deleteRecordingConfirm` | 参数化 |
| 取消 | 复用 `cancel` | |
| 删除 | 复用 `delete` | |
| 已提交删除，正在同步设备 | `deleteSubmittedSyncing` | |
| 呼唤录音 | 复用 `callRecording` | |
| 录制新录音 | `recordNewAudio` | |
| 暂无呼唤录音 | `noRecording` | |
| 录制 1-30 秒语音并同步到喂食器，出粮时呼唤爱宠 | `noRecordingSubtitle` | |
| 未命名录音 | `unnamedRecording` | |
| 同步中 | `syncing` | |
| 已同步 | `synced` | |
| 同步失败 | `syncFailed` | |
| 重命名 | 复用 `rename` | |

### 31. features/device/products/feeder/viewmodels/feeder_viewmodel.dart
| 原文 | 建议 key | 备注 |
|---|---|---|
| 设备已离线，无法执行此操作 | 复用 `deviceOfflineError` | 语义一致 |
| 切换模式失败，请检查设备在线状态 | `switchModeFailed` | |
| 开启定时模式失败，请检查设备在线状态 | `enableTimerFailed` | |
| 关闭定时模式失败 | `disableTimerFailed` | |
| 控制推杆失败 | `controlRodFailed` | |
| 设置童锁失败 | `setChildLockFailed` | |
| 设置时间水印失败 | `setWatermarkFailed` | |
| 设置画面翻转失败 | `setFlipFailed` | |
| 设置定时时间段失败 | `setTimerRangeFailed` | |
| 清空定时失败 | `clearTimerFailed` | |
| 重置网络指令发送失败 | `resetWifiFailed` | |
| 获取直播参数失败 | `liveParamFailed` | |
| 没有要升级的固件 | `noFirmwareToUpgrade` | |
| 下发固件升级失败 | `firmwareDispatchFailed` | |
| OTA 升级超时 | 复用 `upgradeTimeout` | 语义一致 |
| 重命名失败 | `renameFailed` | |
| PETLUX AI Feeder | 非翻译（品牌） | |

### 32. features/device/products/feeder/viewmodels/feeder_audio_viewmodel.dart
| 原文 | 建议 key | 备注 |
|---|---|---|
| 音频播放失败，请稍后重试 | `audioPlayFailed` | |

### 33. features/device/products/feeder/widgets/feeder_control_board.dart
| 原文 | 建议 key | 备注 |
|---|---|---|
| 工作模式说明 | `workModeHelpTitle` | |
| 敞开模式 | 复用 `feederModeOpen` | |
| 仅该模式下支持在控制页手动切换推拉杆的推出与收回。 | `openModeHelp` | |
| 红外模式 | 复用 `feederModeInfrared` | |
| 红外感应到宠物靠近时自动推出，离开后自动收回；该模式下不支持手动推拉。 | `infraredModeHelp` | |
| 猫脸识别 | 复用 `feederModeFaceAi` | |
| 摄像头识别到目标猫咪靠近时自动推出，离开后自动收回；该模式下不支持手动推拉。 | `faceAiModeHelp` | |
| 定时模式（设置页配置） | `timerModeHelp` | |
| 需在敞开模式下执行；到达设定时间段自动推出，结束时自动收回。 | `timerModeHelpDesc` | |
| 我知道了 | 复用 `iUnderstand` | |
| 工作模式 | 复用 `workMode` | |
| 定时 {range} | `timerBadge` | 参数化 |
| 定时已开 | `timerEnabled` | |

### 34. features/device/products/feeder/widgets/feeder_timer_sheet.dart
| 原文 | 建议 key | 备注 |
|---|---|---|
| 定时出粮时间段 | 复用 `feedingTimerRange` | |
| 暂无定时计划，点击右上角图标添加 | `noTimerPlan` | |
| 到达时间推出推杆，结束时自动收回 | `timerDesc` | |
| 选择出粮开始时间 | `selectFeedStartTime` | |
| 选择出粮闭合时间 | `selectFeedEndTime` | |

### 35. features/device/products/feeder/widgets/feeder_wifi_sheet.dart
| 原文 | 建议 key | 备注 |
|---|---|---|
| 网络参数与重置 | `networkParamsReset` | |
| Wi-Fi 名称 | `wifiName` | 与 `wlanName`（含 SSID）区分 |
| 信号强度 | `signalStrength` | 与 `wlanStrength`（含 RSSI）区分 |
| 网络信道 | `networkChannel` | |
| 硬件地址 | `hardwareAddress` | |
| 重置设备网络 | `resetDeviceNetwork` | |
| 重置后设备将断开当前 Wi-Fi 并进入重新配网状态，确认继续？ | `resetNetworkConfirm` | |
| 取消 | 复用 `cancel` | |
| 确认重置 | `confirmReset` | |
| 已发送重置网络指令 | 复用 `resetWifiSuccess` | 语义一致 |

### 36. features/device/products/feeder/widgets/feeder_audio_record_sheet.dart
| 原文 | 建议 key | 备注 |
|---|---|---|
| 呼唤录音{index} | `recordingNameAuto` | 参数化 |
| 请先授予麦克风权限 | `grantMicPermission` | |
| 录音时长不能少于 1 秒 | `recordingTooShort` | |
| 已达到最长 30 秒，自动停止录音 | `recordingReachedLimit` | |
| 本地试听失败 | `previewFailed` | |
| 请先录制 1-30 秒的语音 | `recordFirst` | |
| 请输入录音名称 | `enterRecordingName` | |
| 已上传，正在同步至设备 | `uploadedSyncing` | |
| 录制呼唤语音 | `recordCallVoice` | |
| 正在录音，点击下方按钮结束 | `recordingInProgress` | |
| 录制完成，可试听或重新录制 | `recordingDone` | |
| 支持 1-30 秒语音，点击麦克风开始 | `recordingHint` | |
| 停止 | `stop` | |
| 试听 | `preview` | |
| 结束录音 | `stopRecording` | |
| 重新录制 | `rerecord` | |
| 开始录音 | `startRecording` | |
| 录音名称 | `recordingName` | |
| 上传并同步到设备 | `uploadAndSync` | |

### 37. features/device/products/feeder/widgets/agora_video_widget.dart
| 原文 | 建议 key | 备注 |
|---|---|---|
| 视频连接失败 | `videoConnectFailed` | |
| 设备离线 | `deviceOffline` | |
| 获取直播失败 | `liveFetchFailed` | |
| {tip}，点击重试 | `tapRetry` | 参数化 |
| 等待设备端推流... | `waitingForStream` | |
| 已静音 | `muted` | |
| 声音 | `sound` | |
| 截图 | `screenshot` | |
| 请先授予相册权限以保存截图 | `grantAlbumPermission` | |
| 截图超时，请重试 | `screenshotTimeout` | |
| 截图失败，请稍后重试 | `screenshotFailed` | |
| 截图失败 ({code}) | `screenshotFailedCode` | 参数化 |
| 截图已保存到系统相册 | `screenshotSaved` | |
| 保存相册失败，请检查权限 | `saveAlbumFailed` | |

### 38. features/health/models/health_stats_dto.dart
| 原文 | 建议 key | 备注 |
|---|---|---|
| 日 / 周 / 月 / 年（HealthPeriod.label） | `periodDay` / `periodWeek` / `periodMonth` / `periodYear` | 改为 getLocalizedLabel(S) |
| 较昨日 | `baselinePrevDay` | |
| 较上周日均 | `baselinePrevWeekAvg` | |
| 较上周 | `baselinePrevWeek` | |
| 较上月日均 | `baselinePrevMonthAvg` | |
| 较上月 | `baselinePrevMonth` | |
| 较去年 | `baselinePrevYear` | |
| 较上期 | `baselinePrevPeriod` | |

### 39. features/health/providers/health_stats_provider.dart
| 原文 | 建议 key | 备注 |
|---|---|---|
| {year} 年 | `yearFormat` | 参数化 |
| {year}年{month}月 | `yearMonthFormat` | 参数化 |

### 40. features/health/widgets/health_date_picker_sheet.dart
| 原文 | 建议 key | 备注 |
|---|---|---|
| 选择日期 | `selectDate` | |
| 选择自然周 | `selectWeek` | |
| 选择月份 | `selectMonth` | |
| 选择年份 | `selectYear` | |
| 今年 | `thisYear` | |
| 本月 | `thisMonth` | |
| 今天 | `today` | |
| 日/一/二/三/四/五/六 | `weekdaySun`…`weekdaySat` | 星期表头 |
| {year}年{month}月 | 复用 `yearMonthFormat` | |
| {year} 年 | 复用 `yearFormat` | |
| {month}月 | `monthFormat` | 参数化 |

### 41. features/health/widgets/health_device_picker_sheet.dart
| 原文 | 建议 key | 备注 |
|---|---|---|
| 切换设备 | `switchDevice` | |
| 共 {count} 台 | `totalDevices` | 参数化 |
| 全部 ({count}) | `allDevicesCount` | 参数化 |
| 猫砂盆 ({count}) | `litterBoxFilter` | 参数化 |
| 喂食器 ({count}) | `feederFilter` | 参数化 |
| 智能设备 | `smartDevice` | |
| 智能喂食器 | `smartFeeder` | |
| 智能猫砂盆 | `smartLitterBox` | |
| 当前 | `current` | |
| 在线 | 复用 `online` | |
| 离线 | 复用 `offline` | |

### 42. features/health/pages/health_stats_page.dart
| 原文 | 建议 key | 备注 |
|---|---|---|
| 健康统计 | `healthStats` | |
| 智能设备 | 复用 `smartDevice` | |
| 暂无可统计的智能设备 | `noStatsDevice` | |
| 绑定猫砂盆或喂食器后，即可查看日/周/月/年使用趋势 | `noStatsDeviceSubtitle` | |
| 去添加设备 | `goAddDevice` | |
| 如厕次数 | 复用 `toiletTimes` | |
| 最新体重 | `latestWeight` | |
| 次 | 复用 `timesUnit` | |
| kg | `kgUnit` | |
| g | 复用 `gramUnit` | |
| 进食总量 | `totalFeedAmount` | |
| 进食次数 | `feedCount` | |
| 已归属宠物 {grams}g | `attributedFeed` | 参数化 |
| 未归属 {grams}g | `unattributedFeed` | 参数化 |
| 今日分时段分布 | `todayHourlyDistribution` | |
| {period}趋势统计 | `periodTrend` | 参数化（复用 period*） |
| 进食量 | `feedAmount` | |
| 次数 | `count` | 喂食器指标 |
| 仅支持查看今日 24 小时分布，历史日期展示当日汇总 | `hourlyOnlyToday` | |
| 重新加载 | 复用 `reload` | |
| 持平 | `flat` | 对比差值文案 |

### 43. features/health/widgets/health_bar_chart.dart
| 原文 | 建议 key | 备注 |
|---|---|---|
| 当前周期暂无趋势数据 | `noTrendData` | |

### 44. features/pet/models/pet_dto.dart
| 原文 | 建议 key | 备注 |
|---|---|---|
| 雌性 / 雄性 / 已绝育雌性 / 已绝育雄性（PetSex.label） | `petSexFemale` / `petSexMale` / `petSexNeuteredFemale` / `petSexNeuteredMale` | 改为 getLocalizedLabel(S) |
| 不活跃 / 正常 / 非常活跃（PetActiveness.label） | `activenessLow` / `activenessNormal` / `activenessHigh` | 改为 getLocalizedLabel(S) |
| 未知 | `unknown` | ageStr / 品种兜底复用 |
| 不到1个月 | `ageUnderMonth` | |
| {months} 个月 | `ageMonths` | 参数化 |
| {years} 岁 {months} 个月 | `ageYearsMonths` | 参数化 |
| {years} 岁 | `ageYears` | 参数化 |

### 45. features/pet/pages/pet_list_page.dart
| 原文 | 建议 key | 备注 |
|---|---|---|
| 删除宠物 | `deletePet` | |
| 确定要删除“{name}”的资料吗？此操作无法撤销。 | `deletePetConfirm` | 参数化 |
| 取消 | 复用 `cancel` | |
| 删除 | 复用 `delete` | |
| 爱宠档案 | `petArchive` | 与 user_page 复用 |
| 暂无宠物资料，点击右上角添加 | `noPetEmpty` | |
| 添加宠物 | `addPet` | 与 pet_edit_page 复用 |
| 品种: {breed} · 体重: {weight}kg | `petBreedWeight` | 参数化 |
| 未知 | 复用 `unknown` | |
| 年龄: {age} · 活跃度: {activeness} | `petAgeActiveness` | 参数化 |

### 46. features/pet/pages/pet_edit_page.dart
| 原文 | 建议 key | 备注 |
|---|---|---|
| 已关联喂食器，建议保留 {count} 张清晰侧身照以保证识别速度 | `aiPhotosTooManyHint` | 参数化 |
| 最多只能上传 {count} 张宠物照片 | `maxPhotosHint` | 参数化 |
| 编辑宠物 | `editPet` | |
| 添加宠物 | 复用 `addPet` | |
| 建议上传清晰正面照（含头和前肢），便于识别 | `aiAvatarHint` | |
| 建议上传爱宠清晰正面照（含头和前肢） | `avatarHint` | |
| 猫咪 | `cat` | |
| 狗狗 | `dog` | |
| 名字 | `nameLabel` | |
| 请输入宠物名字 | `enterPetName` | |
| 品种 | `breed` | |
| 请选择品种 | `selectBreed` | |
| 体重 (kg) | `weightKgLabel` | |
| 例如：4.5 | `weightExample` | |
| 生日 | `birthday` | |
| 请选择生日 | `selectBirthday` | |
| 选择宠物出生日期 | `selectBirthDate` | |
| 性别 | `gender` | |
| 活跃程度 | `activenessLabel` | |
| 备注信息 | `remarkInfo` | |
| 选填，如饮食习惯、过敏史等 | `remarkHint` | |
| 保存 | 复用 `save` | |
| 绑定设备 | `boundDevices` | |
| ({count} 台) | 复用 `deviceUnit` | 参数化 |
| 选择设备 | `selectDevice` | 与 feedback_page 复用 |
| 修改绑定 | `modifyBinding` | |
| 暂未绑定智能设备，点击选择 | `noBoundDevice` | |
| 待保存 | `pendingSave` | |
| 主设备 | `primaryDevice` | |
| 默认宠物 | `defaultPet` | |
| 绑定于 {date} | `boundOn` | 参数化 |
| 已复制设备 ID | `deviceIdCopied` | |
| 选择绑定设备（可多选） | `selectBoundDevices` | |
| 可同时关联多台智能设备 | `multiDeviceSubtitle` | |
| 暂无可绑定的智能设备 | `noBindableDevice` | |
| 确定（暂不绑定） | `confirmNoBind` | |
| 确定（已选 {count} 台） | `confirmSelectedDevices` | 参数化 |
| 已关联喂食器，建议将下方照片精简至 2 张以提升识别速度 | `aiTrimPhotosHint` | |
| 已关联喂食器，建议补齐正面头像与 2 张侧身全身照 | `aiCompletePhotosHint` | |
| 照片数量提示 | `photoCountNotice` | |
| 当前已绑定喂食器，宠物照片超过 2 张可能增加设备识别耗时。建议精简为 2 张清晰的左、右侧身全身照，是否先去调整？ | `photoOverLimitContent` | |
| 仍要保存 | `saveAnyway` | |
| 去精简 | `goTrim` | |
| 照片补充提示 | `photoSupplementNotice` | |
| 当前已绑定喂食器，未上传正面头像和侧身照片将影响设备识别效果，是否先去补充？ | `missingBothHint` | |
| 当前已绑定喂食器，未上传清晰正面头像将影响设备识别效果，是否先去补充？ | `missingAvatarHint` | |
| 当前已绑定喂食器，未上传侧身全身照将影响设备识别效果，是否先去补充？ | `missingPhotoHint` | |
| 稍后再传 | `uploadLater` | |
| 去上传 | `goUpload` | |
| 图片正在上传，请稍候 | `uploadingImage` | |
| 请输入宠物昵称 | `enterPetNickname` | |
| 请选择宠物品种 | `selectPetBreed` | |
| 保存失败 | `saveFailed` | |

### 47. features/pet/widgets/breed_picker_sheet.dart
| 原文 | 建议 key | 备注 |
|---|---|---|
| 选择狗狗品种 | `selectDogBreed` | |
| 选择猫咪品种 | `selectCatBreed` | |
| 搜索品种名称或首字母 | `searchBreed` | |
| 重试 | `retry` | |
| 未找到匹配品种 | `noBreedFound` | |

### 48. features/pet/widgets/pet_image_preview.dart
| 原文 | 建议 key | 备注 |
|---|---|---|
| 宠物头像 | `petAvatar` | |
| 删除照片 | `deletePhoto` | |
| 关闭 | `close` | |
| 更换头像 | `replaceAvatar` | |
| 图片加载失败 | `imageLoadFailed` | |

### 49. features/pet/widgets/pet_photo_guide_sheet.dart
| 原文 | 建议 key | 备注 |
|---|---|---|
| 狗狗 / 猫咪 | 复用 `dog` / `cat` | |
| 上传{pet}正面头像 | `uploadFrontAvatar` | 参数化 |
| 上传{pet}侧身 / 全身照 | `uploadSidePhoto` | 参数化 |
| 清晰的正面照（含头和前肢）有助于喂食器更准确地识别爱宠 | `aiAvatarSubtitle` | |
| 建议使用清晰的正面照（含头和前肢），方便展示与区分爱宠档案 | `avatarSubtitle` | |
| 建议上传左、右侧身全身照（最多 2 张），完整清晰识别更快 | `aiPhotoSubtitle` | |
| 建议补充左、右侧身等清晰全身照，完整记录毛色花纹与体型 | `photoSubtitle` | |
| 正面平视，完整拍出头部与前肢 | `guideTipFront` | |
| 光线充足自然，单只宠物入镜 | `guideTipLight` | |
| 适当拉开距离，完整拍出侧身与全身 | `guideTipDistance` | |
| 推荐左、右侧身清晰站姿，主体居中 | `guideTipSidePose` | |
| 逆光过暗、画面模糊或背影遮挡 | `guideTipBadBacklight` | |
| 多只宠物同框，主体不够突出 | `guideTipBadMulti` | |
| 仅拍局部特写或身体被遮挡 | `guideTipBadCloseup` | |
| 多只宠物同框、画面模糊或反光 | `guideTipBadMultiBlur` | |
| 建议构图 | `suggestComposition` | |
| 尽量避免 | `avoidTips` | |
| 我知道了 | 复用 `iUnderstand` | |

### 50. features/pet/widgets/pet_photo_section.dart
| 原文 | 建议 key | 备注 |
|---|---|---|
| 左侧身照 | `leftSidePhoto` | |
| 右侧身照 | `rightSidePhoto` | |
| 补充照片 | `addMorePhoto` | |
| 宠物照片 | `petPhotos` | |
| 拍摄建议 | `shootingGuide` | |
| 左侧身全身 / 右侧身全身 / 正面全身 | `leftSideFull` / `rightSideFull` / `frontFull` | |
| 已关联喂食器，当前照片超过 {count} 张可能影响识别速度，建议点击右上角 × 精简至 {count} 张清晰侧身全身照 | `aiOverLimitHint` | 参数化 |
| 已关联喂食器，建议上传 {count} 张左右侧身清晰全身照（单宠入镜，避免模糊与遮挡）： | `aiPhotoHint` | 参数化 |
| 建议上传清晰侧身或全身照，完整记录爱宠毛色与体型（最多 {count} 张）： | `defaultPhotoHint` | 参数化 |
| 已传满 {count} 张，点击照片可放大预览或删除 | `photoFull` | 参数化 |

### 51. features/user/models/feedback_dto.dart
| 原文 | 建议 key | 备注 |
|---|---|---|
| 使用反馈 / 设备问题（FeedbackKind.label） | `feedbackKindGeneral` / `feedbackKindDevice` | 改为 getLocalizedLabel(S) |
| 待处理 / 处理中 / 已解决 / 已关闭（FeedbackStatus.label） | `feedbackStatusPending` / `feedbackStatusProcessing` / `feedbackStatusResolved` / `feedbackStatusClosed` | 改为 getLocalizedLabel(S) |

### 52. features/user/pages/user_page.dart
| 原文 | 建议 key | 备注 |
|---|---|---|
| 爱宠档案 | 复用 `petArchive` | |
| {count} 只宠物 | `petCountLabel` | 参数化 |
| 未添加 | `notAdded` | |
| 简体中文 | `simplifiedChinese` | 语言名 |
| English | `english` | 语言名 |
| User | 复用 `defaultUserName` | |

### 53. features/user/pages/personal_info_page.dart
| 原文 | 建议 key | 备注 |
|---|---|---|
| 未获取到当前账号 | `accountNotAvailable` | |
| 确定要退出当前账号吗？ | `logoutConfirm` | |

### 54. features/user/pages/about_us_page.dart
| 原文 | 建议 key | 备注 |
|---|---|---|
| 关于我们 | 复用 `aboutUs` | |
| 我们是一家专注于智能宠物产品设计…（第 1 段） | `aboutUsP1` | |
| 我们的使命 | `aboutUsMissionTitle` | |
| 我们相信，利用先进的 AI 技术… | `aboutUsMissionP` | |
| 为什么选择我们？ | `aboutUsWhyTitle` | |
| 全品类产品线 | `aboutUsProductTitle` | |
| 我们的产品覆盖宠物生活的方方面面… | `aboutUsProductP` | |
| 立足全球，贴近本地 | `aboutUsGlobalTitle` | |
| 服务超过 40 个国家和地区… | `aboutUsGlobalP` | |
| 持续创新 | `aboutUsInnovationTitle` | |
| 我们融合人工智能、机器学习和云技术… | `aboutUsInnovationP` | |
| 与我们携手共创未来 | `aboutUsFutureTitle` | |
| 随着对智能宠物产品需求的不断增长… | `aboutUsFutureP` | |
| 让我们携手共进… | `aboutUsFutureP2` | |
| 如果您对我们的产品或服务有任何疑问… | `aboutUsContactP` | |
| 如果您有任何问题或建议… | `aboutUsContactP2` | |
| 电子邮箱: | `emailAddressLabel` | 与 `emailLabel`（邮箱）区分 |
| 官方网站: | `websiteLabel` | |

### 55. features/user/pages/feedback_page.dart
| 原文 | 建议 key | 备注 |
|---|---|---|
| 选择问题设备 | `selectProblemDevice` | |
| 暂不选择 | `notSelect` | |
| 当前暂无已绑定设备 | `noDeviceAvailable` | |
| 请输入问题标题 | `enterFeedbackTitle` | |
| 请填写详细描述 | `enterFeedbackDesc` | |
| 提交成功，感谢您的反馈 | `feedbackSubmitted` | |
| 请描述设备出现的异常现象、发生时间或操作步骤，便于我们快速排查 | `deviceFeedbackHint` | |
| 请详细描述您遇到的问题或改进建议，帮助我们不断优化体验 | `generalFeedbackHint` | |
| 反馈记录 | `feedbackRecords` | 与 feedback_list_page 复用 |
| 反馈类型 | `feedbackType` | |
| 使用反馈 / 设备问题 | 复用 `feedbackKindGeneral` / `feedbackKindDevice` | |
| 关联设备 | `relatedDevice` | |
| 请选择设备 | 复用 `selectDevice` | |
| 反馈内容 | `feedbackContent` | |
| 一句话概括您的问题或建议 | `feedbackTitleHint` | |
| 问题截图 / 照片 | `feedbackImages` | |
| 添加图片 | `addImage` | |
| 选填 | `optional` | |
| 提交反馈 | `submitFeedback` | |

### 56. features/user/pages/feedback_list_page.dart
| 原文 | 建议 key | 备注 |
|---|---|---|
| 反馈记录 | 复用 `feedbackRecords` | |
| 重新加载 | 复用 `reload` | |
| 暂无反馈记录 | `noFeedback` | |
| 使用过程中有任何问题或建议，欢迎随时告诉我们 | `noFeedbackSubtitle` | |
| 去提交反馈 | `goSubmitFeedback` | |
| 全部 | `all` | |
| 待处理 / 处理中 / 已解决 / 已关闭 | 复用 `feedbackStatus*` | |
| 当前暂无“{status}”状态的反馈 | `noFeedbackStatus` | 参数化 |
| 加载中... | `loading` | |
| 继续加载更多 | `continueLoadMore` | |
| 查看全部 | `viewAll` | |
| 加载更多 | 复用 `loadMore` | |
| 已显示全部记录 | `allRecordsShown` | |
| 无标题反馈 | `untitledFeedback` | |
| 已回复 | `replied` | |

### 57. features/user/pages/feedback_detail_page.dart
| 原文 | 建议 key | 备注 |
|---|---|---|
| 反馈详情 | `feedbackDetail` | |
| 未找到该反馈记录 | `feedbackNotFound` | |
| 重新加载 | 复用 `reload` | |
| 反馈回复 | `feedbackReply` | |
| 已关联设备 | `relatedDevice` | 设备名兜底 |
| 该反馈已处理完成。 | `emptyReplyResolved` | |
| 该反馈已关闭。 | `emptyReplyClosed` | |
| 工作人员正在跟进处理中，请耐心等待。 | `emptyReplyProcessing` | |
| 我们已收到您的反馈，将尽快为您核实处理。 | `emptyReplyPending` | |
| 无标题反馈 | 复用 `untitledFeedback` | |

### 58. features/user/viewmodels/user_view_model.dart
| 原文 | 建议 key | 备注 |
|---|---|---|
| 头像上传返回数据异常 | `avatarUploadError` | |
| 未获取到当前账号 | 复用 `accountNotAvailable` | |
| 发送验证码失败 | `sendCodeFailed` | |
| 请输入验证码 | 复用 `enterCode` | |

### 59. features/user/widgets/delete_account_dialog.dart
| 原文 | 建议 key | 备注 |
|---|---|---|
| 注销后账号数据将永久删除且无法恢复。我们将向 {account} 发送验证码以确认操作。 | `deleteAccountConfirm` | 参数化 |
| 确认注销 | `confirmDeleteAccount` | |

### 60. 各 repository（错误提示，经 setError/toast 展示）
| 文件 | 原文 | 建议 key |
|---|---|---|
| pet_repository.dart / health_repository.dart | 未找到有效的家庭信息 | `homeInfoFailed` |
| feedback_repository.dart | 图片上传失败，请稍后重试 | `imageUploadFailed` |
| feedback_repository.dart | 未获取到反馈详情 | `feedbackDetailFailed` |
| feeder_audio_repository.dart | 未获取到家庭信息，请稍后重试 | 复用 `homeInfoFailed` |
| feeder_audio_repository.dart | 服务端返回格式异常，请稍后重试 | `serverFormatError` |
| feeder_audio_repository.dart | 音频上传失败，未返回有效的素材编号 | `audioUploadFailed` |

---

## 三、复用现有 key 汇总（不新增）

`confirm`、`cancel`、`save`、`delete`、`rename`、`done`、`iUnderstand`、`addDevice`、`online`、`offline`、`userAgreement`、`privacyPolicy`、`andText`、`emptyAccountOrPassword`、`enterCode`、`timesUnit`、`secondsUnit`、`deviceOfflineError`、`upgradeTimeout`、`resetWifiSuccess`、`toiletTimes`、`aboutUs`、`user` 等，替换时直接引用对应 `S.xxx`。

## 四、非翻译项说明

- 品牌/产品名：`FULLX PET`、`FULLXPET`、`FULLXPet`、`PETLUX AI Feeder`。
- URL/邮箱：`app_constants.dart` 中的链接与邮箱。
- `debugPrint` 日志、诊断日志（`_addLog`/`_printScanResultDetails`）——建议后续单独处理，暂不纳入。
- 后端数据默认值：`+86`、`CN`、`Asia/Shanghai`、`Unknown Device`、`Unknown User`、`'ALL'`、`'general'`、`'pending'`、`'syncing'`/`'synced'` 等枚举原始值。

> 以上为初步扫描清单，供审核。审核确认后，我将：1) 先向 `app_zh.arb` / `app_en.arb` 追加新 key；2) 再逐个文件替换硬编码为 `S.of(context)!` / `locator<LocaleProvider>().l10n`，并逐文件展示 Diff。









