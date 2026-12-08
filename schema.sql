CREATE DATABASE IF NOT EXISTS ip_finance CHARACTER SET utf8mb4;
USE ip_finance;

CREATE TABLE roles (
  id INT NOT NULL AUTO_INCREMENT,
  name VARCHAR(50) NOT NULL,
  description VARCHAR(255) NULL DEFAULT NULL,
  PRIMARY KEY (id),
  UNIQUE INDEX idx_name (name ASC)
) ENGINE = InnoDB DEFAULT CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci;

CREATE TABLE income_categories (
  id INT NOT NULL AUTO_INCREMENT,
  name VARCHAR(100) NOT NULL,
  taxable TINYINT(1) NULL DEFAULT 1,
  deleted TINYINT(1) NULL DEFAULT 0,
  PRIMARY KEY (id)
) ENGINE = InnoDB DEFAULT CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci;

CREATE TABLE expense_categories (
  id INT NOT NULL AUTO_INCREMENT,
  name VARCHAR(100) NOT NULL,
  deductible TINYINT(1) NULL DEFAULT 1,
  deleted TINYINT(1) NULL DEFAULT 0,
  PRIMARY KEY (id)
) ENGINE = InnoDB DEFAULT CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci;

CREATE TABLE counterparties (
  id INT NOT NULL AUTO_INCREMENT,
  name VARCHAR(255) NOT NULL,
  inn VARCHAR(12) NULL DEFAULT NULL,
  contact_info TEXT NULL DEFAULT NULL,
  deleted TINYINT(1) NULL DEFAULT 0,
  PRIMARY KEY (id)
) ENGINE = InnoDB DEFAULT CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci;

CREATE TABLE users (
  id INT NOT NULL AUTO_INCREMENT,
  login VARCHAR(50) NOT NULL,
  password_hash CHAR(64) NOT NULL,
  role_id INT NOT NULL,
  status ENUM('active', 'blocked') NULL DEFAULT 'active',
  created_at TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE INDEX idx_login (login ASC),
  INDEX idx_role_id (role_id ASC),
  CONSTRAINT fk_users_roles
    FOREIGN KEY (role_id)
    REFERENCES roles (id)
    ON DELETE RESTRICT
) ENGINE = InnoDB DEFAULT CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci;

CREATE TABLE incomes (
  id INT NOT NULL AUTO_INCREMENT,
  date DATE NOT NULL,
  amount DECIMAL(10,2) NOT NULL,
  category_id INT NOT NULL,
  counterparty_id INT NULL DEFAULT NULL,
  user_id INT NOT NULL,
  comment TEXT NULL DEFAULT NULL,
  file_path VARCHAR(255) NULL DEFAULT NULL,
  created_at TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  INDEX idx_category_id (category_id ASC),
  INDEX idx_counterparty_id (counterparty_id ASC),
  INDEX idx_user_id (user_id ASC),
  CONSTRAINT fk_incomes_categories
    FOREIGN KEY (category_id)
    REFERENCES income_categories (id),
  CONSTRAINT fk_incomes_counterparties
    FOREIGN KEY (counterparty_id)
    REFERENCES counterparties (id)
    ON DELETE SET NULL,
  CONSTRAINT fk_incomes_users
    FOREIGN KEY (user_id)
    REFERENCES users (id)
) ENGINE = InnoDB DEFAULT CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci;

CREATE TABLE expenses (
  id INT NOT NULL AUTO_INCREMENT,
  date DATE NOT NULL,
  amount DECIMAL(10,2) NOT NULL,
  category_id INT NOT NULL,
  counterparty_id INT NULL DEFAULT NULL,
  user_id INT NOT NULL,
  comment TEXT NULL DEFAULT NULL,
  file_path VARCHAR(255) NULL DEFAULT NULL,
  created_at TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  INDEX idx_category_id (category_id ASC),
  INDEX idx_counterparty_id (counterparty_id ASC),
  INDEX idx_user_id (user_id ASC),
  CONSTRAINT fk_expenses_categories
    FOREIGN KEY (category_id)
    REFERENCES expense_categories (id),
  CONSTRAINT fk_expenses_counterparties
    FOREIGN KEY (counterparty_id)
    REFERENCES counterparties (id)
    ON DELETE SET NULL,
  CONSTRAINT fk_expenses_users
    FOREIGN KEY (user_id)
    REFERENCES users (id)
) ENGINE = InnoDB DEFAULT CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci;

CREATE TABLE tax_payments (
  id INT NOT NULL AUTO_INCREMENT,
  period_start DATE NOT NULL,
  period_end DATE NOT NULL,
  tax_type VARCHAR(50) NOT NULL,
  amount DECIMAL(10,2) NOT NULL,
  status ENUM('calculated', 'waiting', 'overdue', 'paid', 'cancelled') NULL DEFAULT 'calculated',
  user_id INT NOT NULL,
  paid_date DATE NULL DEFAULT NULL,
  PRIMARY KEY (id),
  INDEX idx_user_id (user_id ASC),
  CONSTRAINT fk_tax_payments_users
    FOREIGN KEY (user_id)
    REFERENCES users (id)
) ENGINE = InnoDB DEFAULT CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci;

CREATE TABLE budgets (
  id INT NOT NULL AUTO_INCREMENT,
  period DATE NOT NULL,
  type ENUM('income', 'expense') NOT NULL,
  income_category_id INT NULL DEFAULT NULL,
  expense_category_id INT NULL DEFAULT NULL,
  planned_amount DECIMAL(10,2) NOT NULL,
  user_id INT NOT NULL,
  PRIMARY KEY (id),
  INDEX idx_income_category_id (income_category_id ASC),
  INDEX idx_expense_category_id (expense_category_id ASC),
  INDEX idx_user_id (user_id ASC),
  CONSTRAINT fk_budgets_income_categories
    FOREIGN KEY (income_category_id)
    REFERENCES income_categories (id),
  CONSTRAINT fk_budgets_expense_categories
    FOREIGN KEY (expense_category_id)
    REFERENCES expense_categories (id),
  CONSTRAINT fk_budgets_users
    FOREIGN KEY (user_id)
    REFERENCES users (id)
    ON DELETE CASCADE
) ENGINE = InnoDB DEFAULT CHARACTER SET = utf8mb4 COLLATE = utf8mb4_unicode_ci;

INSERT IGNORE INTO roles (id, name) VALUES (1, 'ACCOUNTANT'), (2, 'ENTREPRENEUR'), (3, 'ADMIN');
