# CUI で動かす

<!-- Running MADOCA-PPP with the mrtk command, without Docker or the web UI.
     One shared page, not one per OS: only getting the binary and the port name
     differ. A way in, not a reference; details live in the MRTKLIB docs.
     Verified with MRTKLIB v0.7.21 and a mosaic-G5 over USB, up to PPP, the
     solution file and shutdown, on macOS 27.3 (Apple silicon) and on a Linux PC
     with the release archive, and in Ubuntu on WSL2 (Windows 11) with usbipd-win.
     NMEA output and restart: macOS only. -->

本章では、Docker や Web UI を使わず、MRTKLIB のコマンド `mrtk` で MADOCA-PPP のリアルタイム測位を行います。

次のような場合に向いています。

- 測位を自分のスクリプトやプログラムから動かしたい
- 小型の Linux 機（64-bit の Raspberry Pi など）で測位したい
- Web ブラウザのタブを開いたままにせず、測位を続けたい

はじめて MADOCA-PPP を試す方には、画面で状態を確認できる [Web UI](50-using-ui.md) をおすすめします。

!!! note "対応する OS"

    手順のほとんどは、Windows / macOS / Linux で共通です。異なる部分は、タブで切り替えて表示します。

    Windows 用の `mrtk` は配布されていないため、Windows では WSL2 の Ubuntu 上で Linux 版を使い、受信機を usbipd-win で Ubuntu へ渡します。

## 受信機の設定 {#sec-cui-receiver}

受信機には、観測量と補正情報を SBF で出力する設定が必要です。
一度 Web UI で設定して保存しておけば、CUI でもそのまま使用できます。

