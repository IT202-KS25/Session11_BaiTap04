-- Input (IN): p_patient_id	INT	Mã bệnh nhân Và p_phone	VARCHAR(15)	Số điện thoại

-- OUTPUT (OUT): p_total_due DECIMAL(18,2) Và p_message VARCHAR(100)

-- Giải pháp 1 - Dùng cấu trúc rẽ nhánh IF...ELSE
-- Procedure sẽ kiểm tra:
-- Nếu có ID --> tìm theo ID
-- Nếu không có ID nhưng có Phone --> tìm theo Phone
-- Nếu cả 2 đều NULL --> báo lỗi

-- Giải pháp 2 — Dùng truy vấn linh hoạt với OR
-- Viết một câu SELECT duy nhất: Procedure sẽ tự động lọc theo dữ liệu nào được truyền vào.

-- | Tiêu chí              | IF...ELSE   | WHERE linh hoạt |
-- | --------------------- | ----------- | --------------- |
-- | Dễ đọc                | Rất dễ      | Khó hơn         |
-- | Dễ debug              | Cao         | Trung bình      |
-- |Tối ưu hiệu năng       | Tốt hơn     | Có thể chậm hơn |
-- | Phù hợp người mới học | Rất phù hợp | Khó hiểu hơn    |
-- |Kiểm soát logic lỗi    | Rõ ràng     | Dễ sót          |

-- TRIỂN KHAI:
DELIMITER //
CREATE PROCEDURE GetPatientDebt(
    IN p_patient_id INT,
    IN p_phone VARCHAR(15),
    OUT p_total_due DECIMAL(10,0),
    OUT p_message VARCHAR(100)
)
BEGIN

    -- Trường hợp bỏ trống toàn bộ dữ liệu
    IF p_patient_id IS NULL AND p_phone IS NULL THEN
        SET p_total_due = 0;
        SET p_message = 'Lỗi: Phải nhập ID hoặc Số điện thoại';

    ELSE
        -- Tìm theo ID
        IF p_patient_id IS NOT NULL THEN
            SELECT total_due
            INTO p_total_due
            FROM Patient_Invoices
            WHERE patient_id = p_patient_id;

        -- Tìm theo Phone
        ELSE
            SELECT pi.total_due
            INTO p_total_due
            FROM Patients p
            JOIN Patient_Invoices pi ON p.patient_id = pi.patient_id
            WHERE p.phone = p_phone;

        END IF;

        -- Không tìm thấy dữ liệu
        IF p_total_due IS NULL THEN
            SET p_total_due = 0;
            SET p_message = 'Không tìm thấy bệnh nhân';
        ELSE
            SET p_message = 'Tra cứu thành công';
        END IF;
    END IF;

END //

DELIMITER ;
-- NGHIỆM THU: (1) Chỉ truyền ID
CALL GetPatientDebt(
    1,
    NULL,
    @total_due,
    @message
);
SELECT @total_due, @message;

-- (2) Chỉ truyền Phone
CALL GetPatientDebt(
    NULL,
    '0901111222',
    @total_due,
    @message
);
SELECT @total_due, @message;

-- (3) Truyền NULL cả 2
CALL GetPatientDebt(
    NULL,
    NULL,
    @total_due,
    @message
);
SELECT @total_due, @message;

-- Dữ liệu không tồn tại
CALL GetPatientDebt(
    999,
    NULL,
    @total_due,
    @message
);
SELECT @total_due, @message;