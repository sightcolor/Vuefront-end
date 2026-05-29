


这份接口文档设计紧扣你的**前后端分离 + 算法微服务**架构，按照 RESTful API 规范进行设计。

这份文档不仅可以直接粘贴进你的毕业设计论文（作为《系统详细设计》章节的素材），更是接下来你进行 **Vibe Coding** 时喂给 AI 生成 Spring Boot 代码的完美 Prompt。

为了规范化，我们首先约定全局统一的 JSON 返回格式（`Result` 包装类）：
```json
{
  "code": 200,          // 状态码：200成功，400参数错误，401未登录，500服务器异常
  "message": "success", // 提示信息
  "data": {}            // 实际返回的数据体（对象或数组）
}
```

---

# 社区团购智能配送系统 —— RESTful API 接口文档

## 模块一：认证与基础模块 (Auth & Common)

### 1.1 用户登录
*   **接口路径**: `POST /api/auth/login`
*   **接口描述**: 团长或管理员登录，返回 JWT Token。
*   **请求参数 (Body-JSON)**:
    ```json
    {
      "username": "admin",
      "password": "encrypted_password",
      "role": "ADMIN"  // 可选值: ADMIN(管理员), COMMANDER(团长)
    }
    ```
*   **响应数据 (`data` 字段)**:
    ```json
    {
      "token": "eyJhbGciOiJIUzI1NiJ9...",
      "userId": 1,
      "username": "admin",
      "role": "ADMIN"
    }
    ```

### 1.2 用户注册 (团长入驻申请)
*   **接口路径**: `POST /api/auth/register`
*   **接口描述**: 团长自主注册账号并填报其服务社区位置信息。**注册后账号状态默认为“待审核(0)”，需联系管理员审核通过后方可登录。**
*   **请求参数 (Body-JSON)**:
    ```json
    {
      "username": "commander_01",
      "password": "raw_password",
      "realName": "张三",
      "phone": "13800138000",
      "communityName": "幸福里小区",
      "address": "上海市XX区XX路100号",
      "longitude": 121.4737,
      "latitude": 31.2304
    }
    ```
*   **响应数据**: `200 OK` (成功则 code=200)

---

## 模块二：团长端核心业务 (Commander)

### 2.1 团长上报配送订单
*   **接口路径**: `POST /api/commander/order`
*   **接口描述**: 团长录入每天的团购订单需求量，并指定期望的收货时间窗。
*   **请求Header**: `Authorization: Bearer <token>`
*   **请求参数 (Body-JSON)**:
    ```json
    {
      "demandWeight": 50.5,             // 需求重量/体积
      "windowStartTime": "2026-03-08 08:00:00", // 最早到达时间
      "windowEndTime": "2026-03-08 11:30:00",   // 最晚到达时间
      "remark": "生鲜物品，请尽量早送",
      "longitude": 121.4737,            // 配送目的地经度（支持前端直接选点，不传时默认用社区设置点）
      "latitude": 31.2304               // 配送目的地纬度（支持前端直接选点，不传时默认用社区设置点）
    }
    ```

### 2.2 团长查询历史订单列表
*   **接口路径**: `GET /api/commander/order/page`
*   **接口描述**: 团长分页查询自己的订单状态与配送进度。
*   **请求参数 (Query)**:
    *   `page`: 当前页码 (默认1)
    *   `size`: 每页数量 (默认10)
    *   `status`: 订单状态 (可选: 0-待规划, 1-待配送, 2-配送中, 3-已完成)
*   **响应数据 (`data` 字段)**: 分页列表对象，包含订单详情及当前状态。

---

## 模块三：调度端/管理端基础业务 (Admin - Basic)

### 3.1 车辆资源分页查询
*   **接口路径**: `GET /api/admin/vehicle/page`
*   **接口描述**: 调度员查询当前可用的车辆与司机列表，以备调度使用。
*   **请求参数 (Query)**:
    *   `page`: 当前页码 (默认1)
    *   `size`: 每页数量 (默认10)
    *   `plateNo`: 车牌号 (模糊搜索)
    *   `driverName`: 司机姓名 (模糊搜索)
    *   `status`: 车辆状态 (0-维修, 1-可用, 2-配送中)
