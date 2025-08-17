CREATE TABLE users(
    user_id SERIAL PRIMARY KEY,
    username VARCHAR(32) NOT NULL UNIQUE,
    date_joined TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE follows(
    follower INT NOT NULL,
    followed INT NOT NULL,
    FOREIGN KEY (follower) REFERENCES users(user_id) ON DELETE CASCADE,
    FOREIGN KEY (followed) REFERENCES users(user_id) ON DELETE CASCADE,
    PRIMARY KEY (follower, followed),
    CONSTRAINT no_self_follow CHECK(NOT follower = followed)
);

CREATE TABLE posts(
    post_id SERIAL PRIMARY KEY,
    author INT NOT NULL,
    content TEXT,
    date_posted TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (author) REFERENCES users(user_id)
);

CREATE TABLE likes(
    user_id INT NOT NULL,
    post_id INT NOT NULL,
    FOREIGN KEY (user_id) REFERENCES users(user_id),
    FOREIGN KEY (post_id) REFERENCES posts(post_id),
    PRIMARY KEY(user_id, post_id)
);

CREATE TABLE blocks(
    blocker INT NOT NULL,
    blocked INT NOT NULL,
    FOREIGN KEY (blocker) REFERENCES users(user_id) ON DELETE CASCADE,
    FOREIGN KEY (blocked) REFERENCES users(user_id) ON DELETE CASCADE,
    PRIMARY KEY (blocker, blocked),
    CONSTRAINT no_self_block CHECK(NOT blocker = blocked)
);

CREATE VIEW post_likes_count AS
SELECT p.post_id, p.content, p.date_posted, u.username AS author,
       COUNT(l.user_id) AS total_likes
FROM posts p
JOIN users u ON p.author = u.user_id
LEFT JOIN likes l ON p.post_id = l.post_id
GROUP BY p.post_id, p.content, p.date_posted, u.username;
