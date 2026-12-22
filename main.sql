DROP DATABASE IF EXISTS ott_project;
CREATE DATABASE ott_project;
USE ott_project;
SET SQL_SAFE_UPDATES = 0;

-- ==========================================
-- PART 1 : DDL, DML AND DQL (Divyansh)
-- ==========================================

create table users (
    user_id int primary key,
    name varchar(100) not null,
    email varchar(100) unique not null,
    password varchar(100) not null,
    created_at date not null,
    check (char_length(name) > 0)
);

create table genre (
    genre_id int primary key,
    genre_name varchar(50) unique not null,
    check (char_length(genre_name) > 0)
);

create table movie (
    movie_id int primary key,
    title varchar(150) not null,
    description varchar(500),
    release_year int,
    duration int,
    genre_id int,
    foreign key (genre_id) references genre(genre_id),
    check (release_year between 1888 and 2100),
    check (duration > 0)
);

create table subscription (
    subscription_id int primary key,
    user_id int unique,
    plan varchar(20) not null,
    start_date date not null,
    end_date date not null,
    foreign key (user_id) references users(user_id),
    check (plan in ('Basic', 'Standard', 'Premium')),
    check (end_date >= start_date)
);

create table watch_history (
    history_id int primary key,
    user_id int,
    movie_id int,
    watched_at date not null,
    progress int,
    foreign key (user_id) references users(user_id),
    foreign key (movie_id) references movie(movie_id),
    check (progress between 0 and 100)
);

create table rating (
    rating_id int primary key,
    user_id int,
    movie_id int,
    rating decimal(2,1) not null,
    rated_at date not null,
    foreign key (user_id) references users(user_id),
    foreign key (movie_id) references movie(movie_id),
    unique (user_id, movie_id),
    check (rating between 1 and 5)
);

alter table movie
add language varchar(30) default 'Hindi';

alter table movie
modify title varchar(200);

create table demo_table (
    id int primary key,
    name varchar(50)
);

drop table demo_table;

insert into genre values
(1, 'Action'),
(2, 'Comedy'),
(3, 'Drama'),
(4, 'Thriller');

insert into users values
(101, 'rahul', 'rahul@gmail.com', 'pass101', '2026-01-10'),
(102, 'aman', 'aman@gmail.com', 'pass102', '2026-02-15'),
(103, 'rohan', 'rohan@gmail.com', 'pass103', '2026-03-20');

insert into movie
(movie_id, title, description, release_year, duration, genre_id)
values
(1, 'inception', 'science fiction movie', 2010, 148, 1),
(2, '3 idiots', 'comedy drama movie', 2009, 170, 2),
(4, 'interstellar', 'space adventure movie', 2014, 169, 1);

insert into subscription values
(1, 101, 'Basic', CURDATE(), DATE_ADD(CURDATE(), INTERVAL 30 DAY)),
(2, 102, 'Premium', CURDATE(), DATE_ADD(CURDATE(), INTERVAL 60 DAY)),
(3, 103, 'Standard', CURDATE(), DATE_ADD(CURDATE(), INTERVAL 45 DAY));

insert into watch_history values
(1, 101, 1, CURDATE(), 100),
(2, 102, 2, CURDATE(), 70),
(3, 103, 4, CURDATE(), 50);

insert into rating values
(1, 101, 2, 4.0, CURDATE()),
(2, 103, 1, 5.0, CURDATE()),
(3, 101, 1, 3.5, CURDATE());

update subscription
set plan = 'Premium'
where user_id = 103;

update subscription
set end_date = DATE_ADD(end_date, INTERVAL 30 DAY)
where user_id = 103;

delete from rating
where rating_id = 3;

select *
from movie
where release_year > 2010;

select *
from movie
where duration > 150;

select *
from users
where name like '%rahul%';

select count(*) as total_movies
from movie;

select avg(duration) as average_duration
from movie;

select m.title, g.genre_name
from movie m
join genre g
on m.genre_id = g.genre_id;

