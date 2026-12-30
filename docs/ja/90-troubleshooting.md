# トラブルシューティング

<!-- Organized by symptom, roughly in the order a user reaches them during setup.
     Where the remedy differs by OS, the order is Windows, macOS, Linux. -->

うまく動かないときは、まず表示されたエラーメッセージ（`[ERROR]` の行と `Next step:` のヒント）を確認してください。以下は症状別の対処です。

## セキュリティ警告で実行できない（Windows） {#sec-troubleshooting-security-warning}

- **「開いているファイル - セキュリティの警告」** — 「実行」をクリックします。
- **「WindowsによってPCが保護されました」（SmartScreen）** — 「詳細情報」をクリックすると「実行」が現れるので、これをクリックします。詳細は[起動（Windows）](30-run-windows.md)をご参照ください。

## 受信機（COM ポート）が見つからない {#sec-troubleshooting-com-not-found}

起動スクリプトが `No receiver COM port found`（Windows）または `No receiver serial port found`（macOS / Linux）と表示する場合や、Web ブラウザのシリアル ポート選択ダイアログに受信機が表示されない場合。

- **受信機が USB 接続されているか** — ケーブルを挿し直し、受信機の `PWR` LED が赤色に点灯していることを確認します。
- **WSL へアタッチしたままになっていないか（Windows）** — usbipd-win で一度 WSL にアタッチすると、Windows からは COM ポートが見えなくなります。`scripts\windows\stop.bat` または `scripts\windows\detach.bat` を実行してから、やり直してください。
- **アクセサリの接続を許可したか（macOS）** — Apple シリコン搭載の MacBook では、接続を許可していない USB 機器は認識されません。受信機を挿し直し、確認が表示されたら許可してください。確認が表示されない場合は、`システム設定` > `プライバシーとセキュリティ` > `アクセサリ` の設定を確認してください（[Apple サポート](https://support.apple.com/ja-jp/102282)）。
- **他のアプリケーションがポートを掴んでいないか** — RxControl などで受信機を開いていると、Web ブラウザからは開けません。閉じてからやり直してください。
- **別のタブやストリームで既に開いていないか** — 1 つのポートを同時に開けるのは 1 か所だけです。

!!! tip "ヒント（Windows）"

    デバイス マネージャーの「ポート (COM と LPT)」に `Septentrio USB Device - CDC Abstract Control Model (ACM)` が 2 つ表示されていれば、Windows は受信機を認識できています。
    Windows 標準のドライバで認識されるため、ドライバのインストールは不要です。

!!! tip "ヒント（macOS）"

    次のコマンドでポートが 2 つ表示されれば、macOS は受信機を認識できています。macOS 標準のドライバで認識されるため、ドライバのインストールは不要です。

    ```bash
    ls /dev/cu.usbmodem*
    ```

!!! tip "ヒント（Linux）"

    次のコマンドで `Septentrio USB Device` が表示されれば、PC は受信機を USB 機器として認識できています。何も表示されない場合は、ケーブルと接続を確認してください。

    ```bash
    lsusb -d 152a:8231
    ```

    続いて `ls -l /dev/ttyACM*` を実行し、ポートが 2 つ表示されることを確認します。

## 受信機のポートを開けない（Linux） {#sec-troubleshooting-linux-serial-permission}

`start.sh` が `No permission to open the receiver's serial port(s)` と表示する場合や、Web ブラウザでポートを選択しても接続に失敗する場合。

受信機のシリアルポート（`/dev/ttyACM*`）を開けるのは、root または `dialout` グループのユーザーだけです。
次のコマンドの結果に `dialout` が含まれているかを確認します。

```bash
id -nG
```

- **`dialout` が含まれていない** — [ユーザーの権限](22-install-linux.md#sec-linux-groups) の設定を行い、PC を再起動してください。グループの変更は、ログインし直すまで反映されません。
- **`dialout` が含まれているのに開けない** — 他のアプリケーションがポートを使用していないかを確認してください。Ubuntu 標準の Firefox（snap 版）を使っている場合は、Google Chrome で試してください（[Web ブラウザ](22-install-linux.md#sec-linux-browser)）。

## Browser serial を選択できない {#sec-troubleshooting-browser-serial-disabled}

`Streams` の Input で `Browser serial` を選択できない（無効になっている）場合。

- **Web Serial API に対応したブラウザで開いているか** — Microsoft Edge、Google Chrome、または 2026年5月以降のバージョンの Firefox を使用してください（Firefox は動作未確認です）。macOS 標準の Safari は対応していません（Web ブラウザ：[Windows](20-install-windows.md#sec-win-browser) / [macOS](21-install-macos.md#sec-mac-browser) / [Linux](22-install-linux.md#sec-linux-browser)）。
- **アドレスが `http://localhost:8080` になっているか** — Web Serial API は `localhost` または `https` のページでのみ動作します。`http://192.168.x.x:8080` のように IP アドレスで開いていると選択できません。

## 受信機からメッセージが届かない {#sec-troubleshooting-no-messages}

ストリームは開始できたが、`Messages` タブに何も表示されない場合。

- **受信機の設定が済んでいるか** — 初めて使う受信機は、SBF を出力するように設定されていません。`Receiver` タブでプリセットを適用してください（[受信機の設定](50-using-ui.md#sec-connect-receiver-config)）。
- **もう一方のポートを試す** — ストリームを停止し、シリアル ポート選択ダイアログでもう一方のポートを選び直します。
- **`Receiver` タブで受信機が認識されているか** — 受信機の機種が表示されない場合は、選択したポートが受信機のものではない可能性があります。

## 測位中に受信機との接続が切れる {#sec-troubleshooting-stream-stops}

- **タブを閉じた、または再読み込みした** — Web ブラウザ経由（Web Serial API）の接続は、MRTKLIB Console のタブが開いている間だけ続きます。`Streams` でストリームを開始し直し、ポートを選び直してください。
- **USB ケーブルが抜けた** — 接続し直してから、ストリームを開始し直します。
- **PC がスリープした** — スリープから復帰したあとは、ストリームを開始し直してください。

Windows でタブを閉じても測位を続けたい場合は、「[usbipd-win で受信機をコンテナに渡す（Windows）](40-usbipd-windows.md)」の方法をご利用ください。

## コンテナが起動しない {#sec-troubleshooting-container-not-starting}

`docker run failed` や `docker command not found`、あるいは起動が進まない場合。

- **Docker Desktop が起動しているか（Windows）** — タスクバーの隠れているインジケーターで 🐳 にカーソルを重ね、`Docker Desktop Running` を確認します。起動していなければ Docker Desktop を起動してから再実行してください。
- **Docker Desktop が起動しているか（macOS）** — Docker Desktop の画面の左下に `Engine running` と表示されていることを確認します。起動していなければ、「アプリケーション」フォルダの `Docker` を起動してから `start.command` を再実行してください。
- **`==> docker run (...)` と表示されたまま先に進まない（Windows）** — まず、Docker Desktop のフォルダ共有の確認（`Docker Desktop - Filesharing`）が他のウィンドウの後ろに表示されていないかを確認し、表示されていれば「Yes」をクリックします（[Docker コンテナの起動](30-run-windows.md#sec-win-mrtklib-run-container)）。確認の画面がないのに進まない場合は、WSL がインストールされていません。WSL がなくても Docker Desktop は `Docker Desktop Running` と表示されますが、コンテナは起動しません。`Ctrl` + `C` で中断し、[WSL のインストール](20-install-windows.md#sec-win-wsl2-install) と再起動を行ってから、[Docker Desktop の動作確認](20-install-windows.md#sec-win-docker-backend) をやり直してください。
- **`Cannot reach the Docker daemon`（Linux）** — Docker が起動していません。`sudo systemctl start docker` を実行してから、`start.sh` を再実行してください。
- **`User '...' is not allowed to use Docker`（Linux）** — ログインユーザーが `docker` グループに入っていないか、変更が反映されていません。[ユーザーの権限](22-install-linux.md#sec-linux-groups) の設定を行い、PC を再起動してください。
- **`docker command not found`** — Docker が未インストールです。インストールのページ（[Windows](20-install-windows.md) / [macOS](21-install-macos.md) / [Linux](22-install-linux.md)）をご参照ください。
- **ポート 8080 / 2101 が使用中** — 既存コンテナや他アプリがこれらのポートを使っていると起動に失敗します。詳しくは [ポートが使用中で起動できない](#sec-troubleshooting-port-in-use) を参照してください。
- **イメージの取得（pull）が遅い / 失敗する** — 初回はイメージのダウンロードに数分かかります。ネットワークを確認し、時間をおいて再実行してください。
- **起動直後に落ちる** — 次のコマンドでログを確認します。

    ```bash
    docker logs mrtklib-web-ui
    ```

- **usbipd-win を使う場合（`start-usbipd.bat`）** — 上記に加えて、次の項目も確認してください。
    - ログインユーザと管理者ユーザが異なる場合 → [Docker Desktop を管理者権限で起動する](#sec-troubleshooting-docker-admin)
    - `... workspace: Access is denied` や `... no such file or directory` と表示される場合 → [Docker Desktop が WSL2 バックエンドで動作していない](#sec-troubleshooting-backend)

## ポートが使用中で起動できない {#sec-troubleshooting-port-in-use}

コンテナは 2 つのポートを使用します。どちらか一方でも埋まっていると `docker run` が失敗し、コンテナは起動しません。

| ポート | 用途 |
| --- | --- |
| `8080` | Web UI（MRTKLIB Console） |
| `2101` | 測位結果の TCP/IP 出力（[付録：測位結果の出力設定](81-appendix-output.md)） |

!!! note "ノート"

    `2101` は TCP/IP 出力を使わない場合でも起動時に確保されます。出力機能を使う予定がなくても、このポートが埋まっていると起動に失敗します。

起動スクリプトは起動前にポートを確認し、使用中の場合は `Port(s) ... already in use` と表示して中断します。
コンテナの起動時に検出された場合は、次のようなエラーが表示されます（Windows の例）。

```
docker: Error response from daemon: Ports are not available: exposing port TCP 0.0.0.0:2101 -> 127.0.0.1:0: listen tcp 0.0.0.0:2101: bind: Only one usage of each socket address ... is normally permitted.
```

### 前回のコンテナが残っている場合 {#sec-troubleshooting-port-stale-container}

最も多い原因です。次のコマンドで削除してから、起動スクリプトを再実行します。

```bash
docker rm -f mrtklib-web-ui
```

### 他のアプリがポートを使用している場合 {#sec-troubleshooting-port-other-app}

次のコマンドで、ポートを使用しているプロセスを調べます。

=== "Windows"

    ```powershell
    netstat -ano | findstr :2101
    ```

    表示された行の右端が PID です。プロセス名は次のコマンドで確認できます。

    ```powershell
    tasklist /FI "PID eq 1234"
    ```

=== "macOS"

    ```bash
    sudo lsof -nP -iTCP:2101 -sTCP:LISTEN
    ```

    `COMMAND` と `PID` の列に、プロセス名と PID が表示されます。
    `com.docke` と表示された場合は、別の Docker コンテナが使用しています。`docker ps` の `PORTS` 列で確認してください。

=== "Linux"

    ```bash
    sudo ss -ltnp 'sport = :2101'
    ```

    `users:(("プロセス名",pid=...))` の部分に、プロセス名と PID が表示されます。
    `docker-proxy` と表示された場合は、別の Docker コンテナが使用しています。`docker ps` の `PORTS` 列で確認してください。

そのアプリを終了できない場合は、[使用するポートを変更する](#sec-troubleshooting-port-change) を参照してください。

### Windows がポートを予約している場合 {#sec-troubleshooting-port-reserved}

`netstat` に何も表示されないのに起動に失敗し、次のようなエラーが出る場合は、Windows（Hyper-V / WinNAT）がポート範囲を予約している可能性があります。

```
bind: An attempt was made to access a socket in a way forbidden by its access permissions.
```

予約されている範囲は次のコマンドで確認できます。管理者権限の PowerShell で実行してください（[PowerShell を管理者権限で起動](20-install-windows.md#sec-win-wsl2-powershell)）。

```powershell
netsh int ipv4 show excludedportrange protocol=tcp
```

表示された範囲に `8080` または `2101` が含まれていた場合、WinNAT を再起動すると予約が解放されることがあります。

```powershell
net stop winnat
net start winnat
```

解放されない場合は、[使用するポートを変更する](#sec-troubleshooting-port-change) を参照してください。

### 使用するポートを変更する {#sec-troubleshooting-port-change}

次のファイルの冒頭にある値を、空いているポート番号に書き換えます。

=== "Windows"

    `scripts\windows\lib\common.ps1`

    ```powershell
    $HostPort      = 8080   # web UI (MRTKLIB Console)
    $OutPort       = 2101   # TCP/IP output of the solution
    ```

=== "macOS"

    `scripts/macos/lib/common.sh`

    ```bash
    HOST_PORT=8080   # web UI (MRTKLIB Console)
    OUT_PORT=2101    # TCP/IP output of the solution
    ```

=== "Linux"

    `scripts/linux/lib/common.sh`

    ```bash
    HOST_PORT=8080   # web UI (MRTKLIB Console)
    OUT_PORT=2101    # TCP/IP output of the solution
    ```

!!! note "ノート"

    この2つの値はこのファイルの1箇所で定義され、前提条件の確認とコンテナ起動の両方から参照されます。他のファイルを書き換える必要はありません。

!!! danger "重要"

    `$OutPort`（macOS / Linux では `OUT_PORT`）を変更した場合は、UI の `Output Streams` で設定する TCP Server のポート番号も同じ値に合わせてください。数字が一致していないと外部から接続できません。

## ブラウザで UI が開かない {#sec-troubleshooting-browser-not-opening}

- **初回はイメージ取得に時間がかかる** — 起動待ちがタイムアウトしても、コンテナは動いている場合があります。少し待ってから手動で [http://localhost:8080](http://localhost:8080) を開いてください。
- **コンテナが動いているか確認** — 次のコマンドで `mrtklib-web-ui` が `Up` かを確認します。無ければ起動スクリプト（`start.bat` / `start.command` / `start.sh`）を再実行します。

    ```bash
    docker ps
    ```

    動作している場合
    ```powershell
    CONTAINER ID   IMAGE                                    COMMAND                   CREATED          STATUS                    PORTS                                         NAMES
    afa58c127340   hatognss/mrtklib-docker-ui:0.5.3   "uvicorn mrtklib_web…"   47 seconds ago   Up 46 seconds (healthy)   127.0.0.1:8080->8000/tcp, 0.0.0.0:2101->2101/tcp   mrtklib-web-ui
    ```

    動作していない場合
    ```powershell
    CONTAINER ID   IMAGE     COMMAND   CREATED   STATUS    PORTS     NAMES
    ```

## 測位が始まらない / FIX しない {#sec-troubleshooting-no-fix}

- **ローバの入力が受信中になっているか** — `Rover` は Type `TCP Client`、Path `localhost:9000`、Format `Septentrio SBF` に設定します（[UI の使い方](50-using-ui.md#sec-run-ppp-configure-rover)）。ポート番号は `Streams` で設定した TCP Server のポート番号と同じ値にします。`Streams` のストリームが動いていることも確認してください。usbipd-win を使う場合は Type `Serial`、Path `ttyACM0` です。
- **アンテナが遮蔽されていないか** — 屋内や上空が遮られる場所では衛星を捕捉できません。空の開けた場所にアンテナを設置してください。
- **初回は航法データの取得に時間がかかる** — 測位が始まるまで数分待ちます。
- **以前の版のプリセットで受信機を設定していないか** — 衛星数が `0` のまま変わらない場合は、受信機に mrtklib-docker-ui 0.5.2 以前のプリセットの設定が残っている可能性があります。この設定では、航法データが届くまで最大 2 時間ほどかかることがあります。[受信機の設定](50-using-ui.md#sec-connect-receiver-config) の手順で、プリセットの適用と `Save to boot` をもう一度行ってください。
- **QZSS L6 が受信できているか** — MADOCA-PPP は QZSS L6 の補正情報が必要です。QZS の可視状況（仰角）を確認してください（[GNSS View](https://app.qzss.go.jp/GNSSView/gnssview.html)）。

## usbipd-win を使う場合 {#sec-troubleshooting-usbipd}

以降の項目は、[usbipd-win で受信機をコンテナに渡す](40-usbipd-windows.md)方法（`start-usbipd.bat`）を使う場合にのみ該当します。

### usbipd-win を winget でインストールできない {#sec-troubleshooting-winget}

`winget install ... dorssel.usbipd-win` の実行時に、以下のようなエラーで先に進めない場合。

```
ソースの検索中に失敗しました: winget
0x8a15000f : ソースに必要なデータがありません
作業ソースの中にパッケージが見つかりませんでした
```

winget のパッケージ ソース（パッケージ一覧のインデックス）が未初期化、または現在のユーザープロファイルに登録されていない場合に発生します。次の順で対処します。

1. ソースをリセットして再取得します。

    ```powershell
    winget source reset --force
    winget source update
    ```

2. 利用規約を自動承諾してインストールを再実行します。

    ```powershell
    winget install --interactive --exact dorssel.usbipd-win --accept-source-agreements --accept-package-agreements
    ```

上記で解消しない場合は、winget を使わず手動でインストールします。[usbipd-win の GitHub Releases](https://github.com/dorssel/usbipd-win/releases/latest) から最新の `usbipd-win_x.x.x.msi` をダウンロードし、ダブルクリックしてインストールしてください。

!!! note "ノート"

    winget を実行したユーザープロファイルに winget ソースが登録されていない場合にも、本エラーが発生します。この場合も、上記の手動インストール（`.msi`）が確実です。

### usbipd attach に失敗する（WSL ディストリビューションがない） {#sec-troubleshooting-usbipd-attach}

`usbipd attach failed` や、次のメッセージが表示される場合。

```
usbipd: error: There is no WSL 2 distribution running; ...
```

`usbipd attach --wsl` には、実体のある WSL2 ディストリビューション（本ガイドでは Ubuntu）が必要です。Docker Desktop の内部ディストリビューション（`docker-desktop`）はアタッチ先として認識されません。

- **Ubuntu をインストールする** — 未導入の場合は、[Ubuntu のインストール](40-usbipd-windows.md#sec-usbipd-install-ubuntu) の手順に従って `wsl --install -d Ubuntu` を実行し、初回セットアップ（ユーザー名・パスワード）を完了します。
- **WSL2 で動作しているか確認する** — 次のコマンドで `Ubuntu` が表示され、`VERSION` が `2` であることを確認します。

    ```powershell
    wsl -l -v
    ```

### 管理者権限のエラー（usbipd bind failed） {#sec-troubleshooting-permission-error}

`usbipd bind failed` や「管理者権限が必要」と表示される場合。

- `start-usbipd.bat` は実行時に管理者権限を求めます。「このアプリがデバイスに変更を加えることを許可しますか？」で**「はい」**を選んでください。誤って「いいえ」を選んだ場合は、もう一度 `start-usbipd.bat` を実行してください。

### SBF ストリームが検出されない {#sec-troubleshooting-sbf-not-detected}

`No SBF stream detected on the receiver's ports`、または検出時に両ポートが `0 bytes` と表示される場合。

- **SBF の出力先が `USB1` になっているか** — `COM1`（物理シリアル）に出力していると USB 側には届きません。通常は `start-usbipd.bat` が自動設定しますが、手動設定で上書きしている場合は[付録：受信機の手動設定](80-appendix-receiver-setup.md)を確認してください。
- **`QZSL6` の Tracking が有効か** — 補正情報（`QZSRawL6D/E`）が出力されているか、同じく付録をご参照ください。
- **`permission denied for user ...` と表示される** — WSL 内のシリアルデバイス（`/dev/ttyACM*`）は root または `dialout` グループのユーザーしか読めず、`dialout` に入っているかどうかは Ubuntu のバージョンやセットアップ方法によって異なります。`start-usbipd.bat` は検出を root 権限（`wsl -u root`）で実行するためこのエラーにはなりませんが、検出スクリプトを手動で実行した場合に表示されることがあります。恒久的に解消するには、Ubuntu のシェルで次を実行します。

    ```bash
    sudo usermod -aG dialout $USER
    ```

    実行後、PowerShell で `wsl --shutdown` を実行してグループ変更を反映してから再試行してください。

!!! note "ノート"

    SBF の `Support` 群は測位できていなくても出力されます。両ポートが `0 bytes` の場合は「衛星が見えない」ではなく「出力先ポートの設定」を疑ってください。

!!! tip "ヒント"

    受信機からデータが WSL まで届いているかは、次のコマンドで直接確認できます（両方の `ttyACM` ポートを順に読みます）。16進の `24 40` は SBF の同期バイト `$@` です。SBF がどちらのポートに出るかは環境によって変わるため、片方だけ確認して判断しないでください。また、コンテナが起動中の場合はコンテナ側が同じポートを読んでいてデータを取り合うため、`docker stop mrtklib-web-ui` で停止してから確認してください。

    ```powershell
    wsl -u root bash -c 'for p in /dev/ttyACM*; do echo $p:; timeout 3 cat $p | head -c 64 | od -An -tx1; done'
    ```

### Docker Desktop が WSL2 バックエンドで動作していない {#sec-troubleshooting-backend}

`docker run` の実行時に、次のいずれかのエラーが表示される場合。

```
docker: Error response from daemon: error gathering device information while adding custom device "/dev/ttyACM0": no such file or directory
```

```
docker: Error response from daemon: ... workspace: Access is denied.
```

Docker Desktop が **Hyper-V バックエンド**で動作していると、コンテナは WSL2 とは別の仮想マシン上で実行されます。このため、WSL（Ubuntu）へアタッチした受信機のデバイスを参照できず（`no such file or directory`）、Windows のフォルダをマウントする際にもアクセスが拒否される（`Access is denied`）ことがあります。

まず、次のコマンドで `docker-desktop` が登録されているかを確認します。

```powershell
wsl -l -v
```

`docker-desktop` が表示されない場合は Hyper-V バックエンドで動作しています。
[Docker Desktop のバックエンド設定](40-usbipd-windows.md#sec-usbipd-install-backend) の手順に従って `Use the WSL 2 based engine` を有効化し、`WSL Integration` で `Ubuntu` をオンにしてから、`start-usbipd.bat` を再実行してください。

!!! note "ノート"

    usbipd によるアタッチ自体が成功しているかは、次のコマンドで確認できます。
    `/dev/ttyACM0` `/dev/ttyACM1` が表示されていれば、WSL 側までは正常に届いています。

    ```powershell
    wsl ls /dev/ttyACM*
    ```

### Docker Desktop を管理者権限で起動する {#sec-troubleshooting-docker-admin}

ログインユーザと管理者ユーザが異なる場合、**Docker Desktop を管理者権限で起動する必要があります。**
すでに Docker Desktop が起動している場合には、先に[以下の手順](#sec-troubleshooting-docker-admin-stop)で Docker Desktop を停止します。

#### Docker Desktop の停止 {#sec-troubleshooting-docker-admin-stop}

タスクバーの `^` から隠れているインジケーターを表示します。
🐳のアイコンにカーソルを重ね、右クリックで `Quit Docker Desktop` をクリックし、終了します。

![](../assets/img/windows/docker-desktop-quit.png)

#### Docker Desktop の起動 {#sec-troubleshooting-docker-admin-start}

Windows のスタートメニューから `Docker Desktop` を検索し、右クリックして「管理者として実行」をクリックします。

![](../assets/img/windows/docker-desktop-run-as-admin.png)

管理者権限で起動し直した場合、Docker Desktop の設定はユーザごとに保存されるため、**[Docker Desktop のバックエンド設定](40-usbipd-windows.md#sec-usbipd-install-backend)** をあらためて確認してください。
