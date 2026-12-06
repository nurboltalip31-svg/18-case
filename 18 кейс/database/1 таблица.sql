CREATE SCHEMA IF NOT EXISTS eventflow;

SET search_path TO eventflow, public;

CREATE TABLE event_categories (
    category_id SERIAL PRIMARY KEY,
    category_name VARCHAR(100) NOT NULL,
    description VARCHAR(255)
);

CREATE TABLE venues (
    venue_id SERIAL PRIMARY KEY,
    venue_name VARCHAR(150) NOT NULL,
    city VARCHAR(100) NOT NULL,
    address VARCHAR(200) NOT NULL,
    contact_phone VARCHAR(40)
);

CREATE TABLE halls (
    hall_id SERIAL PRIMARY KEY,
    venue_id INT NOT NULL,
    hall_name VARCHAR(120) NOT NULL,
    capacity INT NOT NULL,
    floor_no INT NOT NULL DEFAULT 1
);

CREATE TABLE events (
    event_id SERIAL PRIMARY KEY,
    category_id INT NOT NULL,
    hall_id INT NOT NULL,
    event_title VARCHAR(200) NOT NULL,
    start_datetime TIMESTAMP NOT NULL,
    end_datetime TIMESTAMP NOT NULL,
    event_status VARCHAR(30) NOT NULL,
    planned_budget NUMERIC(14, 2) NOT NULL DEFAULT 0.00
);

CREATE TABLE participants (
    participant_id SERIAL PRIMARY KEY,
    full_name VARCHAR(150) NOT NULL,
    email VARCHAR(150) NOT NULL,
    phone VARCHAR(40),
    company_name VARCHAR(150),
    registered_at DATE NOT NULL
);

CREATE TABLE registrations (
    registration_id SERIAL PRIMARY KEY,
    event_id INT NOT NULL,
    participant_id INT NOT NULL,
    registration_date TIMESTAMP NOT NULL,
    registration_status VARCHAR(30) NOT NULL,
    notes VARCHAR(255)
);

CREATE TABLE ticket_types (
    ticket_type_id SERIAL PRIMARY KEY,
    event_id INT NOT NULL,
    type_name VARCHAR(80) NOT NULL,
    price NUMERIC(12, 2) NOT NULL,
    quota_qty INT NOT NULL
);

CREATE TABLE tickets (
    ticket_id SERIAL PRIMARY KEY,
    registration_id INT NOT NULL,
    ticket_type_id INT NOT NULL,
    ticket_code VARCHAR(60) NOT NULL,
    issued_at TIMESTAMP NOT NULL,
    ticket_status VARCHAR(30) NOT NULL
);

CREATE TABLE payments (
    payment_id SERIAL PRIMARY KEY,
    registration_id INT NOT NULL,
    amount NUMERIC(12, 2) NOT NULL,
    payment_method VARCHAR(30) NOT NULL,
    payment_status VARCHAR(30) NOT NULL,
    paid_at TIMESTAMP
);

CREATE TABLE sponsors (
    sponsor_id SERIAL PRIMARY KEY,
    sponsor_name VARCHAR(150) NOT NULL,
    industry VARCHAR(100),
    contact_email VARCHAR(150),
    tier VARCHAR(30) NOT NULL
);

CREATE TABLE event_sponsors (
    event_sponsor_id SERIAL PRIMARY KEY,
    event_id INT NOT NULL,
    sponsor_id INT NOT NULL,
    sponsorship_amount NUMERIC(14, 2) NOT NULL,
    contract_date DATE NOT NULL
);

CREATE TABLE employees (
    employee_id SERIAL PRIMARY KEY,
    full_name VARCHAR(150) NOT NULL,
    position VARCHAR(100) NOT NULL,
    email VARCHAR(150) NOT NULL,
    hire_date DATE NOT NULL,
    is_active BOOLEAN NOT NULL DEFAULT TRUE
);

CREATE TABLE event_expenses (
    expense_id SERIAL PRIMARY KEY,
    event_id INT NOT NULL,
    expense_category VARCHAR(80) NOT NULL,
    description VARCHAR(255),
    amount NUMERIC(14, 2) NOT NULL,
    incurred_date DATE NOT NULL
);

CREATE TABLE event_staff (
    event_staff_id SERIAL PRIMARY KEY,
    event_id INT NOT NULL,
    employee_id INT NOT NULL,
    role_on_event VARCHAR(100) NOT NULL,
    hours_worked NUMERIC(6, 1) NOT NULL DEFAULT 0.0
);

CREATE TABLE feedback (
    feedback_id SERIAL PRIMARY KEY,
    event_id INT NOT NULL,
    participant_id INT NOT NULL,
    rating INT NOT NULL,
    comment TEXT,
    submitted_at TIMESTAMP NOT NULL
);