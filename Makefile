UV ?= uv
PYTHON ?= .venv/bin/python
PYTEST ?= .venv/bin/pytest

.PHONY: sync test test-fast test-web ingest features targets dashboard docker-build

sync:
	$(UV) sync --locked --group dev

test:
	$(PYTEST) -q

test-fast:
	$(PYTEST) -q tests/test_ml_contract_config.py tests/test_ml_environment.py tests/test_ml_results_handoff_export.py tests/test_feature_drift.py tests/test_feature_drift_export.py tests/test_feature_drift_sources.py tests/test_ml_dataset_preparation.py tests/test_ml_h1.py tests/test_ml_evaluation.py tests/test_ml_replay.py tests/test_ml_training.py

test-web:
	cd web && PATH="$(CURDIR)/.venv/bin:$$PATH" npm test

ingest:
	$(PYTHON) -m src.ingestion.run --config config/ingestion.yaml

features:
	$(PYTHON) -m src.features.run --config config/features.yaml

targets:
	$(PYTHON) -m src.targets.run --config config/target.yaml

dashboard:
	cd web && PATH="$(CURDIR)/.venv/bin:$$PATH" npm run dev

docker-build:
	docker build -t etf-volatility-pipeline:local .
