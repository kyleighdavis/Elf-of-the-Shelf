class Obstacles {
  float x, y, w, h;
  String type;
  PImage obstacleImage;

  // creates an obstacle and loads its corresponding image
  Obstacles(String type, float x, float y, float w, float h) {
    this.type = type;
    this.x = x;
    this.y = y;
    this.w = w;
    this.h = h;

    if (type.equals("mistletoe")) {
      obstacleImage = loadImage("mistletoeSolidString.png");
    }
    else if (type.equals("present")) {
      int colorChoice = int(random(4));

      if (colorChoice == 0) {
        obstacleImage = loadImage("RedGreenPresent.png");
      }
      else if (colorChoice == 1) {
        obstacleImage = loadImage("GreenRedPresent.png");
      }
      else if (colorChoice == 2) {
        obstacleImage = loadImage("BluePresent.png");
      }
      else {
        obstacleImage = loadImage("YellowPresent.png");
      }
    }
  }

  // displays the obstacle
  void display() {
    if (type.equals("mistletoe")) {
      float mistletoeW = 73;
      float mistletoeH = mistletoeW * obstacleImage.height / obstacleImage.width;

      image(obstacleImage, x, 0, mistletoeW, mistletoeH);
    } else {
      image(obstacleImage, x, y, w, h);
    }
  }

  // moves the obstacle along the conveyor belt
  void update(float speed) {
    x -= speed; 
  }

  // checks for collisions with the elf
  boolean checkCollision(Elf elf) {
    float elfX = elf.x + 12;
    float elfY = elf.y + 4;
    float elfW = elf.w - 30;
    float elfH = elf.h - 8;
    
    // hitbox when elf is ducking
    if (elf.sliding && elf.duckTimer >= 6) {
      elfY = elf.y + 35;
      elfH = elf.h - 39;
    }
    
    float obsX = x + 12;
    float obsY = y + 18;
    float obsW = w - 28;
    float obsH = h - 40;
    
    // mistletoe hangs on a string from the ceiling, so its hitbox runs from the top
    // of the screen down to the bottom of the mistletoe. The elf MUST slide, not jump
    if (type.equals("mistletoe")) {
      float bottom = obsY + obsH;
      obsY = 0;
      obsH = bottom;

      obsX = x + 12;
      obsW = 73 - 24;
    }
  
    return (obsX < elfX + elfW && obsX + obsW > elfX && obsY < elfY + elfH && obsY + obsH > elfY);
  }

  // checks if the obstacle leaves the screen
  boolean isOffScreen() {  
    return (x + w < 0);
  }
}
