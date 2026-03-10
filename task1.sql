create database hh_db_lesson;

create type organization_type_enum as enum ('organization', 'individual_entrepreneur');
create type user_role_enum as enum ('founder', 'user', 'hh', 'organization_lead', 'admin', 'system');
create type organization_role_enum as enum ('owner','hr','recruiter','viewer');
create type salary_type_enum as enum ('white', 'gray', 'black');
create type required_experience as enum ('not', 'year_1', 'more_3', 'more_6');
create type subway_station as enum ('all subways stations :)');
create type employment_type_enum as enum ('full', 'part');
create type schedule_type_enum as enum ('...');
create type format_type_enum as enum ('online', 'offline', 'hybrid');
create type gender_enum as enum ('male', 'female', 'not_specified');
create type education_level_enum as enum ('secondary', 'bachelor', 'master', 'phd', 'incomplete_higher');
create type language_level_enum as enum ('a1', 'a2', 'b1', 'b2', 'c1', 'c2', 'native');
create type resume_status_enum as enum ('active', 'hidden', 'archived');
create type application_status_enum as enum ('new', 'viewed', 'contacted', 'interview', 'offer', 'rejected', 'withdrawn', 'hired');


-- ПОЛЬЗОВАТЕЛЕЙ --
create table users
(
    id          int primary key,
    phone       varchar unique,
    email       varchar unique,
    first_name  varchar not null,
    second_name varchar not null,
    last_name   varchar,
    birth_date  date    not null,

    created_at  timestamp default now(),
    updated_at  timestamp default now()
);
create table user_roles
(
    user_id int,
    role    user_role_enum,

    primary key (user_id, role),

    foreign key (user_id) references users (id)
);


-- ОРГАНИЗАЦИИ --
create table organizations
(
    id                int primary key,
    title             varchar,
    address           varchar,
    subway_station    varchar null,
    organization_type organization_type_enum,
    website_url       varchar,
    description       text,
    logo_url          varchar,
    inn               varchar,
    created_at        timestamp,
    updated_at        timestamp,

    rating            numeric
);
create table organization_addresses
(
    id              uuid primary key,
    address_title   varchar,
    organization_id int,

    foreign key (organization_id) references organizations (id)
);
create table cities
(
    id   uuid primary key,
    name varchar
);
create table subway_stations
(
    id      uuid primary key,
    city_id uuid,
    name    varchar
);
create table organization_address_subways
(
    organization_addresses_id uuid,
    city_id                   uuid,
    subway_station_id         uuid,

    on_foot_road_time_minutes int,
    on_bus_road_time_minutes  int,

    primary key (organization_addresses_id, subway_station_id),

    foreign key (organization_addresses_id) references organization_addresses (id),
    foreign key (city_id) references cities (id),
    foreign key (subway_station_id) references subway_stations (id)
);
create table organization_staff
(
    organization_id int,
    user_id         int,
    role            organization_role_enum,

    foreign key (organization_id) references organizations (id),
    foreign key (user_id) references users (id)
);


-- ВАКАНСИИ --
create table vacancies
(
    id                  uuid primary key,
    title               varchar not null,
    min_salary          int,
    max_salary          int,
    salary_currency     varchar   default 'RUB',
    salary_type         salary_type_enum,
    resume_required     bool,
    required_experience required_experience,
    employment          employment_type_enum,
    schedule            schedule_type_enum,
    work_format         format_type_enum,

    organization_id     int,

    created_at          timestamp default now(),
    updated_at          timestamp default now(),

    foreign key (organization_id) references organizations (id)
);
create table skills
(
    id              uuid primary key,
    skill_name      varchar not null,
    parent_skill_id uuid,

    foreign key (parent_skill_id) references skills (id)
);
create table vacancy_skills
(
    vacancy_id  uuid,
    skill_id    uuid,
    is_required bool,

    primary key (vacancy_id, skill_id),

    foreign key (skill_id) references skills (id)
);


-- РЕЗЮМЕ --
create table resumes
(
    id              uuid primary key,
    user_id         int     not null,
    title           varchar not null,

    min_salary      int,
    max_salary      int,
    salary_currency varchar            default 'RUB',

    employment      employment_type_enum,
    schedule        schedule_type_enum,
    work_format     format_type_enum,

    city            varchar not null,
    subway_station  subway_station,

    about_me        text,
    status          resume_status_enum default 'active',

    created_at      timestamp          default now(),
    updated_at      timestamp          default now(),

    foreign key (user_id) references users (id)
);
create table resume_work_experience
(
    id             uuid primary key,
    resume_id      uuid    not null,

    company_name   varchar not null,
    position       varchar not null,

    start_date     date    not null,
    end_date       date,
    is_current_job bool default false,

    description    text,
    achievements   text,

    foreign key (resume_id) references resumes (id) on delete cascade
);
create table resume_education
(
    id               uuid primary key,
    resume_id        uuid    not null,

    institution_name varchar not null,
    faculty          varchar,
    specialty        varchar,

    level            education_level_enum,
    graduation_year  int,

    foreign key (resume_id) references resumes (id) on delete cascade
);
create table resume_skills
(
    resume_id uuid not null,
    skill_id  uuid not null,

    primary key (resume_id, skill_id),

    foreign key (resume_id) references resumes (id) on delete cascade,
    foreign key (skill_id) references skills (id) on delete cascade
);
create table resume_languages
(
    id            uuid primary key,
    resume_id     uuid                not null,
    language_name varchar             not null,
    level         language_level_enum not null,

    foreign key (resume_id) references resumes (id) on delete cascade
);
create table resume_portfolio
(
    id            uuid primary key,
    resume_id     uuid not null,
    project_title varchar,
    project_url   varchar,
    description   text,

    foreign key (resume_id) references resumes (id) on delete cascade
);


-- отклики --
create table applications
(
    id           uuid primary key,
    resume_id    uuid not null,
    vacancy_id   uuid not null,

    status       application_status_enum default 'new',
    comment      text,

    applied_at   timestamp               default now(),
    viewed_at    timestamp,
    responded_at timestamp,
    updated_at   timestamp               default now(),

    foreign key (resume_id) references resumes (id) on delete cascade,
    foreign key (vacancy_id) references vacancies (id) on delete cascade,

    constraint unique_application unique (resume_id, vacancy_id)
);
create table application_status_history
(
    id             uuid primary key,
    application_id uuid                    not null,

    old_status     application_status_enum,
    new_status     application_status_enum not null,

    changed_by     int,
    comment        text,

    changed_at     timestamp default now(),

    foreign key (application_id) references applications (id) on delete cascade,
    foreign key (changed_by) references users (id)
);

