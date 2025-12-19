# Instruções de Compilação e Execução com Docker para whats7

Este documento fornece as instruções detalhadas para compilar e executar a aplicação **whats7** utilizando o Docker e o Docker Compose.

## 1. Pré-requisitos

Para executar a aplicação, você precisará ter instalado em seu sistema:

*   **Docker:** Para construir as imagens e gerenciar os contêineres.
*   **Docker Compose:** Para orquestrar os múltiplos serviços (Backend, Frontend, PostgreSQL e Redis).

## 2. Estrutura do Projeto

Os arquivos necessários para o Docker foram criados na raiz do projeto `whats7`:

*   `Dockerfile`: Contém as instruções de compilação multi-stage para o Backend (Node.js/TypeScript) e o Frontend (React/Nginx).
*   `docker-compose.yml`: Define e orquestra os quatro serviços da aplicação: `whaticketdb` (PostgreSQL), `whats7-redis` (Redis), `whats7-backend` e `whats7-frontend`.

## 3. Compilação das Imagens

Navegue até o diretório raiz do projeto `whats7` no seu terminal e execute o comando de build:

```bash
docker compose build
```

Este comando irá:
1.  Construir a imagem do **Backend** (`whats7-backend`), instalando as dependências e compilando o código TypeScript.
2.  Construir a imagem do **Frontend** (`whats7-frontend`), instalando as dependências e gerando os arquivos estáticos do React.

## 4. Execução da Aplicação

Após a compilação, execute a aplicação com o seguinte comando:

```bash
docker compose up -d
```

Este comando irá:
1.  Criar e iniciar os contêineres `whaticketdb` (PostgreSQL) e `whats7-redis` (Redis).
2.  Criar e iniciar o contêiner `whats7-backend`.
3.  Criar e iniciar o contêiner `whats7-frontend`.

A aplicação estará acessível nas seguintes portas:
*   **Frontend:** `http://localhost:3000`
*   **Backend API:** `http://localhost:8080`

## 5. Configuração Inicial do Banco de Dados

O Backend da aplicação utiliza o Sequelize para gerenciar o banco de dados. É necessário executar as migrações e seeds (dados iniciais) para que a aplicação funcione corretamente.

Execute os comandos abaixo **após** a aplicação estar rodando (`docker compose up -d`):

### 5.1. Executar Migrações

As migrações criam a estrutura do banco de dados:

```bash
docker compose exec whats7-backend npx sequelize db:migrate
```

### 5.2. Executar Seeds (Dados Iniciais)

Os seeds populam o banco de dados com dados de teste ou configuração inicial:

```bash
docker compose exec whats7-backend npx sequelize db:seed:all
```

## 6. Variáveis de Ambiente

Todas as variáveis de ambiente necessárias para a comunicação entre os serviços (como `DB_HOST`, `REDIS_URI` e `REACT_APP_BACKEND_URL`) já estão configuradas no arquivo `docker-compose.yml` para usar os nomes dos serviços Docker.

**Atenção:** Se precisar alterar alguma variável, edite a seção `environment` do serviço correspondente no `docker-compose.yml`.

## 7. Parar e Remover Contêineres

Para parar a execução dos contêineres:

```bash
docker compose stop
```

Para parar e remover os contêineres, redes e volumes (incluindo os dados do PostgreSQL):

```bash
docker compose down -v
```
