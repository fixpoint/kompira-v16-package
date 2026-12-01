# アップデート時の注意点
Kompira Enterprise をアップデートを検討する際は、各リリースのリリースノートを参照して仕様変更や注意点について確認するようにしてください。この資料では、以前のバージョンから最新バージョンまでの注意点についてまとめます。

## v1.6.13.post4
Kompira Enterprise 1.6.13.post4 へアップデートする際の注意点です。特に重要なもの (見出しに【重要】を付けています) を先に、続いて、条件によってはアップデートに失敗するもの、外部連携に支障が生じうるもの、Kompira の振る舞いや保守の手順が変わるもの、以前のバージョンで残ったものの確認、の順に並べています。「対象」を書いている節は、当てはまらない場合は読み飛ばしてください。各リリースの仕様変更は、リリースノートを参照してください。

### 【重要】古いマイナーバージョンの OS 上でのアップデート
- **対象:** OS のマイナーバージョンが、RHEL 9 系は 9.6 以前、RHEL 10 系は 10.0、RHEL 8 系は 8.9 以前の環境 (RHEL 互換 OS (Rocky Linux、AlmaLinux OS、MIRACLE LINUX) も同じです)。CentOS Stream と Amazon Linux 2023 は対象外です。OS のバージョンは、次のコマンドで確かめられます。
    ```
    $ cat /etc/redhat-release
    ```
- **OS のマイナーバージョンが古いままでは、Kompira サーバを 1.6.13.post4 にアップデートできません。install.sh は、パッケージを変更する前に中断します。**
    - 1.6.13.post4 以降をインストール・アップデートできるのは、RHEL 9 系は 9.7 以降、RHEL 10 系は 10.1 以降、RHEL 8 系は 8.10 です。
    - 対象の環境は、OS のバージョンによって次のように扱いが分かれます。
        - **RHEL 9.3 以前・RHEL 8.9 以前:** Kompira が使う Python 3.12 が無いため、インストール・アップデートともできません。OS を更新してから install.sh を実行してください。
        - **RHEL 9.4〜9.6・RHEL 10.0:** 新規インストールはできません。構築済みの環境は、install.sh に `--skip-postgresql-update` を指定すれば、PostgreSQL を更新せずに Kompira をアップデートできます。この場合、PostgreSQL のマイナーバージョンの更新 (セキュリティ修正を含む) は行われず、メジャーバージョンの移行 (`--postgresql-version`) もできません。PostgreSQL も更新するには、OS を更新してください。
        - **ジョブマネージャ・イベント送信だけの環境:** ジョブマネージャ (`--jobmngr`) とイベント送信 (`--sendevt`) だけをインストールする場合は、PostgreSQL を使わないため、RHEL 9.4〜9.6 と RHEL 10.0 でもインストール・アップデートできます。
- **OS を更新する場合**
    - `dnf update` を実行して再起動してから、install.sh を実行してください。マイナーバージョンを固定している場合は、固定を解除してから更新してください (`subscription-manager release --set` で固定している場合は `sudo subscription-manager release --unset` を実行し、`/etc/dnf/vars/releasever` で固定している場合はそのファイルを削除します)。
        ```
        $ sudo dnf update
        $ sudo reboot
        ```
- **OS を更新せずにアップデートする場合 (RHEL 9.4〜9.6・RHEL 10.0 で構築済みの環境)**
    - オンラインでアップデートする場合は、`--skip-postgresql-update` を指定してください。
        ```
        $ sudo ./install.sh --skip-postgresql-update <ほかのオプション>
        ```
    - オフラインでアップデートする場合は、同じバージョンの OS のサーバで `--extra --skip-postgresql-update` を指定して、PostgreSQL を含めない kompira-extra パッケージを作成し、`--offline --skip-postgresql-update` でアップデートしてください。これらのバージョンでは、PostgreSQL を含む kompira-extra パッケージを作成できないため、`--skip-postgresql-update` を指定しないと install.sh は中断します。
        ```
        (kompira-extra パッケージを作成するサーバで)
        $ sudo ./install.sh --extra --skip-postgresql-update

        (アップデートするサーバで)
        $ sudo ./install.sh --offline --skip-postgresql-update <ほかのオプション>
        ```
    - kompira-extra パッケージには、作成したサーバのリポジトリにあるバージョンの OS のパッケージが入るため、アップデートする環境の OS のパッケージも、そのバージョンに更新されることがあります。マイナーバージョンを保ちたい場合は、同じマイナーバージョンに固定したサーバで作成してください。
- 対応するバージョンは、パッケージに同梱の README.md の「対応システム」に、その理由と `--skip-postgresql-update` を指定した場合の制約は、管理ガイドの「制限」に記載しています。

### 【重要】古いバージョンの Kompira からのアップデート
- **対象:** 1.6.7 以前の Kompira からアップデートする環境。
- **古いバージョンの Kompira からは、段階的にアップデートしてください。次の 2 つの場合は、記載のバージョンを経由する必要があります。**
    - 1.6.3 以前から 1.6.13.post4 へは、直接アップデートできません。ファイルをデータベースに移す処理が失敗し、Kompira が起動しなくなります。いったん 1.6.12.post1 に (`--initdata` などを指定せずに) アップデートしてから、1.6.13.post4 にアップデートしてください。
    - 1.6.7 以前からのアップデートで、install.sh の自動バックアップを伴う場合 (`--initdata` や `--backup` の指定、PostgreSQL のダウングレードなど) は、バックアップに失敗して中止します (Kompira は停止せず、環境は変わりません)。先に 1.6.8 以降へ (`--initdata` などを指定せずに) アップデートしてから行なってください。
    - 今の Kompira のバージョンは、Web 画面の上部 (ロゴの横の製品名の下) に表示されています。
    - パッケージに同梱の README.md の「アップデート時の注意点」にも記載しています。

### 【重要】DB の暗号化鍵ファイルをシンボリックリンクにしている環境
- **DB の暗号化鍵ファイル (`/var/opt/kompira/.secret_key`) をシンボリックリンクにしている場合は、1.6.13.post4 の install.sh がエラーで止まります。install.sh は Kompira を停止した後で止まり、Kompira は停止したままになるため、実際のファイルに置き換えてからアップデートしてください。**
    - シンボリックリンクかどうかは、次のコマンドで確かめられます (表示の先頭が `l` なら、シンボリックリンクです)。2 列目のリンク数が 1 でない (ハードリンクがある) 場合も、同じく install.sh が止まります。冗長構成では、両方のサーバで確かめてください。
        ```
        # ls -l /var/opt/kompira/.secret_key
        ```
    - 止まった場合は、実際のファイルに置き換えてから install.sh を実行し直してください。

### 【重要】中身が失われたファイルの確認と対処
- **対象:** 1.6.4 から 1.6.13.post3 までのバージョンで、install.sh がデータベースを作り直したことがある環境と、このバージョンへのアップデートでデータベースを作り直す環境。install.sh は、次の場合にデータベースを作り直します。
    - install.sh に `--initdata` を指定して実行する
    - install.sh で PostgreSQL のバージョンを下げる
    - Amazon Linux で、install.sh でのアップデートのときに PostgreSQL のバージョンが変わる
