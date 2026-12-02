import processing.sound.*;

// game states
final int menu = 0;
final int playing = 1;
final int paused = 2;
final int game_over = 3;
final int victory = 4;
final int instructions = 5;

int gameState = menu;
String difficulty = "easy"; // the selected difficulty: "easy" or "hard"

// main menu buttons
Button easyButton;
Button hardButton;
Button startButton;
Button quitButton;
Button howToButton;
Button backButton;

// Game Over buttons
Button gameOverReturnButton;
Button gameOverAgainButton;

//pause and mute buttons
Button pauseButton;
Button muteButton;
Button resumeButton;
Button pauseMenuButton;

boolean muted = false;
int pauseFrame;

PImage workshopBackground; // background image
PImage conveyorBelt;

// background image movement
float backgroundX1 = 0;
float backgroundX2;
float backgroundSpeed;

// elf
Elf elf;

// santas sleigh
float distance = 0; // elfs current postion on the belt
float endDistance; // the position in which the sleigh appears
boolean sleigh = false;
float sleighX;
float sleighW = 170;
float sleighH = 110;
float sleighY = 200;
PImage sleighImage;

// Split entire belt distance quarters
int quarterDistance;
int lastQuarter;

// Keep track of all obstacles and speed
ArrayList<Obstacles> obstacles = new ArrayList<Obstacles>();
float obstacleSpeed;
int nextSpawnFrame = 0;

// sound files
SoundFile jingleMusic; // background music

// Reuben sounds
SoundFile SantasHelper;
SoundFile SantasNiceList;
SoundFile MerryChristmas;
SoundFile OutOfTime;

// sets up the window and main menu buttoons
void setup(){
  size(740, 358);
  
  // main menu buttons
  easyButton = new Button("Easy", width / 2 - 115, 118, 110, 36);
  hardButton = new Button("Hard", width / 2 + 5, 118, 110, 36);
  startButton = new Button("Start", width / 2 - 90, 168, 180, 40);
  quitButton = new Button("Quit", width / 2 - 90, 218, 180, 40);
  howToButton = new Button("How to Play", width/2 - 90, 268, 180, 40);
  backButton = new Button("Back", width / 2 - 90, 295, 180, 40);
  
  // game over buttons
  gameOverAgainButton = new Button("Play Again", width / 2 - 90, 200, 180, 40);
  gameOverReturnButton = new Button("Main Menu", width / 2 - 90, 250, 180, 40);
  
  //in-game buttons
  pauseButton = new Button("II", 10, 10, 44, 32);
  muteButton = new Button("Mute", 62, 10, 96, 32);
  resumeButton = new Button("Resume", width / 2 - 90, 160, 180, 40);
  pauseMenuButton = new Button("Main Menu", width / 2 - 90, 210, 180, 40);
  
  //load the background image
  workshopBackground = loadImage("SantasWorkshopNew.jpg");
  conveyorBelt = loadImage("ConveyorBeltNew.png");
  
  backgroundX2 = width;

  // load the sounds and start the background music
  jingleMusic = new SoundFile(this, "jingle.mp3");
  SantasHelper = new SoundFile(this, "SantasHelper.mp3");
  SantasNiceList = new SoundFile(this, "SantasNiceList.mp3");
  MerryChristmas = new SoundFile(this, "MerryChristmas.mp3");
  OutOfTime = new SoundFile(this, "OutOfTime.mp3");
  jingleMusic.amp(0.4); // volume
  SantasNiceList.amp(2.5); // volume
  MerryChristmas.amp(2.5); // volume
  OutOfTime.amp(2.5);
  jingleMusic.loop();
  
  // create the static elf
  elf = new Elf(50, 246, 72, 72);
  
  //sleigh
  sleighImage = loadImage("Sleigh.png");
}

// runs every frame drawingthe current state of the game
void draw(){
  // manage game states
  if(gameState == menu){
    drawMenu();
  }
  else if(gameState == playing){
   drawPlaying();
  }
  else if (gameState == instructions){
    drawInstructions();
  } else if (gameState == game_over) {
    drawGameOver();
  }
  else if (gameState == paused){
    drawPaused();
  }
  else if (gameState == victory) {
    drawVictory();
  }
}

