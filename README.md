# Knowledge Share App (初期セットアップ)

このリポジトリには社内ナレッジ共有アプリの設計書と初期インフラ定義が含まれます。

目的: ローカルでLaravel + MySQL + Redis環境をDockerで立て、`src/` にLaravelアプリを作成する。

前提: Docker と Docker Compose がインストールされていること。

初期セットアップ手順:

1. コンテナを起動（DB/Redisは起動します）

```bash
docker compose up -d db redis
```

2. Laravel アプリを作成（`src/` にプロジェクトを作成します）

```bash
./scripts/init_laravel.sh
```

3. .env をコピーしてアプリを構成

```bash
cp .env.example src/.env
# APP_KEY を生成する場合:
docker compose run --rm composer bash -lc "cd /app && php artisan key:generate"
```

4. 全てのコンテナを起動して確認

```bash
docker compose up -d
# ブラウザで http://localhost:8080 を開く
```

注意:
- `scripts/init_laravel.sh` はローカルの `sudo` を使用しています。必要に応じて権限やユーザ調整を行ってください。
- 本リポジトリは初期構成のみ提供します。追加のPHP拡張やcomposerパッケージはプロジェクトの要件に応じて導入してください。
# knowledge-share-app