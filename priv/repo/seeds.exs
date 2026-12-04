# Script for populating the database. You can run it as:
#
#     mix run priv/repo/seeds.exs
#
# Inside the script, you can read and write to any of your
# repositories directly:
#
#     EnfermedadesApp.Repo.insert!(%EnfermedadesApp.SomeSchema{})
#
# We recommend using the bang functions (`insert!`, `update!`
# and so on) as they will fail if something goes wrong.

# Script to input the data for test the DB
alias EnfermedadesApp.Repo

now = DateTime.utc_now() |> DateTime.truncate(:second)

Repo.insert_all(
  "roles",
  [
    %{id: 1, name: "Admin"},
    %{id: 2, name: "User"},
    %{id: 3, name: "Estudiante"}
  ],
  on_conflict: :nothing
)

admin_hash = Bcrypt.hash_pwd_salt("Admin123*")

Repo.insert_all(
  "users",
  [
    %{
      name: "Administrador",
      email: "admin@crud.com",
      password: admin_hash,
      status: "active",
      role_id: 1,
      created_at: now,
      updated_at: now
    }
  ],
  on_conflict: :nothing
)

enfermedades = [
  %{
    nombre: "Gripe común",
    nombre_cientifico: "Influenza",
    nivel_gravedad: "Leve",
    sintomas: "Fiebre, tos, congestión nasal, dolor de garganta",
    medicamentos: "Paracetamol, Loratadina",
    es_contagiosa: true,
    es_cubierta_por_pos: true,
    requiere_incapacidad: false,
    created_at: now,
    updated_at: now
  },
  %{
    nombre: "COVID-19",
    nombre_cientifico: "SARS-CoV-2",
    nivel_gravedad: "Grave",
    sintomas: "Fiebre, tos seca, dificultad respiratoria, anosmia",
    medicamentos: "Paracetamol, Oxígeno suplementario",
    es_contagiosa: true,
    es_cubierta_por_pos: true,
    requiere_incapacidad: true,
    created_at: now,
    updated_at: now
  },
  %{
    nombre: "Varicela",
    nombre_cientifico: "Varicella zoster",
    nivel_gravedad: "Moderada",
    sintomas: "Erupción cutánea, picazón, fiebre",
    medicamentos: "Aciclovir, Antihistamínicos",
    es_contagiosa: true,
    es_cubierta_por_pos: true,
    requiere_incapacidad: true,
    created_at: now,
    updated_at: now
  },
  %{
    nombre: "Hipertensión arterial",
    nombre_cientifico: "Hipertensión esencial",
    nivel_gravedad: "Moderada",
    sintomas: "Dolor de cabeza, mareo, zumbido en los oídos",
    medicamentos: "Losartán, Enalapril",
    es_contagiosa: false,
    es_cubierta_por_pos: true,
    requiere_incapacidad: false,
    created_at: now,
    updated_at: now
  },
  %{
    nombre: "Diabetes tipo 2",
    nombre_cientifico: "Diabetes mellitus tipo 2",
    nivel_gravedad: "Grave",
    sintomas: "Sed excesiva, fatiga, visión borrosa",
    medicamentos: "Metformina, Insulina",
    es_contagiosa: false,
    es_cubierta_por_pos: true,
    requiere_incapacidad: true,
    created_at: now,
    updated_at: now
  },
  %{
    nombre: "Resfriado común",
    nombre_cientifico: "Rhinovirus",
    nivel_gravedad: "Leve",
    sintomas: "Estornudos, congestión nasal, malestar leve",
    medicamentos: "Descongestionante, Vitamina C",
    es_contagiosa: true,
    es_cubierta_por_pos: false,
    requiere_incapacidad: false,
    created_at: now,
    updated_at: now
  }
]

Repo.insert_all("enfermedades", enfermedades, on_conflict: :nothing)
