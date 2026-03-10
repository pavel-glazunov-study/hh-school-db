CREATE INDEX idx_resumes_user_id ON resumes(user_id);

CREATE INDEX idx_vacancies_organization_id ON vacancies(organization_id);

CREATE INDEX idx_applications_vacancy_id ON applications(vacancy_id);

CREATE INDEX idx_vacancies_created_at ON vacancies(created_at);

CREATE INDEX idx_resumes_city ON resumes(city);