// draws main menu title, difficulty buttons, start, quit, and how to play
void drawMenu(){
  image(workshopBackground, 0, 0);
  
  // create a dark see-through layer
  noStroke();
  fill(0, 0, 0, 130);
  rect(0, 0, width, height);
  
  //display the title
  fill(255);
  textAlign(CENTER, CENTER);
  textSize(40);
  text("Elf off the Shelf", width / 2, 45);
  
  // difficulty prompt above the Easy/Hard buttons
  fill(230);
  textSize(16);
  text("Choose Difficulty:", width / 2, 98);
  
  // highlight selected button
  easyButton.selected = difficulty.equals("easy");
  hardButton.selected = difficulty.equals("hard");
  
  // display the main menu buttons
  easyButton.display();
  hardButton.display();
  startButton.display();
  quitButton.display();
  howToButton.display();
}


//draws how to play screen with the objective, controls, and a back button
void drawInstructions(){
  // background image
  image(workshopBackground, 0, 0, width, height);

  // dark see-through layer
  noStroke();
  fill(0, 0, 0, 170);
  rect(0, 0, width, height);

  // title
  fill(255);
  textAlign(CENTER, CENTER);
  textSize(32);
  text("How to Play", width / 2, 45);

  // instructions
  textSize(25);
  text("Help Reuben reach Santa's sleigh!", width / 2, 100);

  textSize(20);
  text("Jump over presents: UP arrow, SPACEBAR, or LEFT click", width / 2, 145);
  text("Slide under mistletoe: DOWN arrow or RIGHT click", width / 2, 180);
  text("Reach Santa's sleigh to win!", width / 2, 215);
  text("P = Pause     M = Mute", width / 2, 250);

  // back to main menu
  backButton.display();
}

// moves both background copies left and wraps them around so they tile forever
void moveBackground() {
  backgroundX1 -= backgroundSpeed;
  backgroundX2 -= backgroundSpeed;

  if (backgroundX1 <= -width) {
    backgroundX1 = backgroundX2 + width;
  }
  if (backgroundX2 <= -width) {
    backgroundX2 = backgroundX1 + width;
  }
}

// draws both background copies where they currently are (the second one mirrored)
void drawBackground() {
  image(workshopBackground, backgroundX1, 0, width, height);

  pushMatrix();
  translate(backgroundX2 + width, 0);
  scale(-1, 1);
  image(workshopBackground, 0, 0, width, height);
  popMatrix();
}


// adds a new obstacle at the right edge: 75% chance of a present, 25% mistletoe
void spawnObstacle() {
  int obstacleChoice = int(random(100));
  
  if (obstacleChoice < 75) {
    // 75% of spawning in
    // spawn random present
    obstacles.add(new Obstacles("present", width, height - 100, 70, 80));
  } else {
    // 25% of spawning in
    // spawn mistletoe
    obstacles.add(new Obstacles("mistletoe", width, height - 155, 100, 70));
  }
}


// draws everything in the game world without moving any of it (used while playing, and behind the pause screen)
void drawScene() {
  drawBackground();

  noStroke();
  fill(80, 80, 80, 110);
  rect(0, 0, width, height);

  image(conveyorBelt, 0, 310, width, 50);
  if (sleigh) {
    drawSleigh();
  }
  elf.display();

  for (Obstacles obs : obstacles) {
    obs.display();
  }
  drawProgressBar();
}


// move everything, spawn obstacles, check for crashes, then draw (one frame at a time)
void drawPlaying() {
  moveBackground();
  elf.update();

  distance += obstacleSpeed;   // the belt moved this far this frame
  calculateQuarters();

  // keep spawning obstacles until the elf reaches the end of the belt
  if (distance < endDistance && frameCount >= nextSpawnFrame) {
    spawnObstacle();

    // set time between obstacles based on difficulty
    if (difficulty.equals("easy")) {
      nextSpawnFrame = frameCount + int(random(100, 200));
    } else if (difficulty.equals("hard")) {
      nextSpawnFrame = frameCount + int(random(50, 100));
    }
  }

  // move obstacles, remove the ones that left the screen, end the game on a crash
  for (int i = obstacles.size() - 1; i >= 0; i--) {
    Obstacles obs = obstacles.get(i);
    obs.update(obstacleSpeed);

    if (obs.isOffScreen()) {
      obstacles.remove(i);
    } else if (obs.checkCollision(elf)) {
      gameState = game_over;
    }
  }

  // once the last obstacle is gone, Santa's sleigh rolls in from the right
  if (distance >= endDistance && obstacles.isEmpty() && !sleigh) {
    sleigh = true;
    sleighX = width;
  }

  if (sleigh) {
    sleighX -= obstacleSpeed;

    if (elf.jumping && elfInSleigh()) {
      gameState = victory;          // jumped into the sleigh
    } else if (sleighX + sleighW < 0) {
      gameState = game_over;        // the sleigh went by without the elf
    }
  }

  drawScene();

  // in-game buttons; the mute label shows what clicking it will do
  muteButton.label = muted ? "Unmute" : "Mute";
  pauseButton.display();
  muteButton.display();
}

