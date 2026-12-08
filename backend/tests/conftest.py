import os
import sys
from pathlib import Path

import pytest

# Run the app in mock mode so tests never call a paid AI API or a real database.
os.environ.setdefault("MOCK_AI", "True")
os.environ.setdefault("GROQ_API_KEY", "test-key")
os.environ["SUPABASE_URL"] = ""
os.environ["SUPABASE_SERVICE_KEY"] = ""

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))


@pytest.fixture(scope="session")
def app_module():
    import app as app_module

    return app_module


@pytest.fixture()
def client(app_module):
    app_module.app.config["TESTING"] = True
    return app_module.app.test_client()
