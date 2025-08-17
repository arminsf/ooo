from flask import Flask, render_template, redirect, url_for, request, session
import psycopg
import os
from markupsafe import escape

conn = psycopg.connect(os.environ["DATABASE_URL"])
conn.autocommit = True
cur = conn.cursor()

app = Flask(__name__)
app.config.from_pyfile("app.config")

@app.before_request
def init_session():
    session.setdefault("current_user_id", None)
    session.setdefault("current_username", None)

    conn = psycopg.connect(os.environ["DATABASE_URL"])
    conn.autocommit = True
    cur = conn.cursor()

@app.route("/user/<username>")
def profile(username):
    cur.execute("SELECT user_id FROM users WHERE LOWER(username)=LOWER(%s);", (username,))
    user_id = cur.fetchone()

    feed = []
    followers = []
    following = []
    is_followed = False
    if user_id:
        user_id = user_id[0]
        cur.execute("SELECT post_id, %s, %s, content, date_posted FROM get_user_posts(%s);", (user_id, username, user_id))
        feed = cur.fetchall()

        cur.execute("SELECT 1 FROM follows WHERE follower=%s AND followed=%s", (session["current_user_id"], user_id))
        if cur.fetchone():
            is_followed = True
        else:
            is_followed = False

        cur.execute("SELECT user_id, username FROM get_followers(%s);", (user_id,))
        followers = cur.fetchall()
        if followers:
            followers = [f[1] for f in followers]

        cur.execute("SELECT user_id, username FROM get_following(%s);", (user_id,))
        following = cur.fetchall()
        if following:
            following = [f[1] for f in following]
    else:
        username = None
    
    return render_template('profile.html', 
        page_title=username+"'s profile" if user_id else "user not found!", 
        current_username=session["current_username"], 
        username=username,
        feed=feed,
        is_followed=is_followed,
        following=following,
        followers=followers
    )

@app.route("/")
def index():
    cur.execute("SELECT post_id, author, author_username, content, date_posted FROM get_feed();")
    feed = cur.fetchall()

    print(session["current_username"])

    return render_template('index.html',
        page_title="main feed", 
        current_username=session["current_username"], 
        feed=feed
    )

@app.post("/login")
def login():
    cur.execute("SELECT user_id, username FROM users WHERE LOWER(username) = LOWER(%s);", (request.form['username'],))
    u = cur.fetchone()
    session["current_user_id"] = None
    session["current_username"] = None
    if u:
        session["current_user_id"] = u[0]
        session["current_username"] = u[1]
    
    return redirect(url_for("index"))

@app.get("/logout")
def logout():
    session["current_user_id"] = None
    session["current_username"] = None
    return redirect(url_for("index"))

@app.post("/new_post")
def new_post():
    if "current_user_id" not in session:
        session["current_user_id"] = None
        session["current_username"] = None

    if session["current_user_id"] != None:
        cur.execute("SELECT new_post(%s, %s);", (session["current_user_id"], request.form['content']))
        return redirect(url_for("profile", username=session["current_username"]))
    else:
        return redirect(url_for("index"))

@app.post("/register")
def register():
    cur.execute("SELECT new_user(%s);", (request.form['username'],))
    return redirect(url_for("index"))

@app.get("/follow_user")
def follow_user():
    cur.execute("SELECT user_id FROM users WHERE username=%s", (request.args['username'],))
    follow_id = cur.fetchone()
    if follow_id:
        follow_id = follow_id[0]
    cur.execute("SELECT follow_user(%s, %s);", (session["current_user_id"], follow_id))
    return redirect(url_for("profile", username=request.args['username']))

@app.get("/unfollow_user")
def unfollow_user():
    cur.execute("SELECT user_id FROM users WHERE username=%s", (request.args['username'],))
    follow_id = cur.fetchone()
    if follow_id:
        follow_id = follow_id[0]
    cur.execute("SELECT unfollow_user(%s, %s);", (session["current_user_id"], follow_id))
    return redirect(url_for("profile", username=request.args['username']))

@app.get("/like_post")
def like_post():
    cur.execute("SELECT post_id FROM posts WHERE post_id=%s", (request.args['post_id'],))
    post_id = cur.fetchone()
    if post_id:
        post_id = post_id[0]
    cur.execute("SELECT like_post(%s, %s);", (session["current_user_id"], post_id))
    return redirect(url_for("profile", username=session["current_user_id"]))