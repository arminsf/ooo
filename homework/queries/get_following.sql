SELECT follows.followed, users.username
FROM follows JOIN users ON (follows.followed = users.user_id)
WHERE follower = id;