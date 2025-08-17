SELECT posts.post_id AS post_id, posts.author AS author, users.username AS author_username, posts.content AS content, posts.date_posted AS date_posted
FROM posts JOIN users ON (posts.author = users.user_id)
ORDER BY date_posted DESC
LIMIT 128;