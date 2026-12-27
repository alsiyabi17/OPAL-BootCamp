USE help_desk;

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
    created_at DATETIME2 DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT uq_role_role_name UNIQUE (role_name)
);

-- 2. DEPARTMENT
CREATE TABLE department (
    department_id INT IDENTITY(1,1) PRIMARY KEY,
    department_name VARCHAR(100) NOT NULL,
    location VARCHAR(100),
    created_at DATETIME2 DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT uq_department_department_name UNIQUE (department_name)
);


-- 3. USERS
CREATE TABLE users (
    user_id INT IDENTITY(1,1) PRIMARY KEY,
    role_id INT NOT NULL,
    department_id INT NOT NULL,
    first_name VARCHAR(50),
    last_name VARCHAR(50),
    email VARCHAR(100) NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    phone VARCHAR(20),
    is_active BIT DEFAULT 1,
    created_at DATETIME2 DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_users_role
        FOREIGN KEY (role_id)
        REFERENCES role(role_id)
        ON DELETE NO ACTION,
    CONSTRAINT fk_users_department
        FOREIGN KEY (department_id)
        REFERENCES department(department_id)
        ON DELETE NO ACTION,
    CONSTRAINT uq_users_email UNIQUE (email)
);


-- 4. TEAM
CREATE TABLE team (
    team_id INT IDENTITY(1,1) PRIMARY KEY,
    department_id INT NOT NULL,
    team_name VARCHAR(100) NOT NULL,
    description VARCHAR(255),
    created_at DATETIME2 DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_team_department
        FOREIGN KEY (department_id)
        REFERENCES department(department_id)
        ON DELETE NO ACTION,
    CONSTRAINT uq_team_team_name UNIQUE (team_name)
);


-- 5. TEAM_MEMBER
CREATE TABLE team_member (
    team_member_id INT IDENTITY(1,1) PRIMARY KEY,
    team_id INT NOT NULL,
    user_id INT NOT NULL,
    team_role VARCHAR(50),
    joined_at DATE DEFAULT CURRENT_TIMESTAMP,
    is_active BIT DEFAULT 1,
    CONSTRAINT fk_team_member_team
        FOREIGN KEY (team_id)
        REFERENCES team(team_id)
        ON DELETE NO ACTION,
    CONSTRAINT fk_team_member_users
        FOREIGN KEY (user_id)
        REFERENCES users(user_id)
        ON DELETE NO ACTION,
    CONSTRAINT uq_team_member_team_user
        UNIQUE (team_id, user_id)
);


-- 6. ASSET
CREATE TABLE asset (
    asset_id INT IDENTITY(1,1) PRIMARY KEY,
    asset_tag VARCHAR(50) NOT NULL,
    asset_type VARCHAR(50),
    serial_number VARCHAR(100),
    model VARCHAR(100),
    status VARCHAR(30),
    assigned_to INT NULL,
    purchased_at DATE,
    CONSTRAINT fk_asset_users
        FOREIGN KEY (assigned_to)
        REFERENCES users(user_id)
        ON DELETE NO ACTION,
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
    description VARCHAR(MAX),
    category VARCHAR(50),
    priority VARCHAR(30),
    status VARCHAR(30),
    created_at DATETIME2 DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME2,
    closed_at DATETIME2,
    CONSTRAINT fk_ticket_users
        FOREIGN KEY (requester_id)
        REFERENCES users(user_id)
        ON DELETE NO ACTION,
    CONSTRAINT fk_ticket_team
        FOREIGN KEY (team_id)
        REFERENCES team(team_id)
        ON DELETE NO ACTION,
    CONSTRAINT fk_ticket_asset
        FOREIGN KEY (asset_id)
        REFERENCES asset(asset_id)
        ON DELETE NO ACTION,
    CONSTRAINT uq_ticket_ticket_number UNIQUE (ticket_number)
);


-- 8. TICKET_SLA
CREATE TABLE ticket_sla (
    sla_id INT IDENTITY(1,1) PRIMARY KEY,
    ticket_id INT NOT NULL,
    target_response_min INT,
    target_resolution_min INT,
    first_response_at DATETIME2 NULL,
    resolved_at DATETIME2 NULL,
    breached BIT DEFAULT 0,
    CONSTRAINT fk_ticket_sla_ticket
        FOREIGN KEY (ticket_id)
        REFERENCES ticket(ticket_id)
        ON DELETE NO ACTION,
    CONSTRAINT uq_ticket_sla_ticket UNIQUE (ticket_id)
);

-- 9. TICKET_ASSIGNMENT
CREATE TABLE ticket_assignment (
    assignment_id INT IDENTITY(1,1) PRIMARY KEY,
    ticket_id INT NOT NULL,
    technician_id INT NOT NULL,
    assigned_by INT NOT NULL,
    assigned_at DATETIME2 DEFAULT CURRENT_TIMESTAMP,
    responsibility VARCHAR(50),
    status VARCHAR(50),

    CONSTRAINT fk_ticket_assignment_ticket
        FOREIGN KEY (ticket_id)
        REFERENCES ticket(ticket_id)
        ON DELETE NO ACTION,
    CONSTRAINT fk_ticket_assignment_technician
        FOREIGN KEY (technician_id)
        REFERENCES users(user_id)
        ON DELETE NO ACTION,
    CONSTRAINT fk_ticket_assignment_assigned_by
        FOREIGN KEY (assigned_by)
        REFERENCES users(user_id)
        ON DELETE NO ACTION,
    CONSTRAINT uq_ticket_assignment_ticket_technician
        UNIQUE (ticket_id, technician_id)
);

-- 10. TICKET_COMMENT
CREATE TABLE ticket_comment (
    comment_id INT IDENTITY(1,1) PRIMARY KEY,
    ticket_id INT NOT NULL,
    user_id INT NOT NULL,
    content VARCHAR(MAX) NOT NULL,
    is_internal BIT DEFAULT 0,
    created_at DATETIME2 DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME2,
    CONSTRAINT fk_ticket_comment_ticket
        FOREIGN KEY (ticket_id)
        REFERENCES ticket(ticket_id)
        ON DELETE NO ACTION,
    CONSTRAINT fk_ticket_comment_users
        FOREIGN KEY (user_id)
        REFERENCES users(user_id)
        ON DELETE NO ACTION
);