// Full C++ STL is available without any #include.
// See https://processing-cpp.github.io/libraries
// Variabel Global
// 0 init screen
// 1 game screen
// 2 game over screen

// ubah warna dinding
// ubah sudut dinding jadi rounded

float ballX, ballY;
int ballSize = 20;
color ballColor;

int currentScreen = 0;
int currentScore = 0;

float gravity = 1;
float ballSpeedVert = 0;

float airfriction = 0.001; // gesekan yang terjadi di udara
float friction = 0.01; // gesekan yang terjadi di permukaan

color racketColor = color(0); // atur warna raket
float racketWidth = 100; // atur lebar raket
float racketHeight = 10; // atur tinggi raket
int racketBounceRate = 20; // atur rate pantulan raket

float ballSpeedHorizon = 10; // bisa mulai dengan 0 tapi untuk test beri nilai 10

int wallSpeed = 5;
int wallInterval = 1000;
float lastAddTime = 0;
int minGapHeight = 200;
int maxGapHeight = 300;
int wallWidth = 80;
color wallColors = color(80, 200, 120);

int maxHealth = 100;
float health = 100;
float healthDecrease = 1;
int healthBarWidth = 60;

// Daftar array ini menyimpan data celah antara dinding
// [gapWallX, gapWallY, gapWallWidht, gapWallHeight]
std::vector<std::array<int, 5>> walls;

void setup() {
  // put your setup code here, to run once:
  size(500, 500);
  ballX = width/4;
  ballY=height/5;
  ballColor = color(0);
  
}

// Tampilkan konten dari layar yang aktif
void draw() {
  // put your main code here, to run repeatedly:
  if (currentScreen == 0){
    initScreen();
  } else if (currentScreen == 1) {
    gameScreen();
  } else if (currentScreen == 2) {
    gameOverScreen();
  }
}

// screen contents
void initScreen() {
  // codes of initial screen
  background(0);
  textAlign(CENTER);
  text("Klik untuk memulai", width/2, height/2);
}

void gameScreen() {
  // codes of game screen
  background(255);
  drawBall();
  
  applyGravity();
  keepInScreen();
  
  drawHealthBar();
  
  drawRacket(); // memanggil metode menggambar raket
  watchRacketBounce(); // memanggil metode melihat bola memantul di raket
  
  applyHorizontalSpeed(); // memanggil metode yang mengontrol kecepatan bola
  
  wallAdder();
  wallHandler();
  printScore();
}

void gameOverScreen() {
  // codes for game over screen
  background(0);
  textAlign(CENTER);
  fill(255);
  textSize(30);
  text("Game Over", height/2, width/2 - 20);
  textSize(15);
  text("Score: " + std::to_string(currentScore), width/2, height/2+10);
  text("Click to Restart", height/2, width/2 + 35);
}

// inputs
void mousePressed() {
  // jika pemain mengklik layar awal 
  if (currentScreen == 0) {
    startGame();
  } else if (currentScreen == 2) {
    restart();
  }
}

// metode ini mengatur varible-variable yang diperlukan unutk memulai game
void startGame() {
  currentScreen=1;
}

void drawBall() {
  fill(ballColor);
  ellipse(ballX, ballY, ballSize, ballSize);
}

void applyGravity() {
  ballSpeedVert += gravity;
  ballY += ballSpeedVert;
  ballSpeedVert -= (ballSpeedVert * airfriction);
}

void makeBounceBottom(float surface) {
  ballY = surface-(ballSize/2);
  ballSpeedVert*=-1;
  ballSpeedVert -= (ballSpeedVert * friction);
}

void makeBounceTop(float surface) {
  ballY = surface+(ballSize/2);
  ballSpeedVert*=-1;
  ballSpeedVert -= (ballSpeedVert * friction);
}

// menjaga bola tetap berada di layar
void keepInScreen() {
  // jika bola menabrak bagian bawah layar
  if (ballY+(ballSize/2) > height) {
    makeBounceBottom(height); 
  }
  // jika bola menabrak bagian atas layar
  if (ballY-(ballSize/2)<0) {
    makeBounceTop(0);
  }
  if (ballX-(ballSize/2) < 0){
    makeBounceLeft(0);
  }
  if (ballX+(ballSize/2) > width){
    makeBounceRight(width);
  }
}

void drawRacket() {
  fill(racketColor); // mengisi warna racket
  rectMode(CENTER); //mengatur pereataan raket
  rect(mouseX, mouseY, racketWidth, racketHeight); // mengatur posisi kotak berdasarkan posisi mouse
}

void watchRacketBounce(){
  float overhead = mouseY - pmouseY;
  if ((ballX+(ballSize/2) > mouseX - (racketWidth/2)) && (ballX - (ballSize/2) < mouseX + (racketWidth/2))) {
    if (dist(ballX, ballY, ballX, mouseY) <= (ballSize/2)+abs(overhead)){
      makeBounceBottom(mouseY);
      ballSpeedHorizon=(ballX-mouseX)/5;
      // racket moving up
      if (overhead<0){
        ballY+=overhead;
        ballSpeedVert += overhead;
      }
    }
  }
}

