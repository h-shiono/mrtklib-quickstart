# 付録：受信機の手動設定

<!-- Appendix: manual receiver configuration via RxControl.
     The receiver is normally configured in the UI (Receiver tab), or by
     start-usbipd.bat on the usbipd path; this chapter is for understanding
     the settings and for manual fallback / verification.
     Consolidates the former Windows/Linux and macOS receiver-setup chapters. -->

!!! note "ノート"

    受信機の設定は、通常は UI の `Receiver` タブで行います（[UI の使い方](50-using-ui.md#sec-connect-receiver-config)）。
    usbipd-win を使う場合は、起動スクリプト（`start-usbipd.bat`）が自動で行います。

    本章は、**その設定の中身を理解したい場合**や、Septentrio のツール（RxControl）を使って**手動で設定・確認したい場合**のための参照です。
    本章で使用する RxTools のインストールは任意で、本ガイドの他の手順には必要ありません。

## なぜこの設定が必要か {#sec-appendix-why}

MADOCA-PPP による測位は、受信機自身が測った**観測量**（擬似距離・搬送波位相）に対して QZSS L6 から届く**補正情報**を適用し、計算を行います。
測位演算を行うのはコンテナ内の MRTKLIB エンジンなので、受信機には**両方を SBF 形式で出力させる**必要があります。
以下の設定は、そのための最小構成です。

| 設定 | なぜ必要か |
| --- | --- |
| **QZSL6 信号を Tracking** | L6 信号を追尾・受信するために必要です。`QZSRawL6E`（MADOCA-PPP：軌道・クロック・バイアス補正）と `QZSRawL6D`（広域電離圏補正）が得られます。 |
| **全コンステレーションを Tracking (All)** | 補強対象の GPS / GLONASS / Galileo / BeiDou / QZSS の観測量を得るために必要です。 |
| **SBF を USB ポート（`USB1`）に出力** | MRTKLIB は受信機の USB シリアルポートから SBF を受け取ります。`COM1` は物理シリアルで USB には出ません。USB ポートは `USB1` と `USB2` の 2 つがあり、本章では `USB1` を使います。 |
| **`Support` メッセージ群** | 生観測量（`MeasEpoch`）・航法データ・`QZSRawL6D/E` をまとめて含み、PPP に必要な入力が揃います。 |
| **`Boot` に保存** | 電源を入れ直しても設定が残るようにするために必要です。 |

!!! note "UI のプリセットとの違い"

    UI の `Receiver` タブのプリセット `MADOCA-PPP (QZSS L6E)` は、`Support` 群ではなく必要なメッセージを個別に選んで出力します。
    出力先は、そのとき接続しているポート（`USB1` または `USB2`）です。
    航法データは GPS / Galileo / QZSS のもので、GLONASS と BeiDou の航法データは含まれません（mrtklib-docker-ui v0.5.1）。

以下は、上記を RxControl の GUI で手動設定する手順です（Windows / Linux 共通、画面は Windows）。

## RxTools のインストール {#sec-win-rxtools}

### RxTools のダウンロード {#sec-win-rxtools-download}

[https://www.septentrio.com/en/products/gps-gnss-receiver-software/rxtools#resources](https://www.septentrio.com/en/products/gps-gnss-receiver-software/rxtools#resources) より、`RxTools v26.1.0 Installer (Windows 64-bit)` をダウンロードします。

!!! note "ノート"

    ダウンロードの際に、以下の情報を入力する必要があります。

    メールアドレス、氏名、国、所属、業種

### RxTools のインストール {#sec-win-rxtools-install}

ダウンロードした `RxTools v26.1.0 Installer (Windows 64-bit)` を実行し、インストーラの指示に従ってインストールを進めます。

「コンポーネントの選択」画面では、全てにチェックを入れたままにして、「次へ」をクリックします。

![](../assets/img/windows/rxtools-install-component.png)

進んでいくと、「インストールの準備ができました」と表示されるので、「インストール」をクリックします。

画面に「このアプリがデバイスに変更を加えることを許可しますか？」と表示されるので、「はい」を選択します。

インストールが進むと以下のポップアップが表示されるので、「OK」をクリックします。

![](../assets/img/windows/rxtools-install-usb-driver.png)

以上にて、RxTools のインストールは完了です。

## 受信機の接続（Windows, Linux） {#sec-appendix-connect}

!!! warning "注意"

    先に「RxTools」のインストール（[Windows](#sec-win-rxtools)）を完了させてから本節をお読みください。

USB ケーブルを使用して、受信機を Windows または Linux の PC に接続します。
正常に接続されると、受信機の PWR LED が赤色に点灯します。

## 受信機の設定（Windows, Linux） {#sec-appendix-config}

!!! note "ノート"

    RxControl では、ダイアログによってポートの呼び方が異なります（接続設定では `Port 2`、SBF 出力設定では `COM1` のように表記が揺れます）。これは Septentrio のツール側の仕様です。混乱しやすいので、各手順ではスクリーンショットに示されたポートをそのまま選択してください。

### RxControl の起動 {#sec-appendix-config-rxcontrol}

`RxControl` を起動します。

初回起動時は、`Connection Setup` ダイアログが表示されます。
`Serial Connection` > `Create New...` を選択し、`Next >` をクリックします。

![](../assets/img/windows/rxcontrol-select-connection.png)

`Serial Port` に接続した受信機の COM ポートが2つ表示されますので、`Port 2` を選択します。
`Connection Name` に任意の名前を設定し、`Finish` をクリックします。

![](../assets/img/windows/rxcontrol-connection-setup.png)

正常に接続されると、`RxControl` のメイン画面が表示されます。

![](../assets/img/windows/rxcontrol.png)

### 受信衛星・信号の設定 {#sec-appendix-config-tracking}

`Navigation` > `Advanced User Settings` > `Tracking...` を開きます。

`Satellite Tracking` タブで、`All` にチェックを入れます。

![](../assets/img/windows/rxcontrol-satellite-tracking.png)

!!! note "ノート"

    MADOCA-PPP では、`GPS`, `GLONASS`, `Galileo`, `BDS`, `QZSS` をサポートしています。

次に、`Signal Tracking` タブで、`QZSL6` にチェックを入れます。

![](../assets/img/windows/rxcontrol-signal-tracking.png)

!!! note "ノート"

    MADOCA-PPP の利用には、`QZSRawL6E` が必要になります。
    今回は技術実証中の広域電離圏補正を使った PPP-AR/Iono 測位を行うため、`QZSRawL6D` も併せて必要になります。
    `QZSL6` にチェックを入れることで、`QZSRawL6D`, `QZSRawL6E` を受信することが可能になります。

最後に、`Apply` > `OK` をクリックして設定を反映します。

### SBF 出力の設定 {#sec-appendix-config-sbf-output}

`Communication` > `Output Settings` > `SBF Output...` を開きます。

- `Stream 1` の `Ports` を `USB1` に設定し、`SBF Messages` の `Support` にチェックを入れます。
- `Interval` を `1 sec` に設定します。

!!! danger "重要"

    出力先に `COM1` を選択しないでください。`COM1` は物理シリアルポートのため、USB 経由では SBF が届きません。

    標準の手順（`start.bat`）では、Web ブラウザで開くポートを、ここで設定した出力先（`USB1`）に合わせる必要があります。
    接続中のポート名は UI の `Receiver` タブに表示されます。`USB2` と表示された場合は、もう一方の COM ポートを選び直してください。

![](../assets/img/windows/rxcontrol-sbf-output.png)

最後に、`Apply` > `OK` をクリックして設定を反映します。

### 受信機設定の保存 {#sec-appendix-config-save}

`File` > `Copy Configuration` を開きます。

`Source` に `Current`、`Target` に `Boot` をそれぞれ設定し、`Apply` > `OK` をクリックして設定を反映します。

![](../assets/img/windows/rxcontrol-copy-configuration.png)

以上にて、受信機の設定は完了です。

## 受信機の設定（macOS） {#sec-appendix-config-macos}

macOS では、[UI の使い方](50-using-ui.md#sec-connect-receiver-config) の手順で、UI の `Receiver` タブから設定します。
