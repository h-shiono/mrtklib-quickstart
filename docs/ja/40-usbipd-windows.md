# usbipd-win で受信機をコンテナに渡す（Windows）

<!-- The alternative Windows path: attach the receiver to WSL with usbipd-win
     and pass it into the container, so positioning does not depend on a
     browser tab. This was the only path before mrtklib-docker-ui 0.5.0; the
     sections below were moved here from 20-install / 30-run / 60-stop. -->

本ガイドの標準の手順では、Web ブラウザが Web Serial API を使って受信機のポートを開きます（UI 上の名称は `Browser serial`）。
この方法は準備が少なくて済む一方、**MRTKLIB Console のタブを閉じると受信機との接続が切れます**。

本章では、usbipd-win を使って受信機を WSL へアタッチし、コンテナへ直接渡す方法を説明します。
受信機をコンテナ自身が読むため、Web ブラウザを閉じても測位やデータの記録が続きます。

<figure class="md-table-figure" markdown id="tbl-usbipd-compare">
<figcaption>2 つの接続方法の比較</figcaption>

| | 標準（Web Serial API） | usbipd-win |
| --- | --- | --- |
| 向いている用途 | まず試す、短時間の体験 | 長時間の測位、データの記録 |
| タブを閉じたとき | 受信機との接続が切れる | 測位は続く |
| 追加のインストール | 不要 | Ubuntu、usbipd-win |
| 管理者権限 | 不要 | 起動のたびに必要 |
| 受信機の設定 | UI の `Receiver` タブで行う | 起動スクリプトが自動で行う |
| 起動 | `start.bat` | `start-usbipd.bat` |
| Rover の入力 | TCP Client `localhost:9000` | Serial `ttyACM0` |

</figure>

!!! warning "注意"

    本章の手順は mrtklib-docker-ui v0.3.0-alpha で確認したものです。
    起動スクリプトは v0.5.0 を起動するように更新していますが、**v0.5.0 との組み合わせではまだ動作を確認できていません**。

## 追加のインストール {#sec-usbipd-install}

[インストール（Windows）](20-install-windows.md) の手順に加えて、以下が必要です。

### Ubuntu {#sec-usbipd-install-ubuntu}

`usbipd attach --wsl` は、実体のある WSL2 ディストリビューションをアタッチ先として必要とします。
Docker Desktop の内部ディストリビューション（`docker-desktop`）はアタッチ先にならないため、Ubuntu をインストールします。

