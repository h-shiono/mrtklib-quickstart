# 起動（Linux）

<!-- Linux: how to run start.sh. The receiver is opened later from the browser.
     Verified on Ubuntu 26.04 with a mosaic-G5 and Google Chrome. -->

## mrtklib-quickstart のダウンロード {#sec-linux-quickstart-download}

端末で次のコマンドを実行し、リポジトリをクローンします。

```bash
sudo apt install git
git clone https://github.com/h-shiono/mrtklib-quickstart.git
cd mrtklib-quickstart
```

!!! note "ノート"

    git を使わない場合は、[https://github.com/h-shiono/mrtklib-quickstart](https://github.com/h-shiono/mrtklib-quickstart) の `<> Code` > `Download ZIP` からダウンロードし、展開したフォルダへ `cd` で移動してください。

## MRTKLIB の起動 {#sec-linux-mrtklib-run}

### 実行前チェック {#sec-linux-mrtklib-run-precheck}

1. **受信機とアンテナを接続**
2. **受信機を USB 接続**

受信機が認識されているかは、次のコマンドで確認できます。

```bash
ls -l /dev/ttyACM*
```

以下のように 2 つ表示されれば、認識できています。番号は環境によって異なります。

```text
crw-rw---- 1 root dialout 166, 0 Dec 29 13:58 /dev/ttyACM0
crw-rw---- 1 root dialout 166, 1 Dec 29 13:58 /dev/ttyACM1
```

### start.sh の実行 {#sec-linux-mrtklib-run-script}

端末で `mrtklib-quickstart` のフォルダに移動し、スクリプトを実行します。ホームフォルダ以外にダウンロードした場合は、`cd` の後をその場所に読み替えてください。`sudo` は付けません。

```bash
cd ~/mrtklib-quickstart
./scripts/linux/start.sh
```

!!! note "ノート"

    スクリプトは次の処理を行います。

    1. **前提条件の確認**: Docker を利用できるか、使用するポートが空いているか、受信機のシリアルポートを開けるかを確認します。
    2. **Docker コンテナの起動**: `mrtklib-docker-ui` を Docker Hub から取得、起動します。
    3. **Web ブラウザの起動**: Google Chrome で MRTKLIB Console を表示します。

    受信機の接続と設定は、このあと Web ブラウザ上で行います（[UI の使い方](50-using-ui.md)）。

### 前提条件の確認 {#sec-linux-mrtklib-run-prereq-check}

`[OK]` が表示されていることを確認します。

```text
==> Starting prerequisite checks
[OK] Docker is running
[OK] Ports 8080, 2101 are free
[OK] Receiver serial port(s): /dev/ttyACM0 /dev/ttyACM1
[OK] Prerequisite checks passed
```

不足しているものがある場合は、次のように**まとめて**表示され、処理は中断されます。
表示された `Next step` に従って対処し、`start.sh` を実行し直してください。

```text
[ERROR] Prerequisite checks failed (1 problem(s))
  1. Cannot reach the Docker daemon
     Next step: Start it with 'sudo systemctl start docker', then check 'systemctl status docker'
```

!!! note "ノート"

    受信機に関する問題は、エラーではなく警告（`[!!]`）として表示され、処理はそのまま続きます。

    - `No receiver serial port found` — 受信機の USB 接続を確認してください。
    - `No permission to open the receiver's serial port(s)` — [ユーザーの権限](22-install-linux.md#sec-linux-groups) を設定し、PC を再起動してください。

### Docker コンテナの起動 {#sec-linux-mrtklib-run-container}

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

    測位結果などのデータは、`mrtklib-quickstart` の中に作られる `mrtklib-quickstart-data` フォルダに保存されます。
    コンテナが作成したファイルは、`start.sh` を実行したユーザーの所有になるので、`sudo` なしで編集や削除ができます。

### Web ブラウザの起動 {#sec-linux-mrtklib-run-browser}

```text
==> Waiting for the web UI at http://localhost:8080
[OK] Web UI is up at http://localhost:8080
[OK] Opening http://localhost:8080 in google-chrome
```

実行が完了すると、端末の表示は次のようになります（初回の例）。

![](../assets/img/linux/start-script.png)

Google Chrome が起動し、MRTKLIB Console の画面が表示されます。端末は閉じても構いません。

![](../assets/img/mrtklib-console.png)

!!! warning "注意"

    アドレスは `http://localhost:8080` のまま使用してください。
    別のアドレスや、Web Serial API に対応していないブラウザでは、受信機を接続する機能（UI 上の名称は `Browser serial`）を利用できません。

以上にて、MRTKLIB と Web UI の起動が完了しました。

## 次のステップ

- [UI の使い方](50-using-ui.md) へ
- 体験が終わったら → [終了処理（Linux）](62-stop-linux.md)
- うまくいかない場合 → [トラブルシューティング](90-troubleshooting.md)
