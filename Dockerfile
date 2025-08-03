FROM debian:bookworm-slim

# Instalar dependências necessárias
RUN apt-get update && \
    apt-get install -y \
    curl \
    gnupg \
    sudo \
    && rm -rf /var/lib/apt/lists/*

# Adicionar repositório da Sia Foundation
RUN curl -fsSL https://linux.sia.tech/debian/gpg | gpg --dearmor -o /usr/share/keyrings/siafoundation.gpg && \
    chmod 644 /usr/share/keyrings/siafoundation.gpg && \
    echo "deb [signed-by=/usr/share/keyrings/siafoundation.gpg] https://linux.sia.tech/debian bookworm main" > /etc/apt/sources.list.d/siafoundation.list

# Atualizar repositórios e instalar renterd
RUN apt-get update && \
    apt-get install -y renterd && \
    rm -rf /var/lib/apt/lists/*

# # Criar diretórios necessários
# RUN mkdir -p /etc/renterd /var/lib/renterd

# Volumes para configuração e dados
VOLUME ["/etc/renterd", "/var/lib/renterd"]

# Expor portas do renterd
# 9980: API/Web interface principal
# 8080: Gateway S3-compatible
EXPOSE 9980 8080

# Para primeira configuração interativa, use:
# docker run -it --rm -v renterd_config:/etc/renterd -v renterd_data:/var/lib/renterd <image> renterd config

# Para execução normal após configuração:
CMD ["renterd"]
