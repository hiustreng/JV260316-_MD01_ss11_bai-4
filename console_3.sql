CREATE TABLE accounts (
                          account_id SERIAL PRIMARY KEY,
                          customer_name VARCHAR(100),
                          balance NUMERIC(12,2)
);

CREATE TABLE transactions (
                              trans_id SERIAL PRIMARY KEY,
                              account_id INT REFERENCES accounts(account_id),
                              amount NUMERIC(12,2),
                              trans_type VARCHAR(20), -- 'WITHDRAW' hoặc 'DEPOSIT'
                              created_at TIMESTAMP DEFAULT NOW()
);
INSERT INTO accounts (customer_name, balance) VALUES ('Nguyen Van A', 1000.00);
DO $$
    DECLARE
        v_account_id INT := 1; -- ID của Nguyen Van A
        v_amount NUMERIC := 200.00;
        v_balance NUMERIC;
    BEGIN
        SELECT balance INTO v_balance FROM accounts WHERE account_id = v_account_id;
        IF v_balance >= v_amount THEN
            UPDATE accounts SET balance = balance - v_amount WHERE account_id = v_account_id;
            INSERT INTO transactions (account_id, amount, trans_type)
            VALUES (v_account_id, v_amount, 'WITHDRAW');

            RAISE NOTICE 'Giao dịch thành công!';
        ELSE
            RAISE EXCEPTION 'Số dư không đủ để thực hiện giao dịch!';
        END IF;
    EXCEPTION
        WHEN OTHERS THEN
            RAISE NOTICE 'Giao dịch bị hủy bỏ: %', SQLERRM;
    END $$;
BEGIN;
UPDATE accounts SET balance = balance - 100.00 WHERE account_id = 1;
INSERT INTO transactions (account_id, amount, trans_type)
VALUES (999, 100.00, 'WITHDRAW');
ROLLBACK;
SELECT * FROM accounts WHERE account_id = 1;
SELECT
    a.customer_name,
    a.balance as current_balance,
    (SELECT SUM(amount) FROM transactions WHERE account_id = a.account_id AND trans_type = 'WITHDRAW') as total_withdrawn
FROM accounts a;