- **以前のバージョンでデータベースを作り直したことがある環境では、ファイル型のフィールドの中身が既に失われている場合があります。この中身は、アップデートしても戻りません。**
    - 該当するか分からない場合も、データベースを作り直さないアップデートでは、該当するファイルをアップデート後の `kompirad.log` に出すので、次のコマンドで確かめられます (何も表示されなければ、中身が失われたファイルはありません)。冗長構成では、両方のサーバで実行してください。
        ```
        # zgrep -h -e 'file data whose content is lost' -e 'file data sharing a large object' /var/log/kompira/kompirad.log*
        ```
    - このバージョンへのアップデートでデータベースを作り直す場合は、install.sh の実行中に件数だけを表示し、該当するファイルは `kompirad.log` に出ません。
    - このバージョンへのアップデートでデータベースを作り直す場合 (上の 3 つの場合) は、ファイル型のフィールドの中身も `/var/opt/kompira/kompira_backup.lo` に書き出すため、ファイルの中身の総量の 120% 以上の空き容量が要ります。足りないとバックアップを中止します。事前に空き容量を確かめてください。また、データベースを作り直した後の kompirad の起動には、ファイルの中身を戻す分だけ時間がかかります。
    - 確かめ方と対処は「[中身が失われたファイルの確認と対処](https://docbase.io/posts/4268609/sharing/dfabcfd3-e815-4c02-b45c-e10d8ddba279)」を参照してください。

### 【重要】AMQPS 接続のクライアント証明書による認証
- **対象:** `--amqps-verify` を指定して構築した Kompira サーバに、クライアント証明書で接続している kompira_sendevt / kompira_jobmngrd のうち、次のもの。
    - Windows 版イベント送信パッケージなど、`kompira.conf` を手で作成・編集しているもの
    - kompira_sendevt / kompira_jobmngrd を、`-c` オプションで指定した設定ファイルや、カレントディレクトリに置いた `kompira.conf` で使っているもの
    - kompira_sendevt / kompira_jobmngrd を、コマンドラインオプション (`--ssl-verify` や `--ssl-certfile`) で接続させているもの
- **【非互換】クライアント証明書による認証 (EXTERNAL 認証) は、新しい設定項目 `ssl_client_auth` で指定するようになりました。対象に該当する場合は、`[amqp-connection]` セクションに `ssl_client_auth = true` を追記してください (コマンドラインオプションでは `--ssl-client-auth` を指定してください)。追記しないと、Kompira サーバに接続できなくなります。追記したら、`kompira_sendevt --test-connection` で接続できることを確かめてください。**
    ```
    [amqp-connection]
    ssl_client_auth = true
    ```
    - install.sh でインストールしたノードの `/opt/kompira/kompira.conf` は、install.sh がアップデートのときに確かめて追記するので、対処は要りません (書き換える前のファイルは `kompira.conf.bak` として保存します)。
    - これまでは `ssl_verify` が、サーバ証明書の検証とクライアント証明書による認証を兼ねていました。1.6.13.post4 からは、`ssl_verify` はサーバ証明書の検証だけを意味し、`ssl_verify` や `ssl_certfile` を指定しただけでは、パスワードによる認証 (PLAIN 認証) になります (Kompira v2.0 と同じです)。
    - 追記が必要なのは、`ssl_certfile` にファイルを指定している場合 (`ssl_verify` の値によりません) と、`ssl_certfile` の行が無く `ssl_verify = true` にしている場合です (install.sh が `/opt/kompira/kompira.conf` を確かめる条件と同じです)。
    - 秘密鍵を同梱した証明書ファイルを `ssl_certfile` に指定している場合は、`ssl_keyfile` にも同じファイルを指定してください。秘密鍵のパス (`ssl_keyfile`) を省略すると、`ssl_verify` の値によらず既定パスの秘密鍵を使うようになりました (`/opt/kompira/kompira.conf` は install.sh が補完します)。
    - 詳しくは、管理ガイドの kompira_sendevt / kompira_jobmngrd の設定ファイルとアップデートの説明を参照してください。

### kompira-extra パッケージの作り直し
- **対象:** オフラインでインストール・アップデートする環境 (`--offline`)。
- **以前のバージョンの install.sh で作った kompira-extra パッケージは、展開しないでください。このバージョンの install.sh で作り直してください。**
    ```
    $ sudo ./install.sh --extra
    ```
    - 以前のバージョンの install.sh (1.6.13.post3 以前を含みます) で作った kompira-extra パッケージには、このバージョンに必要な Python パッケージが無いため、アップデートできません (install.sh は、Kompira を停止する前に確かめて中断します)。pip / setuptools とその他の Python パッケージのバージョンと、certifi (eMudhra の件) を更新しているためです。
    - また、以前のバージョンの install.sh を、root の umask を 077 などに狭めたシェルから実行して作った kompira-extra パッケージは、手順どおり root で `/` に展開すると、`/etc`、`/etc/yum.repos.d`、`/opt`、`/opt/kompira` などの権限が 0700 に変わり、root 以外のユーザで動くサービスなどが正しく動かなくなります。このバージョンの install.sh は、実行したシェルの umask によらず、ほかのユーザも読める権限で作ります。
    - `--with-whl` で追加の wheel パッケージをインストールしている場合は、作り直すときにも同じ `--with-whl` を指定してください。

### Windows 版イベント送信パッケージのアップデート
- 1.6.12.post1 以前のバージョンからアップデートする場合は、Python 3.12 のインストールと仮想環境の作り直しが必要です (1.6.13 から)。古い仮想環境の名前を変えて作り直し、`kompira.conf` と SSL 証明書をコピーする手順は、管理ガイドのイベント送信パッケージの「アップデート」を参照してください。
- コピーした `kompira.conf` でクライアント証明書による認証を行なっていた場合 (`ssl_certfile` を指定しているなど) は、`ssl_client_auth = true` を追記してください (上の「AMQPS 接続のクライアント証明書による認証」)。追記しないと、Kompira サーバに接続できません。

### ジョブマネージャ・イベント送信のノードで SSL 証明書を取得するときの ssh のオプション
- **対象:** ジョブマネージャ・イベント送信のノードで、Kompira サーバから SSL 証明書を取得するとき (`install.sh --jobmngr` / `--sendevt` を `--amqps-verify` 付きで実行したときや、`ssl_utils.sh client-setup` を実行したとき) に、環境変数 `SCP_OPTIONS` で ssh のポート番号や鍵などを指定している環境 (手順書やスクリプトでの指定を含みます)。
- **【非互換】対象に該当する場合は、`SCP_OPTIONS` を新しい環境変数 `SSH_OPTIONS` に書き換えてください。SSL 証明書を scp ではなく ssh で取得するようになったため、`SCP_OPTIONS` は使いません。**
    - scp の `-P <ポート>` は、ssh では `-p <ポート>` と書きます。`-i` と `-o` はそのままで、`-O` は不要です。
        ```
        # SSH_OPTIONS='-p 2222' /opt/kompira/bin/ssl_utils.sh client-setup <KOMPIRA_SERVER>
        # SSH_OPTIONS='-p 2222' ./install.sh --jobmngr --amqps-verify <KOMPIRA_SERVER>
        ```
    - `SCP_OPTIONS` に `-O` 以外のオプションを指定していて、`SSH_OPTIONS` を指定していない場合は、書き換え方を表示して中断します。

### `--amqps-verify` / `--no-https` で構築した環境のアップデート
- **対象:** `--amqps-verify` または `--no-https` を指定して構築した環境。
- **アップデートでは、構築時と同じ `--amqps-verify` / `--no-https` を指定してください。以前のアップデートでオプションを省略して、AMQP のパスワードや HTTPS へのリダイレクトが変わっていた環境も、指定してアップデートすれば元に戻ります。**
    ```
    $ sudo ./install.sh --amqps-verify <ほかのオプション>
    $ sudo ./install.sh --no-https <ほかのオプション>
    ```
    - 以前のバージョンでは、オプションを省略してアップデートすると、`--amqps-verify` で構築した環境では AMQP の kompira ユーザのパスワードが空から既定のパスワードに変わり (PLAIN 認証で接続できるようになります)、`--no-https` で構築した環境では HTTPS へのリダイレクトが有効になっていました。AMQP のパスワードは 1.6.8 以降、HTTPS へのリダイレクトは 1.6.0 以降のバージョンが該当します。
    - 1.6.13.post4 では、オプションを省略した場合も、AMQP の kompira ユーザのユーザ名・パスワードと、HTTPS へのリダイレクトの有無を引き継ぎます (`--amqps-verify` で構築した環境でオプションを省略すると、`--amqps-verify` の指定を促す警告を表示します)。そのほかの設定は引き継がないため、これまでどおりインストール時と同じオプションを指定してください。
    - 変わっているかは、Kompira サーバの root で確かめられます。`--amqps-verify` で構築した環境で、次のコマンドが `0` を表示すれば (パスワードが空でなければ)、パスワードが変わっています (`--allow-insecure-amqp` も指定して構築した環境は、パスワードが空でないのが正常です)。HTTPS へのリダイレクトは、Kompira サーバ自身 (127.0.0.1) からのアクセスには効かないため、ほかのホストからブラウザなどで確かめてください。
        ```
        # grep -c "^KOMPIRA_AMQP_PASSWORD=''" /etc/rabbitmq/kompira_user.conf
        ```

### プロキシの設定の引き継ぎ
- **対象:** install.sh の `--proxy` / `--noproxy` (または環境変数 `http_proxy`) でプロキシを指定してインストール・アップデートしている環境。
- **【非互換】アップデートで `--proxy` / `--noproxy` を省略すると、kompira ユーザの `~/.bash_profile` のプロキシの設定は引き継がなくなりました。`~/.bash_profile` のプロキシの設定だけを変更していた場合は、`--proxy` や `--noproxy` を指定してください。**
    - install.sh は、プロキシの設定を `/etc/sysconfig/kompira_proxy` (root だけが読み書きできます) に書き、アップデートで `--proxy` や `--noproxy` を省略したときはこれを引き継ぎます。1.6.13.post3 以前からのアップデートでは、`/etc/sysconfig/kompirad` などの root の設定ファイルから引き継ぎます。
    - ジョブマネージャ・イベント送信だけの環境では、1.6.13.post3 以前からのアップデートで、プロキシの対象外 (no_proxy) を既定の値にしたことを表示します。プロキシを使っていない環境でも表示されますが、その場合は対処は不要です。
    - プロキシのユーザ名やパスワードに `'` や `\` を含む場合は、`%27` や `%5C` と書いてください。改行などの制御文字、`'`、`\` を含む設定や、2048 バイトを超えるプロキシの URL では、install.sh を中止します。
- プロキシの設定の引き継ぎの詳細は「[認証つきプロキシの認証情報の確認と削除](https://docbase.io/posts/4268610/sharing/7e9926fb-70a1-49e8-9d7e-0b478800f89a)」を参照してください。

### REST API に JSON 以外の形式で送る本文の上限
- **対象:** Kompira の REST API に、JSON 以外の形式 (`application/x-www-form-urlencoded` など) で 2.5 MB を超える本文を送ることがある環境。ジョブフローの `urlopen` で、`encode="json"` を指定せずに Kompira 自身の REST API (ジョブフローの実行 `<ジョブフローパス>.execute` や、チャネルへのメッセージの送信 `<チャネルパス>.send` など) に大きなデータを送っている場合も該当します (指定しないと `application/x-www-form-urlencoded` で送ります)。
- **【非互換】JSON 以外の形式で 2.5 MB を超える本文を送ると、400 になります。対象に該当する場合は、JSON 形式で送るように変更してください (`urlopen` では `encode="json"` を指定します)。2.5 MB 以下の本文は、これまでどおり送れます。**
    - djangorestframework 3.17.2 から、`application/x-www-form-urlencoded` の本文に大きさの上限が適用されるようになったためです。JSON の本文には上限がありません。

### kompira_sendevt の送信の失敗
- **対象:** kompira_sendevt でイベントを送っている環境。
- **【非互換】冗長構成の Kompira サーバへ、切り替えや再起動の直後にもイベントを送ることがある場合 (監視ツールなどから常時送っている場合など) は、送信に失敗しないかを確かめ、必要に応じてリトライの設定を見直してください。**
    - 送信先の Kompira サーバがイベントを受け付ける準備ができていないとき (冗長構成で切り替えや再起動の後に kompirad が起動するまでの間や、新しく構築した Kompira サーバで kompirad を一度も起動していないときなど) は、kompira_sendevt がリトライした後に送信に失敗するようになりました。これまでは、この間に送ったイベントもサーバに溜められ、kompirad が起動した後に受け取られていました。単体構成の Kompira サーバは、再起動しても、これまでどおりイベントを受け付けます。
    - リトライは、既定では 30 秒おきに 3 回です。`kompira.conf` の `[amqp-connection]` セクションの `max_retry` と `retry_interval` で変更できます。
- **Kompira v2.0 のサーバへイベントを送る場合は、kompira_sendevt を 1.6.13.post4 にアップデートしてください (以前のバージョンの kompira_sendevt では、送信に失敗します)。**
    - アップデートの後も、v2.0 のサーバで kompira_sendevt から送ったイベントを受け取れない場合は、サポート窓口へお問い合わせください。
- **冗長構成の両方のサーバを停止してから起動し直す作業 (管理ガイドの「冗長構成の停止・起動」の手順、両系停止アップデートなど) の間は、イベントの送信を止めてください。止められない場合は、アクティブ機を停止してから、起動の後に Kompira を使えるようになるまでの間に送ったイベントを、送り直してください。この間に送ったイベントは、kompira_sendevt が終了コード 0 で終わっても、届かないことがあります (以前のバージョンと同じ動きです)。**
    - アクティブ機を停止するとき、kompirad が止まってから RabbitMQ が止まるまでの間に送ったイベントは、kompira_sendevt は終了コード 0 で終わりますが、届きません。冗長構成の RabbitMQ は、両方のサーバを停止した後の起動で、受け取り済みのメッセージを引き継がないためです。両方のサーバの OS をシャットダウンして起動し直す場合も同じです。
    - 起動のとき、RabbitMQ が起動した直後は、接続が拒まれ (`ACCESS_REFUSED`)、kompira_sendevt が終了コード 1 で終わることがあります。この場合は、`max_retry` の設定にかかわらずリトライしません。

### メールチャネル・SMTP サーバ・LDAP サーバのサーバ証明書の検証
- **対象:** LDAP 認証 (ldaps / STARTTLS)、SSL を使うメールチャネル、SMTP サーバのいずれかを使っている環境。
- **LDAP サーバ型・メールチャネル型・SMTP サーバ型に、サーバ証明書を検証するかどうかを指定するフィールド「サーバ証明書検証」(`ssl_verify`) を追加しました。アップデートすると、既存のものの多くは検証しない設定になります。**
    - アップデートで、ldaps / STARTTLS で接続する既存の LDAP サーバと、SSL を使う既存のメールチャネルは、`ssl_verify` が無効 (これまでどおり検証しない) に設定されます。無効に設定したもののパスは、アップデート後の kompirad の起動時に `kompirad.log` に出力されます。必要に応じて有効にしてください。
        ```
        # zgrep -h 'ssl_verify will be set to false' /var/log/kompira/kompirad.log*
        ```
    - 1.6.13.post3 以前のバージョンでエクスポートした LDAP サーバ・メールチャネルをインポートして新しく作成すると、`ssl_verify` は有効になります (既存のものに上書きでインポートした場合は変わりません)。メジャーアップデートの手順などでインポートし直す場合は、サーバ証明書を検証できるかを確かめてください。
    - 使用中の LDAP サーバで有効にすると、保存した時点から効き、検証に失敗すると LDAP ユーザでログインできなくなります。先に LDAP サーバをコピーして (または同じ設定で新しく作成して) 有効にし、LDAP サーバの画面の「接続テスト」で接続できることを確かめてから、使用中の LDAP サーバを変更してください。接続テストでサーバ証明書の検証に失敗する場合は、LDAP サーバの証明書の発行元 (組織内の CA など) の CA 証明書を、Kompira サーバの OS の信頼ストアに加えてください (`/etc/openldap/ldap.conf` の `TLS_CACERT` などの設定は使いません)。
    - 既存の SMTP サーバは、有効 (これまでどおり検証する) のままです。1.6.12.post1 以前のバージョンから直接アップデートする場合は、SMTP の送信でもサーバ証明書を検証するようになるため、自己署名の証明書などのサーバに送信する SMTP サーバは `ssl_verify` を無効にしてください。
- 設定の方法は、マニュアルのライブラリリファレンスの「MailChannel.ssl_verify」「SmtpServer.ssl_verify」「LdapServer.ssl_verify」を参照してください。

### 新しく作る SMTP サーバ・メールチャネルの暗号化の既定
- **対象:** ジョブフローや REST API などで、SMTP サーバ・メールチャネルを新しく作ることがある環境。
- **【非互換】新しく作る SMTP サーバ・メールチャネルは、既定で TLS / SSL を使い、サーバ証明書を検証します。**
    - ジョブフローや REST API から値を指定せずに作る場合も同じです。Kompira サーバ上の SMTP サーバ (localhost) を使う SMTP サーバを作る場合は、「TLS使用」を無効にしてください。
    - アップデートすると、「TLS使用」「SSL」の値を保存していない既存の SMTP サーバ・メールチャネルは無効 (暗号化しない) に設定され、接続方法は変わりません。

### Microsoft Entra ID (Office365) の OAuth2 の承認フロー
- **対象:** メールチャネル・SMTP サーバの OAuth2 の承認フローで、Microsoft Entra ID (Office365) のログインの後に「管理者の承認が必要」と表示されて、トークンを取得できなかった環境 (Entra ID で、一般ユーザによるアプリケーションへの同意を許可していない場合に起こります)。
- **対象に該当する場合は、アップデートの後に、OAuth2 プロバイダの「認証リクエストの追加パラメータ」(`auth_params`) から `prompt` を削除し、承認フローをやり直してください。**
    - 先に、Microsoft Entra ID の管理者が、Entra ID に登録した Kompira のアプリケーションに管理者として同意しておいてください。
    - OAuth2 プロバイダの編集画面で、「認証リクエストの追加パラメータ」の `prompt` の行を削除して保存します (`access_type` は残しても構いません)。
    - メールチャネル・SMTP サーバの画面を開き直して、「承認フロー開始」をクリックします。`prompt` を削除すると同意の画面が表示されないため、ログインした後すぐにウィンドウが閉じたり、空白の画面が表示されたりすることがあります。もとの Kompira の画面を再読み込みして、トークン有効期限が表示されていれば、トークンを取得できています。
    - Google の OAuth2 プロバイダでは、`prompt` を削除しないでください (リフレッシュトークンを取得できなくなることがあります)。Microsoft Entra ID (Office365) でも、承認フローでトークンを取得できている環境では、変更は要りません。
    - 設定の方法は、マニュアルのライブラリリファレンスの「OAuth2Provider.auth_params」を参照してください。

### 英語環境の LDAP サーバの設定
- **対象:** LDAP 認証を使っている英語環境 (LANG が ja 以外でインストールした環境) で、1.6.8 以降をお使いの環境。
- **アップデートの後に、システム設定 (`/system/config`) の LDAP サーバ (`ldapServer`) を確かめてください。空になっている場合や、SMTP サーバ (SMTP サーバ型のオブジェクト) が選ばれている場合は、設定し直してください。**
    - これまでの英語環境では、システム設定の画面を保存すると、LDAP サーバの設定が空になり、LDAP ユーザがログインできなくなっていました。既存の英語環境の型の指定は、アップデートで kompirad を起動したときに直ります (LDAP サーバの設定の値は変わりません)。

### RHEL 8 系のローカル CA 証明書の作り直し
- **対象:** RHEL 8 系に 1.6.13 から 1.6.13.post3 までのバージョンをインストールした Kompira サーバのうち、サーバ証明書を検証する AMQPS 接続 (`ssl_verify = true`) を使う環境。該当する環境では、1.6.13.post4 へのアップデートのときに、install.sh が実行の最後に次の警告を表示します (表示されなければ対象外です)。
    ```
    The SSL certificate cannot be verified with the bundle CA certificate.
    ```
- **対象の環境では、Kompira サーバのローカル CA 証明書 (`/opt/kompira/ssl/ca-source/kompira-local-ca.crt`) が、サーバ証明書を検証する AMQPS 接続に使えない形式で作られています。1.6.13.post4 にアップデートしてから、CA 証明書を作り直してください。**
    - 作成済みの CA 証明書は、アップデートしても作り直されません。1.6.13.post3 以前の ssl_utils.sh で作り直すと、同じ形式の CA 証明書が作られます。
    - 作り直すと、Kompira サーバから取得した証明書を使っている別のノードの kompira_jobmngrd / kompira_sendevt (Windows 環境の kompira_sendevt を含む) は、取得し直すまで接続できなくなります。メンテナンスの時間帯に、別のノードでの取得し直しまで続けて行なってください。
    - 単体構成の Kompira サーバでは、次のように作り直します。冗長構成の手順と、別のノードでの取得し直しの手順は、管理ガイドの「CA 証明書の作り直し」を参照してください。退避先 (`/opt/kompira/ssl.old`) がすでにある場合は、別の名前にしてください。
        ```
        # mv /opt/kompira/ssl /opt/kompira/ssl.old
        # /opt/kompira/bin/ssl_utils.sh server-setup
        # rabbitmqctl eval 'ssl:clear_pem_cache().'
        ```

### Amazon Linux 2023 の ca-certificates
- **Amazon Linux 2023 では、OS の ca-certificates の修正 (eMudhra (emSign) の中間 CA の秘密鍵が漏洩した件) を、次のコマンドで適用してください。アップデートの前後どちらで実行しても構いません。**
    - install.sh は従来どおりインストール時に OS の ca-certificates を最新に更新しますが、Amazon Linux 2023 ではこのコマンドが必要です。
        ```
        $ sudo dnf update ca-certificates --releasever latest
        ```

### 冗長構成のリソースの既定値の確認と修正
- **対象:** 冗長構成 (1.6.13.post3 以前の setup_cluster.sh で構成した環境)。
- **1.6.13.post3 以前の setup_cluster.sh で構成した冗長構成では、リソースの既定値が意図どおりに設定されていません。1.6.13.post4 の install.sh でアップデートすると、今の setup_cluster.sh と同じ値 (`migration-threshold=1`、`resource-stickiness=INFINITY`) に直します。アップデートで下の警告が表示されず、アップデートの後に「確かめ方」で確認できれば、作業は要りません。**
    - 1.6.13.post3 以前の setup_cluster.sh は、リソースの既定値 `resource-stickiness` を誤った属性名 (`resource-stickness`) で設定していたため、`resource-stickiness=INFINITY` が効いていません。この設定は、障害で切り替わったリソースを元のサーバへ戻さないためのものです。アップデートでは、誤った属性も削除します。
    - RHEL 10 系 (pcs 0.12) では、既定値を設定するコマンドが失敗していたため、1 回の障害でスタンバイ機へ切り替える設定 (`migration-threshold=1`) も入っていません。この設定が入っていないと、リソースの監視で障害を検知しても同じサーバで再起動するだけで、スタンバイ機へは切り替わりません (再起動にも失敗した場合と、サーバの停止を除きます)。
    - 利用者が設定した `migration-threshold` と、1 以外の `resource-stickiness` は変えません。
    - アップデートの前に、`crm_mon -A1 -f` で障害の記録 (Migration Summary と Failed Resource Actions) が無いことを確かめてください。記録がある場合は、表示を控えて原因を確かめてからアップデートしてください (アクティブ機の res_rabbitmq の障害の記録は、スタンバイ機のアップデートの途中で消えることがあります。下の「警告が表示された場合」)。
- **確かめ方**
    - root で、どちらかのサーバで次のコマンドを実行してください。
        ```
        # pcs resource defaults
        ```
    - `migration-threshold=1` と `resource-stickiness=INFINITY` が表示され、`resource-stickness` が表示されなければ、直す必要はありません。
- **アップデートの後の動作 (RHEL 10 系)**
    - RHEL 10 系で構築した冗長構成は、RHEL 8 / 9 系と同じく、1 回の障害でスタンバイ機へ切り替わるようになり、RabbitMQ に障害が起きたサーバに PostgreSQL のマスタを置かない制約も加わります (下の「冗長構成の RabbitMQ の障害時の切り替えと監視」)。障害で切り替わった後は、障害の記録を消すまで (元のアクティブ機で sync_master.sh を実行するまで) そのサーバはスタンバイ機に戻りません。スタンバイ機のサービスの障害も、記録を消すまでそのサーバで止まったままになり、その間は冗長ではありません。障害の後の保守の手順を見直してください。戻し方は、管理ガイドの「フェイルオーバー時の動作と復旧」を参照してください。
- **警告が表示された場合**
    - 次の場合は、既定値を変えずに警告を表示します。
        - 障害の記録 (故障の回数) が残っているサーバがある場合 (`Failure records remain, so the resource defaults are not updated`。記録のあるサーバとリソースを表示します)。RHEL 10 系で構築した冗長構成では、障害が同じサーバでの再起動で治るため、アクティブ機に過去の障害の記録が残っていることがあります。
        - リソースの既定値の属性セットを独自に追加・参照している場合 (`The resource defaults have multiple sets, rules or references`)
        - クラスタを起動しないアップデート (`--skip-cluster-start` など) の場合 (`The resource defaults are not updated while the cluster is stopped on this node`)
    - **障害の記録が残っている場合:** 片系停止アップデートでは、そのサーバを停止して更新するときに記録が消え、既定値もそのときに直ります。すぐに直す場合は、次のようにしてください。
        - アクティブ機に残っている場合: 原因を確認してから `pcs resource cleanup <リソース> node=<ノード>` でアクティブ機の記録を消し、スタンバイ機で install.sh を `--force` を付けて再実行してください。アクティブ機では sync_master.sh を実行しないでください。ノードを省くと、ほかのサーバの記録も消えます。
        - スタンバイ機に残っている場合: スタンバイ機で sync_master.sh を実行してから (res_pgsql の記録が残っている場合は `--force` を付けてください)、スタンバイ機で install.sh を `--force` を付けて再実行してください。sync_master.sh が記録を消すのは Kompira のリソース (res_pgsql、webserver グループの各リソース、res_rabbitmq) だけです。
    - **警告に表示された記録が、アクティブ機の `res_rabbitmq (monitor_…)` だけの場合:** 記録を消す作業は要りません。スタンバイ機のアップデートで RabbitMQ の監視の時間切れを変えるとき (下の「冗長構成の RabbitMQ の障害時の切り替えと監視」) に、Pacemaker がこの記録を消すためです (監視の設定が変わったリソースの障害の記録は、Pacemaker が消します)。警告は表示されますが、アップデートの後に `crm_mon -A1 -f` で確かめても記録は残っていません。既定値は、アクティブ機のアップデートのときに直ります。
    - **クラスタを起動しないアップデートの場合:** 片系停止アップデートでは、もう一方のサーバのアップデート (クラスタを起動する install.sh の実行) のときに直ります。両系停止アップデート (PostgreSQL のメジャーバージョンの移行や rabbitmq-server の互換性のため、install.sh がどちらのサーバでもクラスタを起動しない場合) では、もう一方のサーバのアップデートでも直らないため、クラスタを起動して安定した後に、スタンバイ機で install.sh を `--force` を付けて再実行してください (両系停止アップデートの警告 (`FULL STOP UPGRADES ARE REQUIRED!`) の最後にも、直し方を表示します)。
    - **属性セットを独自に追加・参照している場合:** 次の「手で直す場合」の手順で直してください。
- **手で直す場合**
    - 設定はクラスタ全体で共有されるため、root で、どちらかのサーバで 1 回だけ実行してください。
    - `migration-threshold` を設定すると、障害の回数 (fail-count) が既に残っているリソースは、そのサーバで動かせなくなり、切り替わることがあります (`migration-threshold` が入っていなかった RHEL 10 系が該当します)。先に次のコマンドで確かめ、残っている場合は、上の「障害の記録が残っている場合」と同じ方法で消してから設定してください。ノードを指定しない `pcs resource cleanup` は実行しないでください。
        ```
        # pcs resource failcount show
        ```
    - 次のコマンドで、`resource-stickiness` と `migration-threshold` を設定し、誤った属性 (`resource-stickness`) を削除します。誤った属性が無い場合も、エラーにはなりません。独自の値を設定している属性は、コマンドから省いてください。
        ```
        # pcs resource defaults update resource-stickiness=INFINITY migration-threshold=1 resource-stickness=
        ```
    - 実行すると、`Warning: Defaults do not apply to resources which override them with their own defined values` などの警告が表示されますが、問題ありません。
    - 設定した後に、「確かめ方」のコマンドで、`migration-threshold=1` と `resource-stickiness=INFINITY` が表示され、`resource-stickness` が表示されないことを確かめてください。
    - 既定値の属性セットを独自に追加している場合 (`pcs resource defaults set create` など) は、更新するセットが決まらないため、このコマンドは失敗します。`pcs resource defaults` で属性セットを確認し、1 つにまとめてから実行してください。
    - 1.6.13.post4 の setup_cluster.sh で冗長構成を構成し直した場合は、正しく設定されます。

### 冗長構成の RabbitMQ の障害時の切り替えと監視
- **対象:** 冗長構成。
- **アクティブ機の RabbitMQ (rabbitmq-server) に障害が起きたときにすぐにスタンバイ機へ切り替わるよう、install.sh のアップデートで、RabbitMQ に障害が起きたサーバに PostgreSQL のマスタを置かない制約 (`location-res_pgsql-clone-promoted-without-rabbitmq-failure`) を加えます。**
    - 障害で切り替わった後は、障害の記録を消すまで (そのサーバで sync_master.sh を実行し、スタンバイ機としてクラスタに戻すまで)、そのサーバの RabbitMQ は起動せず、PostgreSQL のマスタにもなりません。
    - res_rabbitmq に効く `migration-threshold` が 1 でない冗長構成 (上の「冗長構成のリソースの既定値の確認と修正」をアップデートで直さなかった場合を含みます) と、res_rabbitmq の操作 (監視・起動・停止) の `on-fail` を `ignore` にしている冗長構成には、制約を加えず (既にあれば外し)、警告を表示します。
    - この制約は Kompira が管理し、監視の間隔などを変えた場合は、次に kompirad が起動したときに合わせ直します。手で外しても、次に kompirad が起動したときに戻ります。
    - 両方のサーバで RabbitMQ に障害が起きた場合は、どちらのサーバも PostgreSQL のマスタにならず、Kompira のサービスが止まります。戻し方は、管理ガイドの「両方のサーバで RabbitMQ の障害が起きた場合」を参照してください。
- **RabbitMQ の監視 (res_rabbitmq の monitor 操作) の時間切れを、60 秒から 120 秒にしました。install.sh のアップデートで、時間切れが 60 秒のままの場合に変えます (RabbitMQ は再起動しません)。**
    - 利用者が監視の時間切れや属性を変えている場合は変えません。以前に監視の間隔を変更したことがある場合は、次のコマンドで、monitor 操作に `timeout=120s` があることを確かめてください。間隔だけを指定して変更すると、時間切れの指定が消えて Pacemaker の既定の 20 秒になり、負荷が高いときや、もう一方のサーバが応答しなくなったときに、RabbitMQ は動いているのに監視が時間切れになって切り替わることがあります。指定し直す手順は、管理ガイドの「RabbitMQ の障害時の動作と監視の間隔の変更」を参照してください。
        ```
        # pcs resource config res_rabbitmq
        ```

### 冗長構成の sync_master.sh の動作の変更
- **対象:** 冗長構成。保守の手順で sync_master.sh (特に `--force`) を使っている場合は、手順を見直してください。
- **【非互換】sync_master.sh は、データベースをコピーし直すと判断したときに、そのサーバが Pacemaker から見て PostgreSQL のマスタ (アクティブ機) であれば、データベースに触れる前に中断するようになりました。**
    - これまでは、アクティブ機で `--force` を付けると、アクティブ機のデータベースを止めてスタンバイ機からコピーし直すため、PostgreSQL のマスタと Kompira のサービスがスタンバイ機に切り替わり、元のアクティブ機の PostgreSQL は止まったままになっていました。`--force` を付けない場合も、アクティブ機でそのサーバの PostgreSQL への接続に失敗すると、同じようにコピーし直していました。
    - `--force` は、スタンバイ機として戻すサーバでだけ付けてください。PostgreSQL のアップグレードの手順でスタンバイ機を `--force` で再開する場合は、これまでどおりデータベースを同期し直します。
    - Pacemaker の状態を確かめられない場合は、少し待って実行し直すよう表示して中断します。
    - sync_master.sh を実行してよい場面と、実行せずにサポート窓口へお問い合わせいただく場面 (両方のサーバを停止した後に、最後に PostgreSQL のマスタだったサーバではないほうを先に、または両方を同時に起動した場合など) を、管理ガイドの「フェイルオーバー時の動作と復旧」と「冗長構成の停止・起動」に整理しました。停止・起動や障害の復旧の手順書に sync_master.sh がある場合は、あわせて見直してください。

### RHEL 10 系の冗長構成の pcsd の認証
- **対象:** RHEL 10 系の冗長構成のうち、ha-kompira1 で `pcs status pcsd` を実行すると ha-kompira2 が `Unable to authenticate` と表示される環境。アップデートで直るので、アップデートで警告が表示されなければ対処は要りません。
- **RHEL 10 系の冗長構成では、構成したときの pcs のバージョンによっては、ha-kompira1 の pcsd の認証情報に ha-kompira2 が登録されていません。この場合、ha-kompira1 のクラスタを停止した状態で sync_master.sh を実行すると、corosync.conf の同期 (`Failed to sync corosync.conf`) で中断します。**
    - install.sh は、アップデートのときに、そのサーバから相手のサーバの pcsd に認証できなければ認証し直します。相手のサーバの pcsd に接続できる状態で両方のサーバをアップデートすれば直ります (片系停止アップデートで ha-kompira2 を先にアップデートした場合は、ha-kompira1 をアップデートした時点で直ります)。
    - hacluster ユーザのパスワードを変更している場合、アップデートするサーバの pcsd が停止している場合、相手のサーバの pcsd に接続できない場合は、認証し直さずに警告を表示します (`The authentication to pcsd on <ノード> failed.`、`pcsd is not running on this node`、`Could not connect to pcsd on <ノード>`)。パスワードを変更している場合は、相手のサーバの pcsd に認証の失敗が 1 回記録されます (faillock を有効にしている場合は、ロックの回数にも数えられます)。hacluster ユーザのパスワードを変更している場合は、アップデートの前に下のコマンドで認証し直しておけば、警告も認証の失敗の記録も出ません。
    - 警告が表示された場合は、両方のサーバの pcsd が動いている状態で `pcs status pcsd` を実行し、`Unable to authenticate` と表示されたサーバで次のコマンドを実行して、hacluster ユーザのパスワードを入力してください (`<node>` には相手のノード名を指定します)。
        ```
        # pcs host auth <node> -u hacluster
        ```
    - 詳しくは、管理ガイドの「pcsd の認証のし直し (RHEL 10 系)」を参照してください。

### 冗長構成で Pacemaker の起動時に使うファイルの置き場所
- **対象:** 冗長構成。両方のサーバをアップデートすれば対処は要りません (`/var/opt/kompira/patches` に独自にファイルを置いている場合は、下の注意を確かめてください)。
- **冗長構成で、Pacemaker の起動時に root の権限で使うファイルを、kompira グループのユーザが書き換えられる `/var/opt/kompira/patches` に置いていたため、これらのユーザの権限から root の権限でファイルを書き換えられる問題を修正しました。root だけが書き換えられる場所に移します。**
    - 両方のサーバで install.sh でアップデートしてください。
    - アップデートで `/var/opt/kompira/patches` は削除します。このディレクトリに独自に置いたファイルも削除され、使われなくなります。
    - ファイルを置けなかった場合などは、警告 (`Failed to install the patches for the resource agents`) を表示し、install.sh の最後にもう一度案内します。原因 (空き容量の不足など) を取り除いて、install.sh を実行し直してください。

### mail_parse() のヘッダの値
- **対象:** ジョブフローで `mail_parse()` を使っている環境。
- **【非互換】`mail_parse()` で、複数行にわたるヘッダ (Received / 長い Content-Type・Content-Disposition 等) の値から改行 (`\r\n`) が除去されるようになりました。encoded-word を含まないヘッダも同じです (継続行の空白・タブはそのまま残ります)。**
    - ヘッダの値に対して `split('\n')` 等での行分割、行頭・行末アンカー (`^` / `$`) を含む正規表現のマッチ、完全一致の比較を行っている場合は、動作を確認してください。

### 監査ログの操作種別
- **対象:** 監査ログを監視・集計している環境。
- **【非互換】タスクの中断・提出、アカウントのロック解除、サーバへの接続テスト、ライセンス操作、リポジトリ操作の監査ログを、実際の操作に合った操作種別で記録するようになりました。**
    - 新たに cancel / submit / unlock / check / lint の操作種別を追加しています (lint は、拒否されたジョブフローの構文チェックで、これまでは update で記録していました)。これらの操作を監視・集計している場合は、条件を見直してください。
    - これまで既定の記録レベルでは記録されていなかった操作 (Web UI でのタスクの中断・提出、ライセンス操作、リポジトリ操作) が記録されるようになります。

### httpd のアクセスログの形式
- **対象:** httpd のアクセスログを解析するツールなどを使っている環境。
- **httpd のアクセスログ (`/var/log/httpd/access_log`、`ssl_access_log`) の各行の末尾に、リクエストの処理時間 (`%D`、マイクロ秒)、応答を終えたときの接続の状態 (`%X`)、リクエストを処理した子プロセスの PID (`%P`) が加わります。**
    - アクセスログを解析するツールなどを使っている場合は、行末に項目が加わっても問題がないか確認してください。
    - `/etc/httpd/conf.d/kompira.conf` で設定し、既存の環境には install.sh の再実行 (アップデート) で反映されます。`httpd.conf` で `combined` などの形式の定義を変更していても、`kompira.conf` の定義が使われます。

### DB の暗号化鍵が記録された場所の確認と削除
- **対象:** 冗長構成 (1.6.6 以降) と、1.6.2 以降で DB の暗号化鍵を変更したことがある環境 (install.sh の `--secret-key` や `manage.py change_secretkey`)。分からない場合は、下の補足記事の手順で確かめてください。
- **1.6.13.post3 以前のバージョンでは、DB の暗号化鍵 (`/var/opt/kompira/.secret_key`) や鍵を 16 進にした値が、ログファイルなどに記録される場合がありました。既に記録されたファイルは、アップデートしても残ります。**
    - 鍵が記録されたログファイルは、必要に応じて削除してください。冗長構成で install.sh を実行しないサーバでは、変更前の鍵を保存するバックアップファイル (`/var/opt/kompira/.secret_key.bak`) がそれまでの権限 (ほかのユーザからも読める 0644 など) のまま残るため、`chmod 600` で権限を変更してください。
    - PostgreSQL のログファイルと kompira_dump.sh のダンプには、このバージョンでも鍵が含まれる場合があります (別途対応します)。
    - 鍵が記録されている場所の確かめ方と削除の手順は「[DB の暗号化鍵が記録された場所の確認と削除](https://docbase.io/posts/4268608/sharing/fdf5b1cc-8433-4e69-9561-ad225b61d3ac)」を参照してください。

### プロキシの認証情報の確認と削除
- **対象:** 認証つきのプロキシ (ユーザ名とパスワードを含む URL) を指定してインストール・アップデートしたことがある環境。
- **認証つきのプロキシを指定してインストール・アップデートしたことがある場合は、以前のバージョンで記録された認証情報が残っています。**
    - 以前のバージョンで記録されたログファイル (`install.<プロセスID>.log`、`/var/log/kompira/kompirad.log`) と kompira_dump.sh のダンプを必要に応じて削除し、以前のアップデートで退避した Kompira の環境 (`/opt/kompira.<日付>`) の `pip.conf` の権限を変更してください。
- 認証情報が残っている可能性がある場所の確かめ方と削除、ファイルの権限の直し方は「[認証つきプロキシの認証情報の確認と削除](https://docbase.io/posts/4268610/sharing/7e9926fb-70a1-49e8-9d7e-0b478800f89a)」を参照してください。

### データベースのバックアップファイルの権限
- **対象:** `kompira_backup.json.gz` を、ほかのディレクトリやサーバ、バックアップ媒体などにコピー・移動している環境。
- **install.sh の `--backup` などで作るデータベースのバックアップ (`/var/opt/kompira/kompira_backup.json.gz`) を、所有者 (kompira) だけが読める権限にしました (以前のバージョンで作ったものも、アップデートのときに変更します)。**
    - ほかのディレクトリやサーバ、バックアップ媒体などにコピー・移動したバックアップの権限は変更しないので、確認してください。バックアップにはデータベースの内容が入ります。

### kompira_sendevt の 1 分ごとのログファイルの削除
- **対象:** kompira_sendevt の設定で `logmaxsz` を 0 (日ごとのローテート) にしている環境。
- **1.6.13 以降の不具合で 1 分ごとにローテートして作られたログファイル (`kompira_sendevt.log.<日付>_<時>-<分>`) が残っています。自動では削除されないので、不要であれば手で削除してください。**

## v1.6.13.post2
- **v1.6.13.post1 でローカル管理アドレスしか持たない環境でハードウェアIDが払い出せずライセンス認証に失敗する問題を修正しました。**
    - v1.6.13.post1 でハードウェアIDが "NODE:UNKNOWN" となっている場合でも、./install.sh に --force オプションを追加すると強制的に v1.6.13.post2 にアップデートできます。
        ```
        $ curl -LO https://github.com/fixpoint/kompira-v16-package/releases/download/v1.6.13.post2/kompira-1.6.13.post2-bin.tar.gz
        $ tar zxf kompira-1.6.13.post2-bin.tar.gz 
        $ cd kompira-1.6.13.post2-bin
        $ sudo ./install.sh --force
        ※ install.sh に --force オプションを付けることでライセンスエラーを無視してアップデートを行ないます。
        ```

## v1.6.13.post1
- **【重要】KE1.6.13.post1 において、ハードウェアIDが UNKNOWN となりライセンスエラーになる場合がある不具合が見つかりました。新規インストールおよびアップデートを控えるようにしてください。**
    - IaaS 環境や KVM 環境など、VM の NIC にローカル管理アドレスが払い出されるプラットフォームにおいて v1.6.13.post1 をインストールまたはアップデートすると、ハードウェアIDが「NODE:UNKNOWN」となる場合があります。これに該当すると、以下のような問題が生じます。
        - NODE:UNKNOWN ではライセンス発行を申請できない。
        - 適用済みのライセンスがあってもライセンスエラーが発生する。
        - アップグレードやダウングレードで install.sh が失敗する。
    - 該当する環境で、v1.6.13.post1 にアップデートしてしまい、ライセンスエラーが発生している場合、大変お手数ですが、以下の手順で v1.6.13  にダウングレードすることをご検討ください。
        ```
        $ curl -LO https://github.com/fixpoint/kompira-v16-package/releases/download/v1.6.13/kompira-1.6.13-bin.tar.gz
        $ tar zxf kompira-1.6.13-bin.tar.gz 
        $ cd kompira-1.6.13-bin
        $ sudo ./install.sh --force
        ※ install.sh に --force オプションを付けることでライセンスエラーを無視してダウングレードを行ないます。
        ```
    - ※ v1.6.13.post2 で修正されました。

## v1.6.13
- **【重要】Python 3.12 に対応し、Python 3.9 以前のサポートを終了しました。**
    - **新規インストールする場合は Python 3.12 を Kompira の環境として利用するように構成します。**
        - インストールする OS によって、Python のマイクロバージョン（3.9.x の x の部分）は異なります。
    - **既存環境をアップデートする場合は Python 3.12 で Kompira 環境を新たに構築しなおします。**
        - KE 1.6.12 まではアップデート時に既存環境の Python バージョンを保持していましたが、1.6.13 では Python バージョンを更新するように変更されました。
        - 既存の /opt/kompira 環境に追加でインストールされていた Python パッケージがある場合は、新しい環境にも追加でインストールするかを選択することができます。
        - KE 1.6.12 以前の環境をアップデートする場合の注意点や手順については「[KE1.6.12 以前からのアップデート](https://docbase.io/posts/4026804/sharing/fe54333d-c1ea-4180-8806-ec0dd1a8907a#22-ke1612-%E4%BB%A5%E5%89%8D%E3%81%8B%E3%82%89%E3%81%AE%E3%82%A2%E3%83%83%E3%83%97%E3%83%87%E3%83%BC%E3%83%88)」を参照してください。
    - **v1.6.13 以降は Python 3.12 で Kompira が動作することになるため、ライブラリオブジェクトの動作に影響を与える可能性があります。** 以下のような場面では、十分に動作確認するようにしてください。
        - Python 3.9 以前の環境で利用していたライブラリオブジェクトを流用する場合。
        - ユーザが自身で Kompira 環境に追加の Python モジュールをインストールして利用する場合。
- **【重要】kompira のログファイルのローテーションを Python ではなく logrotate サービスで行うように変更しました。**
    - ログファイル名などは従来通りですが、ログ監視などを行なっている場合は十分に動作確認するようにしてください。
- EOL になった PostgreSQL 12 ～ 13 のサポートを終了しました。
    - 該当する古い PostgreSQL がインストールされている環境で Kompira をアップデートすると、古い PostgreSQL はそのまま保持されます。
        - PostgreSQL をアップグレードしたい場合は、install.sh に `--postgresql-version=18` などと指定してください。

## v1.6.12
- **【重要】ジョブフロー型定義を一部変更しました。**
    - "errors" フィールドについて、その型を Dictionary 型 から LargeText 型に変更しました。
    - 従来は {行番号: エラー情報, ...} というデータ構造でしたが、エラー箇所の位置情報の詳細化のためには適していないため、フィールド型としては LargeText 型に変更して、エラー情報は JSON 化して保存するようにしました。
    - このフィールドは "invisible" 修飾子が付けられているため、編集画面や詳細画面では見えませんし、エクスポートデータなどにも出力されません。ただしデータベース上には記録されており、そのデータ構造の変更になりますので、データを直接参照しているような場合には修正が必要になります。
- OS標準ではない追加リポジトリ (epel, pgdg*, modern-erlang*, rabbitmq-server* など) については、Kompira のインストール後にデフォルト無効化となるようになりました。
    - インストーラ外で追加リポジトリのパッケージのアップデートをしたい場合は、明示的なリポジトリの有効化指定が必要になります。

## v1.6.11
- **【重要】Kompira 環境が Python 3.9 に対応しました。**
    - **新規インストールする場合は Python 3.9 を Kompira の環境として利用するように構成します。**
        - インストールする OS によって、Python のマイクロバージョン（3.9.x の x の部分）は異なります。
        - 既存のライブラリオブジェクトを流用する場合、Python のバージョン変更に伴って動作が変わる可能性がありますので、十分に動作確認を行なうようにしてください。
        - Kompira v1.6.11 以降を Python 3.8 を利用して新規インストールしたい場合は「[Python 3.8 を利用した新規インストール](https://docbase.io/posts/3764487/sharing/5e749e90-d025-476f-8ae4-5e009ae144da#212-python-38-%E3%82%92%E5%88%A9%E7%94%A8%E3%81%97%E3%81%9F%E6%96%B0%E8%A6%8F%E3%82%A4%E3%83%B3%E3%82%B9%E3%83%88%E3%83%BC%E3%83%AB)」を参照してください。
            - ただし、下記の新規サポート対象になった RHEL 9系 および AmazonLinux 2023 環境については Python 3.8 に対応していないため、この「Python 3.8 を利用した新規インストール」手順は利用できません。
    - **既存環境をアップデートする場合は Python のバージョンの変更はされず保持します。**
        - 既存の /opt/kompira/bin 配下にインストール済みの python のバージョンが保持されます。
        - Python 3.8 などで構成されている Kompira v1.6.10 以前の環境を v1.6.11 以降にアップデートするときに、Python もアップデートしたいという場合は「[Python 3.9 を利用したアップデート](https://docbase.io/posts/3764487/sharing/5e749e90-d025-476f-8ae4-5e009ae144da#222-python-39-%E3%82%92%E5%88%A9%E7%94%A8%E3%81%97%E3%81%9F%E3%82%A2%E3%83%83%E3%83%97%E3%83%87%E3%83%BC%E3%83%88)」を参照してください。
            - ただし、RHEL 7.X および AmazonLinux2 環境については Python 3.9 に対応していないため、この「Python 3.9 を利用したアップデート」手順は利用できません。

- **新規インストール環境では Python 3.9 で Kompira が動作することになるため、ライブラリオブジェクトの動作に影響を与える可能性があります。**以下のような場面では、十分に動作確認するようにしてください。
    - Python 3.6 や Python 3.8 環境で利用していたライブラリオブジェクトを流用する場合。
    - ユーザが自身で Kompira 環境に追加の Python モジュールをインストールして利用する場合。

## v1.6.10
- **【重要】PostgreSQL 13 以上のインストールに対応しました。**
    - **Kompira を新規インストールする場合は、その時点の Kompira およびインストール先の OS が対応している最新の PostgreSQL をインストールします。**
    - **Kompira をアップデートする場合は、既存の PostgreSQL のメジャーバージョンを保持します。** ただし PostgreSQL のマイナーアップデートは実施されます。
    - Kompira v1.6.10 時点で、インストール先の OS ごとに対応する PostgreSQL の最新版は以下のとおりです。
        - RHEL8 / RockyLinux8 / AlmaLinux8 / MiracleLinux8: PostgreSQL 17.x
        - RHEL7: PostgreSQL 15.x
        - AmazonLinux2: PostgreSQL 14.x

- **既存の Kompira 1.6 環境のアップデート時に PostgreSQL のメジャーバージョンをアップグレードできるようになりました。** 
    - **PostgreSQL のアップグレード時はサーバ内で全てのデータをコピーすることになるため、データベースクラスタが利用しているデータ量と同程度の空き容量が必要になります。**
    - **冗長構成における PostgreSQL のアップグレードは両系停止アップデートを基本とした専用の手順となります。**
    - PostgreSQL のアップグレードの詳細な手順については「[PostgreSQL のアップグレード手順](https://docbase.io/posts/3589916/sharing/29f35251-b6f0-4955-8c6d-b087e1059638)」を参考にしてください。
    - なお、AmazonLinux2 環境については PostgreSQL のアップグレードに対応していません。

- 不具合修正または仕様変更により、既存ジョブフローの動作が変わる場合があります。
    - チャネルオブジェクトに対するイベント待ちジョブで権限チェックがなされていない問題を修正しました。チャネルオブジェクトに対するイベント待ちジョブでは少なくとも読み込み権限が必要になります。peek_mode=true でない場合は、さらに書き込み権限が必要になります。 **権限のないイベント待ちジョブを行なっていた場合、アップデート後は実行時エラーになります。**
    - フィールド値でオブジェクトを並び替えしたときに当該フィールドのデータを持たないオブジェクトが一覧に含まれない問題を修正しました。**該当する並び替えを行なっていた場合、アップデート後は並び替えの結果得られるオブジェクト一覧が変わります。**
    - mailto() に指定したアドレスリスト (TO:. CC:, BCC: など) を Python が不正な (RFC 2822 に準拠していない) 形式であると検知した場合は、mailto() のエラーとなるようになりました。この事象は Kompira 環境に利用した Python が脆弱性 CVE-2023-27043 に対応したバージョンの場合において発生します。**不正なアドレスリストを指定していた場合、アップデート後は mailto() が実行時エラーになる場合があります。**
    - Directory.find() メソッドでフィールド値による並び順に対応していない型のフィールドを指定するとエラーになるようになりました。order_by で並び順を指定できるフィールドは、``Password`` / ``Array<T>`` / ``Dictionary<T>`` 以外の型のフィールドです。並び替えに対応していない ``Password`` / ``Array<T>`` / ``Dictionary<T>`` 型のフィールドを order_by に指定した場合はエラーになります。
    - Text オブジェクトでいくつかの拡張子は設定できないようになりました。`update`, `delete`, `rename`, `property` は拡張子として設定できません。**設定できない拡張子を持つ Text オブジェクトデータのインポートもエラーになります。**

## v1.6.9
- **【重要】Kompira 環境が Python 3.8 に対応しました。**
    - **新規インストールする場合は Python 3.8 を Kompira の環境として利用するように構成します。**
        - インストールする OS によって、Python のマイクロバージョン（3.8.x の x の部分）は異なります。
        - 既存のライブラリオブジェクトを流用する場合、Python のバージョン変更に伴って動作が変わる可能性がありますので、十分に動作確認を行なうようにしてください。
        - Kompira v1.6.9 以降を Python 3.6 を利用して新規インストールしたい場合は「[Python 3.6 を利用した新規インストール](https://docbase.io/posts/3161227/sharing/625567c0-cdca-4209-8e80-a619e31e654d#212-python-36-%E3%82%92%E5%88%A9%E7%94%A8%E3%81%97%E3%81%9F%E6%96%B0%E8%A6%8F%E3%82%A4%E3%83%B3%E3%82%B9%E3%83%88%E3%83%BC%E3%83%AB)」を参照してください。
    - **既存環境をアップデートする場合は Python のバージョンの変更はされず保持します。**
        - 既存の /opt/kompira/bin 配下にインストール済みの python のバージョンが保持されます。
        - Python 3.6 で構成されている Kompira v1.6.8 以前の環境を v1.6.9 以降にアップデートするときに、Python もアップデートしたいという場合は「[Python 3.8 を利用したアップデート](https://docbase.io/posts/3161227/sharing/625567c0-cdca-4209-8e80-a619e31e654d#222-python-38-%E3%82%92%E5%88%A9%E7%94%A8%E3%81%97%E3%81%9F%E3%82%A2%E3%83%83%E3%83%97%E3%83%87%E3%83%BC%E3%83%88)」を参照してください。

- **新規インストール環境では Python 3.8 で Kompira が動作することになるため、ライブラリオブジェクトの動作に影響を与える可能性があります。**以下のような場面では、十分に動作確認するようにしてください。
    - Python 3.6 環境で利用していたライブラリオブジェクトを流用する場合。
    - ユーザが自身で Kompira 環境に追加の Python モジュールをインストールして利用する場合。
- ディレクトリ形式でのエクスポート・インポート処理において、代表フィールド（ジョブフローの source フィールドなど）の改行コードの取り扱いが変わっています。
    - 代表フィールドの改行コードはデータベース上では CRLF に、ディレクトリ形式でエクスポートしたファイルは OS 標準の改行コード（Linux であれば LF）になることに注意してください。
    - エクスポートしたデータを github などの外部リポジトリで履歴管理を行なっている場合は、今回のアップデート後の1回については改行コードが差分となる可能性があります。

## v1.6.8.post2
- rabbitmq-server がマイナーバージョンアップした場合は、`rabbitmqctl enable_feature_flag all` コマンドにより rabbitmq-server の機能をすべて有効化するようにしてください。
    - rabbitmq-server が動作中に `rabbitmqctl list_feature_flags` コマンドを実行すると、機能が有効化されているか確認することが出来ます。全ての機能が `enabled` という表記になっているか確認してください。以下は v3.10 での例ですが、機能の数はバージョンによって異なります。

        ```
        # rabbitmqctl list_feature_flags
        Listing feature flags ...
        name    state
        classic_mirrored_queue_version  enabled
        implicit_default_bindings       enabled
        maintenance_mode_status enabled
        quorum_queue    enabled
        stream_queue    enabled
        user_limits     enabled
        virtual_host_metadata   enabled
        ```

    - 以前のアップデート後に機能の有効化を実施しておらず有効 (enabled) になっていない機能がある場合は、Kompira のアップデートを開始する前に `rabbitmqctl enable_feature_flag all` コマンドを実行してください。
    - install.sh が rabbitmq-server のマイナーバージョンアップを検出した場合は、インストールスクリプトの最後に以下のような表示があります。

        ```
        [2023-07-04 22:06:37] INFO: --------------------------------------------------------------------------
        [2023-07-04 22:06:37] INFO: 
        [2023-07-04 22:06:37] INFO: RabbitMQ is upgraded: 3.10.7 -> 3.11.19
        [2023-07-04 22:06:37] INFO: 
        [2023-07-04 22:06:37] INFO: After rabbitmq-server has started, check the feature flags with the following command.
        [2023-07-04 22:06:37] INFO: 
        [2023-07-04 22:06:37] INFO:     # rabbitmqctl list_feature_flags
        [2023-07-04 22:06:37] INFO: 
        [2023-07-04 22:06:37] INFO: If there are any feature flags that are not enabled, 
        [2023-07-04 22:06:37] INFO: enable all feature flags with the following command after the upgrade is complete.
        [2023-07-04 22:06:37] INFO: 
        [2023-07-04 22:06:37] INFO:     # rabbitmqctl enable_feature_flag all
        [2023-07-04 22:06:37] INFO: 
        [2023-07-04 22:06:37] INFO: --------------------------------------------------------------------------
        ```

    - この場合、アップデート後に `rabbitmqctl enable_feature_flag all` コマンドを実行して rabbitmq-server の機能をすべて有効化するようにしてください。

        ```
        # rabbitmqctl enable_feature_flag all
        Enabling all feature flags ...
        ```

    - 冗長構成のアップデートで rabbitmq-server がマイナーバージョンアップした場合は、2台とも更新を終えてクラスタが正常に起動した後に、いずれかのノードで `rabbitmqctl enable_feature_flag all` コマンドを実行するようにしてください。
    - **冗長構成ではこの手順を実施しておかないと、次回のマイナーアップデートで rabbitmq-server が起動できなくなる可能性がありますので、特に注意してください。**

- 冗長構成でのアップデートでは rabbitmq-server はマイナーバージョンが +1 づつしか更新しないようになりました。
    - 現状 3.10.x がインストールされていて最新版は 3.12.x がリリースされていたとしても、3.11.x へのアップデートが実施されます。このようなアップデート後により新しいバージョンが利用可能な場合は、インストールスクリプトの最後に以下のような表示があります。

        ```
        [2023-07-04 22:37:26] INFO: --------------------------------------------------------------------------
        [2023-07-04 22:37:26] INFO: 
        [2023-07-04 22:37:26] INFO: A newer rabbitmq-server is available.
        [2023-07-04 22:37:26] INFO:     current version: 3.11.19
        [2023-07-04 22:37:26] INFO:     available versions:  3.8 3.9 3.10 3.11 3.12
        [2023-07-04 22:37:26] INFO: 
        [2023-07-04 22:37:26] INFO: Please consider updating to every 1 minor version.
        [2023-07-04 22:37:26] INFO: 
        [2023-07-04 22:37:26] INFO: --------------------------------------------------------------------------
        ```

    - このような動作のため、冗長構成で rabbitmq-server を最新版にしたい場合は、複数回アップデートを実施する必要がある場合があります。（rabbitmq-server 3.8.0 以降であれば最新版でなくとも kompira としては動作します）
    - このとき冗長構成として必ず2台セットで rabbitmq-server のマイナーバージョンが +1 づつ更新するようにしてください。たとえばスタンバイ側だけ2回アップデートしてから、アクティブ側も2回アップデートするといった手順は取らないようにしてください。
    - 冗長構成で rabbitmq-server がマイナーアップデートした場合は、2台とも更新を終えてクラスタが正常に起動した後に、前述の rabbitmq-server の機能を有効化する手順を実施するようにしてください。
- 冗長構成のアップデートでアップデート前の rabbitmq-server のバージョンが古すぎる（3.3.X など）場合は、rabbitmq-server のローリングアップデートができないため、両系停止アップデート手順を実施する必要があります。

## v1.6.8
- v1.6.8 でオブジェクトの検索結果（Directory.find() メソッドの結果）などを示す新しい型として「遅延評価配列」が導入されています。
    - v1.6.8 より前の find() の結果は `Array` 型でしたが、遅延評価配列は `LazyArray` 型となります。このようにいくつかの場面でのデータ型が変更になっているため、例えば type() で得られる型名で処理を分岐しているような場合は、意図通りに動作しない可能性がありますのでご注意ください。
- v1.6.8 で標準ユーティリティが付属するようになり、添付されるジョブフローがライセンス上の「ジョブフロー数」のカウント対象になります。
    - ジョブフロー数上限が設定されているライセンスを利用されていて、すでにジョブフロー数が上限に達しているかほぼ余裕が無いような場合は、標準ユーティリティが利用いただけない可能性があります。
- v1.6.8 でセキュリティ強化として rabbitmq-server が SSL 接続するようになり、また一部安全でない接続を禁止するようになりました。
    - 外部ネットワークに配置した kompira_jobmngrd や kompira_sendevt から、内部ネットワークに配置した Kompira サーバ（の rabbitmq-server）に SSL 接続するようにする場合、TCP/5671 ポート (AMPQS) へのアクセスを許可するようにしてください。
    - 外部に配置する kompira_jobmngrd や kompira_sendevt も、Kompira サーバと合わせてアップデートしてください。
- rabbitmq-server の SSL 接続対応に関連して rabbitmq-server および kompira 側の設定が変更にあります。しかし、v1.6.8 より前のバージョンからのアップデートでは、互換性のために以前の構成のまま動作するようになっています。アップデート後に v1.6.8 新規インストールでの構成と同様にする場合は、以下を参考に設定を変更してください。
    - **【注意】冗長構成で設定を変更する場合は、両系を停止した状態で行うようにしてください。**
    - kompira_jobmngrd, kompira_sendevt が rabbitmq-server に SSL 接続するようにする。
        - アップデート時に /opt/kompira/kompira.conf.new というファイルが作成されますので、これを /opt/kompira/kompira.conf にコピーして再起動すると、SSL 接続するようになります。
    - rabbitmq-server が外部からの非 SSL での接続を禁止するようにする。
        - /etc/rabbitmq/conf.d/30-tcp.conf の listeners.tcp.1 という行を listeners.tcp.1 = 127.0.0.1:5672 と変更して再起動すると、外部からの非 SSL でのアクセスが禁止されます。
    - rabbitmq-server が外部からの guest ユーザでのアクセスを禁止するようにする。
        - /etc/rabbitmq/rabbitmq.conf の loopback_users=none という行を削除して再起動すると、外部からの guest ユーザでのアクセスが禁止されます。

## v1.6.7
- v1.6.7 での SSL 関連のライブラリアップデートに伴い、Legacy TLS (v1.0/v1.1) での接続が非推奨になりました。Kompira サーバの OS 設定によっては、Windows 2008R2 など古い Windows に WinRS (HTTPS) で接続できなくなる可能性があります。
    - Kompira サーバに crypto-policies が導入されている場合、設定ファイル `/etc/crypto-policies/back-ends/opensslcnf.config` を編集して `TLS.MinProtocol = TLSv1.0` とすると、TLSv1 でも接続できるようになります。
- v1.6.7 にアップデートした後に、何らかの理由で v1.6.6 以前にダウングレードする場合は、事前に以下のコマンドを実行してセッション情報を削除してください。この手順を実行せずにダウングレードすると、内部エラーになりログインできない状態になる場合があります。その場合にも下記手順を実行してください。

    ```
    $ echo -e "from django.contrib.sessions.models import Session\nSession.objects.all().delete()" | /opt/kompira/bin/manage.py shell
    ```

## v1.6.6
- v1.6.6 で冗長構成のアップデート手順が変更になりました。
    - 以下のように、アップデート後に pcs cluster start 手順が不要になりました。詳細についてはマニュアル「1.9.3. アップデート」を参照してください。
    - 両系停止アップデート手順（切り替えを伴わない）
        - スタンバイ系を停止 (pcs cluster stop)
        - アクティブ系を停止 (pcs cluster stop --force)
        - アクティブ系をアップデート (./install.sh)
        - スタンバイ系をアップデート (./install.sh)
    - 片系停止アップデート手順（切り替えを伴う）
        - スタンバイ系を停止 (pcs cluster stop)
        - スタンバイ系をアップデート (./install.sh)
        - アクティブ系を停止 (pcs cluster stop)
        - 旧アクティブ系をアップデート (./install.sh)

- v1.6.4 ～ v1.6.5 で冗長構成を新規に構築した環境では、パスワードフィールド用の secret key が同期されないという不具合が見つかっております。これに該当する場合は、フェイルオーバーした際に新たなアクティブ系でパスワードフィールドの値が読み込めなくなる、といった問題が生じます。ご利用中の冗長構成の環境で、以下のシークレットキーファイルの内容が同一であるか確認してください。内容が同一であれば、不具合は生じていません。

   ```
   /var/opt/kompira/.secret_key
   ```

    シークレットキーファイルの内容が異なる場合は不具合が生じているため、v1.6.6 にアップデートする前に復旧させる必要があります。詳しくは以下の資料を参考にしてください。
    - [[KE16不具合] 冗長構成でパスワードフィールド用の secret key が同期されない](https://docbase.io/posts/2531947/sharing/97a1c155-edc4-4157-8465-3313243d8dad)

- 冗長構成を v1.6.5 までにアップデートしたことがある環境では、rabbitmq-server の設定ファイルである /etc/rabbitmq/rabbitmq.conf がシングル構成用に書き換えられている場合（内容が1行になっている場合が該当します）があります。そうした環境でアップデートのために install.sh を実行したとき、その最後に以下のような警告メッセージが表示されるようになりました。

    ```
    [2022-07-22 12:00:00] WARN: !!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    [2022-07-22 12:00:00] WARN: 
    [2022-07-22 12:00:00] WARN: CORRUPT CONFIG DETECTED! (/etc/rabbitmq/rabbitmq.conf)
    [2022-07-22 12:00:00] WARN: 
    [2022-07-22 12:00:00] WARN: YOU CAN RESTART THE CLUSTER AS IS.
    [2022-07-22 12:00:00] WARN: HOWEVER THE FOLLOWING MEASURES ARE RECOMMENDED.
    [2022-07-22 12:00:00] WARN: 
    [2022-07-22 12:00:00] WARN: 
    [2022-07-22 12:00:00] WARN: Please copy /etc/rabbitmq/rabbitmq.conf.new to /etc/rabbitmq/rabbitmq.conf
    [2022-07-22 12:00:00] WARN: before restarting the cluster.
    [2022-07-22 12:00:00] WARN: 
    [2022-07-22 12:00:00] WARN:   # cp -f -S .old -b /etc/rabbitmq/rabbitmq.conf.new /etc/rabbitmq/rabbitmq.conf
    [2022-07-22 12:00:00] WARN: 
    [2022-07-22 12:00:00] WARN: CAUTION: PLEASE COPY ON EACH NODES WHEN BOTH CLUSTERS ARE STOPPED.
    [2022-07-22 12:00:00] WARN: 
    [2022-07-22 12:00:00] WARN: !!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
    ```

    この場合、このまま利用することも可能ですが、冗長構成用に改めて用意した設定ファイル（setup_cluster.sh 実行時のものと同様です）に置き換えることを推奨します。メッセージに表示されているように、以下のコマンドをそれぞれのノードで実行してください。

    ```
    # cp -f -S .old -b /etc/rabbitmq/rabbitmq.conf.new /etc/rabbitmq/rabbitmq.conf
    ```

    ただし、設定ファイルをコピーする際は両系のクラスタが停止している状態で実施する必要がありますのでご注意ください。手順的には以下を参考にしてください。

    1. 両系を停止する（スタンバイ系を先に停止させて、後に、アクティブ系を停止させてください）
    2. 設定ファイルをコピーコマンドなどで置き換えてください。
    3. 両系を再開する（アクティブ系を先に再開させて、後に、スタンバイ系を再開させてください）

## v1.6.4
- v1.6.4 から添付ファイルがデータベースに保存されるようになり、また合わせてサイズ制限が緩和されました。データベース上では添付ファイルの実サイズより大きい容量を必要とするため、大きな添付ファイルを扱う場合はディスクの空き容量にご注意ください。
- v1.6.4 からサーバ上に添付ファイルの実体は保持しなくなりますので、サーバ上に添付ファイルの実体が存在することを前提としたジョブフローなどは正常に動作しなくなります。
- v1.6.3 以前からアップデートした場合、既存の添付ファイルは kompirad 起動時に自動的にデータベースに保存されます。そのため、添付ファイルの数が多い場合は起動に時間がかかる場合があります。また、データベース保存に移行した後も、添付ファイルに対応するサーバ上の実ファイルはそのまま残っていますので、不要な場合は手動で `/var/opt/kompira/upload` を削除してください。
- 冗長構成を v1.6.3 以前から v1.6.4 以降にアップデートした場合、pacemaker 配下で lsyncd サービスが動作する設定のままとなっています。v1.6.4 環境で lsyncd が動作していても影響はありませんが、lsyncd サービスを停止させる場合は冗長構成のアップデートが正常に終えたあとに、root 権限で以下のコマンドを実行してください。

    ```
    # pcs resource delete res_lsyncd
    ```

## v1.6.3
- CentOS 7 環境における冗長構成アップデートの注意点
    - 対象：v1.6.0～v1.6.2.post1 から v1.6.2.post2 以降へのアップデート
    - 詳細については以下をご確認ください。
        - https://docbase.io/posts/2118544/sharing/aaab9c34-93a2-4af6-85e0-7b50cef07d3a

## v1.6.2.post5
- 本リリースにより冗長構成の初期セットアップ時に適用される構成パラメータを変更しています。既存の冗長構成においても同様の構成パラメータ変更を適用することを推奨します。アクティブ系の Kompira サーバ上で以下のコマンドを実行してください。

```
# pcs resource update res_pgsql op demote on-fail=restart
# pcs resource update res_pgsql op stop on-fail=ignore
```

上記のパラメータ変更により、冗長構成における以下の問題を解消します。
- Kompiraサーバがクラッシュして、（PostgreSQLのが正しく停止しなかった状態で）そのサーバが再起動してクラスタに参加しようとした時に、アクティブ側の稼働を停止してしまう問題を解消します。（op demote on-fail=restart による解消）
- PostgreSQLプロセスが単独でクラッシュした場合、フェールオーバに失敗する問題を解消します。（op stop on-fail=ignore による解消）

## その他の注意点
### rabbitmq-server のバージョンが古い場合
アップデート前の rabbitmq-server のバージョンが 3.3.X など古い場合に注意が必要です。アップデートによって rabbitmq-server のバージョンが 3.10.X など一気に上がるために、rabbitmq-server の起動に失敗して、結果として install.sh の実行に失敗してしまいます。

この場合、以下の手順により対処することができます。

```
(1) rabbitmq-server の停止
# systemctl stop rabbitmq-server

(2) 起動失敗の原因となっているファイルを移動（バックアップ）
# mv /var/lib/rabbitmq/mnesia /tmp/mnesia.bak

(3) rabbitmq-server の起動
# systemctl start rabbitmq-server

(4) Kompiraのバックアップデータ確認
# ls -l /var/opt/kompira/kompira_backup.json.gz

(5) --no-backup オプション付きで install.sh を再実行
# ./install.sh --no-backup
```
