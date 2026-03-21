# rubocop:disable Rails/SkipsModelValidations
# insert_all is intentional throughout seeds — bulk performance matters more than callbacks here.

BATCH_SIZE = 1_000

FIRST_NAMES = %w[
  Ana Bruno Carlos Daniela Eduardo Fernanda Gabriel Helena Igor Juliana
  Karen Lucas Mariana Nicolas Olivia Pedro Quezia Rafael Sandra Thiago
  Ursula Victor Wanda Xavier Yasmin Zara Beatriz Caio Diego Elisa
].freeze

LAST_NAMES = %w[
  Silva Santos Oliveira Souza Lima Pereira Costa Ferreira Rodrigues Almeida
  Nascimento Carvalho Fernandes Gomes Martins Araújo Rocha Ribeiro Campos Cardoso
].freeze

TURMA_NAMES = %w[
  Alfa Beta Gama Delta Epsilon Zeta Eta Teta Iota Kappa
  Lambda Mi Ni Xi Omicron Pi Ro Sigma Tau Ipsilon
].freeze

SCHOOL_YEARS = %w[1A 1B 2A 2B 3A 3B].freeze
READ_ODDS = [true, false, false].freeze

def random_name(index)
  first = FIRST_NAMES[index % FIRST_NAMES.size]
  last  = LAST_NAMES[(index * 7) % LAST_NAMES.size]
  "#{first} #{last}"
end

def comunicado_rows_for(school_id, idx, now)
  [
    {
      school_id:,
      title: "Reunião de Pais - #{idx + 1}º Bimestre",
      content: 'Convidamos todos os responsáveis para a reunião bimestral de acompanhamento pedagógico.',
      status: Comunicado.statuses[:sent],
      created_at: 2.weeks.ago,
      updated_at: 2.weeks.ago
    },
    {
      school_id:,
      title: "Calendário de Provas - #{idx + 1}º Semestre",
      content: 'Segue em anexo o calendário completo de avaliações para o semestre.',
      status: Comunicado.statuses[:sent],
      created_at: 1.week.ago,
      updated_at: 1.week.ago
    },
    {
      school_id:,
      title: 'Aviso: Feriado Municipal',
      content: 'Informamos que não haverá aula no feriado municipal do próximo dia 15.',
      status: Comunicado.statuses[:draft],
      created_at: now,
      updated_at: now
    }
  ]
end

now = Time.current

Rails.logger.debug '== Cleaning existing data =='
Delivery.delete_all
ComunicadoRecipient.delete_all
Comunicado.delete_all
StudentGuardian.delete_all
StudentTurma.delete_all
Turma.delete_all
Student.delete_all
Guardian.delete_all
School.delete_all

# ── Schools ──────────────────────────────────────────────────────────────────
Rails.logger.debug '== Creating schools =='

School.insert_all([
                    { name: 'Escola Estadual Dom Pedro II', code: 'EP001', created_at: now, updated_at: now },
                    { name: 'Colégio Municipal Tiradentes',   code: 'CM002', created_at: now, updated_at: now },
                    { name: 'Instituto Educacional Palmares', code: 'IE003', created_at: now, updated_at: now }
                  ])

school_ids = School.order(:id).pluck(:id)

# ── Turmas ───────────────────────────────────────────────────────────────────
Rails.logger.debug '== Creating turmas =='

turmas_data = []
turma_counts = [17, 17, 16]

school_ids.each_with_index do |school_id, s_idx|
  turma_counts[s_idx].times do |i|
    year = SCHOOL_YEARS[i % SCHOOL_YEARS.size]
    name = "#{year} #{TURMA_NAMES[i % TURMA_NAMES.size]}"
    code = "#{year}-#{TURMA_NAMES[i % TURMA_NAMES.size].upcase[0, 3]}-S#{s_idx + 1}T#{i}"
    turmas_data << { school_id:, name:, code:, created_at: now, updated_at: now }
  end
end

Turma.insert_all(turmas_data)

turma_ids_by_school = school_ids.index_with do |school_id|
  Turma.where(school_id:).order(:id).pluck(:id)
end

# ── Students ─────────────────────────────────────────────────────────────────
Rails.logger.debug '== Creating 10,000 students =='

STUDENT_COUNT = 10_000

students_data = Array.new(STUDENT_COUNT) do |i|
  {
    name: random_name(i),
    email: "student#{i}@escola.edu.br",
    phone: "119#{format('%08d', i)}",
    created_at: now,
    updated_at: now
  }
end

students_data.each_slice(BATCH_SIZE) { |batch| Student.insert_all(batch) }

student_ids = Student.order(:id).pluck(:id)

# ── Guardians ────────────────────────────────────────────────────────────────
Rails.logger.debug '== Creating 15,000 guardians =='

GUARDIAN_COUNT = 15_000

