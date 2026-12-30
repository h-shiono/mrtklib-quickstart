# 終了処理（Linux）

<!-- Linux teardown: stop the container. -->

体験が終わったら、コンテナを停止します。
これにより、MRTKLIB と Web UI を動かしていたコンテナが停止し、ポートが解放されます。

## stop.sh の実行 {#sec-linux-stop-script}

端末で `mrtklib-quickstart` のフォルダに移動し、スクリプトを実行します。ホームフォルダ以外にダウンロードした場合は、`cd` の後をその場所に読み替えてください。

```bash
cd ~/mrtklib-quickstart
./scripts/linux/stop.sh
```

以下のように `[OK]` が表示されれば完了です。

```text
==> Stopping the mrtklib-docker-ui container
[OK] Container 'mrtklib-web-ui' stopped and removed
```

!!! note "ノート"

    - `mrtklib-quickstart-data` フォルダに保存されたデータは残ります。
    - 次回は、そのまま `start.sh` を実行できます。
    - MRTKLIB Console を開いていたタブは、閉じて構いません。

以上にて、終了処理は完了です。

## 手動で行う場合 {#sec-linux-stop-manual}

`stop.sh` を使わない場合は、次のコマンドでコンテナを停止・削除します。

```bash
docker rm -f mrtklib-web-ui
```