void applyHorizontalSpeed() {
  ballX += ballSpeedHorizon;
  ballSpeedHorizon -= (ballSpeedHorizon * airfriction);
}

void makeBounceLeft(float surface) {
  ballX = surface+(ballSize/2);
  ballSpeedHorizon*=-1;
  ballSpeedHorizon -= (ballSpeedHorizon * friction);
}

void makeBounceRight(float surface) {
  ballX = surface-(ballSize/2);
  ballSpeedHorizon*=-1;
  ballSpeedHorizon-=(ballSpeedHorizon * friction);
}

void wallAdder() {
  if (millis()-lastAddTime>wallInterval) {
    int randHeight = round(random(minGapHeight, maxGapHeight));
    int randY = round(random(0, height-randHeight));
    
    // (gapWallX, gapWallY, gapWallWidth, gapWallHeight)
    std::array<int, 5> randWall = {width, randY, wallWidth, randHeight, 0};
    walls.push_back(randWall);
    lastAddTime = millis();
  }
}

void wallHandler() {
  for (int i = walls.size() - 1; i >= 0; i--) {
    wallMover(i);
    wallDrawer(i);
    watchWallCollision(i);
    wallRemover(i);
  }
}

void wallDrawer(int index) {
   std::array<int, 5>& wall = walls[index];
   // get gap wall settings
   int gapWallX = wall[0];
   int gapWallY = wall[1];
   int gapWallWidth = wall[2];
   int gapWallHeight = wall[3];
   // draw actual walls
   rectMode(CORNER);
   fill(wallColors);
   
   rect(gapWallX, 0, gapWallWidth, gapWallY, 0, 0, 15, 15);
   rect(gapWallX, gapWallY+gapWallHeight, gapWallWidth, height-(gapWallY+gapWallHeight), 15, 15, 0, 0);
}

void wallMover(int index) {
  walls[index][0] -= wallSpeed;
}

void wallRemover(int index) {
  std::array<int, 5>& wall = walls[index];
  if (wall[0] + wall[2] <= 0) {
    walls.erase(walls.begin() + index);
  }
}

void watchWallCollision(int index){
  std::array<int, 5>& wall = walls[index];
  // get gap wall settings
  int gapWallX = wall[0];
  int gapWallY = wall[1];
  int gapWallWidth = wall[2];
  int gapWallHeight = wall[3];
  
  int wallTopX = gapWallX;
  int wallTopY = 0;
  int wallTopWidth = gapWallWidth;
  int wallTopHeight = gapWallY;
  
  int wallBottomX = gapWallX;
  int wallBottomY = gapWallY+gapWallHeight;
  int wallBottomWidth = gapWallWidth;
  int wallBottomHeight = height - (gapWallY + gapWallHeight);
  // int wallScored = wall[4];
  
  if (
    (ballX + (ballSize/2)>wallTopX) &&
    (ballX - (ballSize/2)<wallTopX+wallTopWidth) &&
    (ballY + (ballSize/2)>wallTopY) &&
    (ballY - (ballSize/2)<wallTopY+wallTopHeight)
  ) {
    // collides with upper wall
    decreaseHealth();
  }
  if (
    (ballX + (ballSize/2)>wallBottomX) &&
    (ballX - (ballSize/2)<wallBottomX+wallBottomWidth) &&
    (ballY + (ballSize/2)>wallBottomY) &&
    (ballY - (ballSize/2)<wallBottomY+wallBottomHeight)
  ){
    // collides with lower wall
    decreaseHealth();
  }
  if (
      ballX > gapWallX+(gapWallWidth/2) &&
      wall[4] == 0
    ){
      wall[4] = 1;
      addScore();
    }
}

void drawHealthBar() {
  noStroke();  // Tanpa border
  fill(236, 240, 241);
  rectMode(CORNER);
  rect(ballX-(healthBarWidth/2), ballY - 30, healthBarWidth, 5);
  if (health > 60) {
    fill(46, 204, 113);
  } else if (health > 30) {
    fill(230, 126, 34);
  } else {
    fill(231, 76, 60);
  }
  rectMode(CORNER);
  rect(ballX-(healthBarWidth/2), ballY - 30, healthBarWidth*(health/maxHealth), 5);
}

void decreaseHealth(){
  health -= healthDecrease;
  if(health <= 0){
    currentScreen = 2;
  }
}

void addScore() {
  currentScore++;
}

void printScore(){
  textAlign(CENTER);
  fill(0);
  textSize(30);
  text(currentScore, width/2, 50);
}

void restart() {
  currentScore=0;
  health=maxHealth;
  ballX=width/4;
  ballY=height/5;
  ballSpeedVert = 0;
  ballSpeedHorizon = 10;
  lastAddTime=0;
  walls.clear();
  currentScreen=0;
}