# Flutter Face Click Game

## アプリ概要
顔文字を制限時間内にできるだけ多くタップしてスコアを競うゲームです。

## スクリーンショット

![ホーム画面](screenshots/home.png.png)

![プレイ画面](screenshots/playing.png.png)

![結果画面](screenshots/game_over.png.png)

## 主な機能
- ランダムに顔文字を表示
- スコア表示
- ハイスコア保存（SharedPreferences）
- リセット機能
- 制限時間
- 効果音

## 使用技術
- Flutter
- Dart
- SharedPreferences
- audioplayers

## 工夫した点
- ハイスコアを端末に保存するようにした。
- タップするたびにランダムな位置へ移動するよう実装した。
- ゲーム終了時の演出を追加した。
- ユーザーが直感的に遊べるシンプルなUIを意識した。

## 苦労した点
- ハイスコア保存処理の実装
- ランダムな座標計算
- Widgetの状態管理

## 今後改善したい点
- 難易度選択
- ランキング機能
- アニメーション追加

## 実行方法
```bash
flutter pub get
flutter run
```
