# 起動（Windows）

<!-- Windows: how to run start.bat, getting past SmartScreen. The default path:
     the container only; the receiver is opened later from the browser. -->

## mrtklib-quickstart のダウンロード {#sec-win-quickstart-download}

[https://github.com/h-shiono/mrtklib-quickstart](https://github.com/h-shiono/mrtklib-quickstart) にアクセスし、`<> Code` > `Download ZIP` で `mrtklib-quickstart` をダウンロードしてください。
ダウンロード後、`mrtklib-quickstart-main.zip` を任意のフォルダに解凍・展開してください。

![](../assets/img/mrtklib-quickstart-download.png)

!!! note "ノート"

    git が使える方は、`git clone` でリポジトリをクローンする方法でも問題ありません。
    ```bash
    git clone git@github.com:h-shiono/mrtklib-quickstart.git
    ```

## MRTKLIB の起動 {#sec-win-mrtklib-run}

### 実行前チェック {#sec-win-mrtklib-run-precheck}

実行前に必ず以下を確認してください。

1. **受信機とアンテナを接続**
2. **受信機を USB 接続**
3. **Docker Desktop の起動**

!!! note "ノート"

    Docker Desktop が起動しているかを確認するには、タスクバーの `^` から隠れているインジケーターを表示します。
    🐳のアイコンにカーソルを重ね、`Docker Desktop Running` と表示されれば Docker Desktop は起動中です。

!!! note "ノート"

    受信機を USB 接続すると、Windows は受信機を 2 つの COM ポートとして認識します。
    デバイス マネージャーの「ポート (COM と LPT)」に、`Septentrio USB Device - CDC Abstract Control Model (ACM)` が 2 つ表示されていれば、認識できています。
    ドライバのインストールは不要です。

### バッチファイルの実行 {#sec-win-mrtklib-run-batch}

`scripts/windows/start.bat` をダブルクリックして実行します。
実行すると「**開いているファイル - セキュリティの警告**」という画面が表示され、「**発行元を確認できませんでした。このソフトウェアを実行しますか？**」と尋ねられます。「**実行**」をクリックして続行してください。

!!! note "ノート"

    環境によっては、代わりに「**WindowsによってPCが保護されました**」という画面（Microsoft Defender SmartScreen）が表示される場合があります。
    その場合は「**詳細情報**」をクリックすると「**実行**」ボタンが現れるので、それをクリックして続行してください。

    `start.bat` は本ガイドが提供するスクリプトです。中身は `scripts/windows/` 以下で確認できます。

!!! note "ノート"

    バッチファイルは次の処理を行います。管理者権限は必要ありません。

    1. **前提条件の確認**: Docker Desktop が起動しているか、使用するポートが空いているかを確認します。
    2. **Docker コンテナの起動**: `mrtklib-docker-ui` を Docker Hub から取得、起動します。
    3. **Web ブラウザの起動**: Microsoft Edge を起動し、MRTKLIB Console を表示します。

    受信機の接続と設定は、このあと Web ブラウザ上で行います（[UI の使い方](50-using-ui.md)）。

### 前提条件の確認 {#sec-win-mrtklib-run-prereq-check}

`[OK]` が表示されていることを確認します。

```powershell
==> Starting prerequisite checks
[OK] Docker Desktop is running
[OK] Ports 8080, 2101 are free
[OK] Receiver COM port(s): COM4, COM5
[OK] Prerequisite checks passed
```

COM ポートの番号（`COM4`, `COM5`）は環境によって異なります。

!!! note "ノート"

    `[OK]` にならなかった項目がある場合は、次のように**不足しているものがまとめて**表示され、処理は中断されます。
    表示された `Next step` に従って対処し、`start.bat` を実行し直してください。

    ```powershell
    [ERROR] Prerequisite checks failed (1 problem(s))
      1. Cannot reach the Docker daemon
         Next step: Start Docker Desktop and wait for 'Docker Desktop running'. ...
    ```

!!! note "ノート"

    受信機が見つからない場合は、エラーではなく次の警告が表示され、処理はそのまま続きます。
    受信機の接続を確認してください（[受信機（COM ポート）が見つからない](90-troubleshooting.md#sec-troubleshooting-com-not-found)）。

    ```powershell
    [!!] No receiver COM port found. Connect the receiver by USB; ...
    ```

### Docker コンテナの起動 {#sec-win-mrtklib-run-container}

初回は `mrtklib-docker-ui` のイメージをダウンロードするため、数分かかります。

```powershell
==> Starting the mrtklib-docker-ui container
==> docker run (hatognss/mrtklib-docker-ui:0.5.0)
```

### Web ブラウザの起動 {#sec-win-mrtklib-run-browser}

`[OK]` が表示されていることを確認します。

```powershell
==> Waiting for the web UI at http://localhost:8080
[OK] Web UI is up; opening http://localhost:8080 in Microsoft Edge
```

`[OK] Web UI is up; ...` が表示された後、Microsoft Edge が起動して MRTKLIB Console の画面が表示されます。

<!-- TODO(screenshot): start.bat の実行画面と、v0.5.0 の MRTKLIB Console 初期画面。 -->

!!! warning "注意"

    MRTKLIB Console は、Web Serial に対応した Web ブラウザ（[Web ブラウザ](20-install-windows.md#sec-win-browser)）で開いてください。
    また、アドレスは `http://localhost:8080` のまま使用してください。
    Web Serial に対応していないブラウザや、別のアドレスでは、受信機を接続する機能（Browser serial）を利用できません。

以上にて、MRTKLIB と Web UI の起動が完了しました。

## 次のステップ

- [UI の使い方](50-using-ui.md) へ
- うまくいかない場合 → [トラブルシューティング](90-troubleshooting.md)