select * from users;
select * from genre;
select * from movie;
select * from subscription;
select * from watch_history;
select * from rating;

-- ==========================================
-- PART 2 : JOINS, NESTED QUERIES, SET OPERATIONS (Atharv)
-- ==========================================

SELECT
    m.title,
    g.genre_name
FROM movie m
INNER JOIN genre g
ON m.genre_id = g.genre_id;

SELECT
    u.name,
    m.title,
    w.watched_at,
    r.rating
FROM users u
INNER JOIN watch_history w
ON u.user_id = w.user_id
INNER JOIN movie m
ON w.movie_id = m.movie_id
LEFT JOIN rating r
ON w.user_id = r.user_id
AND w.movie_id = r.movie_id;

SELECT u.name
FROM users u
LEFT JOIN subscription s
ON u.user_id = s.user_id
WHERE s.subscription_id IS NULL;

SELECT g.genre_name
FROM genre g
LEFT JOIN movie m
ON g.genre_id = m.genre_id
WHERE m.movie_id IS NULL;

SELECT
    g.genre_name,
    (
        SELECT COUNT(*)
        FROM watch_history w
        INNER JOIN movie m
        ON w.movie_id = m.movie_id
        WHERE m.genre_id = g.genre_id
    ) AS total_views,
    (
        SELECT ROUND(AVG(r.rating), 2)
        FROM rating r
        INNER JOIN movie m
        ON r.movie_id = m.movie_id
        WHERE m.genre_id = g.genre_id
    ) AS average_rating
FROM genre g;

SELECT
    m.title,
    ROUND(AVG(r.rating), 2) AS average_rating
FROM movie m
LEFT JOIN rating r
ON m.movie_id = r.movie_id
GROUP BY m.movie_id, m.title;

SELECT
    plan,
    COUNT(user_id) AS total_subscribers
FROM subscription
GROUP BY plan;

SELECT title
FROM movie
WHERE movie_id NOT IN
(
    SELECT movie_id
    FROM watch_history
);

SELECT DISTINCT u.name
FROM users u
INNER JOIN watch_history w
ON u.user_id = w.user_id
LEFT JOIN rating r
ON w.user_id = r.user_id
AND w.movie_id = r.movie_id
WHERE r.rating_id IS NULL;

SELECT
    title,
    duration
FROM movie
WHERE duration > (SELECT AVG(duration) FROM movie);

SELECT
    m.title,
    AVG(r.rating) AS average_rating
FROM movie m
INNER JOIN rating r
ON m.movie_id = r.movie_id
GROUP BY m.movie_id, m.title
HAVING AVG(r.rating) =
(
    SELECT MAX(avg_score)
    FROM
    (
        SELECT AVG(rating) AS avg_score
        FROM rating
        GROUP BY movie_id
    ) t
);

SELECT movie_id
FROM watch_history

UNION

SELECT movie_id
FROM rating;

SELECT user_id, movie_id
FROM watch_history

INTERSECT

SELECT user_id, movie_id
FROM rating;

SELECT user_id, movie_id
FROM watch_history

EXCEPT

SELECT user_id, movie_id
FROM rating;

-- ==========================================
-- PART 3 : PROCEDURES, FUNCTIONS, CURSORS, TRIGGERS (Nidhish)
-- ==========================================

CREATE TABLE movie_avg(movie_id INT, avg_rat DECIMAL(3,2));
CREATE TABLE completed(user_id INT, movie_id INT);
CREATE TABLE expired(user_id INT, plan VARCHAR(20));
CREATE TABLE movie_log(movie_id INT, title VARCHAR(150));

DELIMITER $$
CREATE PROCEDURE add_history(IN p_hid INT, IN p_uid INT, IN p_mid INT, IN p_prog INT)
BEGIN
DECLARE EXIT HANDLER FOR SQLEXCEPTION
BEGIN
SELECT 'Error, history not added' AS msg;
END;
INSERT INTO watch_history(history_id, user_id, movie_id, watched_at, progress)
VALUES(p_hid, p_uid, p_mid, CURDATE(), p_prog);
SELECT 'History added' AS msg;
END$$

