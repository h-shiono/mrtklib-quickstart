# UI の使い方

<!-- Connecting the receiver through the browser, configuring it, and running
     real-time PPP (the educational core). Written for the default path;
     40-usbipd-windows lists what differs when the receiver is passed into
     the container. -->

## 処理の流れ {#sec-flow}

本章では、Web ブラウザから受信機を接続・設定し、Real-time PPP 測位を実行します。
流れは次のとおりです。

```mermaid
flowchart LR
  rcv(mosaic-G5) -- "USB (SBF)" --> browser["Web ブラウザ<br/>(Web Serial API)"]
  browser --> streams["Streams<br/>TCP Server :9000"]
  streams --> rt["Real-time<br/>Rover: TCP Client"]
```

1. `Streams` で、Web ブラウザが開いた受信機のポートからデータを受け取り、TCP で配信します。
2. `Real-time` で、そのデータをローバの入力として PPP 測位を行います。

!!! danger "重要"

    受信機との接続は、**MRTKLIB Console を開いているタブが開いている間だけ**続きます。
    タブを閉じたり再読み込みしたりすると、受信機との接続が切れ、測位も止まります。
    測位中は、タブを開いたままにしてください。

    Windows でタブを閉じても測位を続けたい場合は、「[usbipd-win で受信機をコンテナに渡す（Windows）](40-usbipd-windows.md)」の方法をご利用ください。

## 受信機の接続と設定 {#sec-connect-receiver}

### ストリームの作成 {#sec-connect-receiver-stream}

画面上部から `Streams` を開き、`Stream 1` に、次の値を設定します。

<figure class="md-table-figure" markdown id="tbl-setup-stream">
<figcaption>`Stream 1`の設定</figcaption>

| 項目 | 設定値 |
| --- | --- |
| Input の Type | Browser serial |
| Input のボーレート | `115200` |
| Outputs の Type | TCP Server |
| Outputs の Path | `:9000` |

</figure>

![](../assets/img/mrtklib-streams.png)

!!! note "ノート"

    `Browser serial` を選択できない場合は、[Browser serial を選択できない](90-troubleshooting.md#sec-troubleshooting-browser-serial-disabled) を参照してください。

### 受信機のポートの選択 {#sec-connect-receiver-port}

`Start All` をクリックして、ストリームを開始します。
Web ブラウザが、シリアル ポートを選択するダイアログを表示します。

一覧から `Septentrio USB Device` と書かれたポートを選択し、「**接続**」をクリックします。

=== "Windows"

    ![](../assets/img/mrtklib-streams-web-serial-api.png)

=== "macOS"

    ![](../assets/img/macos/chrome-serial-port.png)

    `cu.Bluetooth-Incoming-Port` や `cu.debug-console`、Bluetooth 機器の名前などは、受信機ではないので選択しないでください。

=== "Linux"

    ![](../assets/img/linux/chrome-serial-port.png)

    `ttyS0` などは PC 本体のシリアルポートです。受信機ではないので、選択しないでください。

!!! note "ノート"

    受信機は 2 つのポートとして表示されます（例: Windows では `COM4` と `COM5`、macOS では `cu.usbmodem` で始まる 2 つ、Linux では `ttyACM0` と `ttyACM1`）。
    次の手順で行う受信機の設定は、**接続したポートへ SBF を出力するように**行われるため、どちらを選んでも構いません。

    本ガイドの確認は、片方のポートで行っています。
    うまくいかない場合は、ストリームを停止してもう一方のポートを選び直してください。

### 受信機の設定 {#sec-connect-receiver-config}

ストリームを動かしたまま、`Receiver` タブを開きます。
受信機の機種（`mosaic-G5`）と現在の設定が読み込まれ、接続しているポート名（`USB1` または `USB2`）が表示されます。

1. `Preset` から `MADOCA-PPP (QZSS L6E)` を選択します。
2. `Load into` で、読み込み先とする受信機の SBF 出力ストリーム（例: `Stream 3`）を選択します。
3. `Apply` をクリックします。送信するコマンドが表示されるので、確認して送信します。
4. `Save to boot` をクリックし、設定を受信機に保存します。

<!-- TODO(screenshot): Receiver タブ（Preset 選択後）と Apply の確認ダイアログ。 -->

!!! note "ノート"

    - `Load into` で選択する `Stream` は、**受信機が持つ SBF 出力の番号**です。[ストリームの作成](#sec-connect-receiver-stream) で設定した MRTKLIB Console の `Stream 1` とは別のものです。他の用途で使用していない番号を選択してください。
    - `MADOCA-PPP (QZSS L6E)` のプリセットは、QZSS L6 信号の追尾と、MADOCA-PPP に必要なメッセージ（観測量、航法データ、L6E の補正情報、L6D の広域電離圏補正）の出力を設定します。
    - `Save to boot` を行うと、受信機の電源を入れ直しても設定が残ります。**2 回目以降は、本節の手順を省略できます。**
    - 設定の内容を詳しく知りたい方は、「[付録：受信機の手動設定](80-appendix-receiver-setup.md)」を参照してください。

### 受信の確認 {#sec-connect-receiver-verify}

`Messages` タブを開き、受信機からのメッセージ（`MeasEpoch`、`QZSRawL6E` など）が届いていることを確認します。

<!-- TODO(screenshot): Messages タブ。 -->

メッセージが届いていない場合は、[受信機からメッセージが届かない](90-troubleshooting.md#sec-troubleshooting-no-messages) を参照してください。

## Real-time PPP 測位処理の実行 {#sec-run-ppp}

### 設定ファイルの読み込み {#sec-run-ppp-load-preset}

画面上部から `Real-time` を開き、`Presets` を開きます。

`QZSS MADOCA (PPP-Kinematic)` と書かれた Preset（`Built-in` の表示があるもの）を読み込みます。

<!-- TODO(screenshot): Real-time の Presets。 -->

!!! note "ノート"

    Preset は測位方式や補正情報の種類を設定しますが、次に設定する入力ストリームは変更しません。

### ローバの設定 {#sec-run-ppp-configure-rover}

`I/O Streams` の `Rover` に、次の値を設定します。

<figure class="md-table-figure" markdown id="tbl-setup-rover">
<figcaption>ローバの設定</figcaption>

| 項目 | 設定値 |
| --- | --- |
| Type | TCP Client |
| Path | `localhost:9000` |
| Format | Septentrio SBF |

</figure>

<!-- TODO(screenshot): Real-time の Rover 設定（TCP Client / localhost:9000）。 -->

!!! note "ノート"

    `Path` のポート番号（`9000`）は、[ストリームの作成](#sec-connect-receiver-stream) で設定した TCP Server のポート番号と同じ値にします。
    補正情報は観測量と同じ SBF ストリームに含まれているため、`Correction` の入力を設定する必要はありません。

### 測位処理の実行 {#sec-run-ppp-start}

`Start` をクリックして測位処理を開始します。
初回実行時は、航法データの取得が必要なため測位がはじまるまで少し時間がかかります。

画面下部で、入力が受信中（*receiving*）になっていることを確認します。
衛星数が増え、解の種別が `Single` から `PPP`（Float 解）、`Fix` へと進んでいきます。

<!-- TODO(screenshot): Real-time の測位中の画面。 -->

広域電離圏補正により、条件が良ければ数分で FIX 解が得られます。
上空が遮られている場所では、Float 解のまま FIX しないことがあります。

### Chart の切り替え {#sec-run-ppp-chart}

`Chart` は `2D` / `Map` / `Sky/SNR` / `Time series` をクリックで表示・非表示することが可能です。

### 測位パラメータの確認 {#sec-run-ppp-processing-config}

設定の各項目を開くと、測位パラメータの詳細を確認することが可能です。

!!! note "ノート"

    測位の実行中は、設定を変更できません（読み取り専用になります）。
    設定を変更するときは、`Stop` で測位を止めてから行ってください。

## 以上で MADOCA-PPP の体験は完了です 🎉

体験を終えるときは、終了処理（[Windows](60-stop-windows.md) / [macOS](61-stop-macos.md) / [Linux](62-stop-linux.md)）を行いコンテナを停止してください。

!!! tip "ヒント"

    日本国内で本チュートリアルを実行されているかたは、CLAS (PPP-RTK) の測位もお試しいただくことができます。
    受信機のプリセットを `CLAS PPP-RTK (QZSS L6D)` に、`Real-time` の Preset を `QZSS CLAS (PPP-RTK)` に替えるだけです。
    ぜひ、MADOCA-PPP との違いを体験してみてください。

Galileo HAS など、MADOCA-PPP と CLAS 以外のサービスについては「[他の補強サービス](11-other-services.md)」を参照してください。

さらに学びたい方は、以下のリンクを参考にしてください。

- [みちびき Web](https://qzss.go.jp/index.html)
- [Septentrio mosaic-G5 P6](https://www.septentrio.com/ja/products/gnss-receivers/gnss-receiver-modules/mosaic-G5-P6)
    - 評価キット
        - 🇯🇵: [※4周波コンパス&RTKフル機能小型モジュール](https://shop.cqpub.co.jp/hanbai/books/I/I100637.htm)
        - 🇬🇧: [mosaic-go G5 P6 GNSS module receiver evaluation kit](https://shop.septentrio.com/en/shop/mosaic-go-g5-p6-gnss-module-receiver-evaluation-kit)
- MRTKLIB:
    - [MRTKLIB (Overview)](https://hatognss.dev/oss/mrtklib/)
        - [MRTKLIB (GitHub)](https://github.com/h-shiono/MRTKLIB) ([ドキュメント](https://h-shiono.github.io/MRTKLIB/))
        - [mrtklib-docker-ui (GitHub)](https://github.com/h-shiono/mrtklib-docker-ui)（[ドキュメント](https://h-shiono.github.io/mrtklib-docker-ui/)）
        - [mrtklib-quickstart (GitHub)](https://github.com/h-shiono/mrtklib-quickstart) ([ドキュメント](https://h-shiono.github.io/mrtklib-quickstart/))
    - [Zenn (hato.GNSS)](https://zenn.dev/hatognss)（MRTKLIB メンテナの技術記事）

## うまくいかない場合

- [トラブルシューティング](90-troubleshooting.md)
