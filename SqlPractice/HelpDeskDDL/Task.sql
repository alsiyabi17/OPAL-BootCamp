USE help_desk;

-- Drop children before parents, because a table can't be dropped
-- while another table's foreign key points to it.
DROP TABLE IF EXISTS ticket_comment;
DROP TABLE IF EXISTS ticket_assignment;
DROP TABLE IF EXISTS ticket_sla;
DROP TABLE IF EXISTS ticket;
DROP TABLE IF EXISTS asset;
DROP TABLE IF EXISTS team_member;
DROP TABLE IF EXISTS team;
DROP TABLE IF EXISTS users;
DROP TABLE IF EXISTS department;
DROP TABLE IF EXISTS role;

-- 1. ROLE
CREATE TABLE role (
    role_id INT IDENTITY(1,1) PRIMARY KEY,
    role_name VARCHAR(50) NOT NULL,
    description VARCHAR(255),
    created_at DATETIME2 NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT uq_role_role_name UNIQUE (role_name)
);

-- 2. DEPARTMENT
CREATE TABLE department (
    department_id INT IDENTITY(1,1) PRIMARY KEY,
    department_name VARCHAR(100) NOT NULL,
    location VARCHAR(100),
    created_at DATETIME2 NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT uq_department_department_name UNIQUE (department_name)
);


-- 3. USERS
CREATE TABLE users (
    user_id INT IDENTITY(1,1) PRIMARY KEY,
    role_id INT NOT NULL,
    department_id INT NOT NULL,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    email VARCHAR(100) NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    phone VARCHAR(20),
    is_active BIT NOT NULL DEFAULT 1,
    created_at DATETIME2 NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_users_role
        FOREIGN KEY (role_id)
        REFERENCES role(role_id)
        ON DELETE NO ACTION
        ON UPDATE NO ACTION,
    CONSTRAINT fk_users_department
        FOREIGN KEY (department_id)
        REFERENCES department(department_id)
        ON DELETE NO ACTION
        ON UPDATE NO ACTION,
    CONSTRAINT uq_users_email UNIQUE (email)
);


-- 4. TEAM
CREATE TABLE team (
    team_id INT IDENTITY(1,1) PRIMARY KEY,
    department_id INT NOT NULL,
    team_name VARCHAR(100) NOT NULL,
    description VARCHAR(255),
    created_at DATETIME2 NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_team_department
        FOREIGN KEY (department_id)
        REFERENCES department(department_id)
        ON DELETE NO ACTION
        ON UPDATE NO ACTION,
    CONSTRAINT uq_team_team_name UNIQUE (team_name)
);


-- 5. TEAM_MEMBER
CREATE TABLE team_member (
    team_member_id INT IDENTITY(1,1) PRIMARY KEY,
    team_id INT NOT NULL,
    user_id INT NOT NULL,
    team_role VARCHAR(50) NOT NULL DEFAULT 'Member',
    joined_at DATE NOT NULL DEFAULT CURRENT_TIMESTAMP,
    is_active BIT NOT NULL DEFAULT 1,
    CONSTRAINT fk_team_member_team
        FOREIGN KEY (team_id)
        REFERENCES team(team_id)
        ON DELETE NO ACTION
        ON UPDATE NO ACTION,
    CONSTRAINT fk_team_member_users
        FOREIGN KEY (user_id)
        REFERENCES users(user_id)
        ON DELETE NO ACTION
        ON UPDATE NO ACTION,
    CONSTRAINT uq_team_member_team_user
        UNIQUE (team_id, user_id)
);


-- 6. ASSET
CREATE TABLE asset (
    asset_id INT IDENTITY(1,1) PRIMARY KEY,
    asset_tag VARCHAR(50) NOT NULL,
    asset_type VARCHAR(50) NOT NULL,
    serial_number VARCHAR(100),
    model VARCHAR(100),
    status VARCHAR(30) NOT NULL DEFAULT 'In stock',
    assigned_to INT NULL,
    purchased_at DATE,
    CONSTRAINT fk_asset_users
        FOREIGN KEY (assigned_to)
        REFERENCES users(user_id)
        ON DELETE NO ACTION
        ON UPDATE NO ACTION,
    CONSTRAINT uq_asset_asset_tag UNIQUE (asset_tag)
);


-- 7. TICKET
CREATE TABLE ticket (
    ticket_id INT IDENTITY(1,1) PRIMARY KEY,
    ticket_number VARCHAR(30) NOT NULL,
    requester_id INT NOT NULL,
    team_id INT NOT NULL,
    asset_id INT NULL,
    title VARCHAR(255) NOT NULL,
    description VARCHAR(MAX) NOT NULL,
    category VARCHAR(50) NOT NULL DEFAULT 'Other',
    priority VARCHAR(30) NOT NULL DEFAULT 'Medium',
    status VARCHAR(30) NOT NULL DEFAULT 'Open',
    created_at DATETIME2 NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME2,
    closed_at DATETIME2,
    CONSTRAINT fk_ticket_users
        FOREIGN KEY (requester_id)
        REFERENCES users(user_id)
        ON DELETE NO ACTION
        ON UPDATE NO ACTION,
    CONSTRAINT fk_ticket_team
        FOREIGN KEY (team_id)
        REFERENCES team(team_id)
        ON DELETE NO ACTION
        ON UPDATE NO ACTION,
    CONSTRAINT fk_ticket_asset
        FOREIGN KEY (asset_id)
        REFERENCES asset(asset_id)
        ON DELETE NO ACTION
        ON UPDATE NO ACTION,
    CONSTRAINT uq_ticket_ticket_number UNIQUE (ticket_number)
);