CREATE PROCEDURE add_rating(IN p_rid INT, IN p_uid INT, IN p_mid INT, IN p_r DECIMAL(2,1))
BEGIN
DECLARE EXIT HANDLER FOR 1062
BEGIN
UPDATE rating SET rating = p_r WHERE user_id = p_uid AND movie_id = p_mid;
SELECT 'Rating updated' AS msg;
END;
DECLARE EXIT HANDLER FOR SQLEXCEPTION
BEGIN
SELECT 'Error, rating not added' AS msg;
END;
IF p_r < 1 OR p_r > 5 THEN
SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Rating must be between 1 and 5';
END IF;
INSERT INTO rating(rating_id, user_id, movie_id, rating, rated_at)
VALUES(p_rid, p_uid, p_mid, p_r, CURDATE());
SELECT 'Rating added' AS msg;
END$$
DELIMITER ;

CALL add_history(20, 102, 4, 70);
CALL add_rating(20, 102, 4, 4.5);
CALL add_rating(21, 102, 4, 3.5);
CALL add_rating(22, 101, 2, 8);
SELECT * FROM watch_history;
SELECT * FROM rating;

DELIMITER $$
CREATE FUNCTION avg_rating(p_mid INT)
RETURNS DECIMAL(3,2)
DETERMINISTIC
READS SQL DATA
BEGIN
DECLARE a DECIMAL(3,2);
SELECT IFNULL(AVG(rating), 0) INTO a FROM rating WHERE movie_id = p_mid;
RETURN a;
END$$

CREATE FUNCTION total_views(p_mid INT)
RETURNS INT
DETERMINISTIC
READS SQL DATA
BEGIN
DECLARE t INT;
SELECT COUNT(*) INTO t FROM watch_history WHERE movie_id = p_mid;
RETURN t;
END$$

CREATE FUNCTION sub_status(p_uid INT)
RETURNS VARCHAR(20)
DETERMINISTIC
READS SQL DATA
BEGIN
DECLARE e DATE;
DECLARE CONTINUE HANDLER FOR NOT FOUND SET e = NULL;
SELECT end_date INTO e FROM subscription WHERE user_id = p_uid;
IF e IS NULL THEN
RETURN 'NO PLAN';
ELSEIF e >= CURDATE() THEN
RETURN 'ACTIVE';
ELSE
RETURN 'EXPIRED';
END IF;
END$$
DELIMITER ;

INSERT INTO movie_avg SELECT movie_id, avg_rating(movie_id) FROM movie;
SELECT movie_id, avg_rat, total_views(movie_id) AS views FROM movie_avg;

UPDATE subscription
SET start_date = DATE_SUB(CURDATE(), INTERVAL 40 DAY),
end_date = DATE_SUB(CURDATE(), INTERVAL 10 DAY)
WHERE user_id = 101;

SELECT name, sub_status(user_id) AS status FROM users;

DELIMITER $$
CREATE PROCEDURE fill_completed()
BEGIN
DECLARE done BOOLEAN DEFAULT FALSE;
DECLARE v_uid INT;
DECLARE v_mid INT;
DECLARE cur CURSOR FOR SELECT user_id, movie_id FROM watch_history WHERE progress = 100;
DECLARE CONTINUE HANDLER FOR NOT FOUND SET done = TRUE;
DELETE FROM completed;
OPEN cur;
read_loop: LOOP
FETCH cur INTO v_uid, v_mid;
IF done THEN LEAVE read_loop; END IF;
INSERT INTO completed VALUES(v_uid, v_mid);
END LOOP;
CLOSE cur;
END$$

