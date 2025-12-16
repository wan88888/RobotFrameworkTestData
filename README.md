# Robot Framework 数据驱动测试项目

使用 Google Sheet 作为测试数据源的 Robot Framework 自动化测试项目。

## 项目结构

```
├── tests/
│   └── LoginTests.robot      # 登录测试套件
├── results/                   # 测试结果输出目录
├── GoogleSheetKeywords.py     # Google Sheet 数据读取库
├── resources.robot            # 通用资源文件
├── requirements.txt           # Python 依赖
└── README.md
```

## 环境准备

### 1. 创建虚拟环境

```bash
python3 -m venv venv
source venv/bin/activate  # Linux/Mac
# 或 venv\Scripts\activate  # Windows
```

### 2. 安装依赖

```bash
pip install -r requirements.txt
```

### 3. 配置 Google Sheet

在 Google Sheet 中创建两个工作表：

**Config 表：**
| Key | Value |
|-----|-------|
| BASE_URL | https://www.saucedemo.com |
| BROWSER | chrome |
| TIMEOUT | 10 |

**LoginData 表：**
| TestCaseID | Username | Password | Expected Result |
|------------|----------|----------|-----------------|
| TC01 | standard_user | secret_sauce | success |
| TC02 | locked_out_user | secret_sauce | failure |

## 运行测试

```bash
# 运行所有测试
robot -d results tests/

# 运行指定标签的测试
robot -d results -i smoke tests/

# 运行指定测试文件
robot -d results tests/LoginTests.robot
```

## 查看报告

测试完成后，在 `results/` 目录下查看：
- `report.html` - 测试报告
- `log.html` - 详细日志
- `screenshots/` - 测试截图

## 环境变量

| 变量名 | 说明 | 默认值 |
|--------|------|--------|
| GOOGLE_SHEET_API_URL | Google Sheet API 地址 | 内置默认地址 |

