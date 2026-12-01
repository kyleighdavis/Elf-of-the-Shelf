
class Elf {
  float x;
  float y;
  float w;
  float h;

  PImage[] idleFrames = new PImage[2];
  PImage[] runFrames = new PImage[5];
  PImage[] duckFrames = new PImage[2];
  PImage jumpFrame;

  boolean jumping = false;
  boolean sliding = false;

  int animationTimer = 0;
  int duckTimer = 0;
  int duckDuration = 40;
  
  float velocityY = 0;
  float gravity = 0.5;
  float jumpStrength = -15;

  float groundY;
  // initializes elf's position and size and loads all animation sprites
  Elf(float x, float y, float w, float h) {
    this.x = x;
    this.y = y;
    groundY = y;
    this.w = w;
    this.h = h;

    // Load idle animation
    idleFrames[0] = loadImage("reuben_idle1.png");
    idleFrames[1] = loadImage("reuben_idle2.png");

    // Load running animation
    for (int i = 0; i < 5; i++) {
      runFrames[i] = loadImage("reuben_run" + (i + 1) + ".png");
    }
    
    // Load duck animation
    duckFrames[0] = loadImage("reuben_duck1.png");
    duckFrames[1] = loadImage("reuben_duck2.png");

    // Load jumping sprite
    jumpFrame = loadImage("reuben_jump.png");
  }

  // selects and displays the correct animation frame based on elf's current state
  void display() {
    PImage currentImage;

    if (jumping) {
      currentImage = jumpFrame;
    }
    else if (sliding){
      if (duckTimer < 6) {
        currentImage = duckFrames[0];
      }
      else{
        currentImage = duckFrames[1];
      }
    }
    else if (gameState == playing) {
      currentImage = runFrames[(animationTimer / 6) % 5];
    }
    else {
      currentImage = idleFrames[(animationTimer / 25) % 2];
    }

    image(currentImage, x, y, w, h);
  }

  // updates animation timer, applies jump physics, and controls ducking duration
  void update() {
    animationTimer++;
    
    if (jumping){
      // apply gravity
      velocityY += gravity;
      
      // move elf vertical
      y += velocityY;
      
      // check if landed
      if (y >= groundY){
        y = groundY;
        velocityY = 0;
        jumping = false;
      }
    }
    
    if (sliding) {
      duckTimer++;
    // stop ducking after 2 seconds
      if (duckTimer >= duckDuration) {
        sliding = false;
        duckTimer = 0;
      }
    }
  }

  // allows elf to jump when on the ground and prevents jumping in midair
  void jump() {
    if (!jumping && y >= groundY) {
      // immediatly cancel ducking to speed up response time
      sliding = false;
      duckTimer = 0;
      
      jumping = true;
      velocityY = jumpStrength;
    }
  }
  // begins timed ducking animation if elf is on the ground and not already ducking
  void slide() {
    if (!sliding && y >= groundY) {
      sliding = true;
      duckTimer = 0;
    }
  }

  // resets elf's position, velocity, movement states, and animation timers for new game
  void reset() {
    y = groundY; //reset the elf to the floor
    velocityY = 0;
    
    jumping = false;
    sliding = false;
    animationTimer = 0;
    duckTimer = 0;
  }
}
