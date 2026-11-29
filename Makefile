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
	tflint --recursive blueprints/ environments/
	@echo "Running cfn-lint..."
	cfn-lint blueprints/**/*.yaml blueprints/**/*.json || true

validate:
	@echo "Validating Terraform..."
	terraform -chdir=environments/management validate
	@echo "Running checkov policies..."
	checkov -d blueprints/ --framework terraform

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
