-- Car Pooling and Safety System
-- DBMS Project | SQLite 3
-- Run this script in SQLite. It creates the schema, inserts sample data,
-- and runs the eight report queries documented in the project report.

PRAGMA foreign_keys = ON;

-- 1. TABLE CREATION
CREATE TABLE users (
    user_id INTEGER PRIMARY KEY,
    name VARCHAR(50) NOT NULL,
    email VARCHAR(80) NOT NULL UNIQUE,
    phone_no VARCHAR(15) NOT NULL UNIQUE
);

CREATE TABLE drivers (
    driver_id INTEGER PRIMARY KEY,
    name VARCHAR(50) NOT NULL,
    phone_no VARCHAR(15) NOT NULL UNIQUE,
    license_no VARCHAR(20) NOT NULL UNIQUE
);

CREATE TABLE cabs (
    cab_id INTEGER PRIMARY KEY,
    driver_id INTEGER NOT NULL,
    cab_number VARCHAR(15) NOT NULL UNIQUE,
    model VARCHAR(40) NOT NULL,
    FOREIGN KEY (driver_id) REFERENCES drivers(driver_id)
);

CREATE TABLE rides (
    ride_id INTEGER PRIMARY KEY,
    cab_id INTEGER NOT NULL,
    pickup_loc VARCHAR(60) NOT NULL,
    destination VARCHAR(60) NOT NULL,
    ride_date DATE NOT NULL,
    ride_time TIME NOT NULL,
    total_fare DECIMAL(8,2) NOT NULL CHECK (total_fare > 0),
    FOREIGN KEY (cab_id) REFERENCES cabs(cab_id)
);

CREATE TABLE bookings (
    booking_id INTEGER PRIMARY KEY,
    ride_id INTEGER NOT NULL,
    user_id INTEGER NOT NULL,
    pickup_location VARCHAR(60) NOT NULL,
    drop_location VARCHAR(60) NOT NULL,
    fare_share DECIMAL(8,2) NOT NULL CHECK (fare_share > 0),
    booking_status VARCHAR(12) NOT NULL
        CHECK (booking_status IN ('CONFIRMED', 'CANCELLED', 'COMPLETED')),
    FOREIGN KEY (ride_id) REFERENCES rides(ride_id),
    FOREIGN KEY (user_id) REFERENCES users(user_id)
);

CREATE TABLE payments (
    payment_id INTEGER PRIMARY KEY,
    booking_id INTEGER NOT NULL,
    amount DECIMAL(8,2) NOT NULL,
    payment_method VARCHAR(15) NOT NULL
        CHECK (payment_method IN ('UPI', 'CARD', 'CASH', 'WALLET')),
    payment_status VARCHAR(10) NOT NULL
        CHECK (payment_status IN ('PAID', 'PENDING', 'FAILED')),
    FOREIGN KEY (booking_id) REFERENCES bookings(booking_id)
);

CREATE TABLE emergency_contacts (
    contact_id INTEGER PRIMARY KEY,
    user_id INTEGER NOT NULL,
    contact_name VARCHAR(50) NOT NULL,
    phone_no VARCHAR(15) NOT NULL,
    FOREIGN KEY (user_id) REFERENCES users(user_id)
);

CREATE TABLE safety_alerts (
    alert_id INTEGER PRIMARY KEY,
    user_id INTEGER NOT NULL,
    ride_id INTEGER NOT NULL,
    alert_time TIMESTAMP NOT NULL,
    FOREIGN KEY (user_id) REFERENCES users(user_id),
    FOREIGN KEY (ride_id) REFERENCES rides(ride_id)
);

CREATE TABLE ride_sharing (
    share_id INTEGER PRIMARY KEY,
    user_id INTEGER NOT NULL,
    ride_id INTEGER NOT NULL,
    contact_id INTEGER NOT NULL,
    FOREIGN KEY (user_id) REFERENCES users(user_id),
    FOREIGN KEY (ride_id) REFERENCES rides(ride_id),
    FOREIGN KEY (contact_id) REFERENCES emergency_contacts(contact_id)
);

CREATE INDEX idx_bookings_ride ON bookings(ride_id);
CREATE INDEX idx_alerts_ride ON safety_alerts(ride_id);

-- 2. SAMPLE DATA
INSERT INTO users VALUES
(1, 'Ananya Rao', 'ananya.rao@mail.com', '9876500001'),
(2, 'Karthik Reddy', 'karthik.r@mail.com', '9876500002'),
(3, 'Sneha Iyer', 'sneha.iyer@mail.com', '9876500003'),
(4, 'Imran Khan', 'imran.k@mail.com', '9876500004'),
(5, 'Divya Nair', 'divya.n@mail.com', '9876500005');

INSERT INTO drivers VALUES
(1, 'Ramesh Kumar', '9123400001', 'TS0920190012345'),
(2, 'Suresh Babu', '9123400002', 'TS0920180054321'),
(3, 'Mahesh Goud', '9123400003', 'TS0920210098765');

INSERT INTO cabs VALUES
(1, 1, 'TS09AB1234', 'Maruti Dzire'),
(2, 2, 'TS08CD5678', 'Hyundai Xcent'),
(3, 3, 'TS10EF9012', 'Toyota Etios');

INSERT INTO rides VALUES
(101, 1, 'Kukatpally', 'Gachibowli', '2026-11-03', '08:30', 480.00),
(102, 2, 'Secunderabad', 'HITEC City', '2026-11-03', '09:15', 600.00),
(103, 3, 'Uppal', 'Madhapur', '2026-11-04', '18:00', 540.00),
(104, 1, 'Miyapur', 'Banjara Hills', '2026-11-05', '10:00', 420.00);

INSERT INTO bookings VALUES
(1001, 101, 1, 'Kukatpally', 'Gachibowli', 160.00, 'COMPLETED'),
(1002, 101, 2, 'JNTU', 'Gachibowli', 160.00, 'COMPLETED'),
(1003, 101, 3, 'KPHB', 'Gachibowli', 160.00, 'COMPLETED'),
(1004, 102, 4, 'Secunderabad', 'HITEC City', 300.00, 'COMPLETED'),
(1005, 102, 5, 'Begumpet', 'HITEC City', 300.00, 'COMPLETED'),
(1006, 103, 1, 'Uppal', 'Madhapur', 180.00, 'CONFIRMED'),
(1007, 103, 3, 'Habsiguda', 'Madhapur', 180.00, 'CANCELLED'),
(1008, 104, 2, 'Miyapur', 'Banjara Hills', 210.00, 'CONFIRMED');

INSERT INTO payments VALUES
(5001, 1001, 160.00, 'UPI', 'PAID'),
(5002, 1002, 160.00, 'CARD', 'PAID'),
(5003, 1003, 160.00, 'UPI', 'PAID'),
(5004, 1004, 300.00, 'WALLET', 'PAID'),
(5005, 1005, 300.00, 'CASH', 'PAID'),
(5006, 1006, 180.00, 'UPI', 'PENDING'),
(5007, 1007, 180.00, 'UPI', 'FAILED');

INSERT INTO emergency_contacts VALUES
(1, 1, 'Lakshmi Rao', '9000011111'),
(2, 2, 'Venkat Reddy', '9000022222'),
(3, 3, 'Meera Iyer', '9000033333'),
(4, 4, 'Salma Khan', '9000044444');

INSERT INTO safety_alerts VALUES
(1, 3, 101, '2026-11-03 08:52:10'),
(2, 4, 102, '2026-11-03 09:40:45');

INSERT INTO ride_sharing VALUES
(1, 1, 101, 1),
(2, 2, 101, 2),
(3, 3, 101, 3),
(4, 4, 102, 4),
(5, 1, 103, 1);

-- 3. REPORT QUERIES

-- Query 1: Ride details with driver and cab
SELECT r.ride_id, r.pickup_loc, r.destination, r.ride_date,
       d.name AS driver, c.cab_number
FROM rides r
JOIN cabs c ON r.cab_id = c.cab_id
JOIN drivers d ON c.driver_id = d.driver_id
ORDER BY r.ride_id;

-- Query 2: Passengers and fare shares for ride 101
SELECT b.booking_id, u.name AS passenger, b.pickup_location,
       b.drop_location, b.fare_share, b.booking_status
FROM bookings b
JOIN users u ON b.user_id = u.user_id
WHERE b.ride_id = 101;

-- Query 3: Fare collected per ride for completed bookings
SELECT r.ride_id, r.total_fare, COUNT(b.booking_id) AS passengers,
       SUM(b.fare_share) AS fare_collected
FROM rides r
JOIN bookings b ON r.ride_id = b.ride_id
WHERE b.booking_status = 'COMPLETED'
GROUP BY r.ride_id, r.total_fare;

-- Query 4: Payment summary by status
SELECT p.payment_status, COUNT(*) AS payments, SUM(p.amount) AS total_amount
FROM payments p
GROUP BY p.payment_status;

-- Query 5: Safety alerts and emergency contacts to notify
SELECT a.alert_id, u.name AS user, a.ride_id, a.alert_time,
       ec.contact_name, ec.phone_no
FROM safety_alerts a
JOIN users u ON a.user_id = u.user_id
JOIN ride_sharing rs ON rs.user_id = a.user_id AND rs.ride_id = a.ride_id
JOIN emergency_contacts ec ON rs.contact_id = ec.contact_id;

-- Query 6: Driver earnings from completed bookings
SELECT d.name AS driver, COUNT(DISTINCT r.ride_id) AS rides,
       SUM(b.fare_share) AS earnings
FROM drivers d
JOIN cabs c ON d.driver_id = c.driver_id
JOIN rides r ON c.cab_id = r.cab_id
JOIN bookings b ON b.ride_id = r.ride_id
WHERE b.booking_status = 'COMPLETED'
GROUP BY d.name
ORDER BY earnings DESC;

-- Query 7: Frequent passengers (more than one booking)
SELECT u.name, COUNT(b.booking_id) AS bookings
FROM users u
LEFT JOIN bookings b ON u.user_id = b.user_id
GROUP BY u.name
HAVING COUNT(b.booking_id) > 1;

-- Query 8: Display all users
SELECT * FROM users;
