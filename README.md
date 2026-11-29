# AWS IaC Factory

A standardized, reusable infrastructure-as-code factory for provisioning AWS accounts and resources at scale using Terraform and CloudFormation blueprints.

## 📁 Structure

- **blueprints/** - Reusable infrastructure components (modules, templates)
- **factory/** - Account vending engine and automation logic
- **environments/** - Live deployed infrastructure states
- **governance/** - Policy as code and compliance baselines
- **tests/** - Test harnesses for blueprints and vending
- **.devcontainer/** - Reproducible developer environment
- **.github/workflows/** - CI/CD pipeline definitions

## 🚀 Quick Start

```bash
# Setup development environment
devcontainer open

# Lint and validate
make lint validate

# Run tests
make test

# Format code
make fmt
```

## 📋 Prerequisites

- Terraform >= 1.11.0
- AWS CLI v2
- Docker (for devcontainer)
- asdf or mise (for toolchain management)

**Data platform first-time setup:** see [docs/PREREQUISITES.md](docs/PREREQUISITES.md)
for the one-time steps (state bucket, deployer role, integrations), and
[docs/architecture.drawio](docs/architecture.drawio) for the architecture diagram.

## 📚 Documentation

See individual README.md files in each directory for detailed documentation.

## 🔧 Development

```bash
# Run all checks before committing
make lint test validate

# Format code
make fmt
```

## 📝 License

[Add your license here]
