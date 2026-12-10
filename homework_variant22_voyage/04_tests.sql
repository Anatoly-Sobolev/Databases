
BEGIN;
SET search_path = voyage, public;
CREATE FUNCTION pg_temp.rejected(test_name text, statement text, expected_state text) RETURNS void
LANGUAGE plpgsql AS $$
BEGIN
  BEGIN
    EXECUTE statement;
  EXCEPTION WHEN OTHERS THEN
    IF SQLSTATE <> expected_state THEN
      RAISE EXCEPTION '%: ожидалось %, получено %: %', test_name, expected_state, SQLSTATE, SQLERRM;
    END IF;
    RAISE NOTICE 'OK: % [%]', test_name, SQLSTATE;
    RETURN;
  END;
  RAISE EXCEPTION '%: ошибочная операция не отклонена', test_name;
END $$;

DO $$
BEGIN
  IF (SELECT count(*) FROM trip_itinerary WHERE trip_id=1) <> 2
     OR (SELECT max(departure_from_city) FROM trip_itinerary WHERE trip_id=1) <> DATE '2027-02-14' THEN
    RAISE EXCEPTION 'Не рассчитаны даты программы';
  END IF;
  IF (SELECT count(*) FROM trip_roster WHERE trip_id=1 AND discount_percent=5 AND contract_price=39900) <> 2
     OR (SELECT count(*) FROM trip_roster WHERE trip_id=1 AND discount_percent=0 AND contract_price=42000) <> 1 THEN
    RAISE EXCEPTION 'Ошибочный расчёт групповой/индивидуальной цены';
  END IF;
  IF (SELECT available_seats FROM trip_capacity WHERE trip_id=1) <> 0
     OR (SELECT available_seats FROM trip_capacity WHERE trip_id=2) <> 2 THEN
    RAISE EXCEPTION 'Неверный остаток мест';
  END IF;
  IF (SELECT count(*) FROM compensation_register WHERE trip_id=1 AND amount=6500 AND paid_on='2027-02-17') <> 1 THEN
    RAISE EXCEPTION 'Неверная договорная выплата';
  END IF;
  RAISE NOTICE 'OK: 4 положительные проверки (маршрут, цены, места, компенсация)';
END $$;

SELECT pg_temp.rejected('Чужая страна в маршруте',
 $q$INSERT INTO route_step VALUES (2,1,1,3,3,0,2,'Вне страны')$q$, '23503');
SELECT pg_temp.rejected('Гостиница другого класса',
 $q$INSERT INTO hotel(city_id,name,stars) VALUES(1,'Пять звёзд',5)$q$, '23514');
SELECT pg_temp.rejected('Отель не в городе пункта',
 $q$INSERT INTO route_step VALUES (2,1,1,1,2,0,2,'Другой город')$q$, '23503');
SELECT pg_temp.rejected('Пункт за пределами тура',
 $q$INSERT INTO route_step VALUES (2,1,1,1,1,0,3,'Позднее окончание')$q$, '23514');
SELECT pg_temp.rejected('Выезд без программы',
 $q$INSERT INTO trip(route_id,representative_id,departure_date,capacity,group_size)
     VALUES(2,1,'2027-05-12',3,3)$q$, '23514');
SELECT pg_temp.rejected('План больше вместимости',
 $q$INSERT INTO trip(route_id,representative_id,departure_date,capacity,group_size)
     VALUES(1,1,'2027-05-12',2,3)$q$, '23514');
SELECT pg_temp.rejected('Переполнение группы заявкой',
 $q$INSERT INTO booking(trip_id,party_size) VALUES(2,3)$q$, '23514');
SELECT pg_temp.rejected('Закрытие незаполненной группы',
 $q$UPDATE trip SET finalized=true WHERE trip_id=2$q$, '23514');
SELECT pg_temp.rejected('Новая заявка в закрытый выезд',
 $q$INSERT INTO booking(trip_id,party_size) VALUES(1,1)$q$, '23514');
SELECT pg_temp.rejected('Изменение назначенной программы',
 $q$UPDATE route_step SET excursion='Другая программа' WHERE route_id=1 AND step_no=1$q$, '23514');
