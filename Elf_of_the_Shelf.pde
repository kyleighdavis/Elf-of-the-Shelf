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

PImage workshopBackground; // background image
PImage conveyorBelt;

// background image movement
float backgroundX1 = 0;
float backgroundX2;
float backgroundSpeed;

// elf
Elf elf;

// Keep track of all obstacles and speed
ArrayList<Obstacles> obstacles = new ArrayList<Obstacles>();
float obstacleSpeed;
int nextSpawnFrame = 0;

// sound files
SoundFile jingleMusic; // background music
SoundFile bellSound; // play every 100 points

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
  
  //load the background image
  workshopBackground = loadImage("SantasWorkshopNew.jpg");
  conveyorBelt = loadImage("ConveyorBeltNew.png");
  
  backgroundX2 = width;

  // load the sounds and start the background music
  jingleMusic = new SoundFile(this, "jingle.mp3");
  bellSound = new SoundFile(this, "bell.mp3");
  jingleMusic.amp(0.4); // volume
  jingleMusic.loop();
  
  // create the static elf
  elf = new Elf(50, 246, 72, 72);
}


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
}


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
  text("Help the elf reach Santa's sleigh!", width / 2, 100);

  textSize(20);
  text("Jump over presents: UP arrow or LEFT click", width / 2, 145);
  text("Slide under mistletoe: DOWN arrow or RIGHT click", width / 2, 180);
  text("Reach Santa's sleigh to win!", width / 2, 215);
  text("P = Pause     M = Mute", width / 2, 250);

  // back to main menu
  backButton.display();
}

void scrollBackground() {
  backgroundX1 -= backgroundSpeed;
  backgroundX2 -= backgroundSpeed;
  
  if (backgroundX1 <= -width) {
    backgroundX1 = backgroundX2 + width;
  }
  if (backgroundX2 <= -width) {
    backgroundX2 = backgroundX1 + width;
  }
  // draw first background normally
  image(workshopBackground, backgroundX1, 0, width, height);
  
  // mirror the next one
  pushMatrix();
  translate(backgroundX2 + width, 0);
  scale(-1, 1);
  image(workshopBackground, 0, 0, width, height);
  popMatrix();
}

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

void drawPlaying() {
  // Draw the workshop background
  //image(workshopBackground, 0, 0, width, height);
  scrollBackground();
  noStroke();
  fill(80, 80, 80, 110);
  rect(0, 0, width, height);

  // Draw the conveyor belt
  image(conveyorBelt, 0, 310, width, 50);

  // Draw the elf
  elf.update();
  elf.display();

  // Spawn the obstacles
  if (frameCount >= nextSpawnFrame) {
    spawnObstacle();
    
    // set time between obstacles based on difficulty
    if (difficulty.equals("easy")) {
      nextSpawnFrame = frameCount + int(random(180, 260));
    } else if (difficulty.equals("hard")) {
      nextSpawnFrame = frameCount + int(random(65, 110));
    }
  }
  
  for (int i = obstacles.size() - 1; i >= 0; i--) {
    Obstacles obs = obstacles.get(i);
    
    obs.update(obstacleSpeed);
    obs.display();
    
    // if elf collides with an obstacle, end the game
    if (obs.checkCollision(elf)) {
      gameState = game_over;
      break;
    }
    
    if (obs.isOffScreen()) {
      obstacles.remove(i);
    }
  }

noStroke();
}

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
  text("Oh no! Reuben failed to make it to Santa on time!", width / 2, 155);
  
  // TODO: show final score
  
  // buttons for play again and main menu
  gameOverAgainButton.display();
  gameOverReturnButton.display();
}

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
      if (difficulty.equals("easy")) {
        obstacleSpeed = 2;
        backgroundSpeed = 1;
      } else if (difficulty.equals("hard")) {
        obstacleSpeed = 4;
        backgroundSpeed = 2;
      }
      obstacles.clear();
      nextSpawnFrame = frameCount + 60; 
      gameState = playing;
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
  else if (gameState == game_over) {
    if (gameOverAgainButton.isClicked(mouseX, mouseY)) {
      obstacles.clear();
      nextSpawnFrame = frameCount + 60;
      gameState = playing;
    } else if (gameOverReturnButton.isClicked(mouseX, mouseY)) {
      gameState = menu;
    }
  }
  else if (gameState == playing) {
    if (mouseButton == LEFT) {
      elf.jump();
    }
  }
}

void keyPressed() {
  if (gameState == playing) {
    if (key == CODED && keyCode == UP) {
      elf.jump();
    }
  }
}
