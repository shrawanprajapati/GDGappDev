CREATE DATABASE IF NOT EXISTS uniloop
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE uniloop;

SET FOREIGN_KEY_CHECKS = 0;

DROP TABLE IF EXISTS moderation_actions;
DROP TABLE IF EXISTS content_reports;
DROP TABLE IF EXISTS mentorship_requests;
DROP TABLE IF EXISTS alumni_jobs;
DROP TABLE IF EXISTS reminders;
DROP TABLE IF EXISTS notifications;
DROP TABLE IF EXISTS milestone_feedback;
DROP TABLE IF EXISTS milestones;
DROP TABLE IF EXISTS tasks;
DROP TABLE IF EXISTS applications;
DROP TABLE IF EXISTS project_skills;
DROP TABLE IF EXISTS projects;
DROP TABLE IF EXISTS event_registrations;
DROP TABLE IF EXISTS events;
DROP TABLE IF EXISTS team_members;
DROP TABLE IF EXISTS teams;
DROP TABLE IF EXISTS club_members;
DROP TABLE IF EXISTS clubs;
DROP TABLE IF EXISTS portfolio_achievements;
DROP TABLE IF EXISTS portfolio_projects;
DROP TABLE IF EXISTS user_interests;
DROP TABLE IF EXISTS interests;
DROP TABLE IF EXISTS user_skills;
DROP TABLE IF EXISTS skills;
DROP TABLE IF EXISTS resumes;
DROP TABLE IF EXISTS app_users;

SET FOREIGN_KEY_CHECKS = 1;

