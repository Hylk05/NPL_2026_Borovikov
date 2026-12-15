#!/usr/bin/perl
# 3.4 Сортировка строк файла (Perl)
# Запуск: perl sort_lines.pl [-r] входной_файл [выходной_файл]
use strict;
use warnings;
use utf8;
use Getopt::Long;     # модуль стандартной поставки Perl

binmode(STDOUT, ':encoding(UTF-8)');
binmode(STDERR, ':encoding(UTF-8)');

sub usage {
    print STDERR "Использование: perl sort_lines.pl [-r] входной_файл [выходной_файл]\n";
    print STDERR "  -r, --reverse   сортировать в обратном порядке\n";
    print STDERR "  выходной_файл по умолчанию: sorted.txt\n";
    exit 2;
}

my $reverse = 0;
GetOptions('r|reverse' => \$reverse) or usage();
my ($in_name, $out_name) = @ARGV;
usage() unless defined $in_name;
$out_name = 'sorted.txt' unless defined $out_name;

# 1. Читаем все строки входного файла
open(my $in, '<:encoding(UTF-8)', $in_name)
    or die "Не удалось открыть '$in_name': $!\n";
my @lines = <$in>;
close($in);
chomp(@lines);
s/\r$// for @lines;          # на случай файла с windows-переводами строк

# 2. Сортируем: по алфавиту без учёта регистра, при равенстве - как есть
my @sorted = sort { lc($a) cmp lc($b) or $a cmp $b } @lines;
@sorted = reverse @sorted if $reverse;

# 3. Записываем результат в выходной файл
open(my $out, '>:encoding(UTF-8)', $out_name)
    or die "Не удалось создать '$out_name': $!\n";
print {$out} "$_\n" for @sorted;
close($out) or die "Ошибка при записи '$out_name': $!\n";

# 4. Выводим результат на экран
if (@sorted) {
    printf "Прочитано строк: %d (файл '%s')\n", scalar(@sorted), $in_name;
    print "Результат сортировки", ($reverse ? " (в обратном порядке)" : ""), ":\n";
    print "$_\n" for @sorted;
    print "Результат записан в '$out_name'\n";
} else {
    print "Во входном файле нет строк, выходной файл '$out_name' пуст.\n";
}
