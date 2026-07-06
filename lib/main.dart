import 'package:flutter/material.dart';
import 'dart:async';
import 'dart:math';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const SimpleGame(),
    );
  }
}
//ゲームの大まかな外枠この中にゲームを作っていく
class SimpleGame extends StatefulWidget {
  const SimpleGame({super.key});

  @override
  //おなじみの呼び出し方
  State<SimpleGame> createState() => _SimpleGameState();
}
//上のクラスを継承して「with」で時計と紐付けしてる
class _SimpleGameState extends State<SimpleGame> with TickerProviderStateMixin {
//ここから変数群
  Offset? taregetPosition; //敵キャラのポジション　Null許容なので初期値なし
  int score = 0;//スコア
  final int gameDurationSeconds = 10;//ゲームの継続（制限）時間
  int remainingSeconds = 10;//残り時間（秒）
  int remainingMilliseconds = 0;//残り時間（ミリ秒）
  int highScore = 0;//ハイスコア表示
  bool isGameOver = false;//ゲームオーバーフラグ
  bool isTapped = false;//タップされたか
  bool isGameStarted = false;//ゲームが開始されたか
  late AnimationController _titleController;//この時点ではlateのおかげでオブジェクト化していない　バウンスアニメーションコントローラー（GAME　OVERタイトル）
  late Animation<double> _titleAnimation;//タイトルのアニメーション（GAME　OVERタイトル）
  late AnimationController _hoverController;//ホバーのアニメーションコントローラー（キャラの上下）
  late Animation<double> _hoverAnimation;//ホバーのアニメーション（キャラの上下）
  late AnimationController _rotateController;
  late Animation<double> _rotateAnimation;

  @override
  //アニメーションやゲームの初期化処理まとめ
  void initState() {
    super.initState();
   //GAME OVERタイトルのバウンスアニメーションのコントローラーの初期化
    _titleController =
        AnimationController(duration: Duration(milliseconds: 800), vsync: this)
          ..repeat(reverse: true);
    //ホバーアニメーション（キャラの上下）のコントローラーの初期化
    _hoverController =
        AnimationController(duration: Duration(milliseconds: 1000), vsync: this)
          ..repeat(reverse: true);
    //GAME OVERタイトルのバウンスアニメーションの定義
    _titleAnimation = Tween(begin: 1.0, end: 3.0).animate(
      CurvedAnimation(parent: _titleController, curve: Curves.easeInCubic),
    );
    //ホバーにメーション（キャラの上下）の定義
    _hoverAnimation = Tween(begin: 0.0, end: 100.0).animate(
      CurvedAnimation(parent: _hoverController, curve: Curves.easeInOutSine),
    );

    _rotateController =
        AnimationController(duration: Duration(milliseconds: 500), vsync: this);

    _rotateAnimation =
        Tween(begin: 0.0, end: 2 * pi).animate(_rotateController);

    _loadHighScore();

    WidgetsBinding.instance!.addPostFrameCallback((_) => _initializeGame(),);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _hoverController.dispose();
    _rotateController.dispose();

    super.dispose();
  }
  Future<void> _loadHighScore() async {
    final prefs = await SharedPreferences.getInstance();

    setState(() {
      highScore = prefs.getInt('highScore') ?? 0;
    });
  }

  Future<void> _saveHighScore() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setInt('highScore', highScore);
  }

  void _initializeGame(){
//ゲームの初期化メソッド
    setState(() {
      isGameStarted = false;
      isGameOver = false;
      score = 0;
      remainingSeconds = gameDurationSeconds;
      remainingMilliseconds= 0;
      taregetPosition = null;
    });
  }

//ゲームの初期化状態を設定します

  void _startGameTimer() {
    _initializeGameState();
    _beginCountdownTimer();
  }

