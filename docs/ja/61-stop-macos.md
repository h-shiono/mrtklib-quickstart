# 終了処理（macOS）

<!-- macOS teardown: stop the container. -->

体験が終わったら、コンテナを停止します。
これにより、MRTKLIB と Web UI を動かしていたコンテナが停止し、ポートが解放されます。

## stop.command の実行 {#sec-mac-stop-script}

ターミナルで `mrtklib-quickstart` のフォルダに移動し、スクリプトを実行します。ホームフォルダ以外にダウンロードした場合は、`cd` の後をその場所に読み替えてください。

```bash
cd ~/mrtklib-quickstart
./scripts/macos/stop.command
```

以下のように `[OK]` が表示されれば完了です。

```text
==> Stopping the mrtklib-docker-ui container
[OK] Container 'mrtklib-web-ui' stopped and removed
```

!!! note "ノート"

    - `mrtklib-quickstart-data` フォルダに保存されたデータは残ります。
    - Docker Desktop は起動したままなので、次回もそのまま `start.command` を実行できます。
    - MRTKLIB Console を開いていたタブは、閉じて構いません。

以上にて、終了処理は完了です。

## 手動で行う場合 {#sec-mac-stop-manual}

`stop.command` を使わない場合は、次のコマンドでコンテナを停止・削除します。

```bash
docker rm -f mrtklib-web-ui
```

!!! note "ノート"

    Docker Desktop 自体を終了したい場合は、メニューバーの Docker アイコンから `Quit Docker Desktop` を選びます。
