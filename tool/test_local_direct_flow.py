"""Run the two-account test against the started local Supabase stack."""

import json
import os
import subprocess
from urllib.parse import urlparse

status = subprocess.run(
    ["supabase", "status", "-o", "json"],
    capture_output=True,
    text=True,
    check=True,
)
values = json.loads(status.stdout)
url = values.get("API_URL")
if not url or urlparse(url).hostname not in {"127.0.0.1", "localhost", "::1"}:
    raise SystemExit("Start the local Tsuishin Supabase stack first.")

environment = os.environ.copy()
environment.update(
    TSUISHIN_LOCAL_SUPABASE_URL=url,
    TSUISHIN_LOCAL_SUPABASE_PUBLIC_KEY=values.get("PUBLISHABLE_KEY") or values["ANON_KEY"],
    TSUISHIN_LOCAL_SUPABASE_ADMIN_KEY=values.get("SERVICE_ROLE_KEY") or values["SECRET_KEY"],
)
raise SystemExit(subprocess.call(
    ["flutter", "test", "tool/local_direct_flow_test.dart"], env=environment,
))
