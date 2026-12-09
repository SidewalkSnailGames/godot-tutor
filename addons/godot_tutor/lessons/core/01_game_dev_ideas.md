# Game dev ideas

Before we start, let's learn a few ideas that games commonly use. There is nothing to build in this chapter. You only answer questions.

A game draws a picture on the screen, over and over, very fast. Each picture is called a **frame**. The code that repeats every frame is called the **game loop**.

Games place things in space with **coordinates**, which are numbers that say where something is. A **2D** game has two directions (left-right and up-down; X and Y respectively). A **3D** game adds a third one (near-far/forward-backward; Z).

In Godot, a **scene** is a saved group of things that belong together, like a player or a level.

Following will be a quiz--there are questions you may not know the answers to, but just take a guess! There's no penalty for getting something wrong :)

## Step: what-is-a-frame
type: choice
choices: One picture the game draws | A box around the screen | A saved game
answer: One picture the game draws
explain: A game shows many frames each second. Together they look like movement, like a flip book.
hint: Think of a flip book. What is one page?

What is a **frame**?

## Step: game-loop
type: choice
choices: Read input, update the game, draw the picture | Save the game, close it, open it again | Download an update, install it, restart
answer: Read input, update the game, draw the picture
explain: Every frame the game checks what you pressed, moves things, then draws the result.
hint: The loop runs again and again, many times a second.

What does the **game loop** do on every frame?

## Step: why-sixty
type: choice
choices: The pictures change so fast that your eyes see smooth movement | The computer is resting between frames | Sixty is the number of levels
answer: The pictures change so fast that your eyes see smooth movement
explain: At 60 frames per second, each picture only changes a little. Your eyes blend them into movement.
hint: Think of a flip book. What happens if you flip the pages quickly?

Many games run at **60 frames per second**. Why does that look smooth?

## Step: up-axis
type: choice
choices: X | Y | Z
answer: Y
explain: In Godot 3D, Y points up. X points right and Z points toward you.
hint: X is left-right. Up and down is a different axis.

An **axis** is one direction in space. In Godot 3D, which axis points **up**?

## Step: move-right
type: question
answers: 5
hint: Moving right adds to x.
explain: Moving right adds to x. 2 + 3 = 5.

A node is at x = 2. It moves 3 units to the right. What is its new x? Type a number.

## Step: two-or-three
type: choice
choices: 3D, because the world is 3D | 2D, because the screen is flat | It depends on the camera angle
answer: 3D, because the world is 3D
explain: 2D or 3D is about the world the game is made of, not the camera. A 3D world seen from above is still 3D.
hint: Does looking from above change the world itself?

A game has a maze built in a 3D world. The camera looks straight down from above. Is it a 2D or a 3D game?

## Step: what-is-a-scene
type: choice
choices: A saved tree of nodes that you can reuse | A single picture on the screen | A level that cannot be changed
answer: A saved tree of nodes that you can reuse
explain: A scene is saved in a file. You can use it again and again, for example one ghost scene for many ghosts.
hint: A scene is saved in a file, and it can hold many nodes.

What is a **scene** in Godot?

## Step: use-game-loop
title: Try it: a smooth ghost
type: choice
choices: Move it a tiny bit on every frame | Move it all the way once, when the game starts | Move it only when the game is saved
answer: Move it a tiny bit on every frame
explain: Small moves on every frame add up to smooth motion, like the pages of a flip book. That code runs in the game loop.
hint: Think about the flip book again. Each page changes only a little.

A ghost should glide smoothly across a maze, from one side to the other. How should the game move it?

## Step: use-coordinates
title: Try it: walking on the floor
type: choice
choices: X and Z | Only Y | X and Y
answer: X and Z
explain: On a flat floor the player moves left-right (X) and forward-back (Z). Y would only change if they jumped or fell.
hint: Which axis points up? That one stays the same on a flat floor.

A player walks around on the flat floor of a 3D maze. They never jump or fall. Which coordinates can change?

## Step: use-scenes
title: Try it: twenty coins
type: choice
choices: Make one coin scene and use it 20 times | Build all 20 coins by hand, one by one | Draw the coins in a picture of the level
answer: Make one coin scene and use it 20 times
explain: With one coin scene, a change to it (a new colour, a new sound) shows up on all 20 coins at once.
hint: A scene can be reused again and again.

Your level needs 20 coins that all look and work the same. Later you may want to change how coins look. What is the best way to build them?
