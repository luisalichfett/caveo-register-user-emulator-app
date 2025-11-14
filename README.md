# Cadastro De Usuário Emulator

Sistema de cadastro de usuários que simula operações de registro, validação e gerenciamento de dados de usuários.

## Frontend

O frontend da aplicação foi desenvolvido com foco em usabilidade e responsividade, proporcionando uma interface intuitiva para o cadastro e gerenciamento de usuários.

### Tecnologias Utilizadas

- **React**: Biblioteca TypeScript para construção da interface
- **TypeScript**: Lógica de interação e validação do lado do cliente
- **Styled Components**: Estilização de componentes com CSS-in-TS

### Funcionalidades

- Formulário de cadastro com validação de campos
- Exibição de mensagens de erro e sucesso
- Interface responsiva para diferentes dispositivos
- Comunicação com a API backend para operações CRUD

### Scripts Disponíveis

No diretório do projeto, você pode executar:

#### `yarn start`

Executa o aplicativo no modo de desenvolvimento.\
Abra [http://localhost:3000](http://localhost:3000) para visualizá-lo no navegador.

A página recarregará se você fizer edições.\
Você também verá quaisquer erros de lint no console.

#### `yarn test`

Inicia o executor de testes no modo de observação interativo.\
Veja a seção sobre [running tests](https://facebook.github.io/create-react-app/docs/running-tests) para mais informações.

#### `yarn build`

Compila o aplicativo para produção na pasta `build`.\
Ele agrupa corretamente o React no modo de produção e otimiza a compilação para o melhor desempenho.

A compilação é minificada e os nomes de arquivo incluem os hashes.\
Seu aplicativo está pronto para ser implantado!

Veja a seção sobre [deployment](https://facebook.github.io/create-react-app/docs/deployment) para mais informações.

#### `yarn eject`

**Nota: esta é uma operação irreversível. Uma vez que você execute `eject`, você não pode voltar atrás!**

Se você não estiver satisfeito com a ferramenta de compilação e as escolhas de configuração, você pode executar `eject` a qualquer momento. Este comando removerá a única dependência de compilação do seu projeto.

Em vez disso, ele copiará todos os arquivos de configuração e as dependências transitivas (webpack, Babel, ESLint, etc) diretamente para o seu projeto para que você tenha controle total sobre eles. Todos os comandos, exceto `eject`, ainda funcionarão, mas eles apontarão para os scripts copiados para que você possa ajustá-los. A partir deste ponto você está por conta própria.

Você não precisa usar `eject`. O conjunto de recursos selecionados é adequado para implantações pequenas e médias, e você não deve se sentir obrigado a usar este recurso. No entanto, entendemos que esta ferramenta não seria útil se você não pudesse personalizá-la quando estiver pronto para isso.

### Instalação

#### Pré-requisitos

1. **Instalar Node.js**

   - Acesse [nodejs.org](https://nodejs.org/)
   - Baixe e instale a versão LTS (Long Term Support)
   - Verifique a instalação executando:
     ```bash
     node --version
     npm --version
     ```

2. **Instalar Yarn**
   - Após instalar o Node.js, instale o Yarn globalmente:
     ```bash
     npm install -g yarn
     ```
   - Verifique a instalação:
     ```bash
     yarn --version
     ```

#### Configuração do Projeto

1. Clone o repositório
2. Navegue até o diretório do frontend
3. Instale as dependências:
   ```bash
   yarn install
   ```
4. Execute o projeto:
   ```bash
   yarn start
   ```

## Backend

O backend da aplicação foi desenvolvido para gerenciar as operações de cadastro, validação e armazenamento de dados de usuários de forma segura e eficiente.

### Tecnologias Utilizadas

- **FastAPI**: Framework para construção da API RESTful
- **PostgreSQL**: Banco de dados relacional para armazenamento de dados

### Funcionalidades

- API RESTful para operações CRUD de usuários
- Validação de dados no servidor
- Tratamento de erros e exceções
- Integração com banco de dados para persistência

### Endpoints da API

- `POST /api/users` - Criar novo usuário
- `GET /api/users` - Listar todos os usuários
- `GET /api/users/:id` - Buscar usuário por ID
- `GET /api/users?email={email}` - Buscar usuário por email

### Scripts Disponíveis

#### `uvicorn main:app --host 0.0.0.0 --port 8000`

Inicia o servidor Uvicorn servindo a aplicação FastAPI em 0.0.0.0:8000. Execute a partir do diretório `backend/server` com o ambiente virtual ativado. Para desenvolvimento, pode adicionar `--reload`.

### Instalação

#### Pré-requisitos

1. **FastAPI**

   - Instale Python 3.12 ou superior

   - Crie um ambiente virtual e ative-o:

     ```bash
     cd backend
     python3.12 -m venv venv
     source venv/bin/activate
     ```

   - Instale o FastAPI e suas dependências:

     ```bash
     pip install --no-cache-dir -r requirements.txt
     ```

   - Verifique a instalação executando:
     ```bash
     uvicorn --version
     ```

2. **PostgreSQL**
   - Instalação rápida:
     ```bash
     # macOS (Homebrew)
     brew install postgresql
     # Ubuntu/Debian
     sudo apt install postgresql
     ```
     - Verifique a instalação:
     ```bash
     psql --version
     ```

## Infraestrutura

Esta seção descreve os artefatos de infraestrutura do projeto e como instalar/rodar as ferramentas necessárias localmente.

### Visão geral dos componentes

- Dockerfile

  - Define como construir imagens para serviços (frontend/backend).
  - Local: `./backend/Dockerfile`, `./frontend/Dockerfile`.

- docker-compose.yml

  - Orquestra múltiplos contêineres em desenvolvimento (API, DB, reverse-proxy).
  - Local: `docker-compose.yml`.

- Terraform

  - Provisionamento de infraestrutura em cloud (VPC, instâncias, bancos, registries).
  - Local: `./terraform/*` com módulos e `main.tf`.

- Helm charts

  - Pacotes para deployment (templates em `helm/`).

- Kubernetes manifests (k8s)

  - Manifests CRDs/Manifests usados pelos charts.

- k3d

  - Cluster k3s leve para desenvolvimento local (compatível com Helm e kubectl).

- Makefile
  - Targets comuns: build, up, dev, deploy, tf-plan, tf-apply, helm-install, clean.

### Instalar as ferramentas (macOS / Ubuntu)

- Docker + Docker Compose

  - macOS (Homebrew):
    ```bash
    brew install --cask docker
    ```
  - Ubuntu:
    ```bash
    sudo apt update
    sudo apt install -y ca-certificates curl gnupg lsb-release
    curl -fsSL https://download.docker.com/linux/ubuntu/gpg | sudo gpg --dearmor -o /usr/share/keyrings/docker-archive-keyring.gpg
    echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/docker-archive-keyring.gpg] https://download.docker.com/linux/ubuntu $(lsb_release -cs) stable" | sudo tee /etc/apt/sources.list.d/docker.list > /dev/null
    sudo apt update
    sudo apt install -y docker-ce docker-ce-cli containerd.io
    ```
  - Verificar:
    ```bash
    docker --version
    docker compose version
    ```

- Terraform

  - macOS:
    ```bash
    brew tap hashicorp/tap
    brew install hashicorp/tap/terraform
    ```
  - Ubuntu (binário):
    ```bash
    curl -fsSL https://releases.hashicorp.com/terraform/1.?./terraform_1.?.?_linux_amd64.zip -o terraform.zip
    unzip terraform.zip && sudo mv terraform /usr/local/bin/
    ```
  - Verificar:
    ```bash
    terraform version
    ```

- kubectl

  - macOS:
    ```bash
    brew install kubectl
    ```
  - Ubuntu:
    ```bash
    sudo apt-get update && sudo apt-get install -y kubectl
    ```
  - Verificar: `kubectl version --client`

- Helm

  - macOS:
    ```bash
    brew install helmsman
    ```
  - Ubuntu:
    ```bash
    curl https://baltocdn.com/helm/signing.asc | sudo apt-key add -
    sudo apt-get install apt-transport-https --yes
    echo "deb https://baltocdn.com/helm/stable/debian/ all main" | sudo tee /etc/apt/sources.list.d/helm-stable-debian.list
    sudo apt-get update
    sudo apt-get install helm
    ```
  - Verificar: `helm version`

- k3d

  - macOS:
    ```bash
    brew install k3d
    ```
  - Ubuntu:
    ```bash
    curl -s https://raw.githubusercontent.com/k3d-io/k3d/main/install.sh | bash
    ```
  - Verificar: `k3d --version`

- Make
  - macOS: já disponível via Xcode tools; ou `brew install make`
  - Ubuntu:
    ```bash
    sudo apt install -y make
    ```
  - Verificar: `make --version`

## Rodar Aplicação

### Em Desenvolvimento

```bash
make dot-env
make docker-build
make k3d-create
make tf-apply-all
make k3d-import
make helm-import
make kubectl-pods
```

### Em Produção

```bash
make dot-env
make docker-build
make k3d-create
make tf-apply-all
make docker-push-registry
make helm-registry
```

> Observação: para saber mais sobre cada comando `make`, rode o comando `make help`.
