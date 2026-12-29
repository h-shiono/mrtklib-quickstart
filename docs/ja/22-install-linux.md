# インストール（Linux）

<!-- Installing Docker Engine and the serial-port permission on Ubuntu. The apt
     steps follow https://docs.docker.com/engine/install/ubuntu/. Verified
     with a mosaic-G5 and Google Chrome; the English page is still a stub. -->

本ガイドは **Ubuntu 26.04 LTS** を対象としています。
必要な準備は、**Docker Engine** のインストール、**シリアルポートへのアクセス権**の設定、**Web ブラウザ**の用意の 3 つです。
受信機のドライバや Septentrio のツールをインストールする必要はありません。

## Docker Engine {#sec-linux-docker}

以下のコマンドは「端末」（ターミナル）で実行します。
`sudo` で始まるコマンドでは、ログインユーザーのパスワードを求められます。

### Docker Engine のインストール {#sec-linux-docker-install}

Docker 公式の apt リポジトリを登録します。

```bash
# Add Docker's official GPG key:
sudo apt update
sudo apt install ca-certificates curl
sudo install -m 0755 -d /etc/apt/keyrings
sudo curl -fsSL https://download.docker.com/linux/ubuntu/gpg -o /etc/apt/keyrings/docker.asc
sudo chmod a+r /etc/apt/keyrings/docker.asc

# Add the repository to Apt sources:
sudo tee /etc/apt/sources.list.d/docker.sources <<EOF
Types: deb
URIs: https://download.docker.com/linux/ubuntu
Suites: $(. /etc/os-release && echo "${UBUNTU_CODENAME:-$VERSION_CODENAME}")
Components: stable
Architectures: $(dpkg --print-architecture)
Signed-By: /etc/apt/keyrings/docker.asc
EOF

sudo apt update
```

続いて、Docker Engine をインストールします。

```bash
sudo apt install docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
```

!!! note "ノート"

    Ubuntu が配布する `docker.io` などのパッケージをインストール済みの場合は、競合するため先に削除が必要です。
    最新の手順と合わせて、[Docker 公式ドキュメント](https://docs.docker.com/engine/install/ubuntu/) を参照してください。

## ユーザーの権限 {#sec-linux-groups}

一般ユーザーのまま Docker を使い、受信機のシリアルポートを開けるように、ログインユーザーを 2 つのグループに追加します。

| グループ | 必要な理由 |
| --- | --- |
| `docker` | `sudo` なしで Docker を使うため |
| `dialout` | Web ブラウザが受信機のシリアルポート（`/dev/ttyACM*`）を開くため |

```bash
sudo usermod -aG docker,dialout $USER
```

実行したら、**PC を再起動します**。グループの変更は、ログインし直すまで反映されません。

再起動後、次のコマンドを実行します。

```bash
id -nG
```

表示された一覧に `docker` と `dialout` の両方が含まれていれば、設定は完了です。

!!! warning "注意"

    `docker` グループのユーザーは、実質的に管理者（root）と同じ操作ができます。
    他の人と共有している PC では、追加するユーザーに注意してください。

## Docker の動作確認 {#sec-linux-docker-verify}

コンテナを実際に起動できることを確認します。

```bash
docker run --rm hello-world
```

以下のように `Hello from Docker!` と表示されれば、Docker は正常に動作しています。

```text
Hello from Docker!
This message shows that your installation appears to be working correctly.
...
```

!!! note "ノート"

    - `permission denied` と表示される場合は、[ユーザーの権限](#sec-linux-groups) の設定と再起動が済んでいるかを確認してください。
    - `Cannot connect to the Docker daemon` と表示される場合は、`sudo systemctl start docker` で Docker を起動してください。

## Web ブラウザ {#sec-linux-browser}

本ガイドでは、Web ブラウザが受信機の USB シリアルポートを開きます（Web Serial API）。
本ガイドの手順は **Google Chrome** で確認しています。

[Google Chrome の公式サイト](https://www.google.com/chrome/) から `.deb` 形式のパッケージをダウンロードし、次のコマンドでインストールします。

```bash
sudo apt install ~/Downloads/google-chrome-stable_current_amd64.deb
```

ダウンロード先が `~/ダウンロード` の場合は、パスを読み替えてください。

!!! warning "注意"

    Ubuntu に標準でインストールされている Firefox は snap 版です。
    snap 版のアプリはデバイスへのアクセスが制限されており、受信機のシリアルポートを開けない可能性があります。

    <!-- TODO: snap 版 Firefox で実際に確認する（Chrome は確認済み）。 -->

## 次のステップ

- [起動（Linux）](32-run-linux.md) へ
- うまくいかない場合 → [トラブルシューティング](90-troubleshooting.md)
