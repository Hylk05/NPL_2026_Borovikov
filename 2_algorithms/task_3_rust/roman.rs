// 2.3 Перевод римских чисел в целые и обратно (Rust)
// Сборка: rustc --edition 2021 roman.rs -o roman
// Запуск: ./roman [число или римское число ...]
use std::env;
use std::process;

// Таблица значений от большего к меньшему, вычитающие пары (CM, CD, XC ...) включены
const TABLE: [(u32, &str); 13] = [
    (1000, "M"), (900, "CM"), (500, "D"), (400, "CD"),
    (100, "C"), (90, "XC"), (50, "L"), (40, "XL"),
    (10, "X"), (9, "IX"), (5, "V"), (4, "IV"), (1, "I"),
];

// Целое число (1..3999) -> римская запись
fn to_roman(n: i64) -> Result<String, String> {
    if n < 1 || n > 3999 {
        return Err(format!("число {} вне диапазона 1..3999", n));
    }
    let mut left = n as u32;
    let mut result = String::new();
    for &(value, symbol) in TABLE.iter() {
        while left >= value {
            result.push_str(symbol);
            left -= value;
        }
    }
    Ok(result)
}

// Римская запись -> целое число
fn from_roman(text: &str) -> Result<i64, String> {
    let upper = text.trim().to_uppercase();
    if upper.is_empty() {
        return Err("пустая строка".to_string());
    }
    let mut rest: &str = &upper;
    let mut total: i64 = 0;
    for &(value, symbol) in TABLE.iter() {
        while rest.starts_with(symbol) {
            total += value as i64;
            rest = &rest[symbol.len()..];
        }
    }
    if !rest.is_empty() {
        return Err(format!("'{}' не является римским числом", text.trim()));
    }
    // Проверка: каноническая запись найденного числа должна совпасть с вводом
    // (так отсекаются IIII, VX, IC и подобные неправильные записи)
    match to_roman(total) {
        Ok(ref canonical) if *canonical == upper => Ok(total),
        Ok(canonical) => Err(format!(
            "неверная запись '{}', правильно: {}",
            text.trim(),
            canonical
        )),
        Err(e) => Err(e),
    }
}

// Определяет направление по виду ввода: целое число или римская запись
fn convert(arg: &str) -> Result<String, String> {
    match arg.trim().parse::<i64>() {
        Ok(n) => to_roman(n).map(|r| format!("{} -> {}", n, r)),
        Err(_) => from_roman(arg).map(|n| format!("{} -> {}", arg.trim().to_uppercase(), n)),
    }
}

fn main() {
    let args: Vec<String> = env::args().skip(1).collect();
    let inputs: Vec<String> = if args.is_empty() {
        ["1994", "MCMXCIV", "2026", "3999", "XLII", "0", "4000", "IIII", "VV", "ABC"]
            .iter()
            .map(|s| s.to_string())
            .collect()
    } else {
        args.clone()
    };

    let mut failed = false;
    for input in &inputs {
        match convert(input) {
            Ok(line) => println!("{}", line),
            Err(msg) => {
                println!("{} -> ошибка: {}", input, msg);
                failed = true;
            }
        }
    }
    if failed && !args.is_empty() {
        process::exit(1);
    }
}
