CREATE OR REPLACE PROCEDURE add_or_update_contact(p_name VARCHAR, p_phone VARCHAR) AS $$
BEGIN
    IF EXISTS (SELECT 1 FROM my_phonebook WHERE full_name = p_name) THEN
        UPDATE my_phonebook SET phone_number = p_phone WHERE full_name = p_name;
    ELSE
        INSERT INTO my_phonebook (full_name, phone_number) VALUES (p_name, p_phone);
    END IF;
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE FUNCTION mass_import(names_arr VARCHAR[], phones_arr VARCHAR[])
RETURNS TABLE(err_name VARCHAR, err_phone VARCHAR) AS $$
DECLARE
    i INT;
BEGIN
    FOR i IN 1..array_length(names_arr, 1) LOOP
        IF phones_arr[i] ~ '^[0-9]{11}$' THEN
            INSERT INTO my_phonebook (full_name, phone_number) VALUES (names_arr[i], phones_arr[i]);
        ELSE
            err_name := names_arr[i];
            err_phone := phones_arr[i];
            RETURN NEXT;
        END IF;
    END LOOP;
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE PROCEDURE remove_contact(target_info VARCHAR) AS $$
BEGIN
    DELETE FROM my_phonebook 
    WHERE full_name = target_info OR phone_number = target_info;
END;
$$ LANGUAGE plpgsql;