CREATE ROLE janitor;
GRANT DELETE ON posts TO janitor;

CREATE ROLE moderator;
GRANT janitor TO moderator;
GRANT DELETE ON users TO moderator;