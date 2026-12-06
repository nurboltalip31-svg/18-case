SET search_path TO eventflow, public;

ALTER TABLE halls
    ADD CONSTRAINT fk_halls_venue
    FOREIGN KEY (venue_id) REFERENCES venues (venue_id),
    ADD CONSTRAINT chk_halls_capacity
    CHECK (capacity > 0);

ALTER TABLE events
    ADD CONSTRAINT fk_events_category
    FOREIGN KEY (category_id) REFERENCES event_categories (category_id),
    ADD CONSTRAINT fk_events_hall
    FOREIGN KEY (hall_id) REFERENCES halls (hall_id),
    ADD CONSTRAINT chk_events_dates
    CHECK (end_datetime > start_datetime),
    ADD CONSTRAINT chk_events_status
    CHECK (event_status IN ('planned', 'scheduled', 'completed', 'cancelled')),
    ADD CONSTRAINT chk_events_budget
    CHECK (planned_budget >= 0);

ALTER TABLE participants
    ADD CONSTRAINT uq_participants_email UNIQUE (email);

ALTER TABLE registrations
    ADD CONSTRAINT fk_registrations_event
    FOREIGN KEY (event_id) REFERENCES events (event_id),
    ADD CONSTRAINT fk_registrations_participant
    FOREIGN KEY (participant_id) REFERENCES participants (participant_id),
    ADD CONSTRAINT chk_registrations_status
    CHECK (registration_status IN ('pending', 'confirmed', 'cancelled'));

ALTER TABLE ticket_types
    ADD CONSTRAINT fk_ticket_types_event
    FOREIGN KEY (event_id) REFERENCES events (event_id),
    ADD CONSTRAINT chk_ticket_types_price
    CHECK (price >= 0),
    ADD CONSTRAINT chk_ticket_types_quota
    CHECK (quota_qty > 0);

ALTER TABLE tickets
    ADD CONSTRAINT fk_tickets_registration
    FOREIGN KEY (registration_id) REFERENCES registrations (registration_id),
    ADD CONSTRAINT fk_tickets_ticket_type
    FOREIGN KEY (ticket_type_id) REFERENCES ticket_types (ticket_type_id),
    ADD CONSTRAINT uq_tickets_code UNIQUE (ticket_code),
    ADD CONSTRAINT chk_tickets_status
    CHECK (ticket_status IN ('active', 'used', 'refunded', 'cancelled'));

ALTER TABLE payments
    ADD CONSTRAINT fk_payments_registration
    FOREIGN KEY (registration_id) REFERENCES registrations (registration_id),
    ADD CONSTRAINT chk_payments_amount
    CHECK (amount > 0),
    ADD CONSTRAINT chk_payments_method
    CHECK (payment_method IN ('card', 'cash', 'bank_transfer', 'kaspi_qr')),
    ADD CONSTRAINT chk_payments_status
    CHECK (payment_status IN ('pending', 'paid', 'refunded', 'failed'));

ALTER TABLE sponsors
    ADD CONSTRAINT chk_sponsors_tier
    CHECK (tier IN ('Bronze', 'Silver', 'Gold', 'Platinum'));

ALTER TABLE event_sponsors
    ADD CONSTRAINT fk_event_sponsors_event
    FOREIGN KEY (event_id) REFERENCES events (event_id),
    ADD CONSTRAINT fk_event_sponsors_sponsor
    FOREIGN KEY (sponsor_id) REFERENCES sponsors (sponsor_id),
    ADD CONSTRAINT uq_event_sponsors_pair UNIQUE (event_id, sponsor_id),
    ADD CONSTRAINT chk_event_sponsors_amount
    CHECK (sponsorship_amount > 0);

ALTER TABLE employees
    ADD CONSTRAINT uq_employees_email UNIQUE (email);

ALTER TABLE event_expenses
    ADD CONSTRAINT fk_event_expenses_event
    FOREIGN KEY (event_id) REFERENCES events (event_id),
    ADD CONSTRAINT chk_event_expenses_amount
    CHECK (amount >= 0);

ALTER TABLE event_staff
    ADD CONSTRAINT fk_event_staff_event
    FOREIGN KEY (event_id) REFERENCES events (event_id),
    ADD CONSTRAINT fk_event_staff_employee
    FOREIGN KEY (employee_id) REFERENCES employees (employee_id),
    ADD CONSTRAINT chk_event_staff_hours
    CHECK (hours_worked >= 0);

ALTER TABLE feedback
    ADD CONSTRAINT fk_feedback_event
    FOREIGN KEY (event_id) REFERENCES events (event_id),
    ADD CONSTRAINT fk_feedback_participant
    FOREIGN KEY (participant_id) REFERENCES participants (participant_id),
    ADD CONSTRAINT uq_feedback_event_participant UNIQUE (event_id, participant_id),
    ADD CONSTRAINT chk_feedback_rating
    CHECK (rating BETWEEN 1 AND 5);