# 3.1 Калькулятор ИМТ с историей измерений (Ruby)
# Запуск: ruby bmi.rb            - ввести данные, посчитать ИМТ, записать в историю
#         ruby bmi.rb history    - показать всю сохранённую историю

HISTORY_FILE = "bmi_history.txt"

# Явно работаем в UTF-8, чтобы русские имена читались и записывались
# одинаково при любой локали терминала.
Encoding.default_external = Encoding::UTF_8
$stdin.set_encoding(Encoding::UTF_8)
$stdout.set_encoding(Encoding::UTF_8)

# Переводит строку в число. Принимает и запятую, и точку: "1,75" и "1.75".
# Если это не число, возвращает nil.
def parse_number(text)
  Float(text.strip.tr(",", "."))
rescue ArgumentError, TypeError
  nil
end

# Читает одну строку с консоли. При конце ввода (Ctrl+D) завершает программу.
def ask(prompt)
  print prompt
  line = $stdin.gets
  if line.nil?
    puts
    exit 1
  end
  line.strip
end

def read_name
  loop do
    name = ask("Имя: ")
    return name unless name.empty?
    puts "Имя не может быть пустым."
  end
end

# Повторяет вопрос, пока не будет введено положительное число.
def read_positive(prompt)
  loop do
    value = parse_number(ask(prompt))
    return value if value && value > 0
    puts "Нужно положительное число."
  end
end

# ИМТ = вес (кг) / рост (м) в квадрате.
def bmi(height_cm, weight_kg)
  height_m = height_cm / 100.0
  weight_kg / (height_m**2)
end

# Категория по шкале ВОЗ (упрощённо: три группы).
def category(value)
  case value
  when ...18.5 then "недостаток"
  when 18.5...25 then "норма"
  else "избыток"
  end
end

# Дописывает одну строку в конец файла истории (режим "a" - append).
def save_record(name, height, weight, value, cat)
  date = Time.now.strftime("%Y-%m-%d %H:%M")
  line = format("%s | %s | рост %.1f см | вес %.1f кг | ИМТ %.1f | %s",
                date, name, height, weight, value, cat)
  File.open(HISTORY_FILE, "a:UTF-8") { |f| f.puts(line) }
end

def show_history
  unless File.exist?(HISTORY_FILE)
    puts "История пуста."
    return
  end
  File.foreach(HISTORY_FILE, encoding: "UTF-8").with_index(1) do |line, i|
    puts "#{i}. #{line}"
  end
end

def measure
  name = read_name
  height = read_positive("Рост (см): ")
  weight = read_positive("Вес (кг): ")
  value = bmi(height, weight)
  cat = category(value)
  puts format("ИМТ: %.1f (%s)", value, cat)
  save_record(name, height, weight, value, cat)
  puts "Запись добавлена в #{HISTORY_FILE}"
end

case ARGV.first
when nil then measure
when "history" then show_history
else
  warn "Неизвестная команда: #{ARGV.first}. Используйте: ruby bmi.rb [history]"
  exit 1
end
