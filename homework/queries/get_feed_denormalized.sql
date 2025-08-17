SELECT post_id, author, author_username, content, date_posted
FROM posts
ORDER BY date_posted DESC
LIMIT 128;