CREATE OR REPLACE FUNCTION find_entry(search_val TEXT)
RETURNS TABLE(r_id INT, f_name VARCHAR, p_num VARCHAR) AS $$
BEGIN
    RETURN QUERY 
    SELECT * FROM my_phonebook 
    WHERE full_name ILIKE '%' || search_val || '%' 
       OR phone_number LIKE '%' || search_val || '%';
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE FUNCTION get_paged_list(p_limit INT, p_offset INT)
RETURNS TABLE(r_id INT, f_name VARCHAR, p_num VARCHAR) AS $$
BEGIN
    RETURN QUERY 
    SELECT * FROM my_phonebook 
    ORDER BY record_id 
    LIMIT p_limit OFFSET p_offset;
END;
$$ LANGUAGE plpgsql;