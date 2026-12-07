```
UFCA - UNIVERSIDADE FEDERAL DO CARIRI
ANALISE E DESENVOLVIMENTO DE SISTEMAS - TURMA 2025
DISCIPLINA PROJETO DE BANCO DE DADOS
ALUNO: PABLO HENRIQUE LIMA DE ARAÚJO
PROFESSOR : JAYR ALENCAR PEREIRA
```
# SGA - Sistema de Gestão Acadêmica (Etapa: ORM)


Este projeto implementa o mapeamento objeto-relacional (ORM) para o Sistema de Gestão Acadêmica (SGA), utilizando o **Django ORM** e o banco de dados **PostgreSQL**.

## 📋 Como Executar (Passo a Passo)

1. **Clone o repositório:**
   ```bash
   git clone https://github.com/phpablo/sga.git
   cd sga
   ```

2. **Crie e ative um ambiente virtual (opcional, mas recomendado):**
   ```bash
   python -m venv .venv
   # Windows:
   .venv\Scripts\activate
   # Linux/Mac:
   source .venv/bin/activate
   ```

3. **Instale as dependências:**
   ```bash
   pip install -r requirements.txt
   ```

4. **Configure o banco de dados PostgreSQL:**
   - Crie um banco de dados chamado `sga_db`.
   - Execute o script SQL oficial para criar a estrutura e os dados iniciais:
     ```bash
     psql -U seu_usuario -d sga_db -f sga/sga_db.sql
     ```

## ⚙️ Configuração do Ambiente (.env)

Crie um arquivo `.env` na raiz do projeto e configure as suas credenciais:
```env
DJANGO_SECRET_KEY=sua_chave_secreta
DB_NAME=sga_db
DB_USER=seu_usuario
DB_PASSWORD=sua_senha
DB_HOST=localhost
DB_PORT=5432
```

Para gerar uma `DJANGO_SECRET_KEY` nova, rode:
```bash
python -c "from django.core.management.utils import get_random_secret_key; print(get_random_secret_key())"
```

## 🚀 Comandos de Execução

Para validar todas as operações exigidas (CRUD, JOINs, Filtros), execute o script de demonstração:
```bash
python orm_operations.py
```

## 📝 Exemplos de Uso e Saída

Ao executar o script `orm_operations.py`, você verá uma saída similar a esta no terminal:

```text
--- 🚀 Iniciando Demonstração do ORM Django (Baseado no sga_db.sql) ---

[CREATE] Inserindo cursos...
Inseridos: Desenvolvimento Web, Data Science, Segurança da Informação

[READ] Listando cursos ordenados por carga horária:
- Data Science (160h)
- Desenvolvimento Web (120h)
- Segurança da Informação (80h)

[UPDATE] Atualizando carga horária do curso...
Novo curso: Desenvolvimento Web - 140h

[DELETE] Removendo curso...
Curso ID 15 removido.

[JOIN 1] Listando matrículas com dados do Aluno e do Curso:
Aluno: Ana Souza | Curso: Lógica de Programação | Situação: APROVADO
Aluno: Maria Oliveira | Curso: Desenvolvimento Web | Situação: APROVADO

[JOIN 2] Contagem de turmas por curso:
Curso: Lógica de Programação | Quantidade de Turmas: 1
Curso: Banco de Dados | Quantidade de Turmas: 1

[FILTER + ORDER] Alunos com CR >= 8.0 ordenados por nome:
- Ana Souza (Matrícula: 2024001, CR: 9.50)
- Maria Oliveira (Matrícula: 2024999, CR: 9.00)

--- ✅ Demonstração Finalizada ---
```

## 📂 Arquivos do Projeto

- **[sga/sga_db.sql](sga/sga_db.sql)**: Script SQL (DDL/DML) oficial do banco de dados.
- **[sga/models.py](sga/models.py)**: Mapeamento ORM das classes para o PostgreSQL.
- **[orm_operations.py](sga/orm_operations.py)**: Implementação de CRUD e consultas relacionais.
- **[setup/settings.py](sga/setup/settings.py)**: Configuração central do Django com suporte a variáveis de ambiente.

## ✅ Funcionalidades Implementadas
- [x] Mapeamento de todas as tabelas principais.
- [x] Pelo menos 2 relacionamentos (1-N, N-N).
- [x] CRUD completo (Create, Read, Update, Delete) via ORM.
- [x] Consultas com relacionamento (JOINs).
- [x] Filtros e ordenação.

## 🖼️ Evidências

### Projeto Local
![Projeto Local](evidencias/sga_projeto_local.png)
<br>
<hr>

### Rodando Aplicação
![Rodando Aplicação](evidencias/sga_run_aplicacao.png)

<br>
<hr>

### Resultado da Aplicação 1
![Resultado Aplicação 1](evidencias/sga_running_1.png)

<br>
<hr>

### Resultado da Aplicação 2
![Resultado Aplicação 2](evidencias/sga_running_2.png)

<br>
<hr>

### Resultado da Aplicação 3
![Resultado Aplicação 3](evidencias/sga_running_3.png)
