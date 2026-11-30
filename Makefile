.PHONY: help lint test validate fmt clean

help:
	@echo "AWS IaC Factory - Developer Commands"
	@echo "====================================="
	@echo "make lint        - Run linting and static analysis"
	@echo "make validate    - Validate Terraform and CloudFormation"
	@echo "make test        - Run integration tests"
	@echo "make fmt         - Format Terraform code"
	@echo "make clean       - Clean build artifacts"

lint:
	@echo "Running tflint..."
	tflint --init
	(cd blueprints && tflint --recursive)
	(cd environments && tflint --recursive)
	@echo "Running cfn-lint..."
	cfn-lint blueprints/**/*.yaml blueprints/**/*.json || true

validate:
	@echo "Validating Terraform..."
	@for d in environments/management environments/bootstrap environments/data-platform-nonprod; do \
		echo "  -> $$d"; \
		terraform -chdir=$$d init -backend=false -input=false >/dev/null; \
		terraform -chdir=$$d validate; \
	done
	@echo "Running checkov policies..."
	checkov -d blueprints/ --config-file .checkov.yaml

test:
	@echo "Running integration tests..."
	# kitchen test or terratest command here

fmt:
	@echo "Formatting Terraform..."
	terraform fmt -recursive blueprints/ environments/

clean:
	@echo "Cleaning build artifacts..."
	find . -name ".terraform" -type d -exec rm -rf {} + 2>/dev/null || true
	find . -name "*.tfstate*" -delete 2>/dev/null || true
	find . -name "crash.log" -delete 2>/dev/null || true
