USE RikkeiClinicDB;

DROP PROCEDURE IF EXISTS ProcessPrescription;

DELIMITER //

CREATE PROCEDURE ProcessPrescription(
    IN p_patient_id INT,
    IN p_medicine_id INT,
    IN p_quantity INT,
    IN p_promo_code VARCHAR(50),
    OUT p_message VARCHAR(255)
)
BEGIN
    DECLARE v_current_stock INT;
    DECLARE v_unit_price DECIMAL(18,2);
    DECLARE v_final_cost DECIMAL(18,2);

   
    SELECT stock, price INTO v_current_stock, v_unit_price 
    FROM Medicines 
    WHERE medicine_id = p_medicine_id;

    
    IF v_current_stock < p_quantity THEN
        SET p_message = 'Thất bại: Kho không đủ thuốc';
    ELSE
       
        SET v_final_cost = p_quantity * v_unit_price;

       
        IF p_promo_code = 'NV-RIKKEI' THEN
            SET v_final_cost = v_final_cost * 0.5;
        END IF;

      
        UPDATE Medicines 
        SET stock = stock - p_quantity 
        WHERE medicine_id = p_medicine_id;

       
        UPDATE Patient_Invoices 
        SET total_due = total_due + v_final_cost, 
            last_updated = CURRENT_TIMESTAMP
        WHERE patient_id = p_patient_id;

        SET p_message = 'Thành công: Đã xử lý đơn thuốc';
    END IF;
END //

DELIMITER ;

SET @msg = '';


CALL ProcessPrescription(1, 1, 2, NULL, @msg);
SELECT @msg AS Result;


CALL ProcessPrescription(2, 1, 2, 'NV-RIKKEI', @msg);
SELECT @msg AS Result;


CALL ProcessPrescription(3, 2, 10, NULL, @msg);
SELECT @msg AS Result;


SELECT * FROM Medicines;
SELECT * FROM Patient_Invoices;