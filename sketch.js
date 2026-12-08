// Variabel Global
// 0 init screen
// 1 game screen
// 2 game over screen

let ballX, ballY;
let ballSize = 20;
let ballColor;

let currentScreen = 0;
let currentScore = 0;

let gravity = 1;
let ballSpeedVert = 0;

let airfriction = 0.001; // gesekan yang terjadi di udara
let friction = 0.01; // gesekan yang terjadi di permukaan

let racketColor; // atur warna raket
let racketWidth = 100; // atur lebar raket
let racketHeight = 10; // atur tinggi raket
let racketBounceRate = 20; // atur rate pantulan raket

let ballSpeedHorizon = 10; // bisa mulai dengan 0 tapi untuk test beri nilai 10

let wallSpeed = 5;
let wallInterval = 1000;
let lastAddTime = 0;
let minGapHeight = 200;
let maxGapHeight = 300;
let wallWidth = 80;
let wallColors;

let maxHealth = 100;
let health = 100;
let healthDecrease = 1;
let healthBarWidth = 60;

// Daftar array ini menyimpan data celah antara dinding
// [gapWallX, gapWallY, gapWallWidth, gapWallHeight, scored]
let walls = [];

function setup() {
  createCanvas(500, 500);
  ballX = width / 4;
  ballY = height / 5;
  ballColor = color(0);
  racketColor = color(0);
  wallColors = color(80, 200, 120);
}

// Tampilkan konten dari layar yang aktif
function draw() {
  if (currentScreen == 0) {
    initScreen();
  } else if (currentScreen == 1) {
    gameScreen();
  } else if (currentScreen == 2) {
    gameOverScreen();
  }
}

// screen contents
function initScreen() {
  background(0);
  fill(255);
  textAlign(CENTER);
  text("Klik untuk memulai", width / 2, height / 2);
}

