SELECT follows.follower, users.username
FROM follows JOIN users ON (follows.follower = users.user_id)
WHERE followed = id;