# インストール（Windows）

<!-- Installing the prerequisites on Windows: WSL (no distribution) and Docker
     Desktop. Nothing else is needed on the default (Browser serial) path;
     Ubuntu, usbipd-win and RxTools belong to 40-usbipd-windows / 80-appendix. -->

本ガイドの手順に必要なのは、**WSL** と **Docker Desktop** の 2 つです。
受信機のドライバや Septentrio のツールをインストールする必要はありません。

## WSL {#sec-win-wsl2}

Docker Desktop が利用する Windows Subsystem for Linux (WSL) を、先にインストールします。

### PowerShell を管理者権限で起動 {#sec-win-wsl2-powershell}

Windows のスタートメニューから `PowerShell` を検索し、右クリックして「管理者として実行」をクリックします。

![](../assets/img/windows/power-shell-run-as-admin.png)

画面に「このアプリがデバイスに変更を加えることを許可しますか？」と表示されるので、「はい」を選択します。

### WSL のインストール {#sec-win-wsl2-install}

以下のコマンドを入力して、WSL をインストールします。

```powershell
wsl --install --no-distribution
```

インストールが完了したら、コンピューターを再起動します。

!!! note "ノート"

    `--no-distribution` は、WSL 本体だけをインストールし、Ubuntu などの Linux ディストリビューションをインストールしないオプションです。
    Docker Desktop は専用のディストリビューション（`docker-desktop`）を自分で用意するため、本ガイドの手順ではこれで足ります。

    Ubuntu が必要になるのは、「[usbipd-win で受信機をコンテナに渡す（Windows）](40-usbipd-windows.md)」の方法を使う場合だけです。

以上にて、WSL のインストールは完了です。

## Docker Desktop {#sec-win-docker-desktop}

Docker Desktop をインストールします。

### Docker Desktop のダウンロード {#sec-win-docker-desktop-download}

[https://www.docker.com/products/docker-desktop/](https://www.docker.com/products/docker-desktop/) より、`Docker Desktop for Windows - AMD64` をダウンロードします。

![](../assets/img/docker-desktop-download.png)

### Docker Desktop のインストール {#sec-win-docker-desktop-install}

ダウンロードした `Docker Desktop Installer` を実行します。

![](../assets/img/windows/install-docker-desktop.png)

必要に応じて、 `All-users installation` か `Per-user installation` を選択します。
Desktop にショートカットを作成する場合は `Add shortcut to desktop` にチェックを入れます。

`Per-user installation` は管理者権限なしでインストールできます。
`All-users installation` を選択した場合は管理者権限を要求され、画面に「このアプリがデバイスに変更を加えることを許可しますか？」と表示されるので、「はい」を選択します。

!!! note "ノート"

    本ガイドの手順は `Per-user installation` で確認しています。

    インストーラが「WSL を先にインストールしてください」という旨のメッセージを表示して先に進めない場合は、[WSL のインストール](#sec-win-wsl2-install) と再起動が済んでいるかを確認してください。

インストールが完了すると、以下の画面が表示されるので、`Close and restart` をクリックして PC を再起動します。

![](../assets/img/windows/install-docker-desktop-complete.png)

### Docker Desktop の初回起動 {#sec-win-docker-desktop-first-run}

再起動後、Docker Desktop を起動します。

初回起動時にサービス利用規約の同意を求められるので、内容を確認して「Accept」をクリックします。

![](../assets/img/windows/docker-subscription-service-agreement.png)

Docker Desktop が起動すると、`Welcome to Docker` 画面が表示されます。
今回は `Skip` をクリックし、スキップします。

![](../assets/img/windows/welcome-to-docker.png)

### Docker Desktop の動作確認 {#sec-win-docker-backend}

PowerShell で以下のコマンドを実行します。

```powershell
wsl -l -v
```

#### 設定の確認 {#sec-win-docker-backend-verify}

以下のように、`docker-desktop` が `VERSION` `2` で表示されていれば、正しくインストールされています。

```powershell
  NAME              STATE           VERSION
* docker-desktop    Running         2
```

!!! note "ノート"

    `docker-desktop` が表示されない場合は、Docker Desktop が起動しているかを確認してください。
    起動していても表示されない場合は、Docker Desktop の `Settings` > `General` で `Use the WSL 2 based engine` にチェックが入っているかを確認します。

以上にて、Docker Desktop のインストールは完了です。

## Web ブラウザ {#sec-win-browser}

本ガイドでは、Web ブラウザが受信機の USB シリアルポートを開きます（Web Serial）。
この機能に対応している **Microsoft Edge** または **Google Chrome** を使用してください。

Microsoft Edge は Windows に標準でインストールされているため、追加のインストールは不要です。

!!! warning "注意"

    Firefox は Web Serial に対応していないため、受信機を接続できません。

## 次のステップ

- [起動（Windows）](30-run-windows.md) へ
- うまくいかない場合 → [トラブルシューティング](90-troubleshooting.md)
