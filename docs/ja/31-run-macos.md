# 起動（macOS）

<!-- macOS: how to run start.command. The receiver is opened later from the
     browser. Neither git clone nor curl sets the quarantine attribute, so
     Gatekeeper does not block the scripts; a ZIP downloaded in a browser has it.
     Verified on macOS 27.3 (Apple silicon) with a mosaic-G5 and Google Chrome. -->

## mrtklib-quickstart のダウンロード {#sec-mac-quickstart-download}

「ターミナル」（「アプリケーション」>「ユーティリティ」）を開き、次のコマンドを実行して、リポジトリをクローンします。

```bash
git clone https://github.com/h-shiono/mrtklib-quickstart.git
cd mrtklib-quickstart
```

!!! note "ノート"

    git をまだ使ったことのない Mac では、`git` を実行すると、コマンドラインデベロッパツールのインストールを求める画面が表示されます。
    画面の説明に従ってインストールし、完了したら `git clone` からやり直してください。インストールには時間がかかる場合があります。

    git を使わない場合は、次のコマンドでもダウンロードできます。以降の `mrtklib-quickstart` フォルダは、`mrtklib-quickstart-main` に読み替えてください。

    ```bash
    curl -L https://github.com/h-shiono/mrtklib-quickstart/archive/refs/heads/main.tar.gz | tar xz
    cd mrtklib-quickstart-main
    ```

<!-- TODO: git が未導入の Mac で、インストールを求める画面の実際の表示を確認する。 -->

## MRTKLIB の起動 {#sec-mac-mrtklib-run}

### 実行前チェック {#sec-mac-mrtklib-run-precheck}

1. **受信機とアンテナを接続**
2. **受信機を USB 接続**
3. **Docker Desktop の起動**: 画面の左下に `Engine running` と表示されていることを確認します。

!!! note "ノート"

    Apple シリコン搭載の MacBook では、受信機を初めて接続したときに、アクセサリの接続を許可するか尋ねられる場合があります。許可してください。
    許可しないと、受信機は認識されません（[Apple サポート](https://support.apple.com/ja-jp/102282)）。

受信機が認識されているかは、次のコマンドで確認できます。

```bash
ls /dev/cu.usbmodem*
```

以下のように 2 つ表示されれば、認識できています。番号は環境によって異なります。

```text
/dev/cu.usbmodem12345678901
/dev/cu.usbmodem12345678903
```

### start.command の実行 {#sec-mac-mrtklib-run-script}

ターミナルで `mrtklib-quickstart` のフォルダに移動し、スクリプトを実行します。ホームフォルダ以外にダウンロードした場合は、`cd` の後をその場所に読み替えてください。`sudo` は付けません。

```bash
cd ~/mrtklib-quickstart
./scripts/macos/start.command
```

!!! note "ノート"

    スクリプトは次の処理を行います。

    1. **前提条件の確認**: Docker Desktop が起動しているか、使用するポートが空いているかを確認し、受信機のシリアルポートを探します。
    2. **Docker コンテナの起動**: `mrtklib-docker-ui` を Docker Hub から取得、起動します。
    3. **Web ブラウザの起動**: Google Chrome で MRTKLIB Console を表示します。

    受信機の接続と設定は、このあと Web ブラウザ上で行います（[UI の使い方](50-using-ui.md)）。

!!! tip "ヒント"

    Finder で `scripts/macos/start.command` をダブルクリックしても実行できます。

    ただし、GitHub の `Download ZIP` など、Web ブラウザでダウンロードしたファイルは、macOS のセキュリティ機能（Gatekeeper）によってダブルクリックでの実行がブロックされます。
    その場合は、ターミナルで展開したフォルダへ `cd` で移動し、次のコマンドで実行してください。

    ```bash
    bash scripts/macos/start.command
    ```

    <!-- TODO: Download ZIP の場合の、ダブルクリック時の実際の表示を確認する。 -->

### 前提条件の確認 {#sec-mac-mrtklib-run-prereq-check}

`[OK]` が表示されていることを確認します。

```text
==> Starting prerequisite checks
[OK] Docker Desktop is running
[OK] Ports 8080, 2101 are free
[OK] Receiver serial port(s): /dev/cu.usbmodem12345678901 /dev/cu.usbmodem12345678903
[OK] Prerequisite checks passed
```

不足しているものがある場合は、次のように**まとめて**表示され、処理は中断されます。
表示された `Next step` に従って対処し、`start.command` を実行し直してください。

```text
[ERROR] Prerequisite checks failed (1 problem(s))
  1. Cannot reach the Docker daemon
     Next step: Start Docker Desktop and wait for 'Engine running' at the bottom left of its window
```

!!! note "ノート"

    受信機が見つからない場合は、エラーではなく警告（`[!!] No receiver serial port found`）が表示され、処理はそのまま続きます。
    受信機の USB 接続と、アクセサリの接続を許可したかを確認してください。

### Docker コンテナの起動 {#sec-mac-mrtklib-run-container}

初回は `mrtklib-docker-ui` のイメージをダウンロードするため、数分かかる場合があります。
`==> Downloading the image ...` とダウンロードの進捗は、初回のみ表示されます。

```text
==> Starting the mrtklib-docker-ui container
==> Downloading the image (hatognss/mrtklib-docker-ui:0.5.3); this takes a few minutes the first time
0.5.3: Pulling from hatognss/mrtklib-docker-ui
...
==> docker run (hatognss/mrtklib-docker-ui:0.5.3)
```

!!! note "ノート"

    - 測位結果などのデータは、`mrtklib-quickstart` の中に作られる `mrtklib-quickstart-data` フォルダに保存されます。
    - 「ダウンロード」「デスクトップ」「書類」の中にフォルダを置いた場合は、フォルダへのアクセスを許可するか macOS に尋ねられることがあります。許可してください。

### Web ブラウザの起動 {#sec-mac-mrtklib-run-browser}

```text
==> Waiting for the web UI at http://localhost:8080
[OK] Web UI is up at http://localhost:8080
[OK] Opening http://localhost:8080 in Google Chrome
```

実行が完了すると、ターミナルの表示は次のようになります（初回の例）。

![](../assets/img/macos/start-script.png)

Google Chrome が起動し、MRTKLIB Console の画面が表示されます。ターミナルは閉じても構いません。

![](../assets/img/mrtklib-console.png)

!!! warning "注意"

    アドレスは `http://localhost:8080` のまま使用してください。
    別のアドレスや、Safari など Web Serial API に対応していないブラウザでは、受信機を接続する機能（UI 上の名称は `Browser serial`）を利用できません。

以上にて、MRTKLIB と Web UI の起動が完了しました。

## 次のステップ

- [UI の使い方](50-using-ui.md) へ
- 体験が終わったら → [終了処理（macOS）](61-stop-macos.md)
- うまくいかない場合 → [トラブルシューティング](90-troubleshooting.md)
