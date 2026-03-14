# 前端 Vibe Coding 指南 (Vue3 + 高德地图)

这份文档是你用来指导 AI （比如 Cursor、Windsurf 或 GitHub Copilot 等工具）进行**前端 Vibe Coding** 的终极 Prompt。只需将这篇文档丢给 AI，它就能完美契合你刚刚写好的 Java Spring Boot 后端！

---

## 🎯 整体开发背景与规则设定
你是一个顶级的前端全栈工程师和 UI/UX 设计专家，你的任务是为【基于深度强化学习的社区团购智能配送系统】编写前端应用。
1. **主要技术栈**：Vue 3 (Composition API, `<script setup>`), Vite, Vue Router, Pinia。
2. **UI 框架与样式**：请使用 TailwindCSS 配合 Element Plus（或者你认为更现代、更有质感的 UI 库如 Ant Design Vue、Radix Vue）。重点要求：**UI 必须具有高级感（Premium Aesthetic）**。使用玻璃拟物化（Glassmorphism）、平滑的渐变背景、现代化的大圆角卡片、以及丰富的悬浮和过渡微动画，不要做简陋的 MVP，要有科技感！
3. **第三方核心组件**：必须接入 **高德地图 (AMap)** API。用于在调度看板上绘制带有箭头的运单连线。
4. **接口请求**：统一定义 `axios` 拦截器，统一处理 JWT Token 以及后端的标准 `Result` 响应格式。

---

## 🔗 后端交互约定
由于后端已经使用 Java 编写完毕，以下是我们约定的全局交互契约：
* **服务端地址前缀**: `http://localhost:8080` (请在 vite.config.ts 中配置 proxy 代理消除跨域)。
* **全局请求头**: 登录后获取 Token，所有请求需带上 `Authorization: Bearer <Token>`。
* **统一返回结构**：
  ```json
  {
    "code": 200,          // 200表示成功
    "message": "success", 
    "data": {}            // 核心数据都在这里
  }
  ```

---

## 📦 核心页面与功能拆解要求

### 模块一：团长端 (Mobile-First 响应式)
主要服务于社区团长上报次日需要配送的体积/重量。
* **登录页**：高颜值的现代化登录表单，需要角色选择（团长 / 平台管理员）。
* **提单页 (Order Submit)**：包含数字输入框（货物需求重量/体积）、时间选择器（期望收货的时间窗 `windowStartTime` 到 `windowEndTime`）、文字备注。上报按钮必须有明确的 loading 反馈。
  * POST 接口：`/api/commander/order`
* **历史进度看板**：展示该团长的历史提单列表及当前配送状态（时间轴样式展示）。
  * GET 接口：`/api/commander/order/page`

### 模块二：平台调度台 (Admin Dashboard - 大屏质感)
这是本系统的灵魂！！！必须充满未来科技调度中心的 Vibe。
* **左侧面板（待规划池）**：
  * 展示当前系统中**待规划的订单列表**（调用 `/api/admin/order/pool`）。
  * 展示**当前可用的运力车辆**（调用 `/api/admin/vehicle/page`）。
  * 底部放置一个显眼且带有流光特效的【🚀 一键 AI 智能排班】大按钮！
* **点击一键排班触发**：
  * 调用 `/api/admin/dispatch/trigger-ai`，传入选中的 orderIds 数组和 vehicleIds 数组。
  * 展现充满科技感的 Lottie 加载动画，模拟“深度强化学习推演中...”。
  * 拿到返回的 `batchNo`。
* **地图核心可视化区域**：
  * 使用**高德地图**满铺作为页面占位。
  * 拿到 `batchNo` 后，调用 `/api/admin/dispatch/plan/{batchNo}` 获取车辆完整路线详情。
  * **高能要求**：根据接口返回的每辆车的 `nodes`（节点：含有经纬度 lng, lat 和访问顺序 sequence），在地图上打上 Marker，并按顺序绘制带有方向箭头的折线路径！不同的车辆使用不同的鲜明荧光色进行区分。
* **右侧或底部面板（微调介入）**：
  * 列出当前算法生成的路线步骤栈。
  * 支持**鼠标拖拽**（Drag and Drop）交换访问节点的顺序（即人工干预微调）。
  * 拖拽完成后，调用 `/api/admin/dispatch/plan/adjust` 接口保存新的顺序并重新刷新地图连线。

---

## 🚀 给 AI 的行动准则：
请不要给我一堆凌乱的代码片段，请首先梳理你的文件结构布局（例如 views, components, api, router 等），然后优先为我编写 **Vite 配置和 Axios 基础封装**，紧接着一步步输出 **全局布局（Layout）** 与 **平台调度台大屏视图（AdminDashboard.vue）** 的核心代码。在实现高德地图联动绘制部分，请务必保证代码的健壮性和视觉的高级感！
