#!/usr/bin/perl
# 3.4 Сортировка строк файла (Perl)

use strict;
use warnings;
use utf8;

binmode(STDOUT, ':encoding(UTF-8)');
binmode(STDERR, ':encoding(UTF-8)');

#Аргументы командной строки лежат в массиве @ARGV
my ($in_name, $out_name) = @ARGV;
if (!defined $in_name) {
    print STDERR "Использование: perl sort_lines.pl входной_файл [выходной_файл]\n";
    exit 2;
}
$out_name = 'sorted.txt' unless defined $out_name;

open(my $in, '<:encoding(UTF-8)', $in_name)
    or die "Не удалось открыть '$in_name': $!\n";
my @lines = <$in>;
close($in);
chomp(@lines);               # убираем перевод строки в конце каждой строки
s/\r$// for @lines;          # на случай файла с windows-переводами строк


my @sorted = sort { lc($a) cmp lc($b) or $a cmp $b } @lines;

open(my $out, '>:encoding(UTF-8)', $out_name)
    or die "Не удалось создать '$out_name': $!\n";
print {$out} "$_\n" for @sorted;
close($out) or die "Ошибка при записи '$out_name': $!\n";

if (@sorted) {
    printf "Прочитано строк: %d (файл '%s')\n", scalar(@sorted), $in_name;
    print "Результат сортировки:\n";
    print "$_\n" for @sorted;
    print "Результат записан в '$out_name'\n";
} else {
    print "Во входном файле нет строк, выходной файл '$out_name' пуст.\n";
}
