# form_cart（课堂作业8 · 交互与状态管理）

第 10 周作业：登录表单双校验 → 状态提升版购物车 → Provider 版购物车（跨页角标）。
运行目标：Windows 桌面（`flutter run -d windows`），release 截图见 `docs/screenshots/`。

## 功能与步骤

1. **登录表单**（`lib/pages/login_page.dart`）
   - 学号：必填 / 长度 10 位 / 正则 `^\d{10}$` 三条规则；
   - 密码：必填 / 不少于 6 位；
   - `validate()` 未通过不跳转，错误提示显示在输入框下方；
   - 通过后走命名路由 `/cart`，用 `arguments` 把学号传入购物车页。
2. **状态提升版购物车**（`lib/pages/lifted_cart_page.dart`）
   - 数量与收藏都在页面 State，商品卡与底部汇总条通过构造入参 + 回调上报共享；
   - 入口：Provider 版 AppBar 的“对比”图标（`/lifted`）。
3. **Provider 版购物车**（`lib/pages/cart_page.dart` + `lib/cart_model.dart`）
   - `ChangeNotifierProvider` 在 `main.dart` 顶层注入；
   - 商品卡 `watch`，加购按钮 `read`；顶部角标与登录页角标共用同一个 `CartModel`，跨页实时同步；
   - “故意实验”开关把底部条改成 `read`：加购后卡片与角标变化，底部条停在切换那一刻。
4. **手势**：单击加购、双击收藏、长按删除（确认弹层）。

## 验证

- `dart analyze lib`：`No issues found!`
- 截图：`login_validation.png`（空值提交被拦截）、`cart_provider.png`（数量/角标/汇总一致）、`gestures.png`（双击收藏 + 长按删除）、`read_experiment.png`（read 不更新）、`lifted_cart.png`（状态提升版）。

## AI 使用标注

本工程由 TraeCode（DeepSeek-V4.1-Flash）按实践指南八辅助生成骨架与逻辑，本人逐行核对并在 Windows 桌面实际运行验证：
- AI 建议：`PopUpMenuButton` 做“状态提升版”入口 → 实测菜单在窗口边缘定位不稳，改为 AppBar 图标按钮；
- AI 建议：read 实验直接 `context.read` → 实测页面仍可能因其他重建刷新数值，改为切换时冻结数值，差异稳定可见；
- AI 未参与截图与结论判断。

## 提交记录

- `feat: login form with validators`
- `feat: cart via lifted state`
- `feat: cart via provider with appbar badge`
- `docs: README 与运行截图`
