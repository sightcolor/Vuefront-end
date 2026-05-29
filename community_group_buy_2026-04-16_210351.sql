-- MySQL dump 10.13  Distrib 8.4.4, for Win64 (x86_64)
--
-- Host: 127.0.0.1    Database: community_group_buy
-- ------------------------------------------------------
-- Server version	8.4.4

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!50503 SET NAMES utf8mb4 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

--
-- Table structure for table `commander`
--

DROP TABLE IF EXISTS `commander`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `commander` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '团长ID',
  `username` varchar(50) NOT NULL COMMENT '登录账号(通常为手机号)',
  `password` varchar(100) NOT NULL COMMENT '登录密码',
  `real_name` varchar(50) NOT NULL COMMENT '团长姓名',
  `phone` varchar(20) NOT NULL COMMENT '联系电话',
  `community_name` varchar(100) NOT NULL COMMENT '负责小区/提货点名称',
  `address` varchar(255) NOT NULL COMMENT '详细地址',
  `longitude` decimal(10,6) NOT NULL COMMENT '经度 (高德/百度坐标系)',
  `latitude` decimal(10,6) NOT NULL COMMENT '纬度 (高德/百度坐标系)',
  `status` tinyint DEFAULT '1' COMMENT '状态: 0-禁用, 1-正常',
  `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=18 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='团长(提货点)信息表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `delivery_exception`
--

DROP TABLE IF EXISTS `delivery_exception`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `delivery_exception` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `delivery_record_id` bigint NOT NULL COMMENT '关联的配送节点ID',
  `vehicle_id` bigint NOT NULL COMMENT '上报车辆/司机ID',
  `exception_type` tinyint DEFAULT NULL COMMENT '类型: 1-超时, 2-破损, 3-拒收, 4-车辆故障',
  `description` varchar(255) DEFAULT NULL COMMENT '异常描述',
  `handle_status` tinyint DEFAULT '0' COMMENT '处理状态: 0-待处理, 1-已解决',
  `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '上报时间',
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='配送异常上报表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `delivery_record`
--

DROP TABLE IF EXISTS `delivery_record`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `delivery_record` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '记录ID',
  `route_plan_id` bigint NOT NULL COMMENT '所属路线规划ID',
  `order_id` bigint NOT NULL COMMENT '关联订单ID',
  `visit_sequence` int NOT NULL COMMENT '访问顺序(算法输出的核心序列: 1,2,3...)',
  `eta` datetime NOT NULL COMMENT '预计到达时间(Estimated Time of Arrival)',
  `actual_arrive_time` datetime DEFAULT NULL COMMENT '实际到达/签收时间',
  `status` tinyint DEFAULT '0' COMMENT '节点状态: 0-待配送, 1-已送达, 2-超时送达',
  `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  PRIMARY KEY (`id`),
  KEY `idx_route_plan_id` (`route_plan_id`)
) ENGINE=InnoDB AUTO_INCREMENT=58 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='路线配送节点明细及记录表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `depot`
--

DROP TABLE IF EXISTS `depot`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `depot` (
  `id` bigint NOT NULL COMMENT '固定为1',
  `name` varchar(100) NOT NULL COMMENT '配送中心名称',
  `address` varchar(255) NOT NULL COMMENT '详细地址',
  `lng` decimal(10,6) NOT NULL COMMENT '仓库经度',
  `lat` decimal(10,6) NOT NULL COMMENT '仓库纬度',
  `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='配送中心/起点位置配置表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `order_item`
--

