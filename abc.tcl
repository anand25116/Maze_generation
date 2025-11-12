#! /usr/bin/wish
package require Tk

wm withdraw .

# -------------------------------
# Global Variables
# -------------------------------
global path level increment numTargets score
global canvas_width canvas_height grid_width grid_height
global cell_width cell_height line_width
global move_segments t_blocks pointer mode gameActive
global current_movebox_index pointer_row pointer_col

# -------------------------------
# Game Path
# -------------------------------
set path {
    {2 4 up} {2 3 up} {2 2 right} {3 2 right} {3 3 down} {4 3 right} {4 4 left}
    {3 4 right} {3 5 down} {4 5 right} {4 6 up} {3 6 right} {2 6 left} {1 6 right}
    {0 6 down} {0 5 down} {1 5 left} {1 4 up} {1 3 up} {1 2 up} {0 2 left}
    {0 1 up} {1 1 right} {2 1 up} {2 0 up} {1 0 left} {0 0 left}
}

# -------------------------------
# Initialize Variables
# -------------------------------
set level 1
set increment 1
set numTargets [llength $path]
set score 0
set canvas_width 1800
set canvas_height 1000
set grid_width 9
set grid_height 5
set cell_width [expr {$canvas_width / $grid_width}]
set cell_height [expr {$canvas_height / $grid_height}]
set line_width 80
set current_movebox_index 0
set pointer_row 2
set pointer_col 4
set mode "sequential"
set gameActive 1
set move_segments {}
array set t_blocks {}

# -------------------------------
# Helper: Get Cell Coordinates
# -------------------------------
proc get_cell_coords {row col} {
    global cell_width cell_height
    set x [expr {$col * $cell_width}]
    set y [expr {$row * $cell_height}]
    set x2 [expr {$x + $cell_width}]
    set y2 [expr {$y + $cell_height}]
    return [list $x $y $x2 $y2]
}

# -------------------------------
# Draw a T-block
# -------------------------------
proc draw_t {row col orientation color} {
    global line_width t_blocks
    set coords [get_cell_coords $row $col]
    set x1 [lindex $coords 0]
    set y1 [lindex $coords 1]
    set x2 [lindex $coords 2]
    set y2 [lindex $coords 3]

    set x_middle [expr {($x1+$x2)/2}]
    set y_middle [expr {($y1+$y2)/2}]

    switch $orientation {
        "up" {
            set lines [list \
                [.game.c create line $x_middle $y2 $x_middle $y_middle -width $line_width -fill $color] \
                [.game.c create line $x1 $y_middle $x2 $y_middle -width $line_width -fill $color]]}
        "down" {
            set lines [list \
                [.game.c create line $x_middle $y1 $x_middle $y_middle -width $line_width -fill $color] \
                [.game.c create line $x1 $y_middle $x2 $y_middle -width $line_width -fill $color]]}
        "left" {
            set lines [list \
                [.game.c create line $x_middle $y1 $x_middle $y2 -width $line_width -fill $color] \
                [.game.c create line $x_middle $y_middle $x2 $y_middle -width $line_width -fill $color]]}
        "right" {
            set lines [list \
                [.game.c create line $x_middle $y1 $x_middle $y2 -width $line_width -fill $color] \
                [.game.c create line $x1 $y_middle $x_middle $y_middle -width $line_width -fill $color]]}
    }
    set t_blocks($row,$col) $lines
}

# -------------------------------
# Draw Initial Path (first block visible)
# -------------------------------
proc draw_initial_path {} {
    global path current_movebox_index
    set current_movebox_index 0
    draw_t 2 4 [lindex [lindex $path 0] 2] black
}

# -------------------------------
# Update T-block color
# -------------------------------
proc update_t_color {row col color} {
    global t_blocks
    foreach id $t_blocks($row,$col) {
        .game.c itemconfig $id -fill $color
    }
}

# -------------------------------
# Move Pointer and Reveal Next Block
# -------------------------------
proc move_pointer {drow dcol} {
    global pointer_row pointer_col current_movebox_index path numTargets score

    if {!$::gameActive} {return}

    set current [lindex $path $current_movebox_index]
    set cr [lindex $current 0]
    set cc [lindex $current 1]
    set direction [lindex $current 2]

    # Determine correct key direction
    if {($drow== -1 && $direction eq "up") ||
        ($drow== 1 && $direction eq "down") ||
        ($dcol== -1 && $direction eq "left") ||
        ($dcol== 1 && $direction eq "right")} {

        # Mark current block green
        update_t_color $cr $cc "green"

        # Move pointer
        set pointer_row [expr {$pointer_row + $drow}]
        set pointer_col [expr {$pointer_col + $dcol}]

        # Increment score
        incr score 10
        update_status

        # Reveal next block
        incr current_movebox_index
        if {$current_movebox_index < $numTargets} {
            set next [lindex $path $current_movebox_index]
            draw_t [lindex $next 0] [lindex $next 1] [lindex $next 2] black
        } else {
            game_won
        }
    }
}

# -------------------------------
# Update status
# -------------------------------
proc update_status {} {
    global score
    if {[winfo exists .status]} {
        .status configure -text "Score: $score | T-Maze"
    }
}

# -------------------------------
# Game Won
# -------------------------------
proc game_won {} {
    global gameActive canvas_width canvas_height
    set gameActive 0
    .game.c create text [expr {$canvas_width/2}] [expr {$canvas_height/2}] \
        -text "YOU WIN!" -font {Helvetica 48 bold} -fill "#00adb5"
}

# -------------------------------
# Start Game
# -------------------------------
proc start_game {} {
    global canvas_width canvas_height
    toplevel .game
    wm title .game "T-Maze"

    canvas .game.c -width $canvas_width -height $canvas_height -bg white
    pack .game.c -expand true -fill both

    label .status -text "Score: 0 | T-Maze" -font {Helvetica 12} -bg "#fafafa" -fg "#333"
    pack .status -padx 10 -pady 5

    draw_initial_path

    bind .game <Up> {move_pointer -1 0}
    bind .game <Down> {move_pointer 1 0}
    bind .game <Left> {move_pointer 0 -1}
    bind .game <Right> {move_pointer 0 1}
}

# -------------------------------
# Start Menu (simple)
# -------------------------------
button .start -text "Start Game" -command {start_game; destroy .start}
pack .start -padx 20 -pady 20

wm deiconify .