SELECT pg_temp.rejected('Двойная компенсация',
 $q$INSERT INTO claim(booking_id,client_id,reason,claimed_on)
    VALUES(1,1,'Попытка повторного оформления','2027-02-15')$q$, '23505');
SELECT pg_temp.rejected('Заявление о компенсации до выезда',
 $q$INSERT INTO claim(booking_id,client_id,reason,claimed_on)
    VALUES(1,2,'Некорректная дата','2027-02-01')$q$, '23514');
SELECT pg_temp.rejected('Изменение выплаченной компенсации',
 $q$UPDATE claim SET reason='Другое основание' WHERE claim_id=1$q$, '23514');
SELECT pg_temp.rejected('Дублирование документа клиента',
 $q$INSERT INTO client(last_name,first_name,birth_date,doc_type,doc_series,doc_number,doc_issued_on,doc_issuer,has_foreign_passport)
    VALUES('Проверочный','Клиент','1992-05-07','Тестовый документ','DEMO','A02','2019-08-21','Вымышленное подразделение',true)$q$, '23505');

DO $$
DECLARE
  b1 bigint;
  b2 bigint;
BEGIN
  BEGIN
    INSERT INTO booking(trip_id,party_size) VALUES(2,2) RETURNING booking_id INTO b1;
    INSERT INTO booking_traveler(booking_id,trip_id,client_id,agreed_compensation) VALUES(b1,2,4,0);
    SET CONSTRAINTS ALL IMMEDIATE;
    RAISE EXCEPTION 'Неполная заявка проведена';
  EXCEPTION WHEN check_violation THEN
    RAISE NOTICE 'OK: отложенная проверка неполного состава заявки';
  END;
  BEGIN
    INSERT INTO booking(trip_id,party_size) VALUES(2,1) RETURNING booking_id INTO b1;
    INSERT INTO booking(trip_id,party_size) VALUES(2,1) RETURNING booking_id INTO b2;
    INSERT INTO booking_traveler(booking_id,trip_id,client_id,agreed_compensation) VALUES(b1,2,4,0);
    INSERT INTO booking_traveler(booking_id,trip_id,client_id,agreed_compensation) VALUES(b2,2,4,0);
    RAISE EXCEPTION 'Повторное участие не отклонено';
  EXCEPTION WHEN unique_violation THEN
    RAISE NOTICE 'OK: запрет повторного участия клиента в том же выезде';
  END;
  INSERT INTO booking(trip_id,party_size) VALUES(2,2) RETURNING booking_id INTO b1;
  INSERT INTO booking_traveler(booking_id,trip_id,client_id,agreed_compensation) VALUES(b1,2,1,1000),(b1,2,2,1000);
  SET CONSTRAINTS ALL IMMEDIATE;
  UPDATE trip SET finalized=true WHERE trip_id=2;
  INSERT INTO claim(booking_id,client_id,reason,claimed_on,amount)
  VALUES(b1,1,'Оформление до выплаты','2027-04-20',12345);
  IF (SELECT amount FROM claim WHERE booking_id=b1 AND client_id=1) <> 1000 THEN
    RAISE EXCEPTION 'Переданная вручную сумма не заменена договорной';
  END IF;
  RAISE NOTICE 'OK: транзакция полной заявки, закрытие группы и подстановка договорной суммы';
END $$;
DO $$
BEGIN
  INSERT INTO route_step VALUES (2,1,1,1,1,0,2,'Одногородская программа');
  INSERT INTO trip(route_id,representative_id,departure_date,capacity,group_size)
    VALUES(2,1,'2027-05-12',3,3);
  IF (SELECT count(*) FROM trip_itinerary WHERE route_name='Проверочный маршрут') <> 1 THEN
    RAISE EXCEPTION 'Не удалось назначить выезд в один город';
  END IF;
  RAISE NOTICE 'OK: выезд по полному маршруту в один город';
END $$;
ROLLBACK;

SELECT '22 проверки пройдено' AS result;