CREATE PROCEDURE fill_expired(IN p_date DATE)
BEGIN
DECLARE done BOOLEAN DEFAULT FALSE;
DECLARE v_uid INT;
DECLARE v_plan VARCHAR(20);
DECLARE cur CURSOR FOR SELECT user_id, plan FROM subscription WHERE end_date < p_date;
DECLARE CONTINUE HANDLER FOR NOT FOUND SET done = TRUE;
DELETE FROM expired;
OPEN cur;
read_loop: LOOP
FETCH cur INTO v_uid, v_plan;
IF done THEN LEAVE read_loop; END IF;
INSERT INTO expired VALUES(v_uid, v_plan);
END LOOP;
CLOSE cur;
END$$
DELIMITER ;

CALL fill_completed();
CALL fill_expired(CURDATE());
SELECT * FROM completed;
SELECT * FROM expired;

DELIMITER $$
CREATE TRIGGER new_user_sub
AFTER INSERT ON users
FOR EACH ROW
BEGIN
DECLARE nid INT;
SELECT IFNULL(MAX(subscription_id), 0) + 1 INTO nid FROM subscription;
INSERT INTO subscription(subscription_id, user_id, plan, start_date, end_date)
VALUES(nid, NEW.user_id, 'Basic', CURDATE(), DATE_ADD(CURDATE(), INTERVAL 30 DAY));
END$$

CREATE TRIGGER check_sub
BEFORE INSERT ON watch_history
FOR EACH ROW
BEGIN
DECLARE e DATE;
DECLARE CONTINUE HANDLER FOR NOT FOUND SET e = NULL;
SELECT end_date INTO e FROM subscription WHERE user_id = NEW.user_id;
IF e IS NULL THEN
SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'No subscription found';
ELSEIF e < CURDATE() THEN
SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Subscription expired';
END IF;
END$$

CREATE TRIGGER movie_del
AFTER DELETE ON movie
FOR EACH ROW
BEGIN
INSERT INTO movie_log VALUES(OLD.movie_id, OLD.title);
END$$
DELIMITER ;

INSERT INTO users(user_id, name, email, password, created_at) VALUES(107, 'Test User', 'test@mail.com', 'pass107', CURDATE());
SELECT * FROM subscription WHERE user_id = 107;

CALL add_history(30, 107, 1, 50);
CALL add_history(31, 101, 1, 50);
SELECT * FROM watch_history;

INSERT INTO movie(movie_id, title, description, release_year, duration, genre_id) VALUES(9, 'Test Movie', 'demo', 2020, 100, 1);
DELETE FROM movie WHERE movie_id = 9;
SELECT * FROM movie_log;

-- ==========================================
-- PART 4 : NORMALIZATION AND TRANSACTIONS (Shivansh)
-- final tables carry the suffix _3NF so they do not clash with Part 1 tables
-- ==========================================

CREATE TABLE STREAMING_PLATFORM_UNF (
    user_id INT,
    user_name VARCHAR(100),
    email VARCHAR(100),
    subscription_id INT,
    plan_name VARCHAR(50),
    price DECIMAL(10, 2),
    start_date DATE,
    end_date DATE,
    movie_id INT,
    movie_title VARCHAR(150),
    release_year INT,
    duration INT,
    genre_id INT,
    genre_name VARCHAR(50),
    watch_date DATE,
    rating_id INT,
    score DECIMAL(3, 1),
    review_text VARCHAR(255)
);