function gameScreen() {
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

function gameOverScreen() {
  background(0);
  textAlign(CENTER);
  fill(255);
  textSize(30);
  text("Game Over", width / 2, height / 2 - 20);
  textSize(15);
  text("Score: " + currentScore, width / 2, height / 2 + 10);
  text("Click to Restart", width / 2, height / 2 + 35);
}

// inputs
function mousePressed() {
  if (currentScreen == 0) {
    startGame();
  } else if (currentScreen == 2) {
    restart();
  }
}

function startGame() {
  currentScreen = 1;
}

function drawBall() {
  fill(ballColor);
  ellipse(ballX, ballY, ballSize, ballSize);
}

function applyGravity() {
  ballSpeedVert += gravity;
  ballY += ballSpeedVert;
  ballSpeedVert -= ballSpeedVert * airfriction;
}

function makeBounceBottom(surface) {
  ballY = surface - ballSize / 2;
  ballSpeedVert *= -1;
  ballSpeedVert -= ballSpeedVert * friction;
}

function makeBounceTop(surface) {
  ballY = surface + ballSize / 2;
  ballSpeedVert *= -1;
  ballSpeedVert -= ballSpeedVert * friction;
}

// menjaga bola tetap berada di layar
function keepInScreen() {
  if (ballY + ballSize / 2 > height) {
    makeBounceBottom(height);
  }
  if (ballY - ballSize / 2 < 0) {
    makeBounceTop(0);
  }
  if (ballX - ballSize / 2 < 0) {
    makeBounceLeft(0);
  }
  if (ballX + ballSize / 2 > width) {
    makeBounceRight(width);
  }
}

function drawRacket() {
  fill(racketColor);
  rectMode(CENTER);
  rect(mouseX, mouseY, racketWidth, racketHeight);
}

function watchRacketBounce() {
  let overhead = mouseY - pmouseY;
  if (
    ballX + ballSize / 2 > mouseX - racketWidth / 2 &&
    ballX - ballSize / 2 < mouseX + racketWidth / 2
  ) {
    if (dist(ballX, ballY, ballX, mouseY) <= ballSize / 2 + abs(overhead)) {
      makeBounceBottom(mouseY);
      ballSpeedHorizon = (ballX - mouseX) / 5;
      // racket moving up
      if (overhead < 0) {
        ballY += overhead;
        ballSpeedVert += overhead;
      }
    }
  }
}

function applyHorizontalSpeed() {
  ballX += ballSpeedHorizon;
  ballSpeedHorizon -= ballSpeedHorizon * airfriction;
}

function makeBounceLeft(surface) {
  ballX = surface + ballSize / 2;
  ballSpeedHorizon *= -1;
  ballSpeedHorizon -= ballSpeedHorizon * friction;
}

function makeBounceRight(surface) {
  ballX = surface - ballSize / 2;
  ballSpeedHorizon *= -1;
  ballSpeedHorizon -= ballSpeedHorizon * friction;
}

function wallAdder() {
  if (millis() - lastAddTime > wallInterval) {
    let randHeight = round(random(minGapHeight, maxGapHeight));
    let randY = round(random(0, height - randHeight));

    let randWall = [width, randY, wallWidth, randHeight, 0];
    walls.push(randWall);
    lastAddTime = millis();
  }
}

function wallHandler() {
  for (let i = walls.length - 1; i >= 0; i--) {
    wallMover(i);
    wallDrawer(i);
    watchWallCollision(i);
    wallRemover(i);
  }
}

function wallDrawer(index) {
  let wall = walls[index];
  let gapWallX = wall[0];
  let gapWallY = wall[1];
  let gapWallWidth = wall[2];
  let gapWallHeight = wall[3];

  rectMode(CORNER);
  fill(wallColors);

  rect(gapWallX, 0, gapWallWidth, gapWallY, 0, 0, 15, 15);
  rect(
    gapWallX,
    gapWallY + gapWallHeight,
    gapWallWidth,
    height - (gapWallY + gapWallHeight),
    15,
    15,
    0,
    0
  );
}

function wallMover(index) {
  walls[index][0] -= wallSpeed;
}

function wallRemover(index) {
  let wall = walls[index];
  if (wall[0] + wall[2] <= 0) {
    walls.splice(index, 1);
  }
}

function watchWallCollision(index) {
  let wall = walls[index];
  let gapWallX = wall[0];
  let gapWallY = wall[1];
  let gapWallWidth = wall[2];
  let gapWallHeight = wall[3];

  let wallTopX = gapWallX;
  let wallTopY = 0;
  let wallTopWidth = gapWallWidth;
  let wallTopHeight = gapWallY;

  let wallBottomX = gapWallX;
  let wallBottomY = gapWallY + gapWallHeight;
  let wallBottomWidth = gapWallWidth;
  let wallBottomHeight = height - (gapWallY + gapWallHeight);

  if (
    ballX + ballSize / 2 > wallTopX &&
    ballX - ballSize / 2 < wallTopX + wallTopWidth &&
    ballY + ballSize / 2 > wallTopY &&
    ballY - ballSize / 2 < wallTopY + wallTopHeight
  ) {
    decreaseHealth();
  }
  if (
    ballX + ballSize / 2 > wallBottomX &&
    ballX - ballSize / 2 < wallBottomX + wallBottomWidth &&
    ballY + ballSize / 2 > wallBottomY &&
    ballY - ballSize / 2 < wallBottomY + wallBottomHeight
  ) {
    decreaseHealth();
  }
  if (ballX > gapWallX + gapWallWidth / 2 && wall[4] == 0) {
    wall[4] = 1;
    addScore();
  }
}

function drawHealthBar() {
  noStroke();
  fill(236, 240, 241);
  rectMode(CORNER);
  rect(ballX - healthBarWidth / 2, ballY - 30, healthBarWidth, 5);
  if (health > 60) {
    fill(46, 204, 113);
  } else if (health > 30) {
    fill(230, 126, 34);
  } else {
    fill(231, 76, 60);
  }
  rectMode(CORNER);
  rect(
    ballX - healthBarWidth / 2,
    ballY - 30,
    healthBarWidth * (health / maxHealth),
    5
  );
}

function decreaseHealth() {
  health -= healthDecrease;
  if (health <= 0) {
    currentScreen = 2;
  }
}

function addScore() {
  currentScore++;
}

function printScore() {
  textAlign(CENTER);
  fill(0);
  textSize(30);
  text(currentScore, width / 2, 50);
}

function restart() {
  currentScore = 0;
  health = maxHealth;
  ballX = width / 4;
  ballY = height / 5;
  ballSpeedVert = 0;
  ballSpeedHorizon = 10;
  lastAddTime = 0;
  walls = [];
  currentScreen = 0;
}
