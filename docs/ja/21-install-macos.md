# インストール（macOS）

<!-- Installing Docker Desktop on macOS. The steps after the download follow
     https://docs.docker.com/desktop/setup/install/mac-install/ and were done
     with Docker Desktop 4.103.0 on macOS 27.3 (Apple silicon). Up to 4.88 the
     installer also asked for "recommended settings" and a password. -->

必要な準備は、**Docker Desktop** のインストールと、**Web ブラウザ**（Google Chrome）の用意の 2 つです。
受信機のドライバや Septentrio のツールをインストールする必要はありません。

## Docker Desktop {#sec-mac-docker-desktop}

### Docker Desktop のダウンロード {#sec-mac-docker-desktop-download}

[Install Docker Desktop on Mac](https://docs.docker.com/desktop/setup/install/mac-install/) から、`Docker Desktop for Mac with Apple silicon` または `Docker Desktop for Mac with Intel chip` をクリックしてインストーラをダウンロードします。

![](../assets/img/macos/docker-desktop-download.png)

!!! note "ノート"

    - どちらを選ぶかは、アップルメニュー > `このMacについて` で確認できます。「チップ」に `Apple M` で始まる名前が表示されていれば Apple silicon、「プロセッサ」に `Intel` と表示されていれば Intel chip です。
    - Docker Desktop が対応しているのは、最新の macOS と、その 2 つ前までのメジャーバージョンです。

### Docker Desktop のインストール {#sec-mac-docker-desktop-install}

ダウンロードした `Docker.dmg` を開き、画面の説明に従って Docker アイコンを Applications フォルダにドラッグ&ドロップします。

![](../assets/img/macos/docker-desktop-install.png)

コピーが完了したら上記画面を閉じ、デスクトップに出ている `Docker.dmg` を `右クリック > "Docker" を取り出す` で取り出します。

### Docker Desktop の初回起動 {#sec-mac-docker-desktop-first-run}

「アプリケーション」フォルダの `Docker` をダブルクリックして起動します。
インターネットからダウンロードしたアプリケーションであることを知らせる画面が表示されるので、「開く」をクリックします。

![](../assets/img/macos/docker-desktop-check.png)

利用規約（Docker Subscription Service Agreement）が表示されます。内容を確認し、「Accept」をクリックします。

![](../assets/img/macos/docker-desktop-service-agreement.png)

!!! note "ノート"

    従業員 250 人超、または年間売上 1,000 万ドル超の企業での商用利用には、有償のサブスクリプションが必要です。

サインインの画面が表示されます。本ガイドの手順にサインインは必要ないので、右上の「Skip」をクリックします。

![](../assets/img/macos/docker-desktop-welcome.png)

Docker Desktop の画面の左下に `Engine running` と表示されれば、起動は完了です。


## Docker の動作確認 {#sec-mac-docker-verify}

コンテナを実際に起動できることを確認します。
「ターミナル」（「アプリケーション」>「ユーティリティ」）を開き、次のコマンドを実行します。

```bash
docker run --rm hello-world
```

以下のように `Hello from Docker!` と表示されれば、Docker は正常に動作しています。

```text
Hello from Docker!
This message shows that your installation appears to be working correctly.
...
```

!!! note "ノート"

    - `command not found: docker` と表示される場合は、ターミナルのウインドウを開き直してください。Docker Desktop のインストール前から開いていたウインドウでは、`docker` コマンドが見つかりません。
    - `Cannot connect to the Docker daemon` と表示される場合は、Docker Desktop を起動し、`Engine running` と表示されるまで待ってください。

## Web ブラウザ {#sec-mac-browser}

本ガイドでは、Web ブラウザが受信機の USB シリアルポートを開きます（Web Serial API）。
macOS 標準の **Safari は Web Serial API に対応していない**ため、受信機を接続できません。

[Google Chrome の公式サイト](https://www.google.com/chrome/) からダウンロードし、インストールしてください。

!!! note "ノート"

    Docker Desktop for Mac は、USB 機器をコンテナに渡す機能を備えていません。
    そのため macOS では、コンテナではなく Web ブラウザが受信機と通信します。
    受信機は macOS 標準のドライバで認識されるため、ドライバのインストールは不要です。

## 次のステップ

- [起動（macOS）](31-run-macos.md) へ
- うまくいかない場合 → [トラブルシューティング](90-troubleshooting.md)
