# MS-Chat — Rodando com Docker

Este repositório contém um JAR Spring Boot (`ms-chat-1.0.0-SNAPSHOT.jar`) e arquivos `docker-compose` para rodar a aplicação junto com MySQL, Zookeeper e Kafka em containers Docker.

O objetivo deste README é explicar passo-a-passo como subir tudo com Docker (de preferência via Docker Desktop) de forma que os containers apareçam na UI do Docker Desktop.

## Pré-requisitos
- Docker Desktop (Linux) ou Docker Engine com docker-compose compatível.
- Pelo menos ~2GB livres e portas 9095, 9092, 2181, 3306 disponíveis localmente.

## Arquivos principais
- `kafka-compose.yml` — compose para Zookeeper + Kafka (usa volumes nomeados).
- `docker-compose.app.yml` — compose para MySQL + aplicação (usa o JAR presente na raiz).
- `Dockerfile` — imagem da aplicação que copia o JAR e expõe a porta 9095.

## Comandos rápidos

1) (Opcional) Verificar contexts do docker:

```bash
docker context ls
```

2) Se você usa Docker Desktop, garanta que o contexto do CLI aponte para ele antes de subir o stack — por exemplo o contexto costuma ser `desktop-linux`:

```bash
docker context use desktop-linux
```

3) Subir o stack (build + background):

```bash
docker compose -f kafka-compose.yml -f docker-compose.app.yml up -d --build
```

4) Verificar containers em execução:

```bash
docker ps -a
```

5) Teste rápido de saúde da aplicação (actuator):

```bash
curl http://localhost:9095/ms-chat/api/v1/actuator/health
```

6) Ver logs da aplicação:

```bash
docker logs -f ms-chat-app
# ou via compose
docker compose -f kafka-compose.yml -f docker-compose.app.yml logs -f app
```

7) Parar e remover os containers (mantendo dados em volumes):

```bash
docker compose -f kafka-compose.yml -f docker-compose.app.yml down
```

## Observações sobre contexto/Daemon
- O Docker Desktop usa um contexto/daemon próprio (ex.: `desktop-linux`) que pode ser diferente do daemon do sistema (`default` / `unix:///var/run/docker.sock`). Se você criar os containers em outro daemon, o Docker Desktop UI pode não mostrá-los.
- Se os containers não aparecem no Docker Desktop, certifique-se de trocar o contexto para o do Desktop com `docker context use desktop-linux` e subir o stack novamente.
- Alternativamente, se preferir manter os containers no daemon do sistema, use `--context default` nos comandos `docker` para gerenciar esse daemon via CLI.

## Persistência e volumes
- O compose usa volumes nomeados para Zookeeper, Kafka e MySQL (`chat-api_*`). Dados nessas volumes persistem entre remoções de containers.
- Se você usar bind-mounts para diretórios no host (não recomendado aqui), verifique permissões e paths.

## Credenciais e variáveis
- MySQL root: `root` / `foursales` (configurado no `docker-compose.app.yml`).
- Banco criado automaticamente: `chat`.
- A aplicação roda com o `spring` profile `local` por padrão via compose.

## Problemas comuns e troubleshooting
- Porta em uso: se o `docker compose up` falhar por porta ocupada, pare o processo que usa a porta ou ajuste as portas no compose.
- Contexto errado: se Docker Desktop não mostrar containers, verifique `docker context ls` e use `docker context use desktop-linux`.
- Healthcheck: se `curl` retornar 404, confirme o path do actuator (`/ms-chat/api/v1/actuator/health`) e a porta (9095).

## Criar tópico Kafka manualmente (opcional)
Se você precisa criar o tópico `chat-mention-events` manualmente (geralmente o binder consegue criar), execute no host (após o broker subir):

```bash
docker exec -it kafka1 \
  bash -c "kafka-topics.sh --create --bootstrap-server localhost:9092 --replication-factor 1 --partitions 1 --topic chat-mention-events"
```

> Nota: o caminho do utilitário `kafka-topics.sh` depende da imagem (no `wurstmeister/kafka` ele costuma estar disponível no PATH). Ajuste conforme necessário.

## Perguntas / próximos passos
- Quer que eu adicione um script `make` ou `./scripts/up.sh` para automatizar o `up/down` e healthchecks? Posso adicionar se quiser.

---
Gerado automaticamente para instruir como rodar o stack no Docker Desktop. Se quiser, eu já crio um `scripts/` com comandos de conveniência.
