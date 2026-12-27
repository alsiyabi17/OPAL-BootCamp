IF DB_ID('support_ticket') IS NULL
    CREATE DATABASE support_ticket;
GO

USE support_ticket;

DROP TABLE IF EXISTS ticket_attachment;
DROP TABLE IF EXISTS ticket_message;
DROP TABLE IF EXISTS ticket_tag;
DROP TABLE IF EXISTS tag;
DROP TABLE IF EXISTS ticket_assignment;
DROP TABLE IF EXISTS ticket;
DROP TABLE IF EXISTS ticket_category;
DROP TABLE IF EXISTS customer_profile;
DROP TABLE IF EXISTS users;
DROP TABLE IF EXISTS role;

CREATE TABLE role (
    role_id INT IDENTITY(1,1) PRIMARY KEY,
    role_name VARCHAR(50) NOT NULL,
    description VARCHAR(255),
    created_at DATETIME2 NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT uq_role_role_name UNIQUE (role_name)
);

CREATE TABLE users (
    user_id INT IDENTITY(1,1) PRIMARY KEY,
    role_id INT NOT NULL,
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
    CONSTRAINT uq_users_email UNIQUE (email)
);

CREATE TABLE customer_profile (
    profile_id INT IDENTITY(1,1) PRIMARY KEY,
    user_id INT NOT NULL,
    company_name VARCHAR(150),
    country VARCHAR(80),
    preferred_language VARCHAR(30) NOT NULL DEFAULT 'English',
    created_at DATETIME2 NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_customer_profile_users
        FOREIGN KEY (user_id)
        REFERENCES users(user_id)
        ON DELETE CASCADE
        ON UPDATE NO ACTION,
    CONSTRAINT uq_customer_profile_user_id UNIQUE (user_id)
);

CREATE TABLE ticket_category (
    category_id INT IDENTITY(1,1) PRIMARY KEY,
    category_name VARCHAR(100) NOT NULL,
    description VARCHAR(255),
    parent_category_id INT NULL,
    is_active BIT NOT NULL DEFAULT 1,
    CONSTRAINT fk_ticket_category_parent_category
        FOREIGN KEY (parent_category_id)
        REFERENCES ticket_category(category_id)
        ON DELETE NO ACTION
        ON UPDATE NO ACTION,
    CONSTRAINT uq_ticket_category_category_name UNIQUE (category_name)
);

CREATE TABLE ticket (
    ticket_id INT IDENTITY(1,1) PRIMARY KEY,
    ticket_number VARCHAR(30) NOT NULL,
    requester_id INT NOT NULL,
    category_id INT NOT NULL,
    subject VARCHAR(150) NOT NULL,
    description VARCHAR(MAX) NOT NULL,
    channel VARCHAR(30) NOT NULL DEFAULT 'Web',
    priority VARCHAR(30) NOT NULL DEFAULT 'Medium',
    status VARCHAR(30) NOT NULL DEFAULT 'Open',
    created_at DATETIME2 NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME2 NULL,
    closed_at DATETIME2 NULL,
    CONSTRAINT fk_ticket_users
        FOREIGN KEY (requester_id)
        REFERENCES users(user_id)
        ON DELETE NO ACTION
        ON UPDATE NO ACTION,
    CONSTRAINT fk_ticket_ticket_category
        FOREIGN KEY (category_id)
        REFERENCES ticket_category(category_id)
        ON DELETE NO ACTION
        ON UPDATE NO ACTION,
    CONSTRAINT uq_ticket_ticket_number UNIQUE (ticket_number)
);

CREATE TABLE ticket_assignment (
    assignment_id INT IDENTITY(1,1) PRIMARY KEY,
    ticket_id INT NOT NULL,
    agent_id INT NOT NULL,
    assigned_by INT NOT NULL,
    assigned_at DATETIME2 NOT NULL DEFAULT CURRENT_TIMESTAMP,
    responsibility VARCHAR(50) NOT NULL DEFAULT 'Primary',
    is_active BIT NOT NULL DEFAULT 1,
    CONSTRAINT fk_ticket_assignment_ticket
        FOREIGN KEY (ticket_id)
        REFERENCES ticket(ticket_id)
        ON DELETE NO ACTION
        ON UPDATE NO ACTION,
    CONSTRAINT fk_ticket_assignment_agent
        FOREIGN KEY (agent_id)
        REFERENCES users(user_id)
        ON DELETE NO ACTION
        ON UPDATE NO ACTION,
    CONSTRAINT fk_ticket_assignment_assigned_by
        FOREIGN KEY (assigned_by)
        REFERENCES users(user_id)
        ON DELETE NO ACTION
        ON UPDATE NO ACTION,
    CONSTRAINT uq_ticket_assignment_ticket_agent
        UNIQUE (ticket_id, agent_id)
);