//ゲームのすてーと（開始・終了、ターゲットの位置など）を初期化します。
  void _initializeGameState() {
    setState(() {
      isGameStarted = true;
      isGameOver = false;
      _setRandomTargetPosition();
    });
  }

  void _beginCountdownTimer() {
    Timer.periodic(Duration(milliseconds: 10), (timer) {
      _updateRemainingTime();

      if (_isTimeUP()) {
        _endGame();
        timer.cancel();
      }
      ;
    });
  }

  void _updateRemainingTime() {
    setState(() {
      remainingMilliseconds -= 10;
      if (remainingMilliseconds < 0) {
        remainingMilliseconds = 990;
        remainingSeconds--;
      }
    });
  }

  bool _isTimeUP() {
    return remainingSeconds <= 0 && remainingMilliseconds <= 0;
  }

  void _endGame() async{

    if(score > highScore){
      highScore = score;
      await _saveHighScore();
    }

    _titleController.repeat(reverse: true);

    setState(() {
      isGameOver = true;
      taregetPosition = null;
    });
  }

  void _setRandomTargetPosition(){
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    double x = Random().nextDouble() * (screenWidth - 50);
    double minY = 60.0;
    double maxY = screenHeight - screenHeight * 0.3;
    double y = Random().nextDouble() * (maxY - minY) + minY;

    taregetPosition = Offset(x, y);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(

      appBar: AppBar(title: Text('絵文字10秒タップゲーム'),),
      body: Stack(

        children: [
          _buildEnemyCharacter(),
          _buildScoreTimeDisPlay(),
          _buildOverlayUI(),


        ],

      ),

    );
  }

  Widget _buildEnemyCharacter() {
    final screenWidth = MediaQuery.of(context).size.width;
    final emojiSize = screenWidth / 5;
    if (taregetPosition != null && isGameStarted) {
      return AnimatedPositioned(
        left: taregetPosition!.dx,
        top: taregetPosition!.dy + _hoverAnimation.value,
        duration: Duration(milliseconds: max(50, 250 - (5 * score))),
        child: AnimatedBuilder(
          animation: _rotateAnimation,
          builder: (BuildContext context, Widget? child){
            return Transform.rotate(angle: _rotateAnimation.value, child: child);
          },
          child: GestureDetector(
            onTapDown: (_) {
              if (isTapped) return;
          
              setState(() {
                isTapped = true;
                score++;
                _rotateController.forward(from: 0);
                _setRandomTargetPosition();
              });
            },
            onTapCancel: () {
              Future.delayed(Duration.zero, () {
                setState(() {
                  isTapped = false;
                });
              });
            },
            onTapUp: (_) {
              setState(() {
                isTapped = false;
              });
            },
            child: Text(
              isTapped ? '😱' : '😁',
              style: TextStyle(fontSize: emojiSize),
            ),
          ),
        ),
      );
    }

    return Container();
  }

  Widget _buildScoreTimeDisPlay() {
    return Align(
      alignment: Alignment.topCenter,
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Text(
          'Score: $score | Time $remainingSeconds.${remainingMilliseconds ~/ 10} ',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget _buildOverlayUI() {
    if (!isGameStarted || isGameOver) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (isGameOver)
              AnimatedBuilder(
                  animation: _titleAnimation,
                  builder: (context, child) {
                    return Transform.scale(
                      scale: _titleAnimation.value,
                      child: Text(
                        'GAME OVER',
                        style: TextStyle(
                          fontSize: 30,
                          color: Colors.red,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    );
                  }),
            SizedBox(height: 20),
            Text(
              'Score:$score',
              style: TextStyle(fontSize: 24),
            ),
            SizedBox(height: 20),
            Text("High Score : $highScore",
            style: TextStyle(
              fontSize: 22,
              fontWeight:  FontWeight.bold,
              color:  Colors.orange,
            ),
            ),

            ElevatedButton(
              onPressed: () {
                _titleController.stop();
                _initializeGame();
                _startGameTimer();
              },
              child: Text('Start'),
            )
          ],
        ),
      );
    }
    return Container();
  }
}
