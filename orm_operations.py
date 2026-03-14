import os
import django

# Configurar o ambiente Django
os.environ.setdefault('DJANGO_SETTINGS_MODULE', 'setup.settings')
django.setup()

from sga.models import Pessoa, Aluno, Curso, Turma, Matricula, PreRequisito
from django.db.models import Count

def run_demo():
    print("--- 🚀 Iniciando Demonstração do ORM Django (Baseado no sga_db.sql) ---")

    # --- PARTE 3: Operações CRUD ---

    # 1. Inserção (CREATE) - Inserindo 3 cursos
    print("\n[CREATE] Inserindo cursos...")
    c1 = Curso.objects.create(nome="Desenvolvimento Web", carga_horaria=120, ementa="HTML, CSS, JS e Django")
    c2 = Curso.objects.create(nome="Data Science", carga_horaria=160, ementa="Python, Pandas e Machine Learning")
    c3 = Curso.objects.create(nome="Segurança da Informação", carga_horaria=80, ementa="Criptografia e Redes")
    print(f"Inseridos: {c1}, {c2}, {c3}")

    # 2. Listagem (READ) - Ordenação
    print("\n[READ] Listando cursos ordenados por carga horária:")
    cursos = Curso.objects.all().order_by('-carga_horaria')
    for c in cursos:
        print(f"- {c.nome} ({c.carga_horaria}h)")

    # 3. Atualização (UPDATE)
    print("\n[UPDATE] Atualizando carga horária do curso c1...")
    c1.carga_horaria = 140
    c1.save()
    print(f"Novo curso c1: {c1.nome} - {c1.carga_horaria}h")

    # 4. Remoção (DELETE)
    print("\n[DELETE] Removendo o curso c3...")
    c3_id = c3.id
    c3.delete()
    print(f"Curso ID {c3_id} removido.")

    # Preparando dados para consultas relacionais (Pessoa -> Aluno -> Matricula -> Turma -> Curso)
    p1 = Pessoa.objects.get_or_create(nome="Maria Oliveira", email="maria@email.com")[0]
    a1 = Aluno.objects.get_or_create(matricula="2024999", cr_acumulado=9.0, pessoa=p1)[0]
    
    t1 = Turma.objects.create(
        curso=c1, 
        periodo="2024.2", 
        dias_horarios="Sáb 08:00", 
        vagas_totais=30, 
        local_aula="Sala Virtual 01", 
        status="ABERTA"
    )
    
    m1 = Matricula.objects.create(
        aluno=a1, 
        turma=t1, 
        nota_final=9.8, 
        frequencia=100, 
        situacao="APROVADO"
    )

    # --- PARTE 4: Consultas com Relacionamento ---

    # 1. Consulta Relacional: Listar Alunos e seus respectivos Cursos (via Matrícula -> Turma -> Curso)
    print("\n[JOIN 1] Listando matrículas com dados do Aluno e do Curso:")
    matriculas = Matricula.objects.select_related('aluno__pessoa', 'turma__curso').all()
    for m in matriculas:
        print(f"Aluno: {m.aluno.pessoa.nome} | Curso: {m.turma.curso.nome} | Situação: {m.situacao}")

    # 2. Consulta Relacional: Contagem de turmas por curso (Agregação)
    print("\n[JOIN 2] Contagem de turmas por curso:")
    cursos_com_turmas = Curso.objects.annotate(num_turmas=Count('turmas'))
    for c in cursos_com_turmas:
        print(f"Curso: {c.nome} | Quantidade de Turmas: {c.num_turmas}")

    # 3. Filtro + Ordenação: Alunos com CR >= 8.0 ordenados por nome
    print("\n[FILTER + ORDER] Alunos com CR >= 8.0 ordenados por nome:")
    alunos_top = Aluno.objects.filter(cr_acumulado__gte=8.0).select_related('pessoa').order_by('pessoa__nome')
    for a in alunos_top:
        print(f"- {a.pessoa.nome} (Matrícula: {a.matricula}, CR: {a.cr_acumulado})")

    print("\n--- ✅ Demonstração Finalizada ---")

if __name__ == "__main__":
    run_demo()
