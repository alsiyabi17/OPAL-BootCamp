CREATE DATABASE document_management;
GO

USE document_management;

DROP TABLE IF EXISTS document_lock;
DROP TABLE IF EXISTS document_share;
DROP TABLE IF EXISTS document_version;
DROP TABLE IF EXISTS document;
DROP TABLE IF EXISTS folder;
DROP TABLE IF EXISTS group_member;
DROP TABLE IF EXISTS user_group;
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


-- 4. USER_GROUP
CREATE TABLE user_group (
    group_id INT IDENTITY(1,1) PRIMARY KEY,
    group_name VARCHAR(100) NOT NULL,
    department_id INT NOT NULL,
    description VARCHAR(255),
    created_at DATETIME2 NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_user_group_department
        FOREIGN KEY (department_id)
        REFERENCES department(department_id)
        ON DELETE NO ACTION
        ON UPDATE NO ACTION,
    CONSTRAINT uq_user_group_group_name UNIQUE (group_name)
);


-- 5. GROUP_MEMBER 
CREATE TABLE group_member (
    group_member_id INT IDENTITY(1,1) PRIMARY KEY,
    group_id INT NOT NULL,
    user_id INT NOT NULL,
    group_role VARCHAR(50) NOT NULL DEFAULT 'Member',
    joined_at DATE NOT NULL DEFAULT CURRENT_TIMESTAMP,
    is_active BIT NOT NULL DEFAULT 1,
    CONSTRAINT fk_group_member_user_group
        FOREIGN KEY (group_id)
        REFERENCES user_group(group_id)
        ON DELETE CASCADE
        ON UPDATE NO ACTION,
    CONSTRAINT fk_group_member_users
        FOREIGN KEY (user_id)
        REFERENCES users(user_id)
        ON DELETE NO ACTION
        ON UPDATE NO ACTION,
    CONSTRAINT uq_group_member_group_user
        UNIQUE (group_id, user_id)
);


-- 6. FOLDER
CREATE TABLE folder (
    folder_id INT IDENTITY(1,1) PRIMARY KEY,
    department_id INT NOT NULL,
    parent_folder_id INT NULL,
    created_by INT NOT NULL,
    folder_name VARCHAR(150) NOT NULL,
    folder_path VARCHAR(500) NOT NULL,
    is_public BIT NOT NULL DEFAULT 0,
    created_at DATETIME2 NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME2,
    CONSTRAINT fk_folder_department
        FOREIGN KEY (department_id)
        REFERENCES department(department_id)
        ON DELETE NO ACTION
        ON UPDATE NO ACTION,
    CONSTRAINT fk_folder_parent_folder
        FOREIGN KEY (parent_folder_id)
        REFERENCES folder(folder_id)
        ON DELETE NO ACTION
        ON UPDATE NO ACTION,
    CONSTRAINT fk_folder_users
        FOREIGN KEY (created_by)
        REFERENCES users(user_id)
        ON DELETE NO ACTION
        ON UPDATE NO ACTION,
    CONSTRAINT uq_folder_parent_folder_name
        UNIQUE (parent_folder_id, folder_name)
);


-- 7. DOCUMENT
CREATE TABLE document (
    document_id INT IDENTITY(1,1) PRIMARY KEY,
    folder_id INT NOT NULL,
    created_by INT NOT NULL,
    title VARCHAR(200) NOT NULL,
    description VARCHAR(MAX),
    status VARCHAR(30) NOT NULL DEFAULT 'Draft',
    current_version_no INT NOT NULL DEFAULT 0,
    created_at DATETIME2 NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME2,
    CONSTRAINT fk_document_folder
        FOREIGN KEY (folder_id)
        REFERENCES folder(folder_id)
        ON DELETE NO ACTION
        ON UPDATE NO ACTION,
    CONSTRAINT fk_document_users
        FOREIGN KEY (created_by)
        REFERENCES users(user_id)
        ON DELETE NO ACTION
        ON UPDATE NO ACTION
);


