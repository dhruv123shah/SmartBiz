"""Shared Groq model settings for the SmartBiz backend.

Groq retired llama-3.1-8b-instant in August 2026 and recommends openai/gpt-oss-20b as
its replacement. Override the model with the GROQ_MODEL environment variable.
"""
import os

MODEL_NAME = os.getenv("GROQ_MODEL", "openai/gpt-oss-20b")


def use_low_reasoning(client):
    """Ask gpt-oss models to keep their hidden reasoning short.

    gpt-oss models think before they answer; "low" effort keeps replies fast and leaves
    the token budget for the actual answer. Other models are left untouched.
    """
    create = client.chat.completions.create

    def create_with_reasoning(*args, **kwargs):
        if str(kwargs.get("model", "")).startswith("openai/gpt-oss"):
            extra_body = dict(kwargs.get("extra_body") or {})
            extra_body.setdefault("reasoning_effort", "low")
            kwargs["extra_body"] = extra_body
        return create(*args, **kwargs)

    client.chat.completions.create = create_with_reasoning
    return client
