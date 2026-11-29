
class Elf {
  float x;
  float y;
  float w;
  float h;

  PImage[] idleFrames = new PImage[2];
  PImage[] runFrames = new PImage[5];
  PImage jumpFrame;

  boolean jumping = false;
  boolean sliding = false;

  int animationFrame = 0;
  int animationTimer = 0;
  
  float velocityY = 0;
  float gravity = 0.5;
  float jumpStrength = -15;

  float groundY;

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

    // Load jumping sprite
    jumpFrame = loadImage("reuben_jump.png");
  }

  void display() {
    PImage currentImage;

    if (jumping) {
      currentImage = jumpFrame;
    }
    else if (gameState == playing) {
      currentImage = runFrames[(animationTimer / 6) % 5];
    }
    else {
      currentImage = idleFrames[(animationTimer / 25) % 2];
    }

    image(currentImage, x, y, w, h);
  }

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
  }

  void jump() {
    if (!jumping && !sliding) {
      jumping = true;
      velocityY = jumpStrength;
    }
  }

  void slide() {
    // Implement sliding next
  }

  void reset() {
    y = groundY; //reset the elf to the floor
    velocityY = 0;
    
    jumping = false;
    sliding = false;
    animationTimer = 0;
  }
}
