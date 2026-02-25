from __future__ import annotations

from pydantic_settings import BaseSettings


class Settings(BaseSettings):
    """应用全局配置，从环境变量或 .env 文件加载。"""

    DATABASE_URL: str = "mysql+aiomysql://root:password@localhost:3306/fly_ai"
    REDIS_URL: str = "redis://localhost:6379/0"

    MINIO_ENDPOINT: str = "localhost:9000"
    MINIO_ACCESS_KEY: str = "minioadmin"
    MINIO_SECRET_KEY: str = "minioadmin"
    MINIO_BUCKET: str = "fly-ai"
    MINIO_SECURE: bool = False

    JWT_SECRET_KEY: str = "change-me-in-production"
    JWT_ALGORITHM: str = "HS256"
    JWT_EXPIRE_MINUTES: int = 1440

    MEDIA_SERVER_URL: str = "http://localhost:80"
    MEDIA_SERVER_SECRET: str = ""

    SMS_ACCESS_KEY_ID: str = ""
    SMS_ACCESS_KEY_SECRET: str = ""

    WECHAT_APP_ID: str = ""
    WECHAT_APP_SECRET: str = ""
    WECHAT_REDIRECT_URI: str = "http://localhost:8000/api/v1/auth/wechat/callback"
    CLIENT_BASE_URL: str = "http://localhost:5173"

    EMAIL_HOST: str = "smtp.example.com"
    EMAIL_PORT: int = 465
    EMAIL_USERNAME: str = ""
    EMAIL_PASSWORD: str = ""

    CELERY_BROKER_URL: str = "redis://localhost:6379/1"

    VIDEO_STORAGE_MAX_GB: int = 50

    SNOWFLAKE_WORKER_ID: int = 1
    SNOWFLAKE_DATACENTER_ID: int = 1

    DEBUG: bool = False

    model_config = {
        "env_file": ".env",
        "env_file_encoding": "utf-8",
        "case_sensitive": True,
    }


settings = Settings()
