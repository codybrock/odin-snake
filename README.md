# Snake - Odin + Raylib

based on Karl Zylinski's tutorial: https://youtu.be/lfiQNCNUifI?si=dDxsMc03g7uhWICc

## TODO

- [x] open window
- [x] draw snake head on grid
- [x] zoom w/ camera
- [x] make head move
- [x] input
- [x] multiple body parts
- [x] game over - hit wall
- [x] grow - hit food
- [x] game over - hit self
- [x] snake and food graphics
- [x] score counter
- [x] sound
- [ ] bug: already fixed 180 turns, but also need to add a catch for "backing" into body segment when it's to the side intead of directly behind. basically, you shouldn't be able to turn so sharp you break your neck. you should never be able to crash into `snake[1]`, or even `snake[2]`.

```
 0 1
 3 2
```

## STRETCH GOALS

- [ ] highscore counter
- [ ] smooth move
- [ ] contoller support (`rl.IsGamepadButtonPressed`)
- [ ] music (`rl.PlayMusicStream`)
- [ ] screen shake (`rl.Camer2D`, use target element and timer)
