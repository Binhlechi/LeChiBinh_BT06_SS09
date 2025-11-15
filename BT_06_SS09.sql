-- Tạo bảng Products
CREATE TABLE Products (
    product_id SERIAL PRIMARY KEY,
    name VARCHAR(100),
    price NUMERIC(15,2),
    category_id INT
);

-- Insert dữ liệu mẫu
INSERT INTO Products (name, price, category_id) VALUES
('Laptop Dell XPS 13', 25000000, 1),
('Laptop HP Pavilion', 18000000, 1),
('iPhone 15 Pro', 30000000, 2),
('Samsung Galaxy S24', 22000000, 2),
('iPad Pro', 28000000, 3),
('Samsung Tab S9', 15000000, 3),
('AirPods Pro', 6000000, 4),
('Sony WH-1000XM5', 8000000, 4),
('MacBook Pro M3', 45000000, 1),
('Xiaomi 14 Pro', 19000000, 2);

CREATE OR REPLACE PROCEDURE update_product_price(
    p_category_id INT,
    p_increase_percent NUMERIC
)
LANGUAGE plpgsql
AS $$
DECLARE
    v_product RECORD;
    v_new_price NUMERIC;
    v_count INT := 0;
BEGIN
    -- Kiểm tra category có tồn tại không
    SELECT COUNT(*) INTO v_count
    FROM Products
    WHERE category_id = p_category_id;
    
    IF v_count = 0 THEN
        RAISE NOTICE 'Không tìm thấy sản phẩm nào trong category_id = %', p_category_id;
        RETURN;
    END IF;
    
    RAISE NOTICE '========================================';
    RAISE NOTICE 'Tăng giá % cho category_id = %', p_increase_percent || '%', p_category_id;
    RAISE NOTICE '========================================';
    
    -- Duyệt qua từng sản phẩm trong category
    FOR v_product IN 
        SELECT product_id, name, price 
        FROM Products 
        WHERE category_id = p_category_id
    LOOP
        -- Tính giá mới
        v_new_price := v_product.price * (1 + p_increase_percent / 100);
        
        -- Cập nhật giá
        UPDATE Products 
        SET price = v_new_price 
        WHERE product_id = v_product.product_id;
        
        -- Hiển thị kết quả
        RAISE NOTICE 'ID: % | %: % → %', 
                     v_product.product_id,
                     v_product.name,
                     v_product.price,
                     v_new_price;
        
        v_count := v_count + 1;
    END LOOP;
    
    RAISE NOTICE '========================================';
    RAISE NOTICE 'Đã cập nhật % sản phẩm thành công!', v_count;
    RAISE NOTICE '========================================';
END;
$$;
Call update_product_price(1,10);