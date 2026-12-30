# 終了処理（Windows）

<!-- Windows teardown: stop the container. Detaching USB only applies to the
     usbipd path. -->

体験が終わったら、コンテナを停止します。
これにより、MRTKLIB と Web UI を動かしていたコンテナが停止し、ポートが解放されます。

## stop.bat の実行 {#sec-win-stop-batch}

`scripts/windows/stop.bat` をダブルクリックして実行します。

実行すると、以下のように `[OK]` が表示されれば完了です。

```powershell
==> Stopping the mrtklib-docker-ui container
[OK] Container 'mrtklib-web-ui' stopped and removed
```

!!! note "ノート"

    - `stop.bat` は管理者権限を必要としません。
    - Docker Desktop は起動したままなので、次回もそのまま `start.bat` を実行できます。
    - 受信機は Windows に接続されたままです。取り外す以外の操作は必要ありません。
    - MRTKLIB Console を開いていたタブは、閉じて構いません。

以上にて、終了処理は完了です。

!!! note "usbipd-win を使用している場合"

    usbipd-win がインストールされている PC では、`stop.bat` はコンテナの停止に続けて、WSL にアタッチしていた受信機を Windows 側へ戻します（[usbipd-win で受信機をコンテナに渡す（Windows）](40-usbipd-windows.md#sec-usbipd-stop)）。

## 手動で行う場合 {#sec-win-stop-manual}

`stop.bat` を使わず、手動で片付けることもできます。

### コンテナの停止 {#sec-win-stop-manual-container}

Docker Desktop を開き、`Containers` から `mrtklib-web-ui` を停止（Stop）・削除（Delete）します。

!!! note "ノート"

    Docker Desktop 自体を終了したい場合は、Docker Desktop のメニューから `Quit Docker Desktop` を選びます。