INSERT INTO STREAMING_PLATFORM_UNF VALUES
(101, 'Shivansh Agrawal', 'hishivansh17@gmail.com', 501, 'Basic', 199.00, '2026-01-01', '2026-01-31', 1, 'Inception', 2010, 148, 10, 'Sci-Fi', '2026-01-10', 1001, 4.5, 'Amazing movie!'),
(101, 'Shivansh Agrawal', 'hishivansh17@gmail.com', 501, 'Basic', 199.00, '2026-01-01', '2026-01-31', 5, 'The Great Warrior', 2011, 150, 20, 'Action', '2026-01-15', 1002, 4.5, 'What a Powerful Warrior!'),
(102, 'Divyansh Mishra', 'divyansh01@gmail.com', 502, 'Basic', 199.00, '2026-01-05', '2026-01-31', 2, 'Interstellar', 2014, 169, 10, 'Sci-Fi', '2026-01-15', 1003, 5.0, 'Masterpiece'),
(103, 'Nidhish Gupta', 'n01idhishgupta@gmail.com', 503, 'Premium', 499.00, '2026-02-01', '2026-03-01', 3, 'The Dark Knight', 2008, 152, 20, 'Action', '2026-02-05', 1004, 5.0, 'Best superhero movie'),
(105, 'Atharv Sah', 'atharv174sah@gmail.com', 504, 'Premium', 599.00, '2026-05-04', '2026-06-03', 4, 'Secret Spy', 2012, 155, 25, 'Thriller', '2026-05-10', 1005, 5.0, 'Best Out of Best');

CREATE TABLE STREAMING_PLATFORM_1NF (
    user_id INT,
    user_name VARCHAR(100),
    email VARCHAR(100),
    subscription_id INT,
    plan_name VARCHAR(50),
    price DECIMAL(10, 2),
    start_date DATE,
    end_date DATE,
    movie_id INT,
    movie_title VARCHAR(150),
    release_year INT,
    duration INT,
    genre_id INT,
    genre_name VARCHAR(50),
    watch_date DATE,
    rating_id INT,
    score DECIMAL(3, 1),
    review_text VARCHAR(255),
    PRIMARY KEY (user_id, movie_id, watch_date)
);

INSERT INTO STREAMING_PLATFORM_1NF SELECT * FROM STREAMING_PLATFORM_UNF;

CREATE TABLE USERS_2NF (
    user_id INT PRIMARY KEY,
    user_name VARCHAR(100),
    email VARCHAR(100)
);

CREATE TABLE SUBSCRIPTION_2NF (
    subscription_id INT PRIMARY KEY,
    user_id INT,
    plan_name VARCHAR(50),
    price DECIMAL(10, 2),
    start_date DATE,
    end_date DATE,
    FOREIGN KEY (user_id) REFERENCES USERS_2NF(user_id)
);

CREATE TABLE MOVIE_2NF (
    movie_id INT PRIMARY KEY,
    movie_title VARCHAR(150),
    release_year INT,
    duration INT,
    genre_id INT,
    genre_name VARCHAR(50)
);

CREATE TABLE WATCH_HISTORY_2NF (
    user_id INT,
    movie_id INT,
    watch_date DATE,
    PRIMARY KEY (user_id, movie_id, watch_date),
    FOREIGN KEY (user_id) REFERENCES USERS_2NF(user_id),
    FOREIGN KEY (movie_id) REFERENCES MOVIE_2NF(movie_id)
);

CREATE TABLE RATING_2NF (
    rating_id INT PRIMARY KEY,
    user_id INT,
    movie_id INT,
    score DECIMAL(3, 1),
    review_text VARCHAR(255),
    FOREIGN KEY (user_id) REFERENCES USERS_2NF(user_id),
    FOREIGN KEY (movie_id) REFERENCES MOVIE_2NF(movie_id)
);

INSERT INTO USERS_2NF SELECT DISTINCT user_id, user_name, email FROM STREAMING_PLATFORM_1NF;
INSERT INTO SUBSCRIPTION_2NF SELECT DISTINCT subscription_id, user_id, plan_name, price, start_date, end_date FROM STREAMING_PLATFORM_1NF;
INSERT INTO MOVIE_2NF SELECT DISTINCT movie_id, movie_title, release_year, duration, genre_id, genre_name FROM STREAMING_PLATFORM_1NF;
INSERT INTO WATCH_HISTORY_2NF SELECT user_id, movie_id, watch_date FROM STREAMING_PLATFORM_1NF;
INSERT INTO RATING_2NF SELECT rating_id, user_id, movie_id, score, review_text FROM STREAMING_PLATFORM_1NF;

