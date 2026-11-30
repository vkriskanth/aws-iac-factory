FROM mcr.microsoft.com/devcontainers/base:ubuntu-22.04

# Install Terraform
RUN apt-get update && apt-get install -y \
    unzip \
    wget \
    git \
    curl \
    jq \
    && rm -rf /var/lib/apt/lists/*

# Architecture-aware downloads (arm64 on Apple Silicon, amd64 elsewhere)
ARG TARGETARCH

# Install Terraform
RUN ARCH="${TARGETARCH:-$(dpkg --print-architecture)}" && \
    wget https://releases.hashicorp.com/terraform/1.11.0/terraform_1.11.0_linux_${ARCH}.zip && \
    unzip -o terraform_1.11.0_linux_${ARCH}.zip -d /usr/local/bin && \
    rm terraform_1.11.0_linux_${ARCH}.zip

# Install AWS CLI v2
RUN ARCH="$(uname -m)" && \
    curl "https://awscli.amazonaws.com/awscli-exe-linux-${ARCH}.zip" -o "awscliv2.zip" && \
    unzip -o awscliv2.zip && \
    ./aws/install --update && \
    rm -rf aws awscliv2.zip

# Install checkov
RUN apt-get update && apt-get install -y \
    python3-pip \
    && pip install checkov \
    && rm -rf /var/lib/apt/lists/*

# Install tflint
RUN ARCH="${TARGETARCH:-$(dpkg --print-architecture)}" && \
    wget https://github.com/terraform-linters/tflint/releases/download/v0.50.3/tflint_linux_${ARCH}.zip && \
    unzip -o tflint_linux_${ARCH}.zip -d /usr/local/bin && \
    rm tflint_linux_${ARCH}.zip

# Install GitHub CLI (gh) from the official apt repo
RUN mkdir -p -m 755 /etc/apt/keyrings && \
    wget -qO /etc/apt/keyrings/githubcli-archive-keyring.gpg https://cli.github.com/packages/githubcli-archive-keyring.gpg && \
    chmod go+r /etc/apt/keyrings/githubcli-archive-keyring.gpg && \
    echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/githubcli-archive-keyring.gpg] https://cli.github.com/packages stable main" > /etc/apt/sources.list.d/github-cli.list && \
    apt-get update && apt-get install -y gh && \
    rm -rf /var/lib/apt/lists/*

# Install Node.js (required for Claude Code CLI)
# (Ubuntu 22.04's apt nodejs is v12, too old; use NodeSource 20)
RUN curl -fsSL https://deb.nodesource.com/setup_20.x | bash - && \
    apt-get install -y nodejs && \
    rm -rf /var/lib/apt/lists/*

# Install Claude Code CLI
RUN npm install -g @anthropic-ai/claude-code

# Ensure vscode user owns necessary directories
USER vscode
RUN mkdir -p /home/vscode/.claude && \
    mkdir -p /home/vscode/.aws
