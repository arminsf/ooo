SELECT posts.post_id, posts.author, users.username, posts.content, posts.date_posted
FROM posts JOIN users ON (author = user_id)
WHERE author IN (SELECT followed FROM follows WHERE follower = id)
ORDER BY date_posted DESC
LIMIT 128;