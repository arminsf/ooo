SELECT posts.post_id, posts.content, posts.date_posted
FROM posts
WHERE author = id
ORDER BY date_posted DESC;