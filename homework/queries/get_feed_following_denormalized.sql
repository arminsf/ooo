SELECT posts.post_id, posts.author, author_username, posts.content, posts.date_posted
FROM posts
WHERE author IN (SELECT followed FROM follows WHERE follower = id)
ORDER BY date_posted DESC;