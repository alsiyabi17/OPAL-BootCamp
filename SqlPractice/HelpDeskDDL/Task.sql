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
