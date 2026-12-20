// 3.3 Отчёт по длине строк (ODIN)
// Запуск: odin run . -- input.txt [предел]
// Если предел не указан аргументом, он запрашивается с консоли.
package main

import "core:fmt"
import "core:os"
import "core:strconv"
import "core:strings"
import "core:unicode/utf8"

REPORT_FILE :: "report.txt"

// Читает файл целиком. Весь доступ к файлам собран в две маленькие
// процедуры (read_file и write_file), чтобы их было легко поменять.
read_file :: proc(path: string) -> (text: string, ok: bool) {
	data, err := os.read_entire_file_from_path(path, context.allocator)
	if err != nil {
		return "", false
	}
	return string(data), true
}

write_file :: proc(path: string, text: string) -> bool {
	err := os.write_entire_file(path, transmute([]byte)text)
	return err == nil
}

// Запрашивает предел с консоли и возвращает введённую строку без пробелов по краям.
read_limit_from_console :: proc() -> string {
	fmt.print("Введите предел длины строки: ")
	buf: [64]byte
	n, _ := os.read(os.stdin, buf[:])
	if n <= 0 {
		return ""
	}
	// clone: буфер buf живёт на стеке и исчезнет при выходе из процедуры
	return strings.clone(strings.trim_space(string(buf[:n])))
}

main :: proc() {
	if len(os.args) < 2 {
		fmt.eprintln("Использование: line_report <файл> [предел]")
		os.exit(1)
	}
	path := os.args[1]

	// Предел: второй аргумент командной строки или ввод с консоли.
	limit_text: string
	if len(os.args) >= 3 {
		limit_text = os.args[2]
	} else {
		limit_text = read_limit_from_console()
	}
	limit, limit_ok := strconv.parse_int(limit_text, 10)
	if !limit_ok || limit < 0 {
		fmt.eprintfln("Ошибка: \"%s\" не является неотрицательным целым числом", limit_text)
		os.exit(1)
	}

	text, read_ok := read_file(path)
	if !read_ok {
		fmt.eprintfln("Ошибка: не удалось прочитать файл \"%s\"", path)
		os.exit(1)
	}

	sb := strings.builder_make()
	defer strings.builder_destroy(&sb)

	fmt.sbprintfln(&sb, "Файл: %s", path)
	fmt.sbprintfln(&sb, "Предел длины: %d", limit)
	fmt.sbprintln(&sb, "Строки длиннее предела:")

	total_lines := 0
	total_length := 0
	over_count := 0
	longest_no := 0
	longest_len := 0

	rest := text
	for line in strings.split_lines_iterator(&rest) {
		total_lines += 1
		// Длина считается в символах (рунах), а не в байтах: так кириллица считается верно.
		length := utf8.rune_count_in_string(line)
		total_length += length
		if length > longest_len {
			longest_len = length
			longest_no = total_lines
		}
		if length > limit {
			over_count += 1
			fmt.sbprintfln(&sb, "  строка %d: длина %d", total_lines, length)
		}
	}
	if over_count == 0 {
		fmt.sbprintln(&sb, "  таких строк нет")
	}

	fmt.sbprintln(&sb, "Сводка:")
	fmt.sbprintfln(&sb, "  всего строк: %d", total_lines)
	if total_lines > 0 {
		average := f64(total_length) / f64(total_lines)
		fmt.sbprintfln(&sb, "  самая длинная строка: №%d, длина %d", longest_no, longest_len)
		fmt.sbprintfln(&sb, "  средняя длина: %.2f", average)
	} else {
		fmt.sbprintln(&sb, "  файл пуст")
	}
	fmt.sbprintfln(&sb, "  строк длиннее предела: %d", over_count)

	report := strings.to_string(sb)
	fmt.print(report)

	if write_file(REPORT_FILE, report) {
		fmt.printfln("Отчёт записан в %s", REPORT_FILE)
	} else {
		fmt.eprintfln("Ошибка: не удалось записать файл \"%s\"", REPORT_FILE)
		os.exit(1)
	}
}
