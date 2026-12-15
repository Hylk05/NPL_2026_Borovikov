# 2.4 Сортировка пузырьком (Julia)
# Запуск: julia bubble_sort.jl [числа ...]

# Сортирует массив на месте и возвращает количество обменов.
# Имя функции оканчивается на "!" - в Julia так принято помечать функции,
# которые изменяют свой аргумент.
function bubble_sort!(a::Vector{Int})
    n = length(a)
    swaps = 0
    for i in 1:n-1
        swapped = false
        # после i-го прохода последние i элементов уже на своих местах
        for j in 1:n-i
            if a[j] > a[j+1]
                a[j], a[j+1] = a[j+1], a[j]   # обмен соседних элементов
                swaps += 1
                swapped = true
            end
        end
        swapped || break    # если обменов не было, массив уже отсортирован
    end
    return swaps
end

# Превращает аргументы командной строки в массив целых чисел.
# Если аргументов нет, возвращает демонстрационный массив.
function read_input(args::Vector{String})
    isempty(args) && return [64, 34, 25, 12, 22, 11, 90, 5]
    nums = Int[]
    for s in args
        v = tryparse(Int, s)
        if v === nothing
            println(stderr, "Ошибка: \"$s\" не является целым числом")
            exit(1)
        end
        push!(nums, v)
    end
    return nums
end

function main(args::Vector{String})
    arr = read_input(args)
    println("До сортировки:      ", arr)
    swaps = bubble_sort!(arr)
    println("После сортировки:   ", arr)
    println("Количество обменов: ", swaps)
end

main(ARGS)
