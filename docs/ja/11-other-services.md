# 他の補強サービス

<!-- Other free, satellite-broadcast correction services the same receiver and
     UI can run. A signpost and a comparison; the step-by-step lives in the
     mrtklib-docker-ui docs, so it is linked rather than repeated here. -->

本ガイドは MADOCA-PPP を題材にしていますが、MRTKLIB は**衛星から無償で配信される補強情報**を、ほかにも扱うことができます。
MADOCA-PPP のサービス範囲の外にいる方や、MADOCA-PPP を試したあとで別のサービスも試したい方は、本章を参考にしてください。

いずれのサービスも、補正情報を衛星から受信します。
基準局や通信回線を用意する必要はなく、MADOCA-PPP と同じ受信機・同じ UI で試すことができます。

## サービスの比較 {#sec-other-services-comparison}

<figure class="md-table-figure" markdown id="tbl-other-services">
<figcaption>MRTKLIB で利用できる衛星配信の補強サービス</figcaption>

| サービス | 提供 | サービス範囲 | 測位方式 | 補強対象 GNSS | 配信信号 |
| --- | --- | --- | --- | --- | --- |
| **MADOCA-PPP** | 日本（QZSS） | アジア・オセアニア | PPP / PPP-AR / PPP-AR + 広域電離圏補正 | GPS, GLONASS, Galileo, BeiDou, QZSS | QZSS L6E（電離圏補正は L6D） |
| [CLAS](#sec-other-services-clas) | 日本（QZSS） | 日本 | PPP-RTK | GPS, Galileo, QZSS | QZSS L6D |
| [Galileo HAS](#sec-other-services-has) | 欧州（Galileo） | 全球（現在は[一部に限定](#sec-other-services-has)） | Float PPP | GPS, Galileo | Galileo E6-B |
| [BeiDou PPP-B2b](#sec-other-services-b2b) | 中国（BeiDou） | 中国および周辺地域 | Float PPP | BeiDou（BDS-3） | BDS-3 GEO の B2b |
| [SouthPAN PVS](#sec-other-services-pvs) | オーストラリア・ニュージーランド | オーストラリア・ニュージーランド | Float PPP | GPS, Galileo | SBAS L5（PRN 122） |

</figure>

- 「測位方式」と「補強対象 GNSS」は、MRTKLIB がそのサービスで実行できる内容です。サービスが配信する補正情報のすべてを使うとは限りません。
- MADOCA-PPP の詳細は「[MADOCA-PPP の概要](10-concepts.md)」を参照してください。

!!! note "Float PPP と収束時間"

    Galileo HAS、BeiDou PPP-B2b、SouthPAN PVS は、搬送波位相のバイアス補正を配信していません。
    そのため MRTKLIB は、アンビギュイティを実数のまま推定する **Float PPP** として実行します（「[Float PPP と PPP-AR/Iono](10-concepts.md#sec-ppp-modes)」）。
    収束には数十分かかり、PPP-AR や PPP-RTK のような FIX 解にはなりません。

    各サービスが公表している精度や収束時間は、それぞれの公式資料を参照してください。

## 各サービスの概要 {#sec-other-services-each}

### QZSS CLAS {#sec-other-services-clas}

センチメータ級測位補強サービス（CLAS）は、QZSS の L6D 信号から配信される、日本国内向けのサービスです。
衛星の軌道・クロック・バイアスに加えて、電離圏・対流圏の補正情報も配信するため、**PPP-RTK** により約 1 分でセンチメータ級の精度が得られます。

MADOCA-PPP との位置づけの違いは「[QZSS が配信する補正情報とその位置づけ](10-concepts.md#sec-qzss-corrections)」で説明しています。

- 公式情報: [センチメータ級測位補強サービス（CLAS）](https://qzss.go.jp/technical/system/l6.html)（みちびき Web）

### Galileo HAS {#sec-other-services-has}

Galileo High Accuracy Service (HAS) は、欧州の Galileo が無償で提供するサービスです。
Galileo の E6-B 信号から、GPS と Galileo の軌道・クロック・コードバイアスの補正情報を配信します。
全球を対象とするサービスとして整備が進められており、QZSS が見えない地域でも利用できる場合があります。

!!! note "ノート"

    現在の HAS は Initial Service の段階で、最終的な目標に対してサービス範囲と性能が限定されています。
    また、位相バイアスはまだ配信されていません[^has]。
    お住まいの地域が現在のサービス範囲に含まれるかは、下記の公式情報で確認してください。

- 公式情報: [Galileo High Accuracy Service (HAS)](https://www.gsc-europa.eu/galileo/services/galileo-high-accuracy-service-has)（European GNSS Service Centre）

[^has]: What is Galileo HAS?, European GNSS Service Centre, https://www.gsc-europa.eu/galileo/services/galileo-high-accuracy-service-has, 2026-12-05 アクセス

### BeiDou PPP-B2b {#sec-other-services-b2b}

PPP-B2b は、中国の BeiDou が無償で提供するサービスです。
BDS-3 の静止衛星（GEO）が、B2b 信号から軌道・クロック・コードバイアスの補正情報を配信します。
サービス範囲は中国および周辺地域で、配信している GEO は日本からも見えます。

!!! note "ノート"

    - MRTKLIB は PPP-B2b を **BeiDou のみ**で測位します。GPS の軌道・クロック補正も配信されていますが、GPS のコードバイアスが配信されていないためです。
    - 補正情報を受信するには、配信している GEO（2026年4月の PRN 再割り当て以降は C01～C04）を受信機が追尾している必要があります。

- 公式情報: [BeiDou Navigation Satellite System](http://en.beidou.gov.cn/)

### SouthPAN PVS {#sec-other-services-pvs}

PVS (Precise Point Positioning Via SouthPAN) は、オーストラリアとニュージーランドが共同で運用する SBAS である SouthPAN のサービスの一つです。
静止衛星（PRN 122）の SBAS L5 信号から、GPS と Galileo の軌道・クロックの補正情報を配信します。
SouthPAN は 2022年9月から early Open Service として提供されています[^southpan]。

!!! warning "注意"

    PRN 122 の信号は日本でも受信できますが、補正情報はサービス範囲向けに生成されています。
    意味のある精度を得るには、サービス範囲内で測位する必要があります。

    また、mrtklib-docker-ui 上での PVS の動作は、サービス範囲内ではまだ確認されていません。

- 公式情報: [Southern Positioning Augmentation Network (SouthPAN)](https://www.ga.gov.au/scientific-topics/positioning-navigation/positioning-australia/about-the-program/southpan)（Geoscience Australia）

[^southpan]: Southern Positioning Augmentation Network (SouthPAN), Geoscience Australia, https://www.ga.gov.au/scientific-topics/positioning-navigation/positioning-australia/about-the-program/southpan, 2026-12-05 アクセス

## 試すには {#sec-other-services-try}

どのサービスも、流れは MADOCA-PPP と同じです。変わるのは次の 2 点だけです。

1. **受信機の出力**: そのサービスの信号を追尾し、補正情報のメッセージを SBF で出力するように設定します。
2. **測位の設定**: そのサービス用の Preset を読み込みます。

<figure class="md-table-figure" markdown id="tbl-other-services-presets">
<figcaption>サービスごとの設定（mrtklib-docker-ui v0.5.0）</figcaption>

| サービス | 受信機の出力プリセット（Streams > Receiver） | 測位の Preset（Real-time） |
| --- | --- | --- |
| MADOCA-PPP | `MADOCA-PPP (QZSS L6E)` | `QZSS MADOCA (PPP-Kinematic)` |
| CLAS | `CLAS PPP-RTK (QZSS L6D)` | `QZSS CLAS (PPP-RTK)` |
| Galileo HAS | `Galileo HAS (E6)` | `Galileo HAS (PPP-Kinematic)` |
| BeiDou PPP-B2b | `BeiDou PPP-B2b` | `BeiDou PPP-B2b (PPP-Kinematic)` |
| SouthPAN PVS | `SouthPAN PVS (SBAS L5)` | `SouthPAN PVS (PPP-Kinematic)` |

</figure>

いずれのサービスも、ローバの入力は MADOCA-PPP と同じく `Septentrio SBF` です。
観測量・航法データ・補正情報が 1 本の SBF ストリームにまとまっているため、補正情報用の入力を別に設定する必要はありません。

手順の詳細は、mrtklib-docker-ui のドキュメント「[Real-time with open correction services](https://h-shiono.github.io/mrtklib-docker-ui/guides/realtime-services/)」を参照してください。

!!! warning "注意"

    上表は **mrtklib-docker-ui v0.5.0** の内容です。
    本ガイドの起動スクリプトは、現時点ではそれより前のバージョン（v0.3.0-alpha）を起動します。
    このバージョンには、Galileo HAS、BeiDou PPP-B2b、SouthPAN PVS の Preset と、UI 上の受信機設定がありません。
    起動スクリプトは v0.5.0 へ更新する予定です。

!!! note "対応する受信機"

    mosaic-G5 P3 および P6 で、QZSS L6、Galileo E6、BeiDou B2b、SouthPAN PVS（SBAS L5）の各信号を取得できることを確認しています。

### 通信回線で配信されるサービス {#sec-other-services-internet}

衛星配信ではありませんが、MRTKLIB は IGS Real-Time Service (IGS-RTS) にも対応しています。
補正情報を NTRIP で受信するため通信回線が必要ですが、地域を問わず Float PPP を実行できます。
詳細は上記の mrtklib-docker-ui のドキュメントを参照してください。

## 次のステップ

- はじめて起動する → OS 別のインストール
（[Windows](20-install-windows.md) / [macOS](21-install-macos.md) / [Linux](22-install-linux.md)）
- 2回目以降 → OS 別の起動
（[Windows](30-run-windows.md) / [macOS](31-run-macos.md) / [Linux](32-run-linux.md)）
