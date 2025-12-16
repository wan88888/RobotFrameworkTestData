import requests
import logging
import os
from robot.api import logger

# 配置日志
logging.basicConfig(level=logging.INFO)
log = logging.getLogger(__name__)


class GoogleSheetKeywords:
    """Google Sheet 数据读取关键字库"""

    # 默认 API URL，可通过环境变量 GOOGLE_SHEET_API_URL 覆盖
    DEFAULT_API_URL = "https://script.google.com/macros/s/AKfycbyQIAFzZv_NIAQmyG9Hn8vi_8_51DRdWFgNStfAYqp1pUCceB1jkGjByuqr03Zrgm06/exec"

    def __init__(self, timeout=30, max_retries=3):
        """
        初始化 Google Sheet 关键字库
        
        Args:
            timeout: 请求超时时间（秒），默认 30 秒
            max_retries: 最大重试次数，默认 3 次
        """
        self.base_url = os.environ.get("GOOGLE_SHEET_API_URL", self.DEFAULT_API_URL)
        self.timeout = timeout
        self.max_retries = max_retries

    def get_sheet_data(self, sheet_name):
        """
        从 Google Sheet 获取指定工作表的数据
        
        Args:
            sheet_name: 工作表名称
            
        Returns:
            list: 包含所有行数据的列表，每行是一个字典
            
        Raises:
            Exception: 请求失败或数据解析失败时抛出异常
        """
        url = f"{self.base_url}?sheet={sheet_name}"
        logger.info(f"正在获取工作表数据: {sheet_name}")
        
        last_exception = None
        
        for attempt in range(1, self.max_retries + 1):
            try:
                logger.info(f"第 {attempt} 次请求: {url}")
                response = requests.get(url, timeout=self.timeout)
                
                if response.status_code != 200:
                    raise Exception(f"HTTP {response.status_code}: {response.text}")
                
                data = response.json()
                logger.info(f"成功获取 {len(data)} 条数据")
                return data
                
            except requests.exceptions.Timeout as e:
                last_exception = e
                logger.warn(f"请求超时 (尝试 {attempt}/{self.max_retries})")
            except requests.exceptions.RequestException as e:
                last_exception = e
                logger.warn(f"请求失败 (尝试 {attempt}/{self.max_retries}): {e}")
            except ValueError as e:
                # JSON 解析失败
                raise Exception(f"JSON 解析失败: {e}, 响应内容: {response.text[:200]}")
        
        raise Exception(f"获取工作表 '{sheet_name}' 失败，已重试 {self.max_retries} 次: {last_exception}")

    def get_config(self):
        """
        从 Config 工作表获取配置信息
        
        Returns:
            dict: 配置键值对字典
        """
        logger.info("正在加载配置...")
        rows = self.get_sheet_data("Config")
        config = {row["Key"]: row["Value"] for row in rows}
        logger.info(f"配置加载完成: {list(config.keys())}")
        return config
