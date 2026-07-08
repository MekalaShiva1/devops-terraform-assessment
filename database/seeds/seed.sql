DO $$
DECLARE
    org_ids UUID[] := ARRAY[
        '11111111-1111-1111-1111-111111111111'::UUID,
        '22222222-2222-2222-2222-222222222222'::UUID,
        '33333333-3333-3333-3333-333333333333'::UUID,
        '44444444-4444-4444-4444-444444444444'::UUID
    ];
    cities TEXT[] := ARRAY['delhi', 'mumbai', 'hyderabad', 'bangalore', 'chennai'];
    statuses TEXT[] := ARRAY['confirmed', 'cancelled', 'completed'];
    names TEXT[] := ARRAY[
        'Aarav Sharma', 'Aditi Nair', 'Ananya Verma', 'Arjun Patel', 'Bhavya Rao',
        'Chetan Singh', 'Deepika Iyer', 'Divya Menon', 'Harshit Kapoor', 'Ishaan Joshi',
        'Kavya Reddy', 'Krishna Das', 'Meera Bhatia', 'Nikhil Malhotra', 'Pooja Agarwal',
        'Rahul Khanna', 'Riya Gupta', 'Saanvi Tiwari', 'Sanjay Mehta', 'Shruti Kulkarni',
        'Tanvi Choudhary', 'Uday Bhatt', 'Vikram Kapoor', 'Yashika Srinivasan', 'Zoya Khan'
    ];
    hotel_ids TEXT[] := ARRAY[
        'H1001', 'H1002', 'H1003', 'H1004', 'H1005', 'H1006', 'H1007', 'H1008', 'H1009', 'H1010'
    ];
    i INT;
    org_id UUID;
    city_name TEXT;
    status_name TEXT;
    guest_name TEXT;
    hotel_id_value TEXT;
    checkin_date DATE;
    checkout_date DATE;
    booking_amount NUMERIC(12,2);
    created_at TIMESTAMP;
BEGIN
    FOR i IN 1..100 LOOP
        org_id := org_ids[(i % array_length(org_ids, 1)) + 1];
        city_name := cities[(i % array_length(cities, 1)) + 1];
        status_name := statuses[(i % array_length(statuses, 1)) + 1];
        guest_name := names[(i % array_length(names, 1)) + 1];
        hotel_id_value := hotel_ids[(i % array_length(hotel_ids, 1)) + 1];
        checkin_date := CURRENT_DATE - ((i % 20) + 1);
        checkout_date := checkin_date + ((i % 3) + 1);
        booking_amount := ROUND(1500 + (i % 25) * 125.5 + (i % 7) * 40.0, 2);
        created_at := CURRENT_TIMESTAMP - ((i % 30) * INTERVAL '1 day');

        INSERT INTO hotel_bookings (
            id,
            org_id,
            hotel_id,
            city,
            checkin_date,
            checkout_date,
            amount,
            status,
            created_at
        )
        VALUES (
            gen_random_uuid(),
            org_id,
            hotel_id_value,
            city_name,
            checkin_date,
            checkout_date,
            booking_amount,
            status_name,
            created_at
        );
    END LOOP;
END $$;

INSERT INTO booking_events (booking_id, event_type, payload, created_at)
SELECT
    hb.id,
    'booking_created',
    jsonb_build_object(
        'city', hb.city,
        'status', hb.status,
        'amount', hb.amount
    ),
    hb.created_at
FROM hotel_bookings hb
ORDER BY hb.created_at DESC
LIMIT 60;

INSERT INTO booking_events (booking_id, event_type, payload, created_at)
SELECT
    hb.id,
    'booking_updated',
    jsonb_build_object('status', hb.status),
    hb.created_at + INTERVAL '2 hours'
FROM hotel_bookings hb
WHERE hb.status IN ('confirmed', 'completed')
ORDER BY hb.created_at DESC
LIMIT 40;