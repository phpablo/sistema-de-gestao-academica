from django.db import models

class Pessoa(models.Model):
    id = models.AutoField(primary_key=True)
    nome = models.CharField(max_length=100)
    email = models.EmailField(max_length=100, unique=True)

    class Meta:
        db_table = 'pessoa'

    def __str__(self):
        return self.nome

class Curso(models.Model):
    id = models.AutoField(primary_key=True)
    nome = models.CharField(max_length=100)
    carga_horaria = models.IntegerField()
    ementa = models.TextField(null=True, blank=True)

    class Meta:
        db_table = 'curso'

    def __str__(self):
        return self.nome

class Turma(models.Model):
    id = models.AutoField(primary_key=True)
    periodo = models.CharField(max_length=100, null=True, blank=True)
    dias_horarios = models.CharField(max_length=100, null=True, blank=True)
    vagas_totais = models.IntegerField(null=True, blank=True)
    local_aula = models.CharField(max_length=100, null=True, blank=True)
    status = models.CharField(max_length=100, default='ABERTA')
    curso = models.ForeignKey(Curso, on_delete=models.RESTRICT, db_column='id_curso', related_name='turmas')

    class Meta:
        db_table = 'turma'

    def __str__(self):
        return f"Turma {self.id} - {self.curso.nome}"

class Aluno(models.Model):
    id = models.AutoField(primary_key=True)
    matricula = models.CharField(max_length=100, unique=True)
    cr_acumulado = models.DecimalField(max_digits=5, decimal_places=2, null=True, blank=True)
    pessoa = models.ForeignKey(Pessoa, on_delete=models.RESTRICT, db_column='id_pessoa', related_name='aluno')

    class Meta:
        db_table = 'aluno'

    def __str__(self):
        return f"{self.matricula} - {self.pessoa.nome if self.pessoa else 'Sem nome'}"

class Matricula(models.Model):
    id = models.AutoField(primary_key=True)
    nota_final = models.DecimalField(max_digits=4, decimal_places=2, null=True, blank=True)
    frequencia = models.IntegerField(null=True, blank=True)
    situacao = models.CharField(max_length=100, default='CURSANDO')
    aluno = models.ForeignKey(Aluno, on_delete=models.RESTRICT, db_column='id_aluno', related_name='matriculas')
    turma = models.ForeignKey(Turma, on_delete=models.RESTRICT, db_column='id_turma', related_name='matriculas')

    class Meta:
        db_table = 'matricula'

    def __str__(self):
        return f"Matrícula {self.id}: {self.aluno.matricula} em {self.turma.curso.nome}"

class PreRequisito(models.Model):
    id = models.AutoField(primary_key=True)
    curso_principal = models.ForeignKey(Curso, on_delete=models.CASCADE, db_column='id_curso_principal', related_name='pre_requisitos')
    curso_necessario = models.ForeignKey(Curso, on_delete=models.CASCADE, db_column='id_curso_necessario', related_name='e_pre_requisito_de')

    class Meta:
        db_table = 'pre_requisito'

    def __str__(self):
        return f"{self.curso_principal.nome} exige {self.curso_necessario.nome}"

class LogOperacoes(models.Model):
    id = models.AutoField(primary_key=True)
    tabela_afetada = models.CharField(max_length=50, null=True, blank=True)
    acao = models.CharField(max_length=50, null=True, blank=True)
    data_hora = models.DateTimeField(auto_now_add=True)

    class Meta:
        db_table = 'log_operacoes'
        managed = False