CREATE TABLE app_users (
  id VARCHAR(64) PRIMARY KEY,
  name VARCHAR(160) NOT NULL,
  email VARCHAR(255) NOT NULL UNIQUE,
  password_hash VARCHAR(255) NULL,
  role ENUM('Student', 'Club', 'Professor', 'Admin', 'Alumni', 'Industry') NOT NULL,
  bio VARCHAR(500) NULL,
  about TEXT NULL,
  github_url VARCHAR(255) NULL,
  linkedin_url VARCHAR(255) NULL,
  resume_name VARCHAR(255) NULL,
  is_banned BOOLEAN NOT NULL DEFAULT FALSE,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB;

CREATE TABLE resumes (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  user_id VARCHAR(64) NOT NULL,
  file_name VARCHAR(255) NOT NULL,
  file_url VARCHAR(1000) NULL,
  is_primary BOOLEAN NOT NULL DEFAULT FALSE,
  uploaded_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_resumes_user FOREIGN KEY (user_id) REFERENCES app_users(id) ON DELETE CASCADE,
  INDEX idx_resumes_user (user_id)
) ENGINE=InnoDB;

CREATE TABLE skills (
  id VARCHAR(64) PRIMARY KEY,
  name VARCHAR(100) NOT NULL UNIQUE
) ENGINE=InnoDB;

CREATE TABLE user_skills (
  user_id VARCHAR(64) NOT NULL,
  skill_id VARCHAR(64) NOT NULL,
  PRIMARY KEY (user_id, skill_id),
  CONSTRAINT fk_user_skills_user FOREIGN KEY (user_id) REFERENCES app_users(id) ON DELETE CASCADE,
  CONSTRAINT fk_user_skills_skill FOREIGN KEY (skill_id) REFERENCES skills(id) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE interests (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(160) NOT NULL UNIQUE
) ENGINE=InnoDB;

CREATE TABLE user_interests (
  user_id VARCHAR(64) NOT NULL,
  interest_id BIGINT UNSIGNED NOT NULL,
  PRIMARY KEY (user_id, interest_id),
  CONSTRAINT fk_user_interests_user FOREIGN KEY (user_id) REFERENCES app_users(id) ON DELETE CASCADE,
  CONSTRAINT fk_user_interests_interest FOREIGN KEY (interest_id) REFERENCES interests(id) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE portfolio_projects (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  user_id VARCHAR(64) NOT NULL,
  title VARCHAR(200) NOT NULL,
  description TEXT NULL,
  technology VARCHAR(255) NULL,
  project_url VARCHAR(1000) NULL,
  sort_order INT NOT NULL DEFAULT 0,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_portfolio_projects_user FOREIGN KEY (user_id) REFERENCES app_users(id) ON DELETE CASCADE,
  INDEX idx_portfolio_projects_user (user_id)
) ENGINE=InnoDB;

CREATE TABLE portfolio_achievements (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  user_id VARCHAR(64) NOT NULL,
  title VARCHAR(255) NOT NULL,
  sort_order INT NOT NULL DEFAULT 0,
  CONSTRAINT fk_portfolio_achievements_user FOREIGN KEY (user_id) REFERENCES app_users(id) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE clubs (
  id VARCHAR(64) PRIMARY KEY,
  user_id VARCHAR(64) NOT NULL UNIQUE,
  name VARCHAR(200) NOT NULL,
  description TEXT NULL,
  category VARCHAR(100) NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_clubs_user FOREIGN KEY (user_id) REFERENCES app_users(id) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE club_members (
  club_id VARCHAR(64) NOT NULL,
  user_id VARCHAR(64) NOT NULL,
  membership_role VARCHAR(100) NOT NULL DEFAULT 'Member',
  joined_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (club_id, user_id),
  CONSTRAINT fk_club_members_club FOREIGN KEY (club_id) REFERENCES clubs(id) ON DELETE CASCADE,
  CONSTRAINT fk_club_members_user FOREIGN KEY (user_id) REFERENCES app_users(id) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE teams (
  id VARCHAR(64) PRIMARY KEY,
  name VARCHAR(200) NOT NULL,
  created_by_user_id VARCHAR(64) NOT NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_teams_creator FOREIGN KEY (created_by_user_id) REFERENCES app_users(id)
) ENGINE=InnoDB;

CREATE TABLE team_members (
  team_id VARCHAR(64) NOT NULL,
  user_id VARCHAR(64) NOT NULL,
  membership_role VARCHAR(100) NOT NULL DEFAULT 'Member',
  joined_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (team_id, user_id),
  CONSTRAINT fk_team_members_team FOREIGN KEY (team_id) REFERENCES teams(id) ON DELETE CASCADE,
  CONSTRAINT fk_team_members_user FOREIGN KEY (user_id) REFERENCES app_users(id) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE projects (
  id VARCHAR(64) PRIMARY KEY,
  title VARCHAR(255) NOT NULL,
  description TEXT NULL,
  posted_by_user_id VARCHAR(64) NOT NULL,
  status ENUM('Open', 'In Progress', 'Closed', 'Reviewing') NOT NULL DEFAULT 'Open',
  domain VARCHAR(100) NULL,
  budget_amount DECIMAL(12, 2) NULL,
  budget_currency CHAR(3) NOT NULL DEFAULT 'INR',
  compensation_label VARCHAR(255) NULL,
  timeline VARCHAR(255) NULL,
  expected_deliverables TEXT NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT fk_projects_poster FOREIGN KEY (posted_by_user_id) REFERENCES app_users(id),
  INDEX idx_projects_status (status),
  INDEX idx_projects_domain (domain)
) ENGINE=InnoDB;

CREATE TABLE project_skills (
  project_id VARCHAR(64) NOT NULL,
  skill_id VARCHAR(64) NOT NULL,
  PRIMARY KEY (project_id, skill_id),
  CONSTRAINT fk_project_skills_project FOREIGN KEY (project_id) REFERENCES projects(id) ON DELETE CASCADE,
  CONSTRAINT fk_project_skills_skill FOREIGN KEY (skill_id) REFERENCES skills(id) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE applications (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  project_id VARCHAR(64) NOT NULL,
  applicant_user_id VARCHAR(64) NOT NULL,
  team_id VARCHAR(64) NULL,
  status ENUM('Applied', 'Shortlisted', 'Accepted', 'Declined') NOT NULL DEFAULT 'Applied',
  cover_note TEXT NULL,
  applied_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  UNIQUE KEY uq_project_applicant_team (project_id, applicant_user_id, team_id),
  CONSTRAINT fk_applications_project FOREIGN KEY (project_id) REFERENCES projects(id) ON DELETE CASCADE,
  CONSTRAINT fk_applications_user FOREIGN KEY (applicant_user_id) REFERENCES app_users(id) ON DELETE CASCADE,
  CONSTRAINT fk_applications_team FOREIGN KEY (team_id) REFERENCES teams(id) ON DELETE SET NULL
) ENGINE=InnoDB;

CREATE TABLE tasks (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  project_id VARCHAR(64) NULL,
  team_id VARCHAR(64) NOT NULL,
  title VARCHAR(255) NOT NULL,
  assigned_to_user_id VARCHAR(64) NULL,
  priority ENUM('High', 'Med', 'Low') NOT NULL DEFAULT 'Med',
  status ENUM('Pending', 'In Progress', 'Review', 'Done') NOT NULL DEFAULT 'Pending',
  due_date DATE NULL,
  created_by_user_id VARCHAR(64) NOT NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_tasks_project FOREIGN KEY (project_id) REFERENCES projects(id) ON DELETE SET NULL,
  CONSTRAINT fk_tasks_team FOREIGN KEY (team_id) REFERENCES teams(id) ON DELETE CASCADE,
  CONSTRAINT fk_tasks_assignee FOREIGN KEY (assigned_to_user_id) REFERENCES app_users(id) ON DELETE SET NULL,
  CONSTRAINT fk_tasks_creator FOREIGN KEY (created_by_user_id) REFERENCES app_users(id)
) ENGINE=InnoDB;

CREATE TABLE milestones (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  project_id VARCHAR(64) NOT NULL,
  team_id VARCHAR(64) NOT NULL,
  title VARCHAR(255) NOT NULL,
  submission_link VARCHAR(1000) NULL,
  submission_notes TEXT NULL,
  status ENUM('Submitted', 'Approved', 'Changes Requested') NOT NULL DEFAULT 'Submitted',
  submitted_by_user_id VARCHAR(64) NOT NULL,
  submitted_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  reviewed_at TIMESTAMP NULL,
  CONSTRAINT fk_milestones_project FOREIGN KEY (project_id) REFERENCES projects(id) ON DELETE CASCADE,
  CONSTRAINT fk_milestones_team FOREIGN KEY (team_id) REFERENCES teams(id) ON DELETE CASCADE,
  CONSTRAINT fk_milestones_submitter FOREIGN KEY (submitted_by_user_id) REFERENCES app_users(id)
) ENGINE=InnoDB;

CREATE TABLE milestone_feedback (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  milestone_id BIGINT UNSIGNED NOT NULL UNIQUE,
  reviewer_user_id VARCHAR(64) NOT NULL,
  rating TINYINT UNSIGNED NOT NULL,
  feedback TEXT NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT chk_feedback_rating CHECK (rating BETWEEN 1 AND 5),
  CONSTRAINT fk_feedback_milestone FOREIGN KEY (milestone_id) REFERENCES milestones(id) ON DELETE CASCADE,
  CONSTRAINT fk_feedback_reviewer FOREIGN KEY (reviewer_user_id) REFERENCES app_users(id)
) ENGINE=InnoDB;

CREATE TABLE events (
  id VARCHAR(64) PRIMARY KEY,
  title VARCHAR(255) NOT NULL,
  description TEXT NULL,
  organizer_user_id VARCHAR(64) NOT NULL,
  venue VARCHAR(255) NULL,
  starts_at DATETIME NOT NULL,
  ends_at DATETIME NULL,
  status ENUM('Draft', 'Published', 'Cancelled') NOT NULL DEFAULT 'Draft',
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_events_organizer FOREIGN KEY (organizer_user_id) REFERENCES app_users(id)
) ENGINE=InnoDB;

CREATE TABLE event_registrations (
  event_id VARCHAR(64) NOT NULL,
  user_id VARCHAR(64) NOT NULL,
  registered_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (event_id, user_id),
  CONSTRAINT fk_event_registrations_event FOREIGN KEY (event_id) REFERENCES events(id) ON DELETE CASCADE,
  CONSTRAINT fk_event_registrations_user FOREIGN KEY (user_id) REFERENCES app_users(id) ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE reminders (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  user_id VARCHAR(64) NOT NULL,
  title VARCHAR(255) NOT NULL,
  detail VARCHAR(500) NULL,
  kind ENUM('Project', 'Form', 'Campus', 'Personal') NOT NULL DEFAULT 'Personal',
  due_at DATETIME NULL,
  is_done BOOLEAN NOT NULL DEFAULT FALSE,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_reminders_user FOREIGN KEY (user_id) REFERENCES app_users(id) ON DELETE CASCADE,
  INDEX idx_reminders_user_due (user_id, due_at)
) ENGINE=InnoDB;

CREATE TABLE notifications (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  user_id VARCHAR(64) NOT NULL,
  type VARCHAR(100) NOT NULL,
  text VARCHAR(500) NOT NULL,
  route VARCHAR(255) NULL,
  is_read BOOLEAN NOT NULL DEFAULT FALSE,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_notifications_user FOREIGN KEY (user_id) REFERENCES app_users(id) ON DELETE CASCADE,
  INDEX idx_notifications_user_read (user_id, is_read)
) ENGINE=InnoDB;

CREATE TABLE alumni_jobs (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  posted_by_user_id VARCHAR(64) NOT NULL,
  title VARCHAR(255) NOT NULL,
  company VARCHAR(255) NOT NULL,
  apply_link VARCHAR(1000) NOT NULL,
  description TEXT NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_alumni_jobs_poster FOREIGN KEY (posted_by_user_id) REFERENCES app_users(id)
) ENGINE=InnoDB;

CREATE TABLE mentorship_requests (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  student_user_id VARCHAR(64) NOT NULL,
  alumni_user_id VARCHAR(64) NULL,
  professor_user_id VARCHAR(64) NULL,
  message TEXT NULL,
  status ENUM('Pending', 'Accepted', 'Declined') NOT NULL DEFAULT 'Pending',
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT chk_mentorship_recipient CHECK (
    (alumni_user_id IS NOT NULL AND professor_user_id IS NULL) OR
    (alumni_user_id IS NULL AND professor_user_id IS NOT NULL)
  ),
  CONSTRAINT fk_mentorship_student FOREIGN KEY (student_user_id) REFERENCES app_users(id) ON DELETE CASCADE,
  CONSTRAINT fk_mentorship_alumni FOREIGN KEY (alumni_user_id) REFERENCES app_users(id) ON DELETE SET NULL,
  CONSTRAINT fk_mentorship_professor FOREIGN KEY (professor_user_id) REFERENCES app_users(id) ON DELETE SET NULL
) ENGINE=InnoDB;

CREATE TABLE content_reports (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  reporter_user_id VARCHAR(64) NOT NULL,
  content_type ENUM('Project', 'Event', 'User', 'Club') NOT NULL,
  content_id VARCHAR(64) NOT NULL,
  reason VARCHAR(500) NOT NULL,
  status ENUM('Pending', 'Approved', 'Rejected') NOT NULL DEFAULT 'Pending',
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_content_reports_reporter FOREIGN KEY (reporter_user_id) REFERENCES app_users(id)
) ENGINE=InnoDB;

CREATE TABLE moderation_actions (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  report_id BIGINT UNSIGNED NOT NULL,
  admin_user_id VARCHAR(64) NOT NULL,
  action ENUM('Approve', 'Reject', 'Ban', 'Delete') NOT NULL,
  note VARCHAR(500) NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_moderation_report FOREIGN KEY (report_id) REFERENCES content_reports(id) ON DELETE CASCADE,
  CONSTRAINT fk_moderation_admin FOREIGN KEY (admin_user_id) REFERENCES app_users(id)
) ENGINE=InnoDB;
