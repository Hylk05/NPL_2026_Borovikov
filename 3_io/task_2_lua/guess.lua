-- 3.2 Игра «Угадай число» (Lua)
-- Запуск: lua guess.lua            (число выбирается случайно)
--         lua guess.lua 42         (тестовый режим: загаданное число = 42)

local MIN, MAX = 1, 100
local SCORES_FILE = "scores.txt"

math.randomseed(os.time())

-- Правильная форма слова для фразы «за N попытку/попытки/попыток».
local function attempts_word(n)
  local m10, m100 = n % 10, n % 100
  if m10 == 1 and m100 ~= 11 then
    return "попытку"
  elseif m10 >= 2 and m10 <= 4 and (m100 < 12 or m100 > 14) then
    return "попытки"
  else
    return "попыток"
  end
end

-- Проверяет, что значение - целое число в допустимом диапазоне.
local function is_valid(n)
  return n ~= nil and n == math.floor(n) and n >= MIN and n <= MAX
end

-- Спрашивает имя игрока. Возвращает nil, если ввод закончился (EOF).
local function read_name()
  io.write("Введите ваше имя: ")
  local line = io.read("l")
  if line == nil then return nil end
  line = line:match("^%s*(.-)%s*$")        -- убираем пробелы по краям
  if line == "" then line = "Аноним" end
  return line
end

-- Одна партия. Возвращает число попыток или nil, если игру прервали.
local function play(secret)
  local attempts = 0
  while true do
    io.write(string.format("Попытка %d. Ваше число: ", attempts + 1))
    local line = io.read("l")
    if line == nil then
      print("\nВвод завершён, игра прервана.")
      return nil
    end
    local guess = tonumber(line)
    if not is_valid(guess) then
      print(string.format("Нужно ввести целое число от %d до %d.", MIN, MAX))
    else
      attempts = attempts + 1
      if guess < secret then
        print("Больше")
      elseif guess > secret then
        print("Меньше")
      else
        print(string.format("Верно! Вы угадали число %d за %d %s.",
                            secret, attempts, attempts_word(attempts)))
        return attempts
      end
    end
  end
end

-- Дописывает результат в конец файла (режим "a" = append).
local function save_score(name, attempts)
  local f, err = io.open(SCORES_FILE, "a")
  if not f then
    print("Не удалось открыть файл " .. SCORES_FILE .. ": " .. tostring(err))
    return false
  end
  f:write(string.format("%s | %s | %d\n", os.date("%Y-%m-%d %H:%M:%S"), name, attempts))
  f:close()
  return true
end

-- Печатает все сохранённые результаты.
local function show_scores()
  local f = io.open(SCORES_FILE, "r")
  if not f then return end
  print("--- Результаты игроков (" .. SCORES_FILE .. ": дата | имя | попытки) ---")
  for line in f:lines() do
    print(line)
  end
  f:close()
end

-- ---------------------------- main ----------------------------
local secret = math.random(MIN, MAX)
if arg[1] then
  local fixed = tonumber(arg[1])
  if is_valid(fixed) then
    secret = fixed
    print("(тестовый режим: число задано аргументом командной строки)")
  else
    print("Аргумент должен быть целым числом от 1 до 100.")
    os.exit(1)
  end
end

print(string.format("=== Угадай число (от %d до %d) ===", MIN, MAX))
local name = read_name()
if name == nil then os.exit(1) end
print(string.format("Я загадал число от %d до %d. Попробуйте угадать!", MIN, MAX))

local attempts = play(secret)
if attempts then
  if save_score(name, attempts) then
    print("Результат записан в " .. SCORES_FILE)
    show_scores()
  end
end
