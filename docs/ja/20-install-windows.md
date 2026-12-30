# インストール（Windows）

<!-- Installing the prerequisites on Windows: WSL (no distribution), then Docker
     Desktop from the Microsoft Store. Verified on a freshly reset PC: without
     WSL the Store install completes and shows "Docker Desktop Running", but no
     container ever starts (docker run hangs), so WSL comes first and the check
     at the end runs a container. The docker.com installer is kept at the end of
     the page. Ubuntu, usbipd-win and RxTools belong to 40-usbipd-windows /
     80-appendix. -->

本ガイドの手順に必要なのは、**WSL** と **Docker Desktop** の 2 つです。
受信機のドライバや Septentrio のツールをインストールする必要はありません。

## WSL {#sec-win-wsl2}

Docker Desktop が利用する Windows Subsystem for Linux (WSL) を、先にインストールします。

### PowerShell を管理者権限で起動 {#sec-win-wsl2-powershell}

Windows のスタートメニューから `Windows PowerShell` を検索し、「管理者として実行」をクリックします。

![](../assets/img/windows/powershell-run-as-admin.png)

画面に「このアプリがデバイスに変更を加えることを許可しますか？」と表示されるので、「はい」を選択します。

### WSL のインストール {#sec-win-wsl2-install}

以下のコマンドを入力して、WSL をインストールします。

```powershell
wsl --install --no-distribution
```

インストールが完了したら、コンピューターを再起動します。

!!! note "ノート"

    `--no-distribution` は WSL 本体だけをインストールし、Linux ディストリビューションをインストールしないオプションです。

    「[usbipd-win で受信機をコンテナに渡す（Windows）](40-usbipd-windows.md)」の方法で受信機との接続を行う場合、Linux ディストリビューション（Ubuntu）のインストールが必要になります。

!!! warning "注意"

    WSL をインストールしていなくても、Docker Desktop のインストールと起動はできてしまいます。
    しかし、その状態ではコンテナが起動せず、`start.bat` が途中で止まったままになります。必ず先に WSL をインストールしてください。

以上で WSL のインストールは完了です。

## Docker Desktop {#sec-win-docker-desktop}

Docker Desktop を Microsoft Store からインストールします。

### Docker Desktop のインストール {#sec-win-docker-desktop-download}

Microsoft Store を開いて `Docker Desktop` を検索し、「インストール」をクリックします。

![](../assets/img/windows/docker-desktop-msstore.png)

インストール中に選択する項目はありません。

!!! note "ノート"

    Microsoft Store を利用できない場合は、「[（参考）公式サイトのインストーラを使う場合](#sec-win-docker-desktop-official)」の手順でインストールしてください。

### Docker Desktop の初回起動 {#sec-win-docker-desktop-first-run}

インストールが完了したら、Microsoft Store の「開く」をクリックして Docker Desktop を起動します。
2 回目以降は、スタートメニューから起動できます。

`Welcome to Docker` 画面が表示され、サインインするかどうかを確認されます。
本ガイドの手順ではサインインは不要なので、`Skip` をクリックします。

![](../assets/img/windows/docker-desktop-welcome.png)

### Docker Desktop の動作確認 {#sec-win-docker-backend}

タスクバーの `^` から隠れているインジケーターを表示し、🐳 のアイコンにカーソルを重ねます。
`Docker Desktop Running` と表示されれば、Docker Desktop は起動しています。

続いて、コンテナを実際に起動できることを確認します。
スタートメニューから `Windows PowerShell` を起動し（管理者権限は不要です）、以下のコマンドを入力します。

```powershell
docker run --rm hello-world
```

以下のように `Hello from Docker!` と表示され、入力待ちの状態に戻れば、Docker Desktop は正常に動作しています。

```text
Hello from Docker!
This message shows that your installation appears to be working correctly.
...
```

!!! warning "注意"

    `Status: Downloaded newer image for hello-world:latest` と表示されたまま先に進まない場合は、WSL がインストールされていません。
    `Ctrl` + `C` で中断し、[WSL のインストール](#sec-win-wsl2-install) と再起動を行ってから、もう一度確認してください。

以上にて、Docker Desktop のインストールは完了です。

## Web ブラウザ {#sec-win-browser}

本ガイドでは、Web ブラウザが受信機の USB シリアルポートを開きます（Web Serial API）。
Web Serial API に対応した Web ブラウザを使用してください。

- **Microsoft Edge** — Windows に標準でインストールされているため、追加のインストールは不要です。本ガイドの手順は Microsoft Edge で確認しています。
- **Google Chrome**
- **Firefox** — 2026年5月以降のバージョンで Web Serial API に対応しています。本ガイドの手順では動作を確認していません。

!!! note "ノート"

    起動スクリプト（`start.bat`）は、MRTKLIB Console を Microsoft Edge で開きます。
    他のブラウザを使う場合は、そのブラウザで `http://localhost:8080` を開いてください。

## （参考）公式サイトのインストーラを使う場合 {#sec-win-docker-desktop-official}

Microsoft Store を利用できない場合は、Docker 公式サイトのインストーラでもインストールできます。
この場合も、先に [WSL](#sec-win-wsl2) をインストールしておきます。

### インストーラのダウンロードと実行 {#sec-win-docker-desktop-install}

[Docker 公式サイト](https://www.docker.com/products/docker-desktop/) から `Docker Desktop for Windows - AMD64` をダウンロードします。

![](../assets/img/windows/docker-desktop-download.png)

ダウンロードした `Docker Desktop Installer` を実行します。

![](../assets/img/windows/docker-desktop-install.png)

必要に応じて、 `All-users installation` か `Per-user installation` を選択します。
コンテナを動かす仕組み（バックエンド）は、画像では `Docker VMM` を選択しています。
「[usbipd-win で受信機をコンテナに渡す（Windows）](40-usbipd-windows.md)」の方法を使う場合は、`WSL 2` を選択してください。この設定は、インストール後に Docker Desktop の `Settings` > `General` で変更できます。
Desktop にショートカットを作成する場合は `Add shortcut to desktop` にチェックを入れます。

`Per-user installation` は管理者権限なしでインストールできます。
`All-users installation` を選択した場合は管理者権限を要求され、画面に「このアプリがデバイスに変更を加えることを許可しますか？」と表示されるので、「はい」を選択します。

!!! note "ノート"

    本ガイドでは `Per-user installation` で確認しています。

    インストーラが「WSL を先にインストールしてください」という旨のメッセージを表示して先に進めない場合は、[WSL のインストール](#sec-win-wsl2-install) と再起動が済んでいるかを確認してください。

<!-- TODO: インストール完了時のSSは撮り直していないので要確認 -->

インストールが完了すると、以下の画面が表示されるので、`Close and restart` をクリックして PC を再起動します。

![](../assets/img/windows/docker-desktop-install-complete.png)

再起動後に Docker Desktop を起動すると、サービス利用規約の同意を求められます。内容を確認して「Accept」をクリックします。

![](../assets/img/windows/docker-desktop-service-agreement.png)

以降は「[Docker Desktop の初回起動](#sec-win-docker-desktop-first-run)」と同じです。[Docker Desktop の動作確認](#sec-win-docker-backend) も忘れずに行ってください。

## 次のステップ

- [起動（Windows）](30-run-windows.md) へ
- うまくいかない場合 → [トラブルシューティング](90-troubleshooting.md)