CREATE TABLE GENRE_3NF (
    genre_id INT PRIMARY KEY,
    genre_name VARCHAR(50) NOT NULL UNIQUE
);

CREATE TABLE USERS_3NF (
    user_id INT PRIMARY KEY,
    user_name VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL
);

CREATE TABLE MOVIE_3NF (
    movie_id INT PRIMARY KEY,
    movie_title VARCHAR(150) NOT NULL,
    release_year INT,
    duration INT,
    genre_id INT NOT NULL,
    FOREIGN KEY (genre_id) REFERENCES GENRE_3NF(genre_id)
);

CREATE TABLE SUBSCRIPTION_3NF (
    subscription_id INT PRIMARY KEY,
    user_id INT NOT NULL,
    plan_name VARCHAR(50) CHECK (plan_name IN ('Basic', 'Standard', 'Premium')),
    price DECIMAL(10, 2) NOT NULL,
    start_date DATE NOT NULL,
    end_date DATE NOT NULL,
    FOREIGN KEY (user_id) REFERENCES USERS_3NF(user_id)
);

CREATE TABLE WATCH_HISTORY_3NF (
    watch_id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT NOT NULL,
    movie_id INT NOT NULL,
    watch_date DATE NOT NULL,
    FOREIGN KEY (user_id) REFERENCES USERS_3NF(user_id),
    FOREIGN KEY (movie_id) REFERENCES MOVIE_3NF(movie_id)
);

CREATE TABLE RATING_3NF (
    rating_id INT PRIMARY KEY,
    user_id INT NOT NULL,
    movie_id INT NOT NULL,
    score DECIMAL(3, 1) CHECK (score BETWEEN 1.0 AND 5.0),
    review_text VARCHAR(255),
    FOREIGN KEY (user_id) REFERENCES USERS_3NF(user_id),
    FOREIGN KEY (movie_id) REFERENCES MOVIE_3NF(movie_id)
);

INSERT INTO GENRE_3NF SELECT DISTINCT genre_id, genre_name FROM MOVIE_2NF;
INSERT INTO USERS_3NF SELECT user_id, user_name, email FROM USERS_2NF;
INSERT INTO MOVIE_3NF SELECT movie_id, movie_title, release_year, duration, genre_id FROM MOVIE_2NF;
INSERT INTO SUBSCRIPTION_3NF SELECT subscription_id, user_id, plan_name, price, start_date, end_date FROM SUBSCRIPTION_2NF;
INSERT INTO WATCH_HISTORY_3NF (user_id, movie_id, watch_date) SELECT user_id, movie_id, watch_date FROM WATCH_HISTORY_2NF;
INSERT INTO RATING_3NF SELECT rating_id, user_id, movie_id, score, review_text FROM RATING_2NF;

SET AUTOCOMMIT = 0;

START TRANSACTION;

INSERT INTO GENRE_3NF (genre_id, genre_name)
VALUES (30, 'Anime');

SAVEPOINT SP_GenreAdded;

INSERT INTO USERS_3NF (user_id, user_name, email)
VALUES (104, 'Amit Verma', 'amit@sample.com');

SAVEPOINT SP_UserAdded;

-- this insert fails on purpose (invalid plan). Run the lines below it one by one if your client stops on error
INSERT INTO SUBSCRIPTION_3NF (subscription_id, user_id, plan_name, price, start_date, end_date)
VALUES (999, 104, 'InvalidPlan', 0.00, '2026-01-01', '2026-01-01');

ROLLBACK TO SAVEPOINT SP_UserAdded;

INSERT INTO SUBSCRIPTION_3NF (subscription_id, user_id, plan_name, price, start_date, end_date)
VALUES (505, 104, 'Basic', 199.00, '2026-03-01', '2026-03-31');

COMMIT;

SET AUTOCOMMIT = 1;

SELECT * FROM GENRE_3NF;
SELECT * FROM USERS_3NF;
SELECT * FROM SUBSCRIPTION_3NF;
