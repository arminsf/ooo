CREATE OR REPLACE FUNCTION follow_user(follower_id INT, followed_id INT)
RETURNS VOID AS $$
BEGIN
    INSERT INTO follows(follower, followed) VALUES(follower_id, followed_id)
    ON CONFLICT DO NOTHING;
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE FUNCTION unfollow_user(follower_id INT, followed_id INT)
RETURNS VOID AS $$
BEGIN
    DELETE FROM follows WHERE (follower_id, followed_id) = (follower, followed);
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE FUNCTION like_post(liker INT, target_post INT)
RETURNS VOID AS $$
BEGIN
    INSERT INTO likes(user_id, post_id) VALUES(liker, target_post);
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE FUNCTION unlike_post(liker INT, target_post INT)
RETURNS VOID AS $$
BEGIN
    DELETE FROM likes WHERE (user_id, post_id) = (liker, target_post);
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE FUNCTION new_user(new_username VARCHAR(32))
RETURNS VOID AS $$
BEGIN
        INSERT INTO users(username)
        VALUES(LOWER(new_username))
        ON CONFLICT DO NOTHING;
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE FUNCTION new_post(author_id INT, new_content TEXT)
RETURNS VOID AS $$
BEGIN
    INSERT INTO posts(author, content) VALUES(author_id, new_content);
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE FUNCTION get_followers(id INT)
RETURNS TABLE(user_id INT, username VARCHAR(32)) AS $$
BEGIN
    RETURN QUERY
    SELECT follows.follower, users.username
    FROM follows JOIN users ON (follows.follower = users.user_id)
    WHERE followed = id;
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE FUNCTION get_following(id INT)
RETURNS TABLE(user_id INT, username VARCHAR(32)) AS $$
BEGIN
    RETURN QUERY
    SELECT follows.followed, users.username
    FROM follows JOIN users ON (follows.followed = users.user_id)
    WHERE follower = id;
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE FUNCTION get_user_posts(id INT)
RETURNS TABLE(post_id INT, content TEXT, date_posted TIMESTAMP) AS $$
BEGIN
    RETURN QUERY
    SELECT posts.post_id, posts.content, posts.date_posted
    FROM posts
    WHERE author = id
    ORDER BY date_posted DESC;
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE FUNCTION get_feed()
RETURNS TABLE(post_id INT, author INT, author_username VARCHAR(32), content TEXT, date_posted TIMESTAMP) AS $$
BEGIN
    RETURN QUERY
    SELECT posts.post_id AS post_id, posts.author AS author, users.username AS author_username, posts.content AS content, posts.date_posted AS date_posted
    FROM posts JOIN users ON (posts.author = users.user_id)
    ORDER BY date_posted DESC
    LIMIT 128;
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE FUNCTION get_user_following_feed(id INT)
RETURNS TABLE(post_id INT, author INT, username VARCHAR(32), content TEXT, date_posted TIMESTAMP) AS $$
BEGIN
    RETURN QUERY
    SELECT posts.post_id, posts.author, users.username, posts.content, posts.date_posted
    FROM posts JOIN users ON (author = user_id)
    WHERE author IN (SELECT followed FROM follows WHERE follower = id)
    ORDER BY date_posted DESC;
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE FUNCTION get_post_likes(id INT)
RETURNS TABLE(user_id INT) AS $$
BEGIN
    RETURN QUERY
    SELECT likes.user_id
    FROM likes
    WHERE likes.user_id = id;
END;
$$ LANGUAGE plpgsql
