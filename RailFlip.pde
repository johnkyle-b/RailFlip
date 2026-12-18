
/*
 * Project Title: Rail Flip
 * Author: John Kyle C. Berangel
 * Date: December 2026
 * Purpose: A fast-paced, minimalist 1-button arcade runner designed for students
 *          and casual players who want a quick reflex challenge during study breaks.
 * How to Use: Click the mouse or press the SPACEBAR to start, flip between the
 *             floor and ceiling rails to dodge incoming blocks, and retry after a crash.
 *
 * AI-Use Statement:
 * I used an AI coding assistant to brainstorm the game idea, mechanics and structure the game
 * states and custom functions. I customized the rail layout, block speeds, level
 * indicator loop, and on-screen instructions, and tested all inputs myself.
 */

// Libraries for sounds
import processing.sound.*;

// GLOBAL VARIABLES

// Sound variables
SoundFile scoreUp;
SoundFile explosion;
SoundFile bgMusic;
SoundFile jump;

// Game state variables
int gameState = 0; // 0 = Start Screen, 1 = Playing, 2 = Game Over
int score = 0;
int highScore = 0;

// Player and obstacle variables
float boxW = 30;
float boxH = 45;
float boxX = 600;
float boxY = 110;
boolean boxOnFloor = true;
//index 0 is blue and index 2 is red
color[] playerColors = {color(60, 140, 255), color(255, 60, 60)};

boolean playerOnFloor = true;
float default_speed = 5;
float current_speed = default_speed;
float playerW = 30;
float playerH = 30;
float playerY = 110;
float playerX = 90;


// SETUP

void setup() {
  // Used AI for this to learn how to play sounds in Processing
  scoreUp = new SoundFile(this, "scoreUp.wav");
  explosion = new SoundFile(this, "explosion.wav");
  bgMusic = new SoundFile(this, "bgMusic.mp3");
  jump = new SoundFile(this, "jump.wav");

  size(600, 400);
  surface.setTitle("Rail Flip");
}


// MAIN DRAW LOOP

void draw() {
  background(0);

  // Draw the top and bottom rails
  drawRails(110, 290);

  // Selection (if / else if / else) switches between screens
  if (gameState == 0) {
    drawStartScreen();
  } else if (gameState == 1) {
    playGame();
  } else {
    drawGameOverScreen();
  }
}


// GAMEPLAY

void playGame() {

  // 1. GAME LOGIC
  updatePlayer();
  updateObstacle();
  checkObstacleReset();
  checkGameCollision();

  // 2. GAME RENDERING
  drawPlayer();
  drawObstacle();
  drawHUD();
}


// GAME LOGIC FUNCTIONS

// Updates the player's position depending on the selected rail
void updatePlayer() {
  if (playerOnFloor) {
    playerY = 260;
  } else {
    playerY = 110;
  }
}

// Moves the incoming obstacle
void updateObstacle() {
  boxX -= current_speed;

  if (boxOnFloor) {
    boxY = 245;
  } else {
    boxY = 110;
  }
}

// Resets the block off-screen, awards 1 point, and increases speed
void checkObstacleReset() {
  if (boxX < -30) {
    scoreUp.play();

    boxX = width;
    boxOnFloor = random(1) < 0.5;

    score++;

    if (score > highScore) {
      highScore = score;
    }

    current_speed += 0.25;
  }
}

// Checks if the player crashes into an obstacle
void checkGameCollision() {
  if (checkCollision(boxX, boxW, boxOnFloor)) {
    explosion.play();
    bgMusic.stop();

    gameState = 2;
  }
}


// RENDERING FUNCTIONS

// Draws the player square on either the floor or ceiling
void drawPlayer() {
  if (playerOnFloor) {
    fill(playerColors[0]);
  } else {
    fill(playerColors[1]);
  }

  stroke(255);
  strokeWeight(2);
  rect(playerX, playerY, playerW, playerH);
}

// Draws the incoming obstacle block
void drawObstacle() {
  fill(0);
  rect(boxX, boxY, boxW, boxH);
}

// Draws the score, level indicators, best score, and control hint
void drawHUD() {
  fill(255);
  textAlign(LEFT);
  textSize(18);
  text("SCORE: " + score, 20, 35);

  // Iteration (for-loop): draws small squares under the score for each speed tier
  int level = 1 + (score / 5);

  if (level > 10) {
    level = 10;
  }

  // Draw the speed tier indicator
  for (int i = 0; i < level; i++) {
    rect(20 + (i * 14), 46, 8, 8);
  }

  // Display our score text and guide text
  textAlign(RIGHT);
  text("BEST: " + highScore, width - 20, 35);

  textAlign(CENTER);
  textSize(13);
  text("[CLICK or SPACE] Flip Rail", width / 2, 365);
}


// SCREEN RENDERING

void drawStartScreen() {
  fill(255);
  textAlign(CENTER);
  textSize(32);
  text("RAIL FLIP", width / 2, 185);

  textSize(15);
  text("Dodge incoming blocks by flipping between rails.", width / 2, 220);
  text("CLICK or press SPACE to start & flip", width / 2, 250);
}

void drawGameOverScreen() {
  fill(255);
  textAlign(CENTER);
  textSize(28);
  text("GAME OVER", width / 2, 175);

  textSize(16);
  text("Final Score: " + score + "   |   Best: " + highScore, width / 2, 210);

  textSize(15);
  text("CLICK or press SPACE to play again", width / 2, 250);
}


// CUSTOM FUNCTIONS

// Custom Function 1: Uses parameters to draw the ceiling and floor rails
void drawRails(float topY, float bottomY) {
  stroke(255);
  strokeWeight(2);

  // Uses width so the rails reach all the way to the width of the window screen
  line(0, topY, width, topY);
  line(0, bottomY, width, bottomY);
}

// Custom Function 2: Uses parameters and returns true if player hits the block
boolean checkCollision(float obstacleX, float obstacleW, boolean obstacleOnFloor) {
  boolean sameX = (obstacleX < playerX + playerW) && (obstacleX + obstacleW > playerX);
  boolean sameRail = (playerOnFloor == obstacleOnFloor);

  return sameX && sameRail;
}

// Helper function to reset game values for a new round
void resetGame() {
  playerOnFloor = true;
  boxX = width;
  boxOnFloor = true;
  current_speed = default_speed;
  score = 0;
  gameState = 1;
}


// INPUT HANDLING

// Handles both mouse and keyboard actions
void handleAction() {
  if (gameState == 0) {
    // Plays music when we are playing the game
    bgMusic.loop();
    gameState = 1;
  } else if (gameState == 1) {
    // Makes it so that our player only moves up and down during playing state
    jump.play();
    playerOnFloor = !playerOnFloor;
  } else {
    // Resets the game state
    bgMusic.loop();
    resetGame();
  }
}

// Built-in callback for checking mouse input
void mousePressed() {
  handleAction();
}

// Built-in callback for checking keyboard input
void keyPressed() {
  if (key == ' ') {
    handleAction();
  }
}
