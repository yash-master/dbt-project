"""
Generates synthetic (fully fictional) seed CSVs for the enrollment data
lakehouse demo: partners (universities), programs, students, and a stream
of enrollment status events.

Run: python scripts/generate_seeds.py
Writes to ../seeds/*.csv
"""
import csv
import random
from datetime import date, timedelta
from pathlib import Path

random.seed(42)

SEEDS_DIR = Path(__file__).resolve().parent.parent / "seeds"
SEEDS_DIR.mkdir(exist_ok=True)

PARTNER_NAMES = [
    "Ashcombe University", "Belmont Ridge College", "Cedarhall University",
    "Dunmore State University", "Elderwood College", "Fairview Institute",
    "Grantham University", "Hollyfield College", "Ironwood State University",
    "Juniper Bay University",
]

PROGRAM_NAMES = [
    ("MSN - Family Nurse Practitioner", "Nursing"),
    ("MBA - Healthcare Management", "Business"),
    ("M.Ed. - Curriculum & Instruction", "Education"),
    ("MSW - Social Work", "Social Work"),
    ("MS - Data Analytics", "Technology"),
    ("MPH - Public Health", "Health Sciences"),
    ("MS - Cybersecurity", "Technology"),
    ("Ed.D. - Educational Leadership", "Education"),
    ("MSN - Nurse Educator", "Nursing"),
    ("MBA - General Management", "Business"),
]

FIRST_NAMES = ["Ava", "Liam", "Maya", "Noah", "Zoe", "Ethan", "Priya", "Omar",
               "Grace", "Lucas", "Nina", "Kai", "Sofia", "Mateo", "Ruth", "Diego"]
LAST_NAMES = ["Chen", "Patel", "Garcia", "Nguyen", "Kim", "Brown", "Silva",
              "Johnson", "Okafor", "Rossi", "Muller", "Suzuki", "Khan", "Diaz"]

STATUSES = ["applied", "admitted", "enrolled", "active", "melted", "withdrawn",
            "graduated"]

# 1) partners
partners = []
for i, name in enumerate(PARTNER_NAMES, start=1):
    partners.append({
        "partner_id": f"P{i:03d}",
        "partner_name": name,
        "partner_tier": random.choice(["strategic", "standard", "emerging"]),
        "onboarded_date": (date(2020, 1, 1) + timedelta(days=random.randint(0, 1500))).isoformat(),
    })

# 2) programs (each belongs to a partner)
programs = []
pid = 1
for partner in partners:
    n_programs = random.randint(2, 4)
    for _ in range(n_programs):
        pname, dept = random.choice(PROGRAM_NAMES)
        programs.append({
            "program_id": f"PR{pid:04d}",
            "partner_id": partner["partner_id"],
            "program_name": pname,
            "department": dept,
            "credit_hours": random.choice([30, 36, 42, 48, 60]),
        })
        pid += 1

# 3) students
students = []
for i in range(1, 601):
    students.append({
        "student_id": f"S{i:05d}",
        "first_name": random.choice(FIRST_NAMES),
        "last_name": random.choice(LAST_NAMES),
        "state": random.choice(["NY", "NJ", "CT", "PA", "TX", "CA", "FL", "OH", "GA", "IL"]),
        "birth_year": random.randint(1975, 2004),
    })

# 4) enrollments — one row per student per program they touched, with a
#    status + status_date. This intentionally mimics the shape of a
#    slowly-changing "current status" feed rather than a full event log,
#    which is what the staging/intermediate layers are built to handle.
enrollments = []
eid = 1
for student in students:
    n_programs = random.choices([1, 2], weights=[0.85, 0.15])[0]
    chosen_programs = random.sample(programs, n_programs)
    for program in chosen_programs:
        start = date(2024, 1, 1) + timedelta(days=random.randint(0, 550))
        status = random.choices(
            STATUSES,
            weights=[10, 15, 20, 30, 10, 8, 7],
        )[0]
        enrollments.append({
            "enrollment_id": f"E{eid:06d}",
            "student_id": student["student_id"],
            "program_id": program["program_id"],
            "partner_id": program["partner_id"],
            "status": status,
            "status_date": start.isoformat(),
            "term": random.choice(["2024-SP", "2024-SU", "2024-FA", "2025-SP", "2025-SU"]),
        })
        eid += 1


def write_csv(filename, rows, fieldnames):
    with open(SEEDS_DIR / filename, "w", newline="") as f:
        writer = csv.DictWriter(f, fieldnames=fieldnames)
        writer.writeheader()
        writer.writerows(rows)
    print(f"wrote {len(rows)} rows -> {filename}")


write_csv("raw_partners.csv", partners, list(partners[0].keys()))
write_csv("raw_programs.csv", programs, list(programs[0].keys()))
write_csv("raw_students.csv", students, list(students[0].keys()))
write_csv("raw_enrollments.csv", enrollments, list(enrollments[0].keys()))
