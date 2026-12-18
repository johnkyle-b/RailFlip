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
//library for sounds
import processing.sound.*;

SoundFile scoreUp;
SoundFile explosion;
SoundFile bgMusic;
SoundFile jump;
   
 // GLOBAL VARIABLES
int gameState = 0; // 0 = Start Screen, 1 = Playing, 2 = Game Over
int score = 0;
int highScore = 0;

// Player and obstacle variables
float boxW = 30;
float boxH = 45;
float boxX = 600;
float boxY = 110;
boolean boxOnFloor = true;

boolean playerOnFloor = true;
float default_speed = 5;
float current_speed = default_speed;
float playerW = 30;
float playerH = 30;
float playerY = 110;
float playerX = 90;

void setup() {
  //Used Ai
  scoreUp = new SoundFile(this, "data/scoreUp.wav");
  explosion = new SoundFile(this, "data/explosion.wav");
  bgMusic = new SoundFile(this, "data/bgMusic.mp3");
  jump = new SoundFile(this, "data/jump.wav");
  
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
  if (playerOnFloor) {
    fill(60, 140, 255);
    playerY = 260;
  }
  else
  {
    fill(255, 60, 60);
    playerY = 110;
  }
  
  //fill(0);
  stroke(255);
  strokeWeight(2);
  rect(playerX, playerY, playerW,playerH);

  // 2. Move and draw the incoming obstacle block
  boxX -= current_speed;
  if (boxOnFloor) {
    boxY = 245;
  }
  else
  {
    boxY = 110;
  }
  fill(0);
  rect(boxX, boxY, boxW, boxH);

  // 3. Reset the block off-screen, award 1 point, and increase speed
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

  // 4. Check for a crash using our custom return function
  if (checkCollision(boxX, boxOnFloor)) {
    explosion.play();
    bgMusic.stop();
    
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
  
  // Draw the speed tier indicator (basically for every 5 points it wall create tiny boxes)
  for (int i = 0; i < level; i++) {
    rect(20 + (i * 14), 46, 8, 8);
  }
  
  //Display our score text and guide text
  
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
  //uses width so the rails reacches all the way to width of the window screen
  line(0, topY, width, topY);
  line(0, bottomY, width, bottomY);
}

// Custom Function 2: Uses parameters and returns true if player hits the block
boolean checkCollision(float obstacleX, boolean obstacleOnFloor) {
  boolean sameX = (obstacleX < playerX + 30) && (obstacleX + 30 > playerX);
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
    //plays music when we are playing the game
    bgMusic.loop();
    gameState = 1;
  } 
  //Make it so that our player only moves up and down during playing state
  else if (gameState == 1) {
    jump.play();
    playerOnFloor = !playerOnFloor;
  } 
  else {
    //reset the game state
    bgMusic.loop();
    resetGame();
  }
}

//built in callback for checking mouse input
void mousePressed() {
  handleAction();
}

//built in callback for checking keyboard input
void keyPressed() {
  if (key == ' ') {
    handleAction();
  }
}
