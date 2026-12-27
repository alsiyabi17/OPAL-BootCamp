USE help_desk;

-- 1. ROLE
CREATE TABLE ROLE (
    role_id INT PRIMARY KEY,
    role_name VARCHAR(50) NOT NULL UNIQUE,
    description VARCHAR(255),
    created_at DATETIME2 DEFAULT GETDATE()
);

-- 2. DEPARTMENT
CREATE TABLE DEPARTMENT (
    department_id INT PRIMARY KEY,
    department_name VARCHAR(100) NOT NULL UNIQUE,
    location VARCHAR(100),
    created_at DATETIME2 DEFAULT GETDATE()
);

-- 3. USERS
CREATE TABLE USERS (
    user_id INT PRIMARY KEY,
    role_id INT NOT NULL,
    department_id INT NOT NULL,
    first_name VARCHAR(50),
    last_name VARCHAR(50),
    email VARCHAR(100) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    phone VARCHAR(20),
    is_active BIT DEFAULT 1,
    created_at DATETIME2 DEFAULT GETDATE(),

    FOREIGN KEY (role_id) REFERENCES ROLE(role_id),
    FOREIGN KEY (department_id) REFERENCES DEPARTMENT(department_id)
);

-- 4. TEAM
CREATE TABLE TEAM (
    team_id INT PRIMARY KEY,
    department_id INT NOT NULL,
    team_name VARCHAR(100) NOT NULL UNIQUE,
    description VARCHAR(255),
    created_at DATETIME2 DEFAULT GETDATE(),

    FOREIGN KEY (department_id) REFERENCES DEPARTMENT(department_id)
);

-- 5. TEAM_MEMBER
CREATE TABLE TEAM_MEMBER (
    team_member_id INT PRIMARY KEY,
    team_id INT NOT NULL,
    user_id INT NOT NULL,
    team_role VARCHAR(50),
    joined_at DATE DEFAULT GETDATE(),
    is_active BIT DEFAULT 1,
    FOREIGN KEY (team_id) REFERENCES TEAM(team_id),
    FOREIGN KEY (user_id) REFERENCES USERS(user_id),
    UNIQUE (team_id, user_id)
);

-- 6. ASSET
CREATE TABLE ASSET (
    asset_id INT PRIMARY KEY,
    asset_tag VARCHAR(50) NOT NULL UNIQUE,
    asset_type VARCHAR(50),
    serial_number VARCHAR(100),
    model VARCHAR(100),
    status VARCHAR(30),
    assigned_to INT NULL,
    purchased_at DATE,
    FOREIGN KEY (assigned_to) REFERENCES USERS(user_id)
);

-- 7. TICKET
CREATE TABLE TICKET (
    ticket_id INT PRIMARY KEY,
    ticket_number VARCHAR(30) NOT NULL UNIQUE,
    requester_id INT NOT NULL,
    team_id INT NOT NULL,
    asset_id INT NULL,
    title VARCHAR(255) NOT NULL,
    description VARCHAR(MAX),
    category VARCHAR(50),
    priority VARCHAR(30),
    status VARCHAR(30),
    created_at DATETIME2 DEFAULT GETDATE(),
    updated_at DATETIME2,
    closed_at DATETIME2,
    FOREIGN KEY (requester_id) REFERENCES USERS(user_id),
    FOREIGN KEY (team_id) REFERENCES TEAM(team_id),
    FOREIGN KEY (asset_id) REFERENCES ASSET(asset_id)
);

-- 8. TICKET_SLA
CREATE TABLE TICKET_SLA (
    sla_id INT PRIMARY KEY,
    ticket_id INT NOT NULL UNIQUE,
    target_response_min INT,
    target_resolution_min INT,
    first_response_at DATETIME2 NULL,
    resolved_at DATETIME2 NULL,
    breached BIT DEFAULT 0,
    FOREIGN KEY (ticket_id) REFERENCES TICKET(ticket_id)
);