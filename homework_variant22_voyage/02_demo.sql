
BEGIN;
SET search_path = voyage, public;
INSERT INTO country (name) VALUES ('Армения'), ('Грузия');
INSERT INTO city (country_id, name) VALUES (1,'Ереван'), (1,'Гюмри'), (2,'Тбилиси');
INSERT INTO hotel (city_id, name, stars) VALUES (1,'Учебный отель «Каскад»',4), (2,'Учебный отель «Арка»',3), (3,'Учебный отель «Мост»',4);
INSERT INTO representative (employee_code, last_name, first_name) VALUES ('DEMO-01','Учебный','Пётр');
INSERT INTO route (country_id, name, duration_days, price) VALUES (1,'Города Армении',5,42000), (1,'Проверочный маршрут',3,30000);
INSERT INTO route_step (route_id,step_no,country_id,city_id,hotel_id,arrival_offset,departure_offset,excursion) VALUES
 (1,1,1,1,1,0,2,'Пешая экскурсия по центру Еревана'),
 (1,2,1,2,2,2,4,'Обзорная экскурсия по Гюмри');
INSERT INTO trip (route_id,representative_id,departure_date,capacity,group_size) VALUES
 (1,1,DATE '2027-02-10',4,3),
 (1,1,DATE '2027-04-20',2,2);
INSERT INTO discount_rule VALUES (1,0),(2,5),(3,10),(5,15);
INSERT INTO client (last_name,first_name,birth_date,doc_type,doc_series,doc_number,doc_issued_on,doc_issuer,has_foreign_passport) VALUES
 ('Учебная','Анна','1994-11-18','Тестовый документ','DEMO','A01','2020-07-14','Вымышленное подразделение',true),
 ('Учебный','Борис','1992-05-07','Тестовый документ','DEMO','A02','2019-08-21','Вымышленное подразделение',true),
 ('Учебная','Вера','1996-04-13','Тестовый документ','DEMO','A03','2021-02-03','Вымышленное подразделение',false),
 ('Учебный','Григорий','1990-03-19','Тестовый документ','DEMO','A04','2019-08-22','Вымышленное подразделение',true);
INSERT INTO booking (trip_id,party_size) VALUES (1,2),(1,1);
INSERT INTO booking_traveler (booking_id,trip_id,client_id,agreed_compensation) VALUES
 (1,1,1,6500),(1,1,2,6500),(2,1,3,3000);
UPDATE trip SET finalized = true WHERE trip_id = 1;
INSERT INTO claim (booking_id,client_id,reason,claimed_on,paid_on)
VALUES (1,1,'Оплаченная экскурсия не проведена по вине фирмы','2027-02-14','2027-02-17');
COMMIT;