*   **响应数据 (`data` 字段)**:
    ```json
    {
      "total": 50,
      "records": [
        {
          "id": 1,
          "plateNo": "京A·88888",
          "vehicleModel": "福田时代",
          "engineNo": "ENG123456",
          "buyDate": "2024-01-01",
          "driverName": "王师傅",
          "driverPhone": "13811112222",
          "maxCapacity": 1500.0,
          "status": 1,
          "createTime": "2024-01-01 10:00:00"
        }
      ]
    }
    ```

### 3.2 车辆资源增删改查
*   **新增车辆**: `POST /api/admin/vehicle`
    *   参数: `plateNo`, `vehicleModel`, `engineNo`, `buyDate`, `driverName`, `driverPhone`, `maxCapacity`
*   **修改车辆**: `PUT /api/admin/vehicle`
    *   参数: `id` (必填), `plateNo`, `vehicleModel`, `engineNo`, `buyDate`, `driverName`, `driverPhone`, `maxCapacity`, `status`
*   **删除车辆**: `DELETE /api/admin/vehicle/{id}`
*   **查询单条详情**: `GET /api/admin/vehicle/{id}`

### 3.3 订单池聚合查询
*   **接口路径**: `GET /api/admin/order/pool`
*   **接口描述**: 调度员查询所有团长上报的、**状态为“待规划(0)”**的订单集合。

### 3.4 查询待审核的团长申请列表
*   **接口路径**: `GET /api/admin/commander/pending`
*   **接口描述**: 管理员获取所有状态为“待审核(0)”的团长注册申请。
*   **响应数据 (`data` 字段)**: 团长实体列表。

### 3.5 审核通过团长申请
*   **接口路径**: `POST /api/admin/commander/approve/{id}`
*   **接口描述**: 管理员审核并激活团长账号。
*   **路径参数**: `id` - 团长ID
*   **响应数据**: `200 OK`

### 3.6 新增管理员账号
*   **接口路径**: `POST /api/admin/sys-admin`
*   **接口描述**: 新增后台管理人员。**注意：仅 ID < 10 的超级管理员有权操作此接口。**
*   **请求参数 (Body-JSON)**:
    ```json
    {
      "username": "new_admin",
      "password": "raw_password",
      "realName": "王五"
    }
    ```
*   **响应数据**: `200 OK`

### 3.7 驳回团长申请
*   **接口路径**: `POST /api/admin/commander/reject/{id}`
*   **接口描述**: 管理员拒绝团长注册申请，账号将被清理或标记为拒绝状态。
*   **路径参数**: `id` - 团长ID
*   **响应数据**: `200 OK`

### 3.8 查询配送中心(起点)信息
*   **接口路径**: `GET /api/admin/depot`
*   **接口描述**: 获取当前系统的配送起点位置信息（总仓/Depot）。用于在地图上标出自提点的起始业务位置。
*   **响应数据 (`data` 字段)**:
    ```json
    {
      "id": 1,
      "name": "社区团购总仓",
      "address": "默认中心地址",
      "lng": 116.3800,
      "lat": 39.9000,
      "updateTime": "2026-04-01 20:00:00"
    }
    ```

### 3.9 更新配送中心(起点)配置
*   **接口路径**: `POST /api/admin/depot`
*   **接口描述**: 管理员通过地图选址后更新配送起点信息。
*   **请求参数 (Body-JSON)**:
    ```json
    {
      "name": "XX区物流周转中心",
      "address": "上海市XX路XX号",
      "lng": 121.4737,
      "lat": 31.2304
    }
    ```
*   **响应数据**: `200 OK`

### 3.10 管理员查询全部历史订单列表
*   **接口路径**: `GET /api/admin/order/page`
*   **接口描述**: 管理员分页查询系统中所有团长上报的订单记录，支持通过状态和订单号筛选。
*   **请求参数 (Query)**:
    *   `page`: 当前页码 (默认1)
    *   `size`: 每页数量 (默认10)
    *   `status`: 订单状态 (0-待规划, 1-已规划, 2-配送中, 3-已完成)
    *   `orderNo`: 业务订单号 (模糊搜索)
*   **响应数据 (`data` 字段)**: 分页列表对象 (`Page<Orders>`)。

---

## 模块四：智能调度核心业务 (Admin - Algorithm Dispatch)
*这是整个系统的核心灵魂所在！*

### 4.1 触发深度强化学习调度 (一键派单)
*   **接口路径**: `POST /api/admin/dispatch/trigger-ai`
*   **接口描述**: 将选中的待规划订单和可用车辆，发送给 Python 强化学习算法引擎进行路径规划。
*   **请求参数 (Body-JSON)**:
    ```json
    {
      "orderIds":[101, 102, 103, 104, 105], // 选中的订单池
      "vehicleIds":[1, 2, 3]                // 选用的车辆池
    }
    ```
*   **响应数据 (`data` 字段)**:
    ```json
    {
      "batchNo": "BATCH20260307001",
      "message": "算法调度成功，共生成3条路线"
    }
    ```

### 4.2 调度批次路线结果查询 (用于地图可视化)
*   **接口路径**: `GET /api/admin/dispatch/plan/{batchNo}`
*   **接口描述**: 获取某次调度批次下所有车辆的具体路线和访问节点（此接口数据直接喂给 Vue3 + 高德地图 API 画线）。
*   **响应数据 (`data` 字段)**:
    ```json[
      {
        "routePlanId": 501,
        "vehicleId": 1,
        "plateNo": "京A·88888",
        "totalDistance": 15.6,
        "nodes":[
          {
            "recordId": 1001,
            "orderId": 101,
            "communityName": "外滩九里",
            "address": "上海市黄浦区中山南路566号",
            "lng": 121.498, 
            "lat": 31.229,
            "visitSequence": 1,      // 访问顺序：第1站
            "eta": "2026-03-08 08:15:00"
          },
          {
            "recordId": 1002,
            "orderId": 105,
            "communityName": "静安豪景",
            "address": "上海市静安区武定路555号",
            "lng": 121.450, 
            "lat": 31.235,
            "visitSequence": 2,      // 访问顺序：第2站
            "eta": "2026-03-08 08:40:00"
          }
        ]
      }
    ]
    ```

### 4.3 路线人工微调 (手动拖拽更新顺序)
*   **接口路径**: `PUT /api/admin/dispatch/plan/adjust`
*   **接口描述**: 调度员在前端拖拽改变了某个路线的配送顺序后，保存调整结果。
*   **请求参数 (Body-JSON)**:
    ```json
    {
      "routePlanId": 501,
      "adjustedNodes":[
        {"recordId": 1002, "newSequence": 1},
        {"recordId": 1001, "newSequence": 2}
      ]
    }
    ```

---

## 模块五：内部微服务通信 (Java <---> Python)
*此接口不暴露给前端，仅用于 Spring Boot 后端调用 Python Flask/FastAPI 算法微服务。*

### 5.1 Python DRL 算法求解接口 (Python端实现)
*   **接口路径**: `POST http://localhost:5000/algo/vrp/solve`
*   **接口描述**: 接收业务端传来的张量数据，利用预训练的深度强化学习模型(如 AM 模型)求解 CVRPTW 问题。
*   **请求参数 (Spring Boot 发送给 Python 的 JSON Payload)**:
    ```json
    {
      "depot": { "lng": 116.3800, "lat": 39.9000 }, // 配送中心/总仓坐标
      "vehicles":[
        { "id": 1, "capacity": 500 },
        { "id": 2, "capacity": 500 }
      ],
      "nodes":[
        {
          "id": 101,
          "lng": 116.397428,
          "lat": 39.90923,
          "demand": 50.5,
          "windowStart": "08:00", // 为方便算法，可转换为相对于发车时间的分钟数
          "windowEnd": "11:30"
        }
      ]
    }
    ```
*   **响应数据 (Python 返回给 Spring Boot 的结果)**:
    ```json
    {
      "status": "success",
      "routes":[
        {
          "vehicle_id": 1,
          "route_sequence": [101, 103, 102], // 订单ID的访问顺序
          "estimated_distance": 12.5
        }
      ]
    }
    ```
