
SET search_path = voyage, public;

-- Программа выезда по порядку посещения городов.
SELECT step_no, city, hotel, stars, arrival_date, departure_from_city, stay_days, excursion
FROM trip_itinerary WHERE trip_id = 1 ORDER BY step_no;

-- Состав сформированной группы, сопровождающий и индивидуальная цена.
SELECT representative, traveler, has_foreign_passport, party_size, discount_percent, contract_price
FROM trip_roster WHERE trip_id = 1 ORDER BY booking_id, traveler;

-- Свободные места и заполненность выездов.
SELECT trip_id, departure_date, capacity, group_size, booked_seats, available_seats, finalized
FROM trip_capacity ORDER BY departure_date;

-- Оформленные и фактически выплаченные компенсации за период.
SELECT route_name, traveler, reason, claimed_on, paid_on, amount
FROM compensation_register
WHERE claimed_on >= DATE '2027-02-01' AND claimed_on < DATE '2027-03-01'
ORDER BY claimed_on, claim_id;
