-- Flaschey dummy seed data
-- Login Syaput: email=syahiraputri@gmail.com / password=12345678 (semua akun dummy pakai password sama: 12345678)
-- Run: mysql -u root flaschey < database/seed_dummy_data.sql
SET FOREIGN_KEY_CHECKS=0;

INSERT INTO users (name, username, email, password, avatar_path, streak_count, last_trink_date, created_at, updated_at) VALUES
('Syaput', 'syaput', 'syahiraputri@gmail.com', '$2b$10$KFikJwmtzllds1y/3AlZiuqPs9d.L8Jbtwr5SGzpTtCW8Vv0QGKEm', NULL, 15, '2026-06-11', NOW(), NOW()),
('Dimas Pratama', 'dimas.p', 'dimas.p@example.com', '$2b$10$KFikJwmtzllds1y/3AlZiuqPs9d.L8Jbtwr5SGzpTtCW8Vv0QGKEm', NULL, 8, '2026-06-11', NOW(), NOW()),
('Aulia Rahma', 'aulia.r', 'aulia.r@example.com', '$2b$10$KFikJwmtzllds1y/3AlZiuqPs9d.L8Jbtwr5SGzpTtCW8Vv0QGKEm', NULL, 12, '2026-06-11', NOW(), NOW()),
('Bagas Saputro', 'bagas.s', 'bagas.s@example.com', '$2b$10$KFikJwmtzllds1y/3AlZiuqPs9d.L8Jbtwr5SGzpTtCW8Vv0QGKEm', NULL, 3, '2026-06-11', NOW(), NOW()),
('Citra Lestari', 'citra.l', 'citra.l@example.com', '$2b$10$KFikJwmtzllds1y/3AlZiuqPs9d.L8Jbtwr5SGzpTtCW8Vv0QGKEm', NULL, 6, '2026-06-11', NOW(), NOW()),
('Rendra Wijaya', 'rendra.w', 'rendra.w@example.com', '$2b$10$KFikJwmtzllds1y/3AlZiuqPs9d.L8Jbtwr5SGzpTtCW8Vv0QGKEm', NULL, 1, '2026-06-11', NOW(), NOW()),
('Putri Ayu', 'putri.ayu', 'putri.ayu@example.com', '$2b$10$KFikJwmtzllds1y/3AlZiuqPs9d.L8Jbtwr5SGzpTtCW8Vv0QGKEm', NULL, 4, '2026-06-10', NOW(), NOW()),
('Fajar Nugroho', 'fajar.n', 'fajar.n@example.com', '$2b$10$KFikJwmtzllds1y/3AlZiuqPs9d.L8Jbtwr5SGzpTtCW8Vv0QGKEm', NULL, 2, '2026-06-09', NOW(), NOW()),
('Salsa Amelia', 'salsa.a', 'salsa.a@example.com', '$2b$10$KFikJwmtzllds1y/3AlZiuqPs9d.L8Jbtwr5SGzpTtCW8Vv0QGKEm', NULL, 7, '2026-06-10', NOW(), NOW()),
('Ilham Maulana', 'ilham.m', 'ilham.m@example.com', '$2b$10$KFikJwmtzllds1y/3AlZiuqPs9d.L8Jbtwr5SGzpTtCW8Vv0QGKEm', NULL, 5, '2026-06-08', NOW(), NOW()),
('Nadia Putri', 'nadia.p', 'nadia.p@example.com', '$2b$10$KFikJwmtzllds1y/3AlZiuqPs9d.L8Jbtwr5SGzpTtCW8Vv0QGKEm', NULL, 9, '2026-06-11', NOW(), NOW());

