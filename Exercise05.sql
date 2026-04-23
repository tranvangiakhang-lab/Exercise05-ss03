
CREATE DATABASE cart_db;
USE cart_db;

CREATE TABLE CART_ITEMS (
    CartItemID INT PRIMARY KEY AUTO_INCREMENT,
    UserID INT NOT NULL,
    ProductID INT NOT NULL,
    Quantity INT NOT NULL,
    AddedDate DATETIME DEFAULT CURRENT_TIMESTAMP,
    
    UNIQUE (UserID, ProductID)
);

DELIMITER $$

CREATE PROCEDURE AddToCart(
    IN p_UserID INT,
    IN p_ProductID INT,
    IN p_Quantity INT
)
BEGIN
    DECLARE existing INT;

    IF p_Quantity <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Quantity must be > 0';
    END IF;

    SELECT COUNT(*) INTO existing
    FROM CART_ITEMS
    WHERE UserID = p_UserID AND ProductID = p_ProductID;

    IF existing > 0 THEN
        UPDATE CART_ITEMS
        SET Quantity = Quantity + p_Quantity
        WHERE UserID = p_UserID AND ProductID = p_ProductID;
    ELSE
        INSERT INTO CART_ITEMS(UserID, ProductID, Quantity)
        VALUES (p_UserID, p_ProductID, p_Quantity);
    END IF;
END$$

CREATE PROCEDURE ViewCart(
    IN p_UserID INT
)
BEGIN
    SELECT CartItemID, ProductID, Quantity, AddedDate
    FROM CART_ITEMS
    WHERE UserID = p_UserID;
END$$

CREATE PROCEDURE UpdateCartQuantity(
    IN p_UserID INT,
    IN p_ProductID INT,
    IN p_NewQuantity INT
)
BEGIN
    IF p_NewQuantity <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Quantity must be > 0';
    END IF;

    UPDATE CART_ITEMS
    SET Quantity = p_NewQuantity
    WHERE UserID = p_UserID AND ProductID = p_ProductID;
END$$

CREATE PROCEDURE RemoveFromCart(
    IN p_UserID INT,
    IN p_ProductID INT
)
BEGIN
    DELETE FROM CART_ITEMS
    WHERE UserID = p_UserID AND ProductID = p_ProductID;
END$$

DELIMITER ;

CALL AddToCart(1, 101, 2);
CALL AddToCart(1, 101, 3); 

CALL ViewCart(1);

CALL UpdateCartQuantity(1, 101, 10);

CALL RemoveFromCart(1, 101);

CALL ViewCart(1);