ALTER TABLE posts ADD COLUMN author_username VARCHAR(32);

CREATE OR REPLACE FUNCTION new_post(author_id INT, new_content TEXT)
RETURNS VOID AS $$
BEGIN
    DECLARE uname VARCHAR(32);
    SELECT username INTO uname FROM users WHERE user_id = NEW.author;
    INSERT INTO posts(author, content, author_username) VALUES(author_id, new_content, uname);
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE FUNCTION get_feed()
RETURNS TABLE(post_id INT, author INT, username VARCHAR(32), content TEXT, date_posted TIMESTAMP) AS $$
BEGIN
    RETURN QUERY
    SELECT post_id, author, author_username, content, date_posted
    FROM posts
    ORDER BY date_posted DESC
    LIMIT 128;
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE FUNCTION get_user_following_feed(id INT)
RETURNS TABLE(post_id INT, author INT, username VARCHAR(32), content TEXT, date_posted TIMESTAMP) AS $$
BEGIN
    RETURN QUERY
    SELECT posts.post_id, posts.author, author_username, posts.content, posts.date_posted
    FROM posts
    WHERE author IN (SELECT followed FROM follows WHERE follower = id)
    ORDER BY date_posted DESC;
END;
$$ LANGUAGE plpgsql;