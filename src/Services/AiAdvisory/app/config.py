from pydantic_settings import BaseSettings, SettingsConfigDict


class Settings(BaseSettings):
    service_name: str = "AgriTrace.AiAdvisory.Api"
    database_url: str = "postgresql://ai_user:ai_dev@localhost:5432/ai_db"
    rabbitmq_url: str = "amqp://agritrace:agritrace_dev@localhost:5672/"
    grounded_answer_timeout_ms: int = 1200
    model_version: str = "stub-v0.1"

    model_config = SettingsConfigDict(env_prefix="AI_", env_file=".env", extra="ignore")


settings = Settings()
