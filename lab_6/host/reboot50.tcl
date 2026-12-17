set here [file dirname [file normalize [info script]]]
set bit  [expr {$argc > 0 ? [lindex $argv 0] : [file join $here top.bit]}]
set bit  [file normalize $bit]
set runs          50
set pause         20      ;
set frame_timeout 15      ;
set max_fails     3
set datadir       [file join $here data]   ;

if {![file exists $bit]} { error "Нет файла прошивки: $bit" }

proc n_files {dir} { return [llength [glob -nocomplain -directory $dir puf_*.txt]] }

open_hw_manager
connect_hw_server
open_hw_target
set dev [lindex [get_hw_devices xc7a35t*] 0]
current_hw_device $dev
set_property PROGRAM.FILE $bit $dev

set i 1
set fails 0
while {$i <= $runs} {
    set before [n_files $datadir]

    if {[catch {program_hw_devices $dev} err]} {
        incr fails
        puts "ОПЫТ $i: ошибка прошивки (попытка $fails/$max_fails): $err"
        if {$fails >= $max_fails} { puts "Остановка."; break }
        after 2000
        continue
    }
    set t_prog [clock seconds]

    set got 0
    while {[clock seconds] - $t_prog < $frame_timeout} {
        if {[n_files $datadir] > $before} { set got 1; break }
        after 250
    }

    if {!$got} {
        incr fails
        puts "ОПЫТ $i: кадр не получен за $frame_timeout с (неудача $fails/$max_fails). Запущен ли capture.py? SW0 = 1? Порт открыт?"
        if {$fails >= $max_fails} { puts "Остановка."; break }
        continue                      ;# повторить тот же опыт
    }

    set fails 0
    puts "ОПЫТ $i/$runs: кадр получен ([n_files $datadir] файлов в $datadir/)"
    incr i
    if {$i <= $runs} { after [expr {$pause * 1000}] }
}

close_hw_manager
puts "Готово. Файлов в $datadir/: [n_files $datadir]"