-- 8. DOCUMENT_VERSION
CREATE TABLE document_version (
    version_id INT IDENTITY(1,1) PRIMARY KEY,
    document_id INT NOT NULL,
    uploaded_by INT NOT NULL,
    version_number INT NOT NULL,
    file_name VARCHAR(255) NOT NULL,
    file_path VARCHAR(500) NOT NULL,
    file_type VARCHAR(50) NOT NULL,
    file_size_bytes BIGINT NOT NULL,
    checksum VARCHAR(64) NOT NULL,
    change_note VARCHAR(MAX),
    created_at DATETIME2 NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_document_version_document
        FOREIGN KEY (document_id)
        REFERENCES document(document_id)
        ON DELETE NO ACTION
        ON UPDATE NO ACTION,
    CONSTRAINT fk_document_version_users
        FOREIGN KEY (uploaded_by)
        REFERENCES users(user_id)
        ON DELETE NO ACTION
        ON UPDATE NO ACTION,
    CONSTRAINT uq_document_version_document_number
        UNIQUE (document_id, version_number)
);


-- 9. DOCUMENT_SHARE 
CREATE TABLE document_share (
    share_id INT IDENTITY(1,1) PRIMARY KEY,
    document_id INT NOT NULL,
    user_id INT NOT NULL,
    permission_level VARCHAR(20) NOT NULL DEFAULT 'View',
    shared_by INT NOT NULL,
    shared_at DATETIME2 NOT NULL DEFAULT CURRENT_TIMESTAMP,
    expires_at DATETIME2 NULL,
    is_active BIT NOT NULL DEFAULT 1,
    CONSTRAINT fk_document_share_document
        FOREIGN KEY (document_id)
        REFERENCES document(document_id)
        ON DELETE NO ACTION
        ON UPDATE NO ACTION,
    CONSTRAINT fk_document_share_users
        FOREIGN KEY (user_id)
        REFERENCES users(user_id)
        ON DELETE NO ACTION
        ON UPDATE NO ACTION,
    CONSTRAINT fk_document_share_shared_by
        FOREIGN KEY (shared_by)
        REFERENCES users(user_id)
        ON DELETE NO ACTION
        ON UPDATE NO ACTION,
    CONSTRAINT uq_document_share_document_user
        UNIQUE (document_id, user_id)
);


-- 10. DOCUMENT_LOCK
CREATE TABLE document_lock (
    lock_id INT IDENTITY(1,1) PRIMARY KEY,
    document_id INT NOT NULL,
    locked_by INT NOT NULL,
    locked_at DATETIME2 NOT NULL DEFAULT CURRENT_TIMESTAMP,
    expires_at DATETIME2 NULL,
    reason VARCHAR(255),
    CONSTRAINT fk_document_lock_document
        FOREIGN KEY (document_id)
        REFERENCES document(document_id)
        ON DELETE NO ACTION
        ON UPDATE NO ACTION,
    CONSTRAINT fk_document_lock_users
        FOREIGN KEY (locked_by)
        REFERENCES users(user_id)
        ON DELETE NO ACTION
        ON UPDATE NO ACTION,
    CONSTRAINT uq_document_lock_document UNIQUE (document_id)
);

GO

ALTER TABLE document ADD CONSTRAINT ck_document_status
    CHECK (status IN ('Draft', 'Published', 'Archived'));

ALTER TABLE document_share ADD CONSTRAINT ck_document_share_permission_level
    CHECK (permission_level IN ('View', 'Comment', 'Edit'));
GO

-- Keeps current_version_no equal to the highest version
CREATE TRIGGER tr_document_version_set_current
ON document_version
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE document
    SET current_version_no = (
            SELECT MAX(version_number)
            FROM document_version
            WHERE document_version.document_id = document.document_id
        ),
        updated_at = CURRENT_TIMESTAMP
    WHERE document_id IN (SELECT document_id FROM inserted);
END;
GO

-- Stops saved versions from being changed or deleted
CREATE TRIGGER tr_document_version_immutable
ON document_version
INSTEAD OF UPDATE, DELETE
AS
BEGIN
    SET NOCOUNT ON;
    RAISERROR('A document version cannot be changed or deleted. Add a new version.', 16, 1);
END;
GO