管理者権限の PowerShell（[PowerShell を管理者権限で起動](20-install-windows.md#sec-win-wsl2-powershell)）で、以下のコマンドを実行します。

```powershell
wsl --install -d Ubuntu
```

インストール後、スタートメニューから `Ubuntu` を起動し、初回セットアップ（UNIX ユーザー名とパスワードの設定）を完了します。

### Docker Desktop のバックエンド設定 {#sec-usbipd-install-backend}

!!! danger "重要"

    usbipd-win で受信機の USB を WSL2 へアタッチし、そのデバイスをコンテナから読み取ります。Docker Desktop が Hyper-V バックエンドで動作していると、コンテナは WSL2 とは別の仮想マシン上で動作するためデバイスを参照できず、`docker run` が失敗します。**この設定は必須です。**

#### WSL2 バックエンドの有効化 {#sec-win-docker-backend-engine}

Docker Desktop を起動し、右上の歯車アイコンから `Settings` を開きます。
`General` を選択し、`Use the WSL 2 based engine` にチェックを入れます。

![](../assets/img/windows/docker-desktop-wsl2-engine.png)

設定を変更した場合は、右下の `Apply & restart` をクリックして Docker Desktop を再起動します。

#### WSL Integration の有効化 {#sec-win-docker-backend-integration}

続いて `Settings` の `Resources` > `WSL Integration` を開きます。
`Enable integration with my default WSL distro` が有効であることを確認し、一覧の `Ubuntu` をオンにします。

![](../assets/img/windows/docker-desktop-wsl-integration.png)

`Apply & restart` をクリックして Docker Desktop を再起動します。

#### 設定の確認 {#sec-usbipd-install-backend-verify}

PowerShell で以下のコマンドを実行します。

```powershell
wsl -l -v
```

以下のように、`Ubuntu` と `docker-desktop` がいずれも `VERSION` `2` で表示されていれば、正しく設定されています。

```powershell
  NAME              STATE           VERSION
* Ubuntu            Running         2
  docker-desktop    Running         2
```

!!! note "ノート"

    `docker-desktop` が表示されない場合、Docker Desktop はまだ Hyper-V バックエンドで動作しています。
    `Use the WSL 2 based engine` の設定を再確認してください。

以上にて、Docker Desktop のインストールおよびバックエンド設定は完了です。

### usbipd-win {#sec-win-usbipd-install}

Windows パッケージ マネージャー (winget) を使用して usbipd-win をインストールします。

```powershell
winget install --interactive --exact dorssel.usbipd-win
```

!!! note "ノート"

    `--interactive` を省略すると、コンピューターが直ちに再起動する可能性があります。

## 起動 {#sec-usbipd-run}

受信機を USB 接続し、Docker Desktop を起動した状態で、`scripts/windows/start-usbipd.bat` をダブルクリックして実行します。

セキュリティの警告は [起動（Windows）](30-run-windows.md#sec-win-mrtklib-run-batch) と同じように「実行」をクリックして進めます。
続いて画面に「このアプリがデバイスに変更を加えることを許可しますか？」と表示されるので、「はい」を選択します。

!!! danger "重要"

    ログインユーザと管理者ユーザが異なる場合、Docker Desktop を管理者権限で起動する必要があります。
    [Docker Desktop を管理者権限で起動する](90-troubleshooting.md#sec-troubleshooting-docker-admin) をご参照ください。

バッチファイルは次の処理を行います。

1. **前提条件の確認**
2. **受信機の設定**: mosaic-G5 に QZS L6 信号受信および、Raw データ出力の設定を行います。
3. **USB のアタッチ**: usbipd を使って Windows から WSL2 へ USB をアタッチします。
4. **Docker コンテナの起動**: アタッチした受信機をコンテナへ渡して起動します。
5. **Web ブラウザの起動**

### 前提条件の確認 {#sec-usbipd-run-prereq-check}

`[OK]` が表示されていることを確認します。

```powershell
==> Starting prerequisite checks
[OK] Administrator privileges
[OK] WSL2 distribution: Ubuntu
[OK] Docker Desktop is running
[OK] Docker Desktop is using the WSL2 backend
[OK] usbipd-win 5.3.0
[OK] mosaic-G5 found at BusId 1-4
[OK] Ports 8080, 2101 are free
[OK] Prerequisite checks passed
```

!!! note "ノート"

    `[OK]` にならなかった項目がある場合は、次のように**不足しているものがまとめて**表示され、処理は中断されます。
    表示された `Next step` に従って対処し、`start-usbipd.bat` を実行し直してください。

    ```powershell
    [ERROR] Prerequisite checks failed (2 problem(s))
      1. Cannot reach the Docker daemon
         Next step: Start Docker Desktop and wait for 'Docker Desktop running'. ...
      2. mosaic-G5 (VID_152A&PID_8231) is not connected
         Next step: Connect the receiver by USB and check Device Manager ...
    ```

### 受信機の設定 {#sec-win-mrtklib-run-receiver}

`[OK]` が表示されていることを確認します。

```powershell
==> Configuring the receiver over COM
[OK] Using receiver COM port COM9
[OK]   setSignalTracking,+QZSL6
[OK]   setSatelliteTracking,all
[OK]   setSBFOutput,Stream1,USB1,Support,sec1
[OK]   setDataInOut,USB1, ,+SBF
[OK]   exeCopyConfigFile,Current,Boot
[OK] Receiver configured and saved to boot configuration
```

### USB のアタッチ {#sec-win-mrtklib-run-usb-attach}

`[OK]` が表示されていることを確認します。

```powershell
==> Attaching the USB device (mosaic-G5) to WSL
[OK] Found mosaic-G5 at BusId 1-4
==> Binding BusId 1-4 (usbipd bind)
usbipd: info: Device with busid '1-4' was already shared.
==> Attaching BusId 1-4 to WSL (usbipd attach --wsl)
usbipd: info: Using WSL distribution 'Ubuntu' to attach; the device will be available in all WSL 2 distributions.
usbipd: info: Detected networking mode 'nat'.
usbipd: info: Using IP address 172.24.80.1 to reach the host.
[OK] mosaic-G5 attached to WSL (BusId 1-4); both COM ports are now available in WSL
```

### Docker コンテナの起動 {#sec-usbipd-run-container}

`[OK]` が表示されていることを確認します。

```powershell
==> Starting the mrtklib-docker-ui container
==> Detecting the SBF serial port in WSL
  /dev/ttyACM0: 4096 bytes, SBF sync '$@' x24
  /dev/ttyACM1: 0 bytes, SBF sync '$@' x0
[OK] SBF stream detected on /dev/ttyACM0
[OK] Passing device: /dev/ttyACM0 -> /dev/ttyACM0 (as seen in the container)
```

!!! note "ノート"

    受信機は2つの仮想 COM ポートを持ち、SBF が出ている方は環境によって `ttyACM0` にも `ttyACM1` にもなります。
    バッチファイルは検出した方のポートだけを、**コンテナ内では必ず `/dev/ttyACM0`** として渡します。
    そのため、後ほど UI で設定するパスは常に `ttyACM0` です。

## UI の設定 {#sec-usbipd-ui}

受信機の設定は起動スクリプトが済ませており、受信機はコンテナに直接渡されています。
そのため、[UI の使い方](50-using-ui.md) の「受信機の接続と設定」は不要です。
`Real-time` で Preset を読み込んだあと、`Rover` に次の値を設定してください。

<figure class="md-table-figure" markdown id="tbl-usbipd-rover">
<figcaption>ローバの設定（usbipd-win）</figcaption>

| 項目 | 設定値 |
| --- | --- |
| Type | Serial |
| Path | `ttyACM0` |
| Format | Septentrio SBF |

</figure>

!!! note "ノート"

    `Path` は常に `ttyACM0` です。受信機のどちらの仮想 COM ポートから SBF が出ていても、起動スクリプトがコンテナ内では `/dev/ttyACM0` として見えるように渡すため、環境によって書き換える必要はありません。
    先頭の `/dev/` は不要です。

## 終了処理 {#sec-usbipd-stop}

`scripts/windows/stop.bat` を実行すると、コンテナの停止に続けて、WSL にアタッチしていた受信機を Windows 側へ戻します。

```powershell
==> Stopping the mrtklib-docker-ui container
[OK] Container 'mrtklib-web-ui' stopped and removed
==> Detaching the USB device (mosaic-G5) from WSL
==> Detaching BusId 1-4 (usbipd detach)
[OK] mosaic-G5 detached from WSL (BusId 1-4); the COM ports return to Windows
```

手動でデタッチだけを行う場合は、`scripts\windows\detach.bat` を実行します。

!!! warning "注意"

    受信機を WSL にアタッチしている間、Windows からは受信機の COM ポートが見えません。
    標準の手順（`start.bat`）に戻るときは、先に `stop.bat` または `detach.bat` を実行してください。

## うまくいかない場合

- [トラブルシューティング](90-troubleshooting.md)