SET @u_syaput = (SELECT id FROM users WHERE username='syaput');
SET @u_dimas_p = (SELECT id FROM users WHERE username='dimas.p');
SET @u_aulia_r = (SELECT id FROM users WHERE username='aulia.r');
SET @u_bagas_s = (SELECT id FROM users WHERE username='bagas.s');
SET @u_citra_l = (SELECT id FROM users WHERE username='citra.l');
SET @u_rendra_w = (SELECT id FROM users WHERE username='rendra.w');
SET @u_putri_ayu = (SELECT id FROM users WHERE username='putri.ayu');
SET @u_fajar_n = (SELECT id FROM users WHERE username='fajar.n');
SET @u_salsa_a = (SELECT id FROM users WHERE username='salsa.a');
SET @u_ilham_m = (SELECT id FROM users WHERE username='ilham.m');
SET @u_nadia_p = (SELECT id FROM users WHERE username='nadia.p');

INSERT INTO tumblers (user_id, name, capacity_ml, created_at, updated_at) VALUES
(@u_syaput, 'Tumbler Pink Hydro', 500, NOW(), NOW()),
(@u_syaput, 'Botol Sport Biru', 1000, NOW(), NOW()),
(@u_dimas_p, 'Tumbler Hitam Doff', 750, NOW(), NOW()),
(@u_aulia_r, 'Botol Lucu Pastel', 600, NOW(), NOW()),
(@u_bagas_s, 'Tumbler Stainless', 900, NOW(), NOW()),
(@u_citra_l, 'Botol Minimalis', 500, NOW(), NOW()),
(@u_rendra_w, 'Tumbler Olahraga', 1000, NOW(), NOW());

SET @t_syaput = (SELECT id FROM tumblers WHERE user_id=@u_syaput AND name='Tumbler Pink Hydro' LIMIT 1);
SET @t_dimas_p = (SELECT id FROM tumblers WHERE user_id=@u_dimas_p AND name='Tumbler Hitam Doff' LIMIT 1);
SET @t_aulia_r = (SELECT id FROM tumblers WHERE user_id=@u_aulia_r AND name='Botol Lucu Pastel' LIMIT 1);
SET @t_bagas_s = (SELECT id FROM tumblers WHERE user_id=@u_bagas_s AND name='Tumbler Stainless' LIMIT 1);
SET @t_citra_l = (SELECT id FROM tumblers WHERE user_id=@u_citra_l AND name='Botol Minimalis' LIMIT 1);
SET @t_rendra_w = (SELECT id FROM tumblers WHERE user_id=@u_rendra_w AND name='Tumbler Olahraga' LIMIT 1);

INSERT INTO trinks (user_id, tumbler_id, ml_amount, photo_path, is_pinned, posted_at, created_at, updated_at) VALUES
(@u_syaput, @t_syaput, 300, NULL, 1, '2026-06-11 06:30:00', '2026-06-11 06:30:00', '2026-06-11 06:30:00'),
(@u_syaput, @t_syaput, 250, NULL, 0, '2026-06-11 09:15:00', '2026-06-11 09:15:00', '2026-06-11 09:15:00'),
(@u_syaput, NULL, 400, NULL, 0, '2026-06-11 12:45:00', '2026-06-11 12:45:00', '2026-06-11 12:45:00'),
(@u_syaput, @t_syaput, 350, NULL, 0, '2026-06-11 16:20:00', '2026-06-11 16:20:00', '2026-06-11 16:20:00'),
(@u_dimas_p, @t_dimas_p, 500, NULL, 0, '2026-06-11 07:00:00', '2026-06-11 07:00:00', '2026-06-11 07:00:00'),
(@u_dimas_p, NULL, 400, NULL, 0, '2026-06-11 11:30:00', '2026-06-11 11:30:00', '2026-06-11 11:30:00'),
(@u_dimas_p, NULL, 600, NULL, 0, '2026-06-11 15:00:00', '2026-06-11 15:00:00', '2026-06-11 15:00:00'),
(@u_aulia_r, @t_aulia_r, 600, NULL, 0, '2026-06-11 07:30:00', '2026-06-11 07:30:00', '2026-06-11 07:30:00'),
(@u_aulia_r, NULL, 700, NULL, 0, '2026-06-11 10:45:00', '2026-06-11 10:45:00', '2026-06-11 10:45:00'),
(@u_aulia_r, NULL, 700, NULL, 0, '2026-06-11 14:30:00', '2026-06-11 14:30:00', '2026-06-11 14:30:00'),
(@u_bagas_s, @t_bagas_s, 450, NULL, 0, '2026-06-11 08:00:00', '2026-06-11 08:00:00', '2026-06-11 08:00:00'),
(@u_bagas_s, NULL, 450, NULL, 0, '2026-06-11 13:10:00', '2026-06-11 13:10:00', '2026-06-11 13:10:00'),
(@u_citra_l, @t_citra_l, 500, NULL, 0, '2026-06-11 08:45:00', '2026-06-11 08:45:00', '2026-06-11 08:45:00'),
(@u_citra_l, NULL, 600, NULL, 0, '2026-06-11 12:00:00', '2026-06-11 12:00:00', '2026-06-11 12:00:00'),
(@u_citra_l, NULL, 650, NULL, 0, '2026-06-11 17:30:00', '2026-06-11 17:30:00', '2026-06-11 17:30:00'),
(@u_rendra_w, @t_rendra_w, 550, NULL, 0, '2026-06-11 09:00:00', '2026-06-11 09:00:00', '2026-06-11 09:00:00'),
(@u_rendra_w, NULL, 550, NULL, 0, '2026-06-11 14:00:00', '2026-06-11 14:00:00', '2026-06-11 14:00:00'),
(@u_syaput, NULL, 300, NULL, 0, '2026-06-10 07:00:00', '2026-06-10 07:00:00', '2026-06-10 07:00:00'),
(@u_syaput, NULL, 350, NULL, 0, '2026-06-10 12:00:00', '2026-06-10 12:00:00', '2026-06-10 12:00:00'),
(@u_syaput, NULL, 250, NULL, 0, '2026-06-10 18:00:00', '2026-06-10 18:00:00', '2026-06-10 18:00:00'),
(@u_dimas_p, NULL, 400, NULL, 0, '2026-06-10 07:00:00', '2026-06-10 07:00:00', '2026-06-10 07:00:00'),
(@u_dimas_p, NULL, 500, NULL, 0, '2026-06-10 12:00:00', '2026-06-10 12:00:00', '2026-06-10 12:00:00'),
(@u_aulia_r, NULL, 600, NULL, 0, '2026-06-10 07:00:00', '2026-06-10 07:00:00', '2026-06-10 07:00:00'),
(@u_aulia_r, NULL, 650, NULL, 0, '2026-06-10 12:00:00', '2026-06-10 12:00:00', '2026-06-10 12:00:00'),
(@u_citra_l, NULL, 500, NULL, 0, '2026-06-10 07:00:00', '2026-06-10 07:00:00', '2026-06-10 07:00:00'),
(@u_citra_l, NULL, 400, NULL, 0, '2026-06-10 12:00:00', '2026-06-10 12:00:00', '2026-06-10 12:00:00'),
(@u_syaput, NULL, 200, NULL, 0, '2026-06-01 07:30:00', '2026-06-01 07:30:00', '2026-06-01 07:30:00'),
(@u_syaput, NULL, 200, NULL, 0, '2026-06-01 12:30:00', '2026-06-01 12:30:00', '2026-06-01 12:30:00'),
(@u_syaput, NULL, 450, NULL, 0, '2026-06-01 17:30:00', '2026-06-01 17:30:00', '2026-06-01 17:30:00'),
(@u_syaput, NULL, 250, NULL, 0, '2026-06-02 07:30:00', '2026-06-02 07:30:00', '2026-06-02 07:30:00'),
(@u_syaput, NULL, 250, NULL, 0, '2026-06-02 12:30:00', '2026-06-02 12:30:00', '2026-06-02 12:30:00'),
(@u_syaput, NULL, 450, NULL, 0, '2026-06-03 07:30:00', '2026-06-03 07:30:00', '2026-06-03 07:30:00'),
(@u_syaput, NULL, 450, NULL, 0, '2026-06-04 07:30:00', '2026-06-04 07:30:00', '2026-06-04 07:30:00'),
(@u_syaput, NULL, 400, NULL, 0, '2026-06-05 07:30:00', '2026-06-05 07:30:00', '2026-06-05 07:30:00'),
(@u_syaput, NULL, 200, NULL, 0, '2026-06-05 12:30:00', '2026-06-05 12:30:00', '2026-06-05 12:30:00'),
(@u_syaput, NULL, 400, NULL, 0, '2026-06-05 17:30:00', '2026-06-05 17:30:00', '2026-06-05 17:30:00'),
(@u_syaput, NULL, 200, NULL, 0, '2026-06-06 07:30:00', '2026-06-06 07:30:00', '2026-06-06 07:30:00'),
(@u_syaput, NULL, 200, NULL, 0, '2026-06-06 12:30:00', '2026-06-06 12:30:00', '2026-06-06 12:30:00'),
(@u_syaput, NULL, 250, NULL, 0, '2026-06-07 07:30:00', '2026-06-07 07:30:00', '2026-06-07 07:30:00'),
(@u_syaput, NULL, 400, NULL, 0, '2026-06-08 07:30:00', '2026-06-08 07:30:00', '2026-06-08 07:30:00'),
(@u_syaput, NULL, 200, NULL, 0, '2026-06-09 07:30:00', '2026-06-09 07:30:00', '2026-06-09 07:30:00'),
(@u_syaput, NULL, 400, NULL, 0, '2026-06-09 12:30:00', '2026-06-09 12:30:00', '2026-06-09 12:30:00'),
(@u_syaput, NULL, 250, NULL, 0, '2026-06-09 17:30:00', '2026-06-09 17:30:00', '2026-06-09 17:30:00'),
(@u_syaput, NULL, 250, NULL, 0, '2026-05-02 08:15:00', '2026-05-02 08:15:00', '2026-05-02 08:15:00'),
(@u_syaput, NULL, 350, NULL, 0, '2026-05-02 14:15:00', '2026-05-02 14:15:00', '2026-05-02 14:15:00'),
(@u_syaput, NULL, 500, NULL, 0, '2026-05-04 08:15:00', '2026-05-04 08:15:00', '2026-05-04 08:15:00'),
(@u_syaput, NULL, 500, NULL, 0, '2026-05-04 14:15:00', '2026-05-04 14:15:00', '2026-05-04 14:15:00'),
(@u_syaput, NULL, 500, NULL, 0, '2026-05-05 08:15:00', '2026-05-05 08:15:00', '2026-05-05 08:15:00'),
(@u_syaput, NULL, 450, NULL, 0, '2026-05-07 08:15:00', '2026-05-07 08:15:00', '2026-05-07 08:15:00'),
(@u_syaput, NULL, 300, NULL, 0, '2026-05-09 08:15:00', '2026-05-09 08:15:00', '2026-05-09 08:15:00'),
(@u_syaput, NULL, 300, NULL, 0, '2026-05-09 14:15:00', '2026-05-09 14:15:00', '2026-05-09 14:15:00'),
(@u_syaput, NULL, 250, NULL, 0, '2026-05-12 08:15:00', '2026-05-12 08:15:00', '2026-05-12 08:15:00'),
(@u_syaput, NULL, 200, NULL, 0, '2026-05-14 08:15:00', '2026-05-14 08:15:00', '2026-05-14 08:15:00'),
(@u_syaput, NULL, 200, NULL, 0, '2026-05-14 14:15:00', '2026-05-14 14:15:00', '2026-05-14 14:15:00'),
(@u_syaput, NULL, 200, NULL, 0, '2026-05-15 08:15:00', '2026-05-15 08:15:00', '2026-05-15 08:15:00'),
(@u_syaput, NULL, 300, NULL, 0, '2026-05-15 14:15:00', '2026-05-15 14:15:00', '2026-05-15 14:15:00'),
(@u_syaput, NULL, 400, NULL, 0, '2026-05-18 08:15:00', '2026-05-18 08:15:00', '2026-05-18 08:15:00'),
(@u_syaput, NULL, 300, NULL, 0, '2026-05-18 14:15:00', '2026-05-18 14:15:00', '2026-05-18 14:15:00'),
(@u_syaput, NULL, 450, NULL, 0, '2026-05-20 08:15:00', '2026-05-20 08:15:00', '2026-05-20 08:15:00'),
(@u_syaput, NULL, 400, NULL, 0, '2026-05-22 08:15:00', '2026-05-22 08:15:00', '2026-05-22 08:15:00'),
(@u_syaput, NULL, 200, NULL, 0, '2026-05-22 14:15:00', '2026-05-22 14:15:00', '2026-05-22 14:15:00'),
(@u_syaput, NULL, 200, NULL, 0, '2026-05-25 08:15:00', '2026-05-25 08:15:00', '2026-05-25 08:15:00'),
(@u_syaput, NULL, 400, NULL, 0, '2026-05-25 14:15:00', '2026-05-25 14:15:00', '2026-05-25 14:15:00'),
(@u_syaput, NULL, 500, NULL, 0, '2026-05-27 08:15:00', '2026-05-27 08:15:00', '2026-05-27 08:15:00'),
(@u_syaput, NULL, 450, NULL, 0, '2026-05-27 14:15:00', '2026-05-27 14:15:00', '2026-05-27 14:15:00'),
(@u_syaput, NULL, 400, NULL, 0, '2026-05-28 08:15:00', '2026-05-28 08:15:00', '2026-05-28 08:15:00'),
(@u_syaput, NULL, 250, NULL, 0, '2026-05-28 14:15:00', '2026-05-28 14:15:00', '2026-05-28 14:15:00'),
(@u_syaput, NULL, 200, NULL, 0, '2026-04-03 09:00:00', '2026-04-03 09:00:00', '2026-04-03 09:00:00'),
(@u_syaput, NULL, 300, NULL, 0, '2026-04-06 09:00:00', '2026-04-06 09:00:00', '2026-04-06 09:00:00'),
(@u_syaput, NULL, 250, NULL, 0, '2026-04-09 09:00:00', '2026-04-09 09:00:00', '2026-04-09 09:00:00'),
(@u_syaput, NULL, 350, NULL, 0, '2026-04-11 09:00:00', '2026-04-11 09:00:00', '2026-04-11 09:00:00'),
(@u_syaput, NULL, 350, NULL, 0, '2026-04-14 09:00:00', '2026-04-14 09:00:00', '2026-04-14 09:00:00'),
(@u_syaput, NULL, 300, NULL, 0, '2026-04-14 14:00:00', '2026-04-14 14:00:00', '2026-04-14 14:00:00'),
(@u_syaput, NULL, 300, NULL, 0, '2026-04-17 09:00:00', '2026-04-17 09:00:00', '2026-04-17 09:00:00'),
(@u_syaput, NULL, 250, NULL, 0, '2026-04-20 09:00:00', '2026-04-20 09:00:00', '2026-04-20 09:00:00'),
(@u_syaput, NULL, 300, NULL, 0, '2026-04-20 14:00:00', '2026-04-20 14:00:00', '2026-04-20 14:00:00'),
(@u_syaput, NULL, 400, NULL, 0, '2026-04-23 09:00:00', '2026-04-23 09:00:00', '2026-04-23 09:00:00'),
(@u_syaput, NULL, 400, NULL, 0, '2026-04-26 09:00:00', '2026-04-26 09:00:00', '2026-04-26 09:00:00'),
(@u_syaput, NULL, 250, NULL, 0, '2026-04-29 09:00:00', '2026-04-29 09:00:00', '2026-04-29 09:00:00'),
(@u_putri_ayu, NULL, 400, NULL, 0, '2026-06-10 09:00:00', '2026-06-10 09:00:00', '2026-06-10 09:00:00'),
(@u_putri_ayu, NULL, 400, NULL, 0, '2026-06-09 15:00:00', '2026-06-09 15:00:00', '2026-06-09 15:00:00'),
(@u_fajar_n, NULL, 400, NULL, 0, '2026-06-10 09:00:00', '2026-06-10 09:00:00', '2026-06-10 09:00:00'),
(@u_fajar_n, NULL, 500, NULL, 0, '2026-06-09 15:00:00', '2026-06-09 15:00:00', '2026-06-09 15:00:00'),
(@u_salsa_a, NULL, 500, NULL, 0, '2026-06-10 09:00:00', '2026-06-10 09:00:00', '2026-06-10 09:00:00'),
(@u_salsa_a, NULL, 500, NULL, 0, '2026-06-09 15:00:00', '2026-06-09 15:00:00', '2026-06-09 15:00:00'),
(@u_ilham_m, NULL, 300, NULL, 0, '2026-06-10 09:00:00', '2026-06-10 09:00:00', '2026-06-10 09:00:00'),
(@u_ilham_m, NULL, 500, NULL, 0, '2026-06-09 15:00:00', '2026-06-09 15:00:00', '2026-06-09 15:00:00'),
(@u_nadia_p, NULL, 400, NULL, 0, '2026-06-10 09:00:00', '2026-06-10 09:00:00', '2026-06-10 09:00:00'),
(@u_nadia_p, NULL, 300, NULL, 0, '2026-06-09 15:00:00', '2026-06-09 15:00:00', '2026-06-09 15:00:00');

INSERT INTO friendships (requester_id, addressee_id, status, created_at, updated_at) VALUES
(@u_syaput, @u_dimas_p, 'accepted', NOW(), NOW()),
(@u_syaput, @u_aulia_r, 'accepted', NOW(), NOW()),
(@u_syaput, @u_bagas_s, 'accepted', NOW(), NOW()),
(@u_syaput, @u_citra_l, 'accepted', NOW(), NOW()),
(@u_syaput, @u_rendra_w, 'accepted', NOW(), NOW()),
(@u_putri_ayu, @u_fajar_n, 'accepted', NOW(), NOW()),
(@u_putri_ayu, @u_salsa_a, 'accepted', NOW(), NOW()),
(@u_fajar_n, @u_ilham_m, 'accepted', NOW(), NOW()),
(@u_salsa_a, @u_nadia_p, 'accepted', NOW(), NOW()),
(@u_ilham_m, @u_nadia_p, 'accepted', NOW(), NOW()),
(@u_putri_ayu, @u_ilham_m, 'accepted', NOW(), NOW()),
(@u_nadia_p, @u_syaput, 'pending', NOW(), NOW());

-- Likes & comments on Syaput's first trink hari ini, dan likes Syaput ke trink Aulia
SET @trink1 = (SELECT id FROM trinks WHERE user_id=@u_syaput AND posted_at='2026-06-11 06:30:00' LIMIT 1);
SET @trink2 = (SELECT id FROM trinks WHERE user_id=@u_aulia_r AND posted_at='2026-06-11 07:30:00' LIMIT 1);
INSERT INTO likes (user_id, trink_id, created_at, updated_at) VALUES
(@u_dimas_p, @trink1, NOW(), NOW()),
(@u_aulia_r, @trink1, NOW(), NOW()),
(@u_citra_l, @trink1, NOW(), NOW()),
(@u_syaput, @trink2, NOW(), NOW()),
(@u_dimas_p, @trink2, NOW(), NOW());

INSERT INTO comments (user_id, trink_id, body, created_at, updated_at) VALUES
(@u_dimas_p, @trink1, 'Semangat terus minumnya! 💪', NOW(), NOW()),
(@u_aulia_r, @trink1, 'Mantap, lanjutkan!', NOW(), NOW()),
(@u_syaput, @trink2, 'Wah udah banyak banget!', NOW(), NOW());

SET FOREIGN_KEY_CHECKS=1;