CREATE TABLE tag (
    tag_id INT IDENTITY(1,1) PRIMARY KEY,
    tag_name VARCHAR(50) NOT NULL,
    description VARCHAR(255),
    created_at DATETIME2 NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT uq_tag_tag_name UNIQUE (tag_name)
);

CREATE TABLE ticket_tag (
    ticket_tag_id INT IDENTITY(1,1) PRIMARY KEY,
    ticket_id INT NOT NULL,
    tag_id INT NOT NULL,
    tagged_by INT NOT NULL,
    tagged_at DATETIME2 NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_ticket_tag_ticket
        FOREIGN KEY (ticket_id)
        REFERENCES ticket(ticket_id)
        ON DELETE NO ACTION
        ON UPDATE NO ACTION,
    CONSTRAINT fk_ticket_tag_tag
        FOREIGN KEY (tag_id)
        REFERENCES tag(tag_id)
        ON DELETE CASCADE
        ON UPDATE NO ACTION,
    CONSTRAINT fk_ticket_tag_tagged_by
        FOREIGN KEY (tagged_by)
        REFERENCES users(user_id)
        ON DELETE NO ACTION
        ON UPDATE NO ACTION,
    CONSTRAINT uq_ticket_tag_ticket_tag
        UNIQUE (ticket_id, tag_id)
);

CREATE TABLE ticket_message (
    message_id INT IDENTITY(1,1) PRIMARY KEY,
    ticket_id INT NOT NULL,
    author_id INT NOT NULL,
    message_body VARCHAR(MAX) NOT NULL,
    is_internal BIT NOT NULL DEFAULT 0,
    created_at DATETIME2 NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME2 NULL,
    CONSTRAINT fk_ticket_message_ticket
        FOREIGN KEY (ticket_id)
        REFERENCES ticket(ticket_id)
        ON DELETE NO ACTION
        ON UPDATE NO ACTION,
    CONSTRAINT fk_ticket_message_users
        FOREIGN KEY (author_id)
        REFERENCES users(user_id)
        ON DELETE NO ACTION
        ON UPDATE NO ACTION
);

CREATE TABLE ticket_attachment (
    attachment_id INT IDENTITY(1,1) PRIMARY KEY,
    message_id INT NOT NULL,
    uploaded_by INT NOT NULL,
    file_name VARCHAR(255) NOT NULL,
    file_path VARCHAR(500) NOT NULL,
    file_type VARCHAR(50) NOT NULL,
    file_size_bytes BIGINT NOT NULL,
    uploaded_at DATETIME2 NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_ticket_attachment_ticket_message
        FOREIGN KEY (message_id)
        REFERENCES ticket_message(message_id)
        ON DELETE CASCADE
        ON UPDATE NO ACTION,
    CONSTRAINT fk_ticket_attachment_users
        FOREIGN KEY (uploaded_by)
        REFERENCES users(user_id)
        ON DELETE NO ACTION
        ON UPDATE NO ACTION
);
GO

ALTER TABLE role ADD CONSTRAINT ck_role_role_name
    CHECK (role_name IN ('Customer', 'Agent', 'Administrator'));

ALTER TABLE ticket ADD CONSTRAINT ck_ticket_channel
    CHECK (channel IN ('Web', 'Email', 'Phone', 'Chat'));

ALTER TABLE ticket ADD CONSTRAINT ck_ticket_priority
    CHECK (priority IN ('Low', 'Medium', 'High', 'Critical'));

ALTER TABLE ticket ADD CONSTRAINT ck_ticket_status
    CHECK (status IN ('Open', 'In progress', 'On hold', 'Resolved', 'Closed'));

ALTER TABLE ticket ADD CONSTRAINT ck_ticket_closed_at
    CHECK (status <> 'Closed' OR closed_at IS NOT NULL);

ALTER TABLE ticket_assignment ADD CONSTRAINT ck_ticket_assignment_responsibility
    CHECK (responsibility IN ('Primary', 'Support'));
GO
