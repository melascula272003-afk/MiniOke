"""Storage backends for processed audio."""

from __future__ import annotations

import shutil
import urllib.request
from pathlib import Path
from typing import Protocol


class StorageBackend(Protocol):
    def put(self, local_path: Path, remote_key: str) -> str:
        """Uploads a file and returns its public/storage reference."""
        ...


class LocalStorage:
    """Copies files to a local directory (dry runs, CI, self-hosted)."""

    def __init__(self, root: str | Path):
        self.root = Path(root)

    def put(self, local_path: Path, remote_key: str) -> str:
        destination = self.root / remote_key
        destination.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(local_path, destination)
        return str(destination)


class SupabaseStorage:
    """Uploads to a Supabase Storage bucket with the service role key."""

    def __init__(
        self,
        supabase_url: str,
        service_role_key: str,
        bucket: str = "song-audio",
    ):
        if not supabase_url or not service_role_key:
            raise ValueError(
                "SupabaseStorage requires SUPABASE_URL and SUPABASE_SERVICE_ROLE_KEY"
            )
        self.url = supabase_url.rstrip("/")
        self.key = service_role_key
        self.bucket = bucket

    def put(self, local_path: Path, remote_key: str) -> str:
        url = f"{self.url}/storage/v1/object/{self.bucket}/{remote_key}"
        data = local_path.read_bytes()
        request = urllib.request.Request(
            url,
            data=data,
            method="POST",
            headers={
                "apikey": self.key,
                "Authorization": f"Bearer {self.key}",
                "x-upsert": "true",
                "Content-Type": "application/octet-stream",
            },
        )
        with urllib.request.urlopen(request, timeout=120):
            pass
        return f"{self.bucket}/{remote_key}"
