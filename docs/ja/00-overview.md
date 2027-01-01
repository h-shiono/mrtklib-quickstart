# 概要

<!-- What we do and the big picture (OS-independent). -->

## 本ガイドの目的 {#sec-purpose}

本ガイドでは、Septentrio mosaic-G5 受信機と MRTKLIB を使って、MADOCA-PPP による Real-time PPP 測位を体験することを目的としています。
MRTKLIB は、初期設定済みの Docker コンテナとして起動し、Web ブラウザ上の GUI から操作します。

## 始める前に {#sec-prerequisites}

### 実行環境の確認 {#sec-prerequisites-environment}

本ガイドでは、以下の環境での動作を確認しています。

- Windows 11 25H2 (AMD64)
- macOS 27.3 (Apple Silicon)
- Ubuntu 26.04 (AMD64)

### サービス範囲の確認 {#sec-prerequisites-coverage}

MADOCA-PPP は、QZSS が見えるアジア・オセアニア地域で利用できます（[サービス範囲](10-concepts.md#fig-madoca-ppp-service-area)）。

サービス範囲の外にいる場合は、Galileo HAS など別のサービスを同じ受信機で試せる可能性があります。
「[他の補強サービス](11-other-services.md)」を参照してください。

### 受信機・アンテナ・ケーブルの準備 {#sec-prerequisites-hardware}

本ガイドでは、以下の受信機・アンテナ・ケーブルを使用することを前提としています。

- 受信機: Septentrio mosaic-G5 P6 evaluation kit
- アンテナ: フルバンド GNSS アンテナ (例: ヨコオ YOZ-52728)
- USB ケーブル: 受信機をホスト PC に接続するための USB ケーブル

!!! note "ノート"

    受信機は mosaic-G5 P3 あるいは P8 でも同様の手順にて体験いただけます。

## 全体像 {#sec-big-picture}

下図は本ガイドの全体像を示したものです。
フルバンド GNSS アンテナと mosaic-G5 にて GPS, GLONASS, Galileo, BeiDou, QZSS の信号を受信し、その Raw データを Docker 上の MRTKLIB で PPP 測位し、Web UI を通して結果を表示します。

受信機の USB シリアルポートは Web ブラウザが開き、受け取ったデータを Docker 上の MRTKLIB へ渡します。

```mermaid
flowchart LR

  gps((GPS)) -.-> ant(GNSS Antenna)
  glo((GLO)) -.-> ant
  gal((GAL)) -.-> ant
  bds((BDS)) -.-> ant
  qzs((QZS)) -.-> ant

  ant -- RF --> rcv(mosaic-G5 P6)
  rcv -- "USB Serial<br/>(SBF)" --> ui

  subgraph Host
    ui["Web UI<br/>(Web browser)"]
    subgraph Docker
      container["MRTKLIB Engine"]
    end
    ui <--> container
  end

  ui -.- user((User))
```

## 次のステップ

- 仕組みを知る → [MADOCA-PPP の概要](10-concepts.md) / [他の補強サービス](11-other-services.md)
- とにかく動かしたい
    - はじめて起動する → OS 別のインストール
    （[Windows](20-install-windows.md) / [macOS](21-install-macos.md) / [Linux](22-install-linux.md)）
    - 2回目以降 → OS 別の起動
    （[Windows](30-run-windows.md) / [macOS](31-run-macos.md) / [Linux](32-run-linux.md)）
- Web UI を使わず、コマンドで動かしたい（macOS / Linux） → [CUI で動かす](70-cui.md)
