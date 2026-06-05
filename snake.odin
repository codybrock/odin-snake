package snake

import "core:fmt"
import "core:math"
import rl "vendor:raylib"

Vec2i :: [2]int

BG_COLOR :: rl.Color{76, 53, 83, 255}
SNAKE_COLOR :: rl.WHITE
FOOD_COLOR :: rl.GREEN
SCORE_COLOR :: rl.GRAY

WINDOW_SIZE :: Vec2i{1000, 1000}
GRID_SIZE :: Vec2i{20, 20}
CELL_SIZE :: 16
CANVAS_SIZE: Vec2i
TICK_RATE :: 0.13
MAX_SNAKE_LENGTH :: GRID_SIZE.x * GRID_SIZE.y

DIR_DOWN :: Vec2i{0, 1}
DIR_UP :: Vec2i{0, -1}
DIR_RIGHT :: Vec2i{1, 0}
DIR_LEFT :: Vec2i{-1, 0}

tick_timer: f32 = TICK_RATE
move_direction: Vec2i
snake: [MAX_SNAKE_LENGTH]Vec2i
snake_length: int
game_over: bool
food_pos: Vec2i

spritesheet: rl.Texture2D

place_food :: proc() {
	occupied: [GRID_SIZE.x][GRID_SIZE.y]bool

	for i in 0 ..< snake_length {
		occupied[snake[i].x][snake[i].y] = true
	}

	free_cells := make([dynamic]Vec2i, context.temp_allocator)
	for x in 0 ..< GRID_SIZE.x {
		for y in 0 ..< GRID_SIZE.y {
			if !occupied[x][y] {
				append(&free_cells, Vec2i{x, y})
			}
		}
	}

	if len(free_cells) > 0 {
		random_cell_index := rl.GetRandomValue(0, i32(len(free_cells)) - 1)
		food_pos = free_cells[random_cell_index]
	}

}

init :: proc() {
	start_head_position := GRID_SIZE / 2
	snake[0] = start_head_position
	snake[1] = start_head_position + DIR_DOWN
	snake[2] = start_head_position + 2 * DIR_DOWN
	snake_length = 3
	move_direction = DIR_UP
	game_over = false
	place_food()

}

handle_input :: proc() {

	if game_over {
		if rl.IsKeyPressed(.ENTER) {
			init()
		}
	} else {

		if rl.IsKeyDown(.UP) && move_direction != DIR_DOWN {
			move_direction = DIR_UP
		}

		if rl.IsKeyDown(.DOWN) && move_direction != DIR_UP {
			move_direction = DIR_DOWN
		}

		if rl.IsKeyDown(.RIGHT) && move_direction != DIR_LEFT {
			move_direction = DIR_RIGHT
		}

		if rl.IsKeyDown(.LEFT) && move_direction != DIR_RIGHT {
			move_direction = DIR_LEFT
		}

		tick_timer -= rl.GetFrameTime()
	}
}

draw :: proc() {
	rl.BeginDrawing()
	rl.ClearBackground(BG_COLOR)

	// camera
	camera := rl.Camera2D {
		zoom = f32(WINDOW_SIZE.y / CANVAS_SIZE.y),
	}
	rl.BeginMode2D(camera)

	// draw food
	food_source := rl.Rectangle{0, 0, 16, 16}
	food_dest := rl.Rectangle {
		f32(food_pos.x) * CELL_SIZE + 0.5 * CELL_SIZE,
		f32(food_pos.y) * CELL_SIZE + 0.5 * CELL_SIZE,
		CELL_SIZE,
		CELL_SIZE,
	}
	rl.DrawTexturePro(
		spritesheet,
		food_source,
		food_dest,
		{CELL_SIZE, CELL_SIZE} * 0.5,
		0.0,
		rl.WHITE,
	)

	// draw snake
	for i in 0 ..< snake_length {
		dir: Vec2i

		// figure out where to source the sprite
		snake_source := rl.Rectangle{32, 0, 16, 16}
		if i == 0 {
			snake_source.x = 48
			dir = move_direction
		} else if i == snake_length - 1 {
			snake_source.x = 16
			dir = snake[i - 1] - snake[i]
		} else {
			dir = snake[i - 1] - snake[i]
		}

		rot := math.atan2(f32(dir.y), f32(dir.x)) * math.DEG_PER_RAD
		snake_dest := rl.Rectangle {
			f32(snake[i].x) * CELL_SIZE + 0.5 * CELL_SIZE,
			f32(snake[i].y) * CELL_SIZE + 0.5 * CELL_SIZE,
			CELL_SIZE,
			CELL_SIZE,
		}
		rl.DrawTexturePro(
			spritesheet,
			snake_source,
			snake_dest,
			{CELL_SIZE, CELL_SIZE} * 0.5,
			rot,
			rl.WHITE,
		)
	}

	if game_over {
		rl.DrawText("Game Over!", 4, 4, 25, rl.RED)
		rl.DrawText("Press ENTER to play again", 4, 30, 15, rl.BLACK)
	}

	// score
	score := snake_length - 3
	score_str := fmt.ctprintf("Score: %v", score)
	rl.DrawText(score_str, 4, i32(CANVAS_SIZE.y - 14), 10, SCORE_COLOR)

	rl.EndMode2D()
	rl.EndDrawing()
}

main :: proc() {
	// SETUP
	CANVAS_SIZE = GRID_SIZE * CELL_SIZE

	rl.SetConfigFlags({.VSYNC_HINT})
	rl.InitWindow(i32(WINDOW_SIZE.x), i32(WINDOW_SIZE.y), "Snake")
	rl.InitAudioDevice()

	init()

	spritesheet = rl.LoadTexture("spritesheet.png")

	eat_sound := rl.LoadSound("collect.wav")
	crash_sound := rl.LoadSound("lose.wav")

	// MAIN GAME LOOP
	for !rl.WindowShouldClose() {

		handle_input()

		if tick_timer <= 0 {
			old_head_pos := snake[0]
			snake[0] += move_direction

			// check wall collision
			head_pos := snake[0]
			if head_pos.x < 0 ||
			   head_pos.y < 0 ||
			   head_pos.x > GRID_SIZE.x ||
			   head_pos.y > GRID_SIZE.y {
				game_over = true
				rl.PlaySound(crash_sound)
			}

			// move snake parts
			next_part_pos := old_head_pos
			for i in 1 ..< snake_length {
				cur_pos := snake[i]

				// check body collision
				if cur_pos == head_pos {
					game_over = true
					rl.PlaySound(crash_sound)
				}

				snake[i] = next_part_pos
				next_part_pos = cur_pos
			}

			// check food
			if head_pos == food_pos {
				snake_length += 1
				snake[snake_length - 1] = next_part_pos
				place_food()
				rl.PlaySound(eat_sound)
			}

			tick_timer = TICK_RATE + tick_timer
		}

		draw()

		free_all(context.temp_allocator)
	}

	// CLEAN UP
	rl.UnloadTexture(spritesheet)

	rl.CloseAudioDevice()
	rl.CloseWindow()

}

