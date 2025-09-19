import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flappy Bird',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: GameScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class GameScreen extends StatefulWidget {
  @override
  _GameScreenState createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  // Game variables
  double birdY = 0.5;
  double birdVelocity = 10;
  double gravity = 0.001; // Very low gravity for easy gameplay
  double jumpForce = -0.010; // Gentle jump
  
  List<PipeData> pipes = [];
  int score = 0;
  bool gameStarted = false;
  bool gameOver = false;
  
  Timer? gameTimer;
  
  // Game constants
  static const double pipeWidth = 60.0;
  static const double pipeGap = 180.0;
  static const double pipeSpeed = 0.001;

  @override
  void dispose() {
    gameTimer?.cancel();
    super.dispose();
  }

  void startGame() {
    setState(() {
      gameStarted = true;
      gameOver = false;
      score = 0;
      birdY = 0.5;
      birdVelocity = 0;
      pipes.clear();
    });
    
    gameTimer = Timer.periodic(Duration(milliseconds: 20), (timer) {
      updateGame();
    });
  }

  void updateGame() {
    if (gameOver) return;
    
    setState(() {
      // Update bird physics
      birdVelocity += gravity;
      birdY += birdVelocity;
      
      // Check ground collision
      if (birdY > 0.85) {
        gameOver = true;
        gameTimer?.cancel();
        return;
      }
      
      // Check ceiling collision
      if (birdY < 0.1) {
        birdY = 0.1;
        birdVelocity = 0;
      }
      
      // Update pipes
      for (int i = pipes.length - 1; i >= 0; i--) {
        pipes[i].x -= pipeSpeed;
        
        // Remove pipes that are off screen and increase score
        if (pipes[i].x < -pipeWidth / MediaQuery.of(context).size.width) {
          pipes.removeAt(i);
          score++;
        }
        
        // Check collision with pipes
        if (checkCollision(pipes[i])) {
          gameOver = true;
          gameTimer?.cancel();
          return;
        }
      }
      
      // Add new pipes
      if (pipes.isEmpty || pipes.last.x < 0.8) {
        pipes.add(PipeData(
          x: 1.0,
          topHeight: Random().nextDouble() * 0.3 + 0.2,
        ));
      }
    });
  }

  bool checkCollision(PipeData pipe) {
    double screenWidth = MediaQuery.of(context).size.width;
    double screenHeight = MediaQuery.of(context).size.height;
    
    // Bird dimensions
    double birdLeft = screenWidth * 0.15;
    double birdRight = screenWidth * 0.25;
    double birdTop = screenHeight * birdY - 20;
    double birdBottom = screenHeight * birdY + 20;
    
    // Pipe dimensions
    double pipeLeft = pipe.x * screenWidth;
    double pipeRight = pipeLeft + pipeWidth;
    
    // Check if bird is within pipe's x range
    if (birdRight > pipeLeft && birdLeft < pipeRight) {
      // Check collision with top pipe
      if (birdTop < pipe.topHeight * screenHeight) {
        return true;
      }
      // Check collision with bottom pipe
      double bottomPipeTop = pipe.topHeight * screenHeight + pipeGap;
      if (birdBottom > bottomPipeTop) {
        return true;
      }
    }
    
    return false;
  }

  void jump() {
    if (!gameStarted) {
      startGame();
    } else if (!gameOver) {
      setState(() {
        birdVelocity = jumpForce;
      });
    } else {
      startGame();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.lightBlue[200],
      body: GestureDetector(
        onTap: jump,
        child: Stack(
          children: [
            // Background
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.lightBlue[100]!,
                    Colors.lightBlue[300]!,
                  ],
                ),
              ),
            ),
            
            // Ground
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Container(
                height: 80,
                decoration: BoxDecoration(
                  color: Colors.green[600],
                  border: Border(
                    top: BorderSide(color: Colors.green[800]!, width: 3),
                  ),
                ),
              ),
            ),
            
            // Pipes
            ...pipes.map((pipe) => buildPipe(pipe)).toList(),
            
            // Bird
            Positioned(
              left: MediaQuery.of(context).size.width * 0.15,
              top: MediaQuery.of(context).size.height * birdY - 20,
              child: Transform.rotate(
                angle: birdVelocity * 3,
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: Colors.yellow[600],
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.orange[800]!, width: 2),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black26,
                        blurRadius: 4,
                        offset: Offset(2, 2),
                      ),
                    ],
                  ),
                  child: Icon(
                    Icons.flight,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
              ),
            ),
            
            // Score
            Positioned(
              top: 60,
              left: 0,
              right: 0,
              child: Center(
                child: Text(
                  'Score: $score',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    shadows: [
                      Shadow(
                        offset: Offset(2, 2),
                        blurRadius: 4,
                        color: Colors.black54,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            
            // Game Over Screen
            if (gameOver)
              Container(
                color: Colors.black54,
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Game Over!',
                        style: TextStyle(
                          fontSize: 42,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      SizedBox(height: 20),
                      Text(
                        'Final Score: $score',
                        style: TextStyle(
                          fontSize: 22,
                          color: Colors.white,
                        ),
                      ),
                      SizedBox(height: 30),
                      ElevatedButton(
                        onPressed: startGame,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green[600],
                          padding: EdgeInsets.symmetric(
                            horizontal: 30,
                            vertical: 15,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: Text(
                          'Play Again',
                          style: TextStyle(
                            fontSize: 18,
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            
            // Start Screen
            if (!gameStarted && !gameOver)
              Container(
                color: Colors.black54,
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Flappy Bird',
                        style: TextStyle(
                          fontSize: 42,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      SizedBox(height: 20),
                      Text(
                        'Tap to Start!',
                        style: TextStyle(
                          fontSize: 22,
                          color: Colors.white,
                        ),
                      ),
                      SizedBox(height: 30),
                      Icon(
                        Icons.touch_app,
                        size: 60,
                        color: Colors.white,
                      ),
                      SizedBox(height: 20),
                      Text(
                        'Easy Mode',
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.yellow[300],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget buildPipe(PipeData pipe) {
    double screenWidth = MediaQuery.of(context).size.width;
    double screenHeight = MediaQuery.of(context).size.height;
    
    return Stack(
      children: [
        // Top pipe
        Positioned(
          left: pipe.x * screenWidth,
          top: 0,
          child: Container(
            width: pipeWidth,
            height: pipe.topHeight * screenHeight,
            decoration: BoxDecoration(
              color: Colors.green[700],
              border: Border.all(color: Colors.green[900]!, width: 2),
            ),
            child: Stack(
              children: [
                // Pipe cap
                Positioned(
                  bottom: 0,
                  left: -8,
                  right: -8,
                  child: Container(
                    height: 25,
                    decoration: BoxDecoration(
                      color: Colors.green[800],
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        
        // Bottom pipe
        Positioned(
          left: pipe.x * screenWidth,
          bottom: 80, // Ground height
          child: Container(
            width: pipeWidth,
            height: screenHeight * (1.0 - pipe.topHeight) - pipeGap - 80,
            decoration: BoxDecoration(
              color: Colors.green[700],
              border: Border.all(color: Colors.green[900]!, width: 2),
            ),
            child: Stack(
              children: [
                // Pipe cap
                Positioned(
                  top: 0,
                  left: -8,
                  right: -8,
                  child: Container(
                    height: 25,
                    decoration: BoxDecoration(
                      color: Colors.green[800],
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class PipeData {
  double x;
  double topHeight;
  
  PipeData({required this.x, required this.topHeight});
}