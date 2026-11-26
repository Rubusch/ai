FROM vllm/vllm-openai:latest

# Enable high-performance Xet transfers for Hugging Face Hub downloads
ENV HF_XET_HIGH_PERFORMANCE=1

# Optional: create a directory for custom chat templates if needed later
RUN mkdir -p /app/templates

EXPOSE 8000
