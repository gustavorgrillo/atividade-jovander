# Exercicio Pratico - Docker na AWS (EC2 + Git + Persistencia)

Projeto da atividade pratica com Apache + PHP + MySQL no mesmo container, reutilizando a imagem da Aula 07 (`cpxgugu/agenda:1.0`) como base e trazendo os arquivos da aplicacao via Git durante o build.

## Arquitetura

- Apache para servir a aplicacao PHP.
- PHP para o formulario de cadastro de contatos.
- MySQL no mesmo container para armazenar os dados.
- Persistencia aplicada somente ao diretorio `/var/lib/mysql`.
- Arquivos da aplicacao embutidos na imagem por meio de `git clone`, sem volume para PHP/SQL.

## Repositorio Git utilizado

- GitHub: [https://github.com/gustavorgrillo/atividade-jovander](https://github.com/gustavorgrillo/atividade-jovander)

## Arquivos obrigatorios

- `cadastro_contatos.php`
- `banco_contatos.sql`
- `Dockerfile`

## Aplicacao

- Cadastro de nome e telefone.
- Validacao do telefone no formato `(xx) x xxxx-xxxx`.
- Listagem dos contatos ja cadastrados.

## Build da imagem

```bash
docker build -t cpxgugu/agenda:2.0 .
```

## Publicacao no Docker Hub

```bash
docker login
docker push cpxgugu/agenda:2.0
```

Repositorio da imagem no Docker Hub:

- [https://hub.docker.com/r/cpxgugu/agenda](https://hub.docker.com/r/cpxgugu/agenda)

## Execucao na EC2 Ubuntu

Abra a porta `80` no Security Group da instancia e instale o Docker na EC2 Ubuntu usando o repositorio oficial da Docker.

Comandos de instalacao do Docker na EC2 Ubuntu, conforme a documentacao oficial da Docker:

```bash
sudo apt-get update
sudo apt-get install -y ca-certificates curl
sudo install -m 0755 -d /etc/apt/keyrings
sudo curl -fsSL https://download.docker.com/linux/ubuntu/gpg -o /etc/apt/keyrings/docker.asc
sudo chmod a+r /etc/apt/keyrings/docker.asc
echo \
  "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.asc] https://download.docker.com/linux/ubuntu \
  $(. /etc/os-release && echo "${UBUNTU_CODENAME:-$VERSION_CODENAME}") stable" | \
  sudo tee /etc/apt/sources.list.d/docker.list > /dev/null
sudo apt-get update
sudo apt-get install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
sudo systemctl enable docker
sudo systemctl start docker
```

### Comando completo `docker run`

```bash
docker run -d \
  -p 80:80 \
  -v /home/ubuntu/mysql_data:/var/lib/mysql \
  --name meu_container \
  cpxgugu/agenda:2.0
```

## URL de acesso na EC2

- Substitua pelo endereco real da instancia apos o deploy: `http://IP_PUBLICO_DA_EC2`
- Exemplo de acesso esperado: `http://IP_PUBLICO_DA_EC2/cadastro_contatos.php`

## Persistencia do MySQL

- A persistencia foi aplicada somente ao MySQL com `-v /home/ubuntu/mysql_data:/var/lib/mysql`.
- Os arquivos `cadastro_contatos.php` e `banco_contatos.sql` ficam dentro da imagem e sao copiados para `/var/www/html` durante o build.
- Nao ha volume para os arquivos PHP/SQL, atendendo a mudanca pedida na atividade.

## Observacao importante

O GitHub publico do usuario ainda precisa receber estes arquivos para que o `git clone` do Dockerfile funcione diretamente contra o repositiorio remoto. Enquanto isso, o Dockerfile possui um fallback local apenas para validacao nesta maquina, sem alterar o requisito final da atividade.
