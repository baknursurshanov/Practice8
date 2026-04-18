from connect import get_db_connection

def main():
    conn = get_db_connection()
    if not conn: return
    cur = conn.cursor()

    cur.execute("CREATE TABLE IF NOT EXISTS my_phonebook (record_id SERIAL PRIMARY KEY, full_name VARCHAR(100), phone_number VARCHAR(20));")
    conn.commit()

    while True:
        print("\n=== MY PHONEBOOK MENU ===")
        print("1. Поиск контакта")
        print("2. Добавить/Обновить (Upsert)")
        print("3. Массовый импорт")
        print("4. Просмотр списка (Пагинация)")
        print("5. Удалить контакт")
        print("0. Выход")
        
        cmd = input("\nВыберите действие: ")

        if cmd == '1':
            val = input("Введите имя или номер для поиска: ")
            cur.execute("SELECT * FROM find_entry(%s)", (val,))
            for row in cur.fetchall(): print(row)

        elif cmd == '2':
            name, phone = input("Имя: "), input("Телефон: ")
            cur.execute("CALL add_or_update_contact(%s, %s)", (name, phone))
            conn.commit()
            print("Выполнено.")

        elif cmd == '3':
            names = input("Имена через запятую: ").replace(" ", "").split(',')
            phones = input("Номера через запятую (11 цифр): ").replace(" ", "").split(',')
            cur.execute("SELECT * FROM mass_import(%s, %s)", (names, phones))
            errs = cur.fetchall()
            conn.commit()
            if errs: print("Ошибка в данных:", errs)
            else: print("Все данные успешно загружены.")

        elif cmd == '4':
            l, o = int(input("Лимит: ")), int(input("Смещение: "))
            cur.execute("SELECT * FROM get_paged_list(%s, %s)", (l, o))
            for row in cur.fetchall(): print(row)

        elif cmd == '5':
            target = input("Имя или номер для удаления: ")
            cur.execute("CALL remove_contact(%s)", (target,))
            conn.commit()
            print("Удалено.")

        elif cmd == '0':
            break

    cur.close()
    conn.close()

if __name__ == "__main__":
    main()