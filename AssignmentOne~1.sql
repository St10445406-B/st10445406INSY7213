CREATE USER C##john IDENTIFIED BY johnch2024;

GRANT SELECT ON VEHICLE TO C##john;
GRANT SELECT ON STAFF TO C##john;
GRANT SELECT ON DRIVER TO C##john;
GRANT SELECT ON DELIVERY_ITEM TO C##john;
GRANT SELECT ON DRIVER_DELIVERY TO C##john;
GRANT SELECT ON CUSTOMER TO C##john;
GRANT SELECT ON BILL TO C##john;

CREATE USER C##Hannah IDENTIFIED BY Hannahch2024;

GRANT INSERT ON VEHICLE TO C##Hannah;
GRANT INSERT ON STAFF TO C##Hannah;
GRANT INSERT ON DRIVER TO C##Hannah;
GRANT INSERT ON DELIVERY_ITEM TO C##Hannah;
GRANT INSERT ON DRIVER_DELIVERY TO C##Hannah;
GRANT INSERT ON CUSTOMER TO C##Hannah;
GRANT INSERT ON BILL TO C##Hannah;

GRANT CREATE SESSION TO C##john;
GRANT CREATE SESSION TO C##Hannah;

-- VEHICLE TABLE
CREATE TABLE VEHICLE (
    VIN_NUMBER       VARCHAR2(20) PRIMARY KEY,
    VEHICLE_TYPE     VARCHAR2(50),
    MILEAGE          NUMBER,
    COLOUR           VARCHAR2(20),
    MANUFACTURER     VARCHAR2(30)
);
-- STAFF TABLE
CREATE TABLE STAFF (
    STAFF_ID    NUMBER PRIMARY KEY,
    FIRST_NAME  VARCHAR2(50),
    SURNAME     VARCHAR2(50),
    POSITION    VARCHAR2(30),
    PHONE_NUM   VARCHAR2(20),
    ADDRESS     VARCHAR2(100),
    EMAIL       VARCHAR2(100)
);
-- DRIVER TABLE
CREATE TABLE DRIVER (
    DRIVER_ID   NUMBER PRIMARY KEY,
    FIRST_NAME  VARCHAR2(50),
    SURNAME     VARCHAR2(50),
    DRIVER_CODE VARCHAR2(10),
    PHONE_NUM   VARCHAR2(20),
    ADDRESS     VARCHAR2(100)
);
-- DELIVERY ITEM TABLE
CREATE TABLE DELIVERY_ITEM (
    DELIVERY_ITEM_ID NUMBER PRIMARY KEY,
    DESCRIPTION      VARCHAR2(100),
    STAFF_ID         NUMBER,
    CONSTRAINT fk_delivery_staff FOREIGN KEY (STAFF_ID) REFERENCES STAFF(STAFF_ID)
);
-- DRIVER DELIVERY TABLE 
CREATE TABLE DRIVER_DELIVERY (
    DRIVER_DELIVERY_ID NUMBER PRIMARY KEY,
    VIN_NUMBER         VARCHAR2(20),
    DRIVER_ID          NUMBER,
    DELIVERY_ITEM_ID   NUMBER,
    CONSTRAINT fk_dd_vehicle FOREIGN KEY (VIN_NUMBER) REFERENCES VEHICLE(VIN_NUMBER),
    CONSTRAINT fk_dd_driver FOREIGN KEY (DRIVER_ID) REFERENCES DRIVER(DRIVER_ID),
    CONSTRAINT fk_dd_item FOREIGN KEY (DELIVERY_ITEM_ID) REFERENCES DELIVERY_ITEM(DELIVERY_ITEM_ID)
);
-- CUSTOMER TABLE
CREATE TABLE CUSTOMER (
    CUSTOMER_ID NUMBER PRIMARY KEY,
    FIRST_NAME  VARCHAR2(50),
    SURNAME     VARCHAR2(50),
    ADDRESS     VARCHAR2(100),
    PHONE_NUM   VARCHAR2(20),
    EMAIL       VARCHAR2(100)
);
-- BILL TABLE
CREATE TABLE BILL (
    BILL_ID     NUMBER PRIMARY KEY,
    CUSTOMER_ID NUMBER,
    STAFF_ID    NUMBER,
    BILL_DATE   DATE,
    CONSTRAINT fk_bill_customer FOREIGN KEY (CUSTOMER_ID) REFERENCES CUSTOMER(CUSTOMER_ID),
    CONSTRAINT fk_bill_staff FOREIGN KEY (STAFF_ID) REFERENCES STAFF(STAFF_ID)
);

select * from VEHICLE;
select * from STAFF;
select * from DRIVER;
select * from DELIVERY_ITEM;
select * from DRIVER_DELIVERY;
select * from CUSTOMER;
select * from BILL;

-- 4.1
SELECT 
    d.first_name || ', ' || d.surname AS DRIVER,
    d.driver_code AS CODE,
    v.vin_number,
    v.mileage
FROM driver_delivery dd
JOIN driver d ON dd.driver_id = d.driver_id
JOIN vehicle v ON dd.vin_number = v.vin_number
WHERE v.mileage < 80000;

-- Question 5
SET SERVEROUTPUT ON;

DECLARE
    v_staff_id   staff.staff_id%TYPE;
    v_first      staff.first_name%TYPE;
    v_surname    staff.surname%TYPE;
    v_count      NUMBER;
BEGIN
    SELECT * INTO v_staff_id, v_first, v_surname, v_count
    FROM (
        SELECT s.staff_id, s.first_name, s.surname, COUNT(di.delivery_item_id) AS deliveries
        FROM staff s
        JOIN delivery_item di ON s.staff_id = di.staff_id
        GROUP BY s.staff_id, s.first_name, s.surname
        ORDER BY COUNT(di.delivery_item_id) DESC
    )
    WHERE ROWNUM = 1;

    DBMS_OUTPUT.PUT_LINE('Staff member with most deliveries:');
    DBMS_OUTPUT.PUT_LINE(v_first || ' ' || v_surname || 
                         ' (ID: ' || v_staff_id || 
                         ') processed ' || v_count || ' deliveries.');
END;
/