DROP TABLE IF EXISTS `order_item`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `order_item` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `order_id` bigint NOT NULL COMMENT '关联主订单ID',
  `product_id` bigint NOT NULL COMMENT '商品ID',
  `quantity` int NOT NULL COMMENT '购买数量',
  `sub_weight` decimal(10,2) NOT NULL COMMENT '小计重量(单重*数量)',
  PRIMARY KEY (`id`),
  KEY `idx_order_id` (`order_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='订单商品明细表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `orders`
--

DROP TABLE IF EXISTS `orders`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `orders` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '订单ID',
  `order_no` varchar(64) NOT NULL COMMENT '业务订单号(如年月日+流水号)',
  `commander_id` bigint NOT NULL COMMENT '所属团长ID',
  `demand_weight` decimal(10,2) NOT NULL COMMENT '总货物量/需求量(算法核心输入)',
  `lng` decimal(10,6) NOT NULL COMMENT '配送经度(冗余防篡改)',
  `lat` decimal(10,6) NOT NULL COMMENT '配送纬度(冗余防篡改)',
  `window_start_time` datetime NOT NULL COMMENT '时间窗要求-最早到达时间',
  `window_end_time` datetime NOT NULL COMMENT '时间窗要求-最晚到达时间',
  `status` tinyint DEFAULT '0' COMMENT '订单状态: 0-待规划, 1-已规划/待配送, 2-配送中, 3-已完成, 4-异常',
  `remark` varchar(255) DEFAULT NULL COMMENT '团长备注',
  `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '下单时间',
  `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`),
  UNIQUE KEY `order_no` (`order_no`),
  KEY `idx_commander_id` (`commander_id`),
  KEY `idx_status` (`status`)
) ENGINE=InnoDB AUTO_INCREMENT=64 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='社区团购订单聚合表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `product`
--

DROP TABLE IF EXISTS `product`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `product` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `product_name` varchar(100) NOT NULL COMMENT '商品名称',
  `unit_weight` decimal(10,2) NOT NULL COMMENT '单件重量(kg)',
  `price` decimal(10,2) NOT NULL COMMENT '售价',
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='团购商品库';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `route_plan`
--

DROP TABLE IF EXISTS `route_plan`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `route_plan` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '路线规划ID',
  `batch_no` varchar(64) NOT NULL COMMENT '调度批次号(同一批算法运算的结果)',
  `vehicle_id` bigint NOT NULL COMMENT '分配的车辆ID',
  `total_demand` decimal(10,2) DEFAULT '0.00' COMMENT '该路线总载货量',
  `total_distance` decimal(10,2) DEFAULT '0.00' COMMENT '预计总行驶里程(km)',
  `status` tinyint DEFAULT '0' COMMENT '状态: 0-待发车(可人工微调), 1-执行中, 2-已完成',
  `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '规划生成时间',
  PRIMARY KEY (`id`),
  KEY `idx_batch_no` (`batch_no`)
) ENGINE=InnoDB AUTO_INCREMENT=32 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='算法生成的路径规划主表(按车次)';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `sys_admin`
--

DROP TABLE IF EXISTS `sys_admin`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sys_admin` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '主键ID',
  `username` varchar(50) NOT NULL COMMENT '登录账号',
  `password` varchar(100) NOT NULL COMMENT '登录密码(加密)',
  `real_name` varchar(50) DEFAULT NULL COMMENT '管理员姓名',
  `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` datetime DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='系统管理员表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `sys_operation_log`
--

DROP TABLE IF EXISTS `sys_operation_log`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sys_operation_log` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `operator` varchar(50) DEFAULT NULL COMMENT '操作人账号(管理员/团长)',
  `module` varchar(50) DEFAULT NULL COMMENT '操作模块(如:调度中心, 订单管理)',
  `action` varchar(255) DEFAULT NULL COMMENT '操作动作(如:触发智能调度, 修改路线)',
  `ip_address` varchar(50) DEFAULT NULL COMMENT '操作人IP',
  `cost_time` int DEFAULT NULL COMMENT '接口耗时(ms)',
  `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '操作时间',
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='系统操作审计日志表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Table structure for table `vehicle`
--

DROP TABLE IF EXISTS `vehicle`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `vehicle` (
  `id` bigint NOT NULL AUTO_INCREMENT COMMENT '车辆ID',
  `plate_no` varchar(20) NOT NULL COMMENT '车牌号',
  `driver_name` varchar(50) NOT NULL COMMENT '司机姓名',
  `driver_phone` varchar(20) NOT NULL COMMENT '司机电话',
  `max_capacity` decimal(10,2) NOT NULL COMMENT '最大载荷容量(kg/体积, 算法约束条件)',
  `status` tinyint DEFAULT '1' COMMENT '状态: 0-维修/休息, 1-空闲可用, 2-配送中',
  `create_time` datetime DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `vehicle_model` varchar(50) DEFAULT NULL COMMENT '车型',
  `engine_no` varchar(50) DEFAULT NULL COMMENT '发动机号',
  `buy_date` date DEFAULT NULL COMMENT '购买日期',
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=9 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='车辆与司机信息表';
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping routines for database 'community_group_buy'
--
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2026-04-16 21:03:55
