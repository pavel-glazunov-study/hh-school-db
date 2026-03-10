import os
import random
import uuid
from datetime import datetime, timedelta

import psycopg2
from dotenv import load_dotenv
from faker import Faker

fake = Faker("ru_RU", seed=1)
load_dotenv()

conn = psycopg2.connect(
    dbname="hh_db_lesson",
    user="postgres",
    password=os.getenv("db_password"),
    host="localhost",
    port="5432"
)
cur = conn.cursor()

tables = [
    "application_status_history",
    "applications",
    "resume_portfolio",
    "resume_languages",
    "resume_skills",
    "resume_work_experience",
    "resume_education",
    "resumes",
    "vacancy_skills",
    "skills",
    "organization_staff",
    "organization_address_subways",
    "organization_addresses",
    "organizations",
    "subway_stations",
    "cities",
    "user_roles",
    "users"
]

for table in tables:
    cur.execute(f"TRUNCATE TABLE {table} CASCADE;")
conn.commit()
print("Tables cleared")

NUM_USERS = 5000
NUM_ORGS = 1000
NUM_VACANCIES = 10_000
NUM_RESUMES = 100_000
NUM_APPLICATIONS = 50_000
NUM_CITIES = 70
NUM_SUBWAYS = 100

print("Generating users")
users = []
for i in range(NUM_USERS):
    users.append((
        i + 1,
        fake.unique.phone_number(),
        fake.unique.email(),
        fake.first_name(),
        fake.first_name(),
        fake.last_name(),
        fake.date_of_birth(minimum_age=18, maximum_age=60)
    ))

cur.executemany("""
INSERT INTO users (id, phone, email, first_name, second_name, last_name, birth_date)
VALUES (%s,%s,%s,%s,%s,%s,%s)
""", users)
conn.commit()

print("Generating organizations")
orgs = []
for i in range(NUM_ORGS):
    orgs.append((
        i + 1,
        fake.company(),
        fake.address(),
        None,
        random.choice(["organization", "individual_entrepreneur"]),
        fake.url(),
        fake.text(200),
        fake.image_url(),
        str(random.randint(1000000000, 9999999999)),
        datetime.now(),
        datetime.now(),
        round(random.uniform(3, 5), 2)
    ))

cur.executemany("""
INSERT INTO organizations
(id,title,address,subway_station,organization_type,website_url,
description,logo_url,inn,created_at,updated_at,rating)
VALUES (%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s)
""", orgs)
conn.commit()

print("Generating cities")
cities = []
city_id_map = {}
for i in range(1, NUM_CITIES + 1):
    city_uuid = str(uuid.uuid4())
    cities.append((city_uuid, fake.city()))
    city_id_map[i] = city_uuid

cur.executemany("""
INSERT INTO cities (id, name)
VALUES (%s, %s)
""", cities)
conn.commit()

print("Generating subway stations")
stations = []
station_ids = []
for i in range(NUM_SUBWAYS):
    station_id = str(uuid.uuid4())
    station_ids.append(station_id)
    city_uuid = city_id_map[(i % NUM_CITIES) + 1]
    stations.append((station_id, city_uuid, fake.word()))

cur.executemany("""
INSERT INTO subway_stations (id, city_id, name)
VALUES (%s, %s, %s)
""", stations)
conn.commit()

print("Generating organization addresses")
org_addresses = []
org_address_ids = []
for org_id in range(1, NUM_ORGS + 1):
    for _ in range(random.randint(1, 3)):
        address_id = str(uuid.uuid4())
        org_address_ids.append(address_id)
        org_addresses.append((address_id, fake.address(), org_id))

cur.executemany("""
INSERT INTO organization_addresses (id, address_title, organization_id)
VALUES (%s, %s, %s)
""", org_addresses)
conn.commit()

print("Generating organization_address_subways")
org_address_subways = []
for addr_id in org_address_ids:
    used_stations = set()
    for _ in range(random.randint(1, 2)):
        subway_station_id = random.choice(station_ids)
        if subway_station_id in used_stations:
            continue
        used_stations.add(subway_station_id)
        city_id = next(c_id for (s_id, c_id, _) in stations if s_id == subway_station_id)
        org_address_subways.append((
            addr_id,
            city_id,
            subway_station_id,
            random.randint(5, 30),
            random.randint(5, 40)
        ))

cur.executemany("""
INSERT INTO organization_address_subways
(organization_addresses_id, city_id, subway_station_id, on_foot_road_time_minutes, on_bus_road_time_minutes)
VALUES (%s, %s, %s, %s, %s)
""", org_address_subways)
conn.commit()

print("Generating vacancies")
vacancies = []
vacancy_ids = []
for _ in range(NUM_VACANCIES):
    vacancy_id = str(uuid.uuid4())
    vacancy_ids.append(vacancy_id)
    min_salary = random.randint(40000, 100000)
    max_salary = min_salary + random.randint(10000, 200000)
    vacancies.append((
        vacancy_id,
        fake.job(),
        min_salary,
        max_salary,
        "RUB",
        random.choice(["white", "gray", "black"]),
        random.choice([True, False]),
        random.choice(["not", "year_1", "more_3", "more_6"]),
        random.choice(["full", "part"]),
        None,
        random.choice(["online", "offline", "hybrid"]),
        random.randint(1, NUM_ORGS),
        datetime.now() - timedelta(days=random.randint(0, 365)),
        datetime.now()
    ))

cur.executemany("""
INSERT INTO vacancies
(id,title,min_salary,max_salary,salary_currency,salary_type,
resume_required,required_experience,employment,schedule,
work_format,organization_id,created_at,updated_at)
VALUES (%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s)
""", vacancies)
conn.commit()

# --- Резюме ---
print("Generating resumes")
resumes = []
resume_ids = []
for _ in range(NUM_RESUMES):
    resume_id = str(uuid.uuid4())
    resume_ids.append(resume_id)
    min_salary = random.randint(40000, 90000)
    max_salary = min_salary + random.randint(10000, 150000)
    resumes.append((
        resume_id,
        random.randint(1, NUM_USERS),
        fake.job(),
        min_salary,
        max_salary,
        "RUB",
        random.choice(["full", "part"]),
        None,
        random.choice(["online", "offline", "hybrid"]),
        fake.city(),
        None,
        fake.text(200),
        random.choice(["active", "hidden", "archived"]),
        datetime.now() - timedelta(days=random.randint(0, 365)),
        datetime.now()
    ))

cur.executemany("""
INSERT INTO resumes
(id,user_id,title,min_salary,max_salary,salary_currency,
employment,schedule,work_format,city,subway_station,
about_me,status,created_at,updated_at)
VALUES (%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s)
""", resumes)
conn.commit()

print("Generating applications")
applications_set = set()
for _ in range(NUM_APPLICATIONS):
    while True:
        resume_id = random.choice(resume_ids)
        vacancy_id = random.choice(vacancy_ids)
        key = (resume_id, vacancy_id)
        if key not in applications_set:
            applications_set.add(key)
            break
    cur.execute("""
        INSERT INTO applications
        (id,resume_id,vacancy_id,status,comment,applied_at,viewed_at,responded_at,updated_at)
        VALUES (%s,%s,%s,%s,%s,%s,%s,%s,%s)
    """, (
        str(uuid.uuid4()),
        resume_id,
        vacancy_id,
        random.choice(["new", "viewed", "contacted", "interview", "offer", "rejected"]),
        fake.sentence(),
        datetime.now() - timedelta(days=random.randint(0, 90)),
        None,
        None,
        datetime.now()
    ))

conn.commit()

cur.close()
conn.close()
print("Done!")
