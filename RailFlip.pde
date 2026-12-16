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

// GLOBAL VARIABLES
int gameState = 0; // 0 = Start Screen, 1 = Playing, 2 = Game Over
int score = 0;
int highScore = 0;

// Player and obstacle variables
boolean onFloor = true;
float boxX = 600;
boolean boxOnFloor = true;
float speed = 5.0;
float playerY = 110;
float playerX = 90;

void setup() {
  size(600, 400);
  surface.setTitle("Rail Flip");
}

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

// GAMEPLAY LOGIC
void playGame() {
  // 1. Draw the player square on either the floor (260) or ceiling (110)
  playerY = 110;
  if (onFloor) {
    playerY = 260;
  }
  fill(0);
  stroke(255);
  strokeWeight(2);
  rect(playerX, playerY, 30, 30);

  // 2. Move and draw the incoming obstacle block
  boxX -= speed;
  float boxY = 110;
  if (boxOnFloor) {
    boxY = 245;
  }
  rect(boxX, boxY, 30, 45);

  // 3. Reset the block off-screen, award 1 point, and increase speed
  if (boxX < -30) {
    boxX = width;
    boxOnFloor = random(1) < 0.5;
    score++;
    if (score > highScore) {
      highScore = score;
    }
    speed += 0.25;
  }

  // 4. Check for a crash using our custom return function
  if (checkCollision(boxX, boxOnFloor)) {
    gameState = 2;
  }

  // 5. On-screen HUD (Score, Level Squares, Best, and Control Hint)
  fill(255);
  textAlign(LEFT);
  textSize(18);
  text("SCORE: " + score, 20, 35);

  // Iteration (for-loop): draws small squares under the score for each speed tier
  int level = 1 + (score / 5);
  if (level > 10) {
    level = 10;
  }
  
  // Draw the speed tier indicator (basically for every 5 points it wall create tiny white boxes at the top left corner)
  for (int i = 0; i < level; i++) {
    rect(20 + (i * 14), 46, 8, 8);
  }

  textAlign(RIGHT);
  text("BEST: " + highScore, width - 20, 35);

  textAlign(CENTER);
  textSize(13);
  text("[CLICK or SPACE] Flip Rail", width / 2, 365);
}

// CUSTOM FUNCTIONS

// Custom Function 1: Uses parameters to draw the ceiling and floor rails
void drawRails(float topY, float bottomY) {
  stroke(255);
  strokeWeight(2);
  line(0, topY, width, topY);
  line(0, bottomY, width, bottomY);
}

// Custom Function 2: Uses parameters and returns true if player hits the block
boolean checkCollision(float obstacleX, boolean obstacleOnFloor) {
  boolean sameX = (obstacleX < playerX + 30) && (obstacleX + 30 > playerX);
  boolean sameRail = (onFloor == obstacleOnFloor);
  return sameX && sameRail;
}

// Helper function to reset game values for a new round
void resetGame() {
  onFloor = true;
  boxX = width;
  boxOnFloor = true;
  speed = 5.0;
  score = 0;
  gameState = 1;
}

// SCREENS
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

// INPUT HANDLING (Safe against unexpected keys or clicks)
void handleAction() {
  if (gameState == 0) {
    gameState = 1;
  } else if (gameState == 1) {
    onFloor = !onFloor;
  } else {
    resetGame();
  }
}

void mousePressed() {
  handleAction();
}

void keyPressed() {
  if (key == ' ') {
    handleAction();
  }
}