guardians_data = Array.new(GUARDIAN_COUNT) do |i|
  {
    name: random_name(i + 500),
    email: "guardian#{i}@email.com",
    phone: "112#{format('%08d', i)}",
    created_at: now,
    updated_at: now
  }
end

guardians_data.each_slice(BATCH_SIZE) { |batch| Guardian.insert_all(batch) }

guardian_ids = Guardian.order(:id).pluck(:id)

# ── StudentTurmas ────────────────────────────────────────────────────────────
Rails.logger.debug '== Enrolling students in turmas =='

# Distribute students across schools in thirds, then round-robin across that school's turmas
students_per_school = [
  student_ids[0, 3_334],
  student_ids[3_334, 3_333],
  student_ids[6_667, 3_333]
]

student_turmas_data = []
school_ids.each_with_index do |school_id, s_idx|
  turmas = turma_ids_by_school[school_id]
  students_per_school[s_idx].each_with_index do |student_id, i|
    student_turmas_data << {
      student_id:,
      turma_id: turmas[i % turmas.size],
      created_at: now,
      updated_at: now
    }
  end
end

student_turmas_data.each_slice(BATCH_SIZE) { |batch| StudentTurma.insert_all(batch) }

# ── StudentGuardians ─────────────────────────────────────────────────────────
Rails.logger.debug '== Linking students to guardians =='

student_guardian_data = []

# Every student gets a primary guardian (first 10k guardians, one per student)
student_ids.each_with_index do |student_id, i|
  student_guardian_data << {
    student_id:,
    guardian_id: guardian_ids[i],
    created_at: now,
    updated_at: now
  }
end

# First 5,000 students also get a second guardian (from the remaining 5k guardians)
student_ids.first(5_000).each_with_index do |student_id, i|
  student_guardian_data << {
    student_id:,
    guardian_id: guardian_ids[10_000 + i],
    created_at: now,
    updated_at: now
  }
end

student_guardian_data.each_slice(BATCH_SIZE) { |batch| StudentGuardian.insert_all(batch) }

# ── Comunicados ──────────────────────────────────────────────────────────────
Rails.logger.debug '== Creating comunicados =='

comunicados_data = school_ids.each_with_index.flat_map { |school_id, idx| comunicado_rows_for(school_id, idx, now) }

Comunicado.insert_all(comunicados_data)

all_comunicados  = Comunicado.order(:id).select(:id, :school_id, :status, :updated_at).to_a
sent_comunicados = all_comunicados.select { |c| c.status == 'sent' }

# ── ComunicadoRecipients ─────────────────────────────────────────────────────
Rails.logger.debug '== Creating comunicado recipients =='

recipients_data = sent_comunicados.map do |comunicado|
  {
    comunicado_id: comunicado.id,
    recipient_type: 'School',
    recipient_id: comunicado.school_id,
    created_at: now,
    updated_at: now
  }
end

ComunicadoRecipient.insert_all(recipients_data)

# ── Deliveries ───────────────────────────────────────────────────────────────
Rails.logger.debug '== Creating deliveries for sent comunicados =='

sent_comunicados.each do |comunicado|
  school_index       = school_ids.index(comunicado.school_id)
  school_student_ids = students_per_school[school_index]

  guardian_id_set = Set.new
  StudentGuardian.where(student_id: school_student_ids).pluck(:guardian_id).each do |gid|
    guardian_id_set << gid
  end

  sent_at       = comunicado.updated_at
  delivery_rows = guardian_id_set.map do |guardian_id|
    read_at = READ_ODDS.sample ? sent_at + rand(1..72).hours : nil
    { comunicado_id: comunicado.id, guardian_id:, read_at:, created_at: sent_at, updated_at: sent_at }
  end

  delivery_rows.each_slice(BATCH_SIZE) do |batch|
    Delivery.insert_all(batch, unique_by: %i[comunicado_id guardian_id])
  end

  Rails.logger.debug { "   Comunicado ##{comunicado.id}: #{delivery_rows.size} deliveries" }
end

Rails.logger.debug ''
Rails.logger.debug '== Seed complete =='
Rails.logger.debug { "   Schools:          #{School.count}" }
Rails.logger.debug { "   Turmas:           #{Turma.count}" }
Rails.logger.debug { "   Students:         #{Student.count}" }
Rails.logger.debug { "   Guardians:        #{Guardian.count}" }
Rails.logger.debug { "   StudentTurmas:    #{StudentTurma.count}" }
Rails.logger.debug { "   StudentGuardians: #{StudentGuardian.count}" }
Rails.logger.debug do
  "   Comunicados:      #{Comunicado.count} (#{sent_comunicados.size} sent, #{Comunicado.draft.count} draft)"
end
Rails.logger.debug { "   Deliveries:       #{Delivery.count}" }
# rubocop:enable Rails/SkipsModelValidations
