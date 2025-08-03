# Sia Renterd Docker Container

Este container executa o renterd da Sia Foundation em Debian slim.

## Primeira configuração

1. **Build da imagem:**
   ```bash
   docker compose build
   ```

2. **Configuração inicial interativa:**
   ```bash
   docker compose run --rm renterd renterd config
   ```
   
   Este comando abrirá o assistente de configuração interativo para criar o arquivo `./config/renterd.yml`.

3. **Ajustar endereços de bind (importante):**
   Edite o arquivo `./config/renterd.yml` e altere:
   ```yaml
   http:
     address: 0.0.0.0:9980  # era localhost:9980
   s3:
     address: 0.0.0.0:8080  # era localhost:8080
   ```
   
   **Por quê?** O renterd por padrão só escuta no localhost, mas dentro do container precisamos que escute em todas as interfaces para ser acessível externamente.

4. **Executar o renterd:**
   ```bash
   docker compose up -d
   ```

## Migração de volumes antigos

Se você já tinha configuração em volumes Docker, pode copiá-los:

```bash
# Parar container se estiver rodando
docker compose down

# Copiar configuração do volume antigo
docker run --rm -v renterd_config:/source -v $(pwd)/config:/dest alpine cp -r /source/. /dest/

# Copiar dados do volume antigo  
docker run --rm -v renterd_data:/source -v $(pwd)/data:/dest alpine cp -r /source/. /dest/

# Remover volumes antigos (opcional)
docker volume rm renterd_config renterd_data
```

## Estrutura

- **Configuração:** `./config/renterd.yml` (diretório local `config/`)
- **Dados:** `./data/` (diretório local com blockchain e contratos)
- **Portas:** 
  - `9980` - API/Web interface principal do renterd
  - `8080` - Gateway S3-compatible para upload de arquivos

## Comandos úteis

- **Ver logs:** `docker compose logs -f`
- **Parar:** `docker compose down`
- **Reconfigurar:** `docker compose run --rm renterd renterd config`
- **Shell no container:** `docker compose exec renterd bash`

## Volumes persistentes

Os dados e configurações são salvos em diretórios locais para melhor portabilidade:
- `./config/`: Arquivo de configuração `renterd.yml`
- `./data/`: Dados do blockchain, contratos e chaves

**Importante:** Estes diretórios contêm informações sensíveis e estão no `.gitignore`

## Observações

- A primeira inicialização pode demorar para sincronizar com a rede Sia
- Certifique-se de fazer backup do arquivo de configuração e das chaves
- O renterd precisa de conectividade com a internet para funcionar
- **Gateway S3:** A porta 8080 fornece uma API compatível com S3 para upload de arquivos
- **Segurança:** O gateway S3 não deve ser exposto diretamente à internet sem um proxy reverso