-- 8. TICKET_SLA
CREATE TABLE ticket_sla (
    sla_id INT IDENTITY(1,1) PRIMARY KEY,
    ticket_id INT NOT NULL,
    target_response_min INT NOT NULL,
    target_resolution_min INT NOT NULL,
    first_response_at DATETIME2 NULL,
    resolved_at DATETIME2 NULL,
    breached BIT NOT NULL DEFAULT 0,
    CONSTRAINT fk_ticket_sla_ticket
        FOREIGN KEY (ticket_id)
        REFERENCES ticket(ticket_id)
        ON DELETE NO ACTION
        ON UPDATE NO ACTION,
    CONSTRAINT uq_ticket_sla_ticket UNIQUE (ticket_id)
);

-- 9. TICKET_ASSIGNMENT
CREATE TABLE ticket_assignment (
    assignment_id INT IDENTITY(1,1) PRIMARY KEY,
    ticket_id INT NOT NULL,
    technician_id INT NOT NULL,
    assigned_by INT NOT NULL,
    assigned_at DATETIME2 NOT NULL DEFAULT CURRENT_TIMESTAMP,
    responsibility VARCHAR(50) NOT NULL DEFAULT 'Primary',
    status VARCHAR(50) NOT NULL DEFAULT 'Active',

    CONSTRAINT fk_ticket_assignment_ticket
        FOREIGN KEY (ticket_id)
        REFERENCES ticket(ticket_id)
        ON DELETE NO ACTION
        ON UPDATE NO ACTION,
    CONSTRAINT fk_ticket_assignment_technician
        FOREIGN KEY (technician_id)
        REFERENCES users(user_id)
        ON DELETE NO ACTION
        ON UPDATE NO ACTION,
    CONSTRAINT fk_ticket_assignment_assigned_by
        FOREIGN KEY (assigned_by)
        REFERENCES users(user_id)
        ON DELETE NO ACTION
        ON UPDATE NO ACTION,
    CONSTRAINT uq_ticket_assignment_ticket_technician
        UNIQUE (ticket_id, technician_id)
);

-- 10. TICKET_COMMENT
CREATE TABLE ticket_comment (
    comment_id INT IDENTITY(1,1) PRIMARY KEY,
    ticket_id INT NOT NULL,
    user_id INT NOT NULL,
    content VARCHAR(MAX) NOT NULL,
    is_internal BIT NOT NULL DEFAULT 0,
    created_at DATETIME2 NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME2,
    CONSTRAINT fk_ticket_comment_ticket
        FOREIGN KEY (ticket_id)
        REFERENCES ticket(ticket_id)
        ON DELETE NO ACTION
        ON UPDATE NO ACTION,
    CONSTRAINT fk_ticket_comment_users
        FOREIGN KEY (user_id)
        REFERENCES users(user_id)
        ON DELETE NO ACTION
        ON UPDATE NO ACTION
);


-- CHECK RULES: only these values are allowed
ALTER TABLE team_member ADD CONSTRAINT ck_team_member_team_role
    CHECK (team_role IN ('Lead', 'Member'));

ALTER TABLE asset ADD CONSTRAINT ck_asset_asset_type
    CHECK (asset_type IN ('Laptop', 'Desktop', 'Monitor', 'Printer', 'Phone', 'Other'));

ALTER TABLE asset ADD CONSTRAINT ck_asset_status
    CHECK (status IN ('In stock', 'In use', 'In repair', 'Retired'));

ALTER TABLE ticket ADD CONSTRAINT ck_ticket_category
    CHECK (category IN ('Hardware', 'Software', 'Network', 'Access', 'Other'));

ALTER TABLE ticket ADD CONSTRAINT ck_ticket_priority
    CHECK (priority IN ('Low', 'Medium', 'High', 'Critical'));

ALTER TABLE ticket ADD CONSTRAINT ck_ticket_status
    CHECK (status IN ('Open', 'In progress', 'On hold', 'Resolved', 'Closed'));

-- A Closed ticket must have closed_at
ALTER TABLE ticket ADD CONSTRAINT ck_ticket_closed_at
    CHECK (status <> 'Closed' OR closed_at IS NOT NULL);

ALTER TABLE ticket_assignment ADD CONSTRAINT ck_ticket_assignment_responsibility
    CHECK (responsibility IN ('Primary', 'Support'));

ALTER TABLE ticket_assignment ADD CONSTRAINT ck_ticket_assignment_status
    CHECK (status IN ('Active', 'Completed', 'Cancelled'));


-- INDEXES on foreign keys
-- team_member.team_id, ticket_sla.ticket_id and ticket_assignment.ticket_id
-- are not here, because their UNIQUE rule already made an index for them.
CREATE INDEX ix_users_role_id ON users (role_id);
CREATE INDEX ix_users_department_id ON users (department_id);
CREATE INDEX ix_team_department_id ON team (department_id);
CREATE INDEX ix_team_member_user_id ON team_member (user_id);
CREATE INDEX ix_asset_assigned_to ON asset (assigned_to);
CREATE INDEX ix_ticket_requester_id ON ticket (requester_id);
CREATE INDEX ix_ticket_team_id ON ticket (team_id);
CREATE INDEX ix_ticket_asset_id ON ticket (asset_id);
CREATE INDEX ix_ticket_assignment_technician_id ON ticket_assignment (technician_id);
CREATE INDEX ix_ticket_assignment_assigned_by ON ticket_assignment (assigned_by);
CREATE INDEX ix_ticket_comment_ticket_id ON ticket_comment (ticket_id);
CREATE INDEX ix_ticket_comment_user_id ON ticket_comment (user_id);

-- INDEXES on columns we often search by
CREATE INDEX ix_ticket_status ON ticket (status);
CREATE INDEX ix_ticket_created_at ON ticket (created_at);