// game over screen. shows how far reuben got, play again & menu buttons
void drawGameOver() {
  // background image
  image(workshopBackground, 0, 0, width, height);
  
  // dark see-through layer
  noStroke();
  fill(0, 0, 0, 170);
  rect(0, 0, width, height);
  
  // Game Over title
  fill(255, 80, 80);
  textAlign(CENTER, CENTER);
  textSize(45);
  text("GAME OVER!", width / 2, 90);
  
  // message
  fill(255);
  textSize(22);
  text("Oh no! Reuben failed to make it to Santa on time!", width / 2, 140);
  
   // calculate how far the player made it
  int progress = int(constrain(distance / endDistance, 0, 1) * 100);
  
  // display final progress
  fill(#FFD700);
  textSize(18);
  
  if (progress >= 100) {
    text("You reached Santa's sleigh, but missed it!",
         width / 2, 160);
  } else {
    text("You made it " + progress + "% of the way to Santa's sleigh...",
         width / 2, 173);
  }
  
  // buttons for play again and main menu
  gameOverAgainButton.display();
  gameOverReturnButton.display();
}

// handles mouse clicks for buttons and in game actions
void mousePressed(){
   // track player selections
  if(gameState == menu){
    if(easyButton.isClicked(mouseX, mouseY)){
      difficulty = "easy";
    }
    else if(hardButton.isClicked(mouseX, mouseY)){
      difficulty = "hard";
    }
    else if(startButton.isClicked(mouseX, mouseY)){
     startRun();
    }
    else if(quitButton.isClicked(mouseX, mouseY)){
      exit();
    }
    else if (howToButton.isClicked(mouseX, mouseY)){
      gameState = instructions;
    }
  }
  else if (gameState == instructions){
    if (backButton.isClicked(mouseX, mouseY)){
      gameState = menu;
    }
  }
  else if (gameState == game_over || gameState == victory) {
    if (gameOverAgainButton.isClicked(mouseX, mouseY)) {
      startRun();
    } else if (gameOverReturnButton.isClicked(mouseX, mouseY)) {
      gameState = menu;
    }
  }
  else if (gameState == playing) {
    if (pauseButton.isClicked(mouseX, mouseY)) {
      pauseGame(); // handles pause button
    } else if (muteButton.isClicked(mouseX, mouseY)) {
      toggleMute(); //handles mute button
    } else if (mouseButton == LEFT) {
      elf.jump();
      }
    else if (mouseButton == RIGHT) {
      elf.slide();
    }
  } else if (gameState == paused) { //for buttons in pause menu
    if (resumeButton.isClicked(mouseX, mouseY)) {
      resumeGame();
    } else if (pauseMenuButton.isClicked(mouseX, mouseY)) {
      gameState = menu;
    }
  }
}


// handles all keyboard interaction
void keyPressed() {
  //muting
  if (key == 'm' || key == 'M') {
    toggleMute();
    return;
  }
  
  if (gameState == playing) {
    if (key == CODED && keyCode == UP || key == ' ') {
      elf.jump();
    }
    else if (key == CODED && keyCode == DOWN) {
      elf.slide();
    }
    else if (key == 'p' || key == 'P') {
      pauseGame(); //can only pause in game
    }
  }
  else if (gameState == paused) {
    if (key == 'p' || key == 'P') {
      resumeGame(); // handles unpausing
    }
  }
}


// draw pause screen... frozen game behind a dark layer, with resume and Main Menu buttons
void drawPaused() {
  drawScene();

  noStroke();
  fill(0, 0, 0, 150);
  rect(0, 0, width, height);

  fill(255);
  textAlign(CENTER, CENTER);
  textSize(40);
  text("PAUSED", width / 2, 100);

  resumeButton.display();
  pauseMenuButton.display();
}

// freezes the game and remembers when it was paused
void pauseGame() {
  pauseFrame = frameCount;
  gameState = paused;
}

// unfreezes the game; pushes the next spawn back by however long the game was paused,
// so an obstacle doesn't appear the instant you resume
void resumeGame() {
  nextSpawnFrame += frameCount - pauseFrame;
  gameState = playing;
}

// turns the music on or off
void toggleMute() {
  muted = !muted;
  if (muted) {
    jingleMusic.amp(0);
  } else {
    jingleMusic.amp(0.4);
  }
}

// resets everything for a new run at the selected difficulty and starts playing
void startRun() {
  if (!muted) {
    SantasHelper.play();
    SantasHelper.amp(1.5); // volume
  }
  if (difficulty.equals("easy")) {
    obstacleSpeed = 4;
    backgroundSpeed = 2;
    endDistance = int(random(8000, 10000));   // shorter belt, random distance to make game different every time
  } else if (difficulty.equals("hard")) {
    obstacleSpeed = 6;
    backgroundSpeed = 3;
    endDistance = int(random(18000, 20000));   // longer belt, random distance to make game different every time
  }

  obstacles.clear();
  elf.reset();
  lastQuarter = 0;
  distance = 0;
  sleigh = false;
  nextSpawnFrame = frameCount + 60;
  gameState = playing;
}


// Split the entire belt distance into quarters, and play reuben sound every 25% of progress
void calculateQuarters() {
  quarterDistance = int(endDistance / 4);
  
  int currentQuarter = int(distance / quarterDistance);
  
  if (currentQuarter > lastQuarter) {
    lastQuarter = currentQuarter;
    
    if (!muted) {
      if (currentQuarter == 1) {
        SantasNiceList.play();
      } else if (currentQuarter == 2) {
        MerryChristmas.play();
      } else if (currentQuarter == 3) {
        OutOfTime.play();
      }
    }
  }
}

// draws Santa's sleigh, shows a placeholder box until sleigh.png is added to data
void drawSleigh() {
  if (sleighImage != null) {
    image(sleighImage, sleighX, sleighY, sleighW, sleighH);
  } else {
    fill(200, 30, 40);
    stroke(255);
    rect(sleighX, sleighY, sleighW, sleighH, 12);
    fill(255);
    textAlign(CENTER, CENTER);
    textSize(18);
    text("SLEIGH", sleighX + sleighW / 2, sleighY + sleighH / 2);
  }
}

// true when the elf overlaps the top of the sleigh (the sack). The elf's feet have to
// come down into the sleigh, so a high jump only counts once it starts landing.
boolean elfInSleigh() {
  float elfLeft = elf.x + 12;
  float elfRight = elf.x + elf.w - 18;
  float elfBottom = elf.y + elf.h - 4;

  return elfRight > sleighX + 20 &&
         elfLeft < sleighX + sleighW - 20 &&
         elfBottom > sleighY + 10;
}

// victory screen: celebration message with Play Again and Main Menu buttons
void drawVictory() {
  image(workshopBackground, 0, 0, width, height);

  noStroke();
  fill(0, 0, 0, 170);
  rect(0, 0, width, height);

  fill(120, 230, 120);
  textAlign(CENTER, CENTER);
  textSize(45);
  text("YOU MADE IT!", width / 2, 90);

  fill(255);
  textSize(22);
  text("Reuben made it into Santa's sleigh!", width / 2, 155);


  gameOverAgainButton.display();
  gameOverReturnButton.display();
}


// draw progress bar and update it actively during game plus a warning for when the sleigh is near
void drawProgressBar() {
  // progress between 0 and 1
  float progress = constrain(distance / endDistance, 0, 1);

  // progress bar position and size
  float barX = 250;
  float barY = 15;
  float barW = 240;
  float barH = 18;

  // background of progress bar
  noStroke();
  fill(80);
  rect(barX, barY, barW, barH, 5);

  // green fill
  fill(#267627);
  rect(barX + 2, barY + 2, (barW - 4) * progress, barH - 4, 3);
  
  noFill();
  stroke(255);
  strokeWeight(2);
  rect(barX, barY, barW, barH, 5);
  noStroke();

  // percentage inside the bar
  fill(255);
  textAlign(CENTER, CENTER);
  textSize(12);
  text(int(progress * 100) + "%",
       barX + barW / 2, barY + barH / 2);

  // message appears below the bar when sleigh is reached
  if (progress >= 1) {
    textAlign(CENTER, CENTER);
    textSize(22);

    fill(0);
    text("Don't Miss Santa's Sleigh!",
         width / 2 + 2, 65 + 2);

    // yellow text
    fill(#FFD700);
    text("Don't Miss Santa's Sleigh!",
         width / 2, 65);
  }
}
