from __future__ import annotations

import io
from typing import BinaryIO

from minio import Minio
from minio.error import S3Error

from app.core.config import settings

_minio_client: Minio | None = None


def _get_client() -> Minio:
    """获取或创建 MinIO 客户端单例。"""
    global _minio_client
    if _minio_client is None:
        _minio_client = Minio(
            endpoint=settings.MINIO_ENDPOINT,
            access_key=settings.MINIO_ACCESS_KEY,
            secret_key=settings.MINIO_SECRET_KEY,
            secure=settings.MINIO_SECURE,
        )
        if not _minio_client.bucket_exists(settings.MINIO_BUCKET):
            _minio_client.make_bucket(settings.MINIO_BUCKET)
    return _minio_client


def upload_file(
    object_name: str,
    data: BinaryIO | bytes,
    length: int = -1,
    content_type: str = "application/octet-stream",
    bucket: str | None = None,
) -> str:
    """上传文件到 MinIO。

    Args:
        object_name: 对象存储路径。
        data: 文件数据（二进制流或 bytes）。
        length: 数据长度，-1 表示未知。
        content_type: MIME 类型。
        bucket: 存储桶名称，默认使用配置值。

    Returns:
        上传后的对象名称。
    """
    client = _get_client()
    target_bucket = bucket or settings.MINIO_BUCKET

    if isinstance(data, bytes):
        data = io.BytesIO(data)
        length = len(data.getvalue())

    client.put_object(
        bucket_name=target_bucket,
        object_name=object_name,
        data=data,
        length=length,
        content_type=content_type,
    )
    return object_name


def download_file(
    object_name: str,
    bucket: str | None = None,
) -> bytes:
    """从 MinIO 下载文件。

    Args:
        object_name: 对象存储路径。
        bucket: 存储桶名称，默认使用配置值。

    Returns:
        文件二进制内容。
    """
    client = _get_client()
    target_bucket = bucket or settings.MINIO_BUCKET

    try:
        response = client.get_object(target_bucket, object_name)
        return response.read()
    finally:
        response.close()
        response.release_conn()


def delete_file(
    object_name: str,
    bucket: str | None = None,
) -> None:
    """从 MinIO 删除文件。

    Args:
        object_name: 对象存储路径。
        bucket: 存储桶名称，默认使用配置值。
    """
    client = _get_client()
    target_bucket = bucket or settings.MINIO_BUCKET
    client.remove_object(target_bucket, object_name)


def get_presigned_url(
    object_name: str,
    expires: int = 3600,
    bucket: str | None = None,
) -> str:
    """获取对象的预签名访问 URL。

    Args:
        object_name: 对象存储路径。
        expires: 链接有效期（秒），默认 3600。
        bucket: 存储桶名称，默认使用配置值。

    Returns:
        预签名 URL 字符串。
    """
    from datetime import timedelta

    client = _get_client()
    target_bucket = bucket or settings.MINIO_BUCKET
    return client.presigned_get_object(
        target_bucket,
        object_name,
        expires=timedelta(seconds=expires),
    )