まだ設定していない場合は、「[受信機の設定](50-using-ui.md#sec-connect-receiver-config)」の手順でプリセット `MADOCA-PPP (QZSS L6E)` を適用し、`Save to boot` で保存してください。

!!! warning "注意"

    受信機のポートを使用できるアプリケーションは、同時に 1 つだけです。
    CUI で測位する前に、MRTKLIB Console のストリームを停止し、そのタブを閉じてください。

    CUI での測位中に、同じポートを Web ブラウザで開くと、エラーが表示されないまま測位が止まることがあります（macOS で確認）。

## mrtk の準備 {#sec-cui-install}

ターミナルで、次のコマンドを実行します。
本章では MRTKLIB v0.7.21 を使用します。

=== "Windows"

    先に、[Ubuntu](40-usbipd-windows.md#sec-usbipd-install-ubuntu) と [usbipd-win](40-usbipd-windows.md#sec-win-usbipd-install) をインストールします。

    スタートメニューから `Ubuntu` を起動し、ビルド済みのファイルをダウンロードして展開します。

    ```bash
    cd ~
    VER=v0.7.21
    ARCH=$(uname -m)
    curl -LO https://github.com/h-shiono/MRTKLIB/releases/download/$VER/mrtk-$VER-linux-$ARCH.tar.gz
    tar xzf mrtk-$VER-linux-$ARCH.tar.gz
    cd mrtk-$VER-linux-$ARCH
    ```

    本章のコマンドは、`PowerShell` と書かれているものを除き、この Ubuntu の画面で実行します。

=== "macOS"

    ソースコードからビルドします。コマンドラインデベロッパツールと [CMake](https://cmake.org/download/)（Homebrew では `brew install cmake`）が必要です。

    ```bash
    git clone --depth 1 --branch v0.7.21 https://github.com/h-shiono/MRTKLIB.git
    cd MRTKLIB
    cmake --preset default
    cmake --build build --target mrtk
    cp build/mrtk .
    ```

=== "Linux"

    ビルド済みのファイルをダウンロードして展開します。

    ```bash
    VER=v0.7.21
    ARCH=$(uname -m)
    curl -LO https://github.com/h-shiono/MRTKLIB/releases/download/$VER/mrtk-$VER-linux-$ARCH.tar.gz
    tar xzf mrtk-$VER-linux-$ARCH.tar.gz
    cd mrtk-$VER-linux-$ARCH
    ```

    `uname -m` が `x86_64` または `aarch64` と表示される環境で使用できます。

以降のコマンドは、このフォルダで実行します。
次のコマンドでバージョンが表示されれば、準備は完了です。

```bash
./mrtk --version
```

```text
mrtk (MRTKLIB ver.0.7.21 git v0.7.21)
```

## 設定ファイルの準備 {#sec-cui-config}

MRTKLIB に含まれている、MADOCA-PPP + 広域電離圏補正用の設定ファイルをコピーします。

```bash
cp conf/madocalib/rtkrcv_madoca_pppar_iono.toml madoca.toml
```

!!! note "ノート"

    日本国内では、広域電離圏補正をまだ受信できません（[MADOCA-PPP の概要](10-concepts.md#fig-madoca-ppp-iono-service-area)）。
    その場合も、同じ設定ファイルのまま、広域電離圏補正を使わない MADOCA-PPP として測位できます。

受信機のポート名を確認します。

=== "Windows"

    ポートを開くには、Ubuntu のユーザーが `dialout` グループに入っている必要があります。
    Ubuntu の画面で `id -nG` と入力し、`dialout` が含まれていない場合は、次のコマンドで追加します。
    その後、PowerShell で `wsl --shutdown` を実行して Ubuntu を起動し直し、`cd` で `mrtk` のフォルダに戻ってください。

    ```bash
    sudo usermod -aG dialout $USER
    ```

    Ubuntu の画面を開いたまま、管理者権限の PowerShell（[起動方法](20-install-windows.md#sec-win-wsl2-powershell)）で、受信機を Ubuntu へ渡します。
    `<BUSID>` は、`usbipd list` で `152a:8231` と表示された行の番号（例: `1-4`）に置き換えます。

    ```powershell
    usbipd list
    usbipd bind --busid <BUSID>
    usbipd attach --wsl --busid <BUSID>
    ```

    `usbipd bind` が必要なのは初回だけです。受信機をつなぎ直したときや、Ubuntu を終了したときは、`usbipd attach` をもう一度実行してください。

    Ubuntu の画面に戻り、ポート名を確認します。

    ```bash
    ls /dev/ttyACM*
    ```

=== "macOS"

    ```bash
    ls /dev/cu.usbmodem*
    ```

=== "Linux"

    ```bash
    ls /dev/ttyACM*
    ```

    ポートを開くには、ユーザーが `dialout` グループに入っている必要があります。
    `id -nG` の表示に `dialout` が含まれていない場合は、次のコマンドで追加し、PC を再起動してから、`cd` で `mrtk` のフォルダに戻ってください。

    ```bash
    sudo usermod -aG dialout $USER
    ```

2 つ表示されるうちの 1 つを使用します。
`madoca.toml` をテキストエディタで開き、`[streams.input.rover]` の `path` を、`/dev/` を除いたポート名に書き換えます。`:115200` 以降は変更しません。

=== "Windows"

    ```toml
    [streams.input.rover]
    type = "serial"
    path = "ttyACM0:115200:8:n:1:off"
    format = "sbf"
    ```

=== "macOS"

    ```toml
    [streams.input.rover]
    type = "serial"
    path = "cu.usbmodem12345678901:115200:8:n:1:off"
    format = "sbf"
    ```

=== "Linux"

    ```toml
    [streams.input.rover]
    type = "serial"
    path = "ttyACM0:115200:8:n:1:off"
    format = "sbf"
    ```

続けて、`[streams.output.stream1]` の `path` を次のように書き換えます。測位結果が、実行を開始した日時の付いたファイルに保存されます。

```toml
[streams.output.stream1]
type = "file"
path = "madoca_%Y%m%d_%h%M%S.pos"
format = "llh"
```

!!! note "ノート"

    - 元の設定のままでは、実行するたびに同じファイルへ**上書き**されます。
    - ファイル名の日時は GPS 時刻です。日本時間より約 9 時間遅れています。

## 測位の実行 {#sec-cui-run}

```bash
./mrtk run -s -o madoca.toml
```

`-s` は、起動と同時に測位を始める指定です。以下のように `rtkrcv>` が表示され、コマンドを入力できる状態になります。

```text
no navigation data: rtkrcv.nav
Error: vt is NULL

** rtkrcv(MRTKLIB ver.0.7.21 git v0.7.21) console (h:help) **
rtkrcv>
```

!!! note "ノート"

    最初の 2 行は、そのまま進めて問題ありません。
    `no navigation data` は、前回の実行で保存した航法データがない場合に表示されます。

!!! warning "注意"

    PC がスリープすると、測位が止まります。
    macOS では、次のように実行すると、測位中の自動スリープを防げます。ノート PC のふたは開けたままにしてください。

    ```bash
    caffeinate -i ./mrtk run -s -o madoca.toml
    ```

### 受信の確認 {#sec-cui-run-stream}

`stream` と入力し、`Enter` キーを押します。

```text
rtkrcv> stream
Stream       Type     Fmt   S    In-byte  In-bps   Out-byte Out-bps Path                     Message
input1       serial   sbf   C     170452   63619          0       0 cu.usbmodem12345678901:1 /dev/cu.usbmodem12345678901
```

`input1` の `In-byte` が増え、`In-bps` が `0` でなければ、受信機のデータを受信できています。

`0` のままの場合は、`shutdown` で終了し、`madoca.toml` のポート名をもう一方に書き換えてください。
Web UI で設定した受信機は、**設定したときに接続していたポート**だけに出力します。

### 測位の状態の確認 {#sec-cui-run-status}

`status` と入力すると、測位の状態が表示されます。主な項目は次のとおりです。

| 項目 | 内容 |
| --- | --- |
| `solution status` | 解の種類。`PPP` は収束の途中を含む Float 解、`fix` はアンビギュイティが決まった解 |
| `# of satellites rover` | 受信している衛星の数 |
| `# of valid satellites` | 測位に使っている衛星の数 |
| `pos xyz float std (m) rover` | 推定した位置の標準偏差。収束するにつれて小さくなる |

`status 1` のように秒数を付けると、その間隔で表示を更新します。`Ctrl` + `C` で更新を止めます。

!!! warning "注意"

    測位を始めてしばらくは、`fix` と表示されていても、位置が数メートルずれていることがあります。
    位置の動きが落ち着くまで待ってから、結果を利用してください。

## 測位結果 {#sec-cui-output}

測位結果は、`madoca_20261229_080612.pos` のような名前のテキストファイルに、1 秒ごとに 1 行ずつ保存されます。

```text
%  GPST                  latitude(deg) longitude(deg)  height(m)   Q  ns   sdn(m)   sde(m)   sdu(m) ...
2026/12/29 08:09:15.000   35.xxxxxxxxx  139.xxxxxxxxx    xx.xxxx   6  14   0.3389   0.3510   0.6274 ...
```

| 列 | 内容 |
| --- | --- |
| `Q` | 解の種類。`1` は FIX、`6` は PPP |
| `ns` | 測位に使った衛星の数 |
| `sdn` / `sde` / `sdu` | 南北・東西・上下方向の標準偏差 |

!!! tip "他のアプリケーションへ出力する"

    `[streams.output.stream2]` を次のように書き換えると、測位結果を TCP/IP で NMEA として出力できます。

    ```toml
    [streams.output.stream2]
    type = "tcpsvr"
    path = ":2101"
    format = "nmea"
    ```

    接続の確認方法は「[付録：測位結果の出力](81-appendix-output.md#sec-output-tcpsvr-verify)」を参照してください。

!!! warning "注意"

    この出力に認証機能はなく、**同じ LAN 上の他の端末からも接続できます**。
    共用の Wi-Fi など、信頼できないネットワークでは使用しないか、PC のファイアウォールで `2101` への接続を制限してください。
    付録にある、起動スクリプトの公開範囲を変更する方法は Docker 用です。CUI で動かす `mrtk` には効果がありません。

## 終了 {#sec-cui-stop}

`shutdown` と入力し、`Enter` キーを押します。`Ctrl` + `C` では終了しません。

```text
rtkrcv> shutdown
rtk server shutdown ...
```

!!! note "Windows の場合"

    Ubuntu へ渡している間、Windows の Web ブラウザからは受信機を使用できません。
    Web UI を使う前に、PowerShell で次のコマンドを実行し、受信機を Windows へ戻してください。

    ```powershell
    usbipd detach --busid <BUSID>
    ```

以上で、CUI での測位は完了です。

## さらに詳しく {#sec-cui-more}

- [Quick Start: MADOCA-PPP](https://h-shiono.github.io/MRTKLIB/guide/quickstart-madoca-ppp/) — 後処理の手順と、設定の意味
- [CLI Reference](https://h-shiono.github.io/MRTKLIB/guide/cli/) — `mrtk` のすべてのコマンド
- [Configuration (TOML)](https://h-shiono.github.io/MRTKLIB/guide/configuration/) — 設定ファイルの書き方
- [Installation](https://h-shiono.github.io/MRTKLIB/getting-started/install/) — 動作環境とビルドの詳細

いずれも MRTKLIB のドキュメント（英語）です。
