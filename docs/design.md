# 社内ナレッジ共有アプリ 設計書（ドラフト）

作成日: 2026-06-20
バージョン: 0.1

## 1. 要約
本設計書はシステム構成、主要コンポーネント、データモデル、主要APIの概要、セキュリティ設計、運用方針を示す。

## 2. アーキテクチャ概要
- フロントエンド: サーバーサイドレンダリング（Laravel Blade）によるHTML/CSS（必要に応じて最小限のJavaScriptを使用）
- バックエンド: Laravel（PHP 8+, Eloquent ORM） — サーバーサイドレンダリングを主体とし、必要に応じてREST APIを提供
- データベース: リレーショナルDB（MySQLを想定）
- 検索: 専用検索エンジン（Elasticsearch / OpenSearch）※日本語全文検索要件が強い場合
- キャッシュ: Redis
- ストレージ: オブジェクトストレージ（S3互換）
- 認証: OIDC/SAMLによるSSO、Laravel Sanctum/Passport 等の導入検討
- ワーカー: バックグラウンド処理（添付ファイル処理、サムネ生成、メール送信）

## 3. コンポーネント詳細
### フロントエンド
- 記事一覧、記事詳細、エディタ、管理画面、検索UIを含む。
- サーバーサイドレンダリング（Bladeテンプレート）で主要ページを提供し、フォームや検索などはHTML/CSSで実装する。クライアント側の挙動が必要な箇所は最小限のJavaScriptで強化する（プログレッシブエンハンスメント）。
### APIサーバ
- 認証ミドルウェア、権限チェック、入力バリデーション、APIレート制御。
- サーバーサイドレンダリングが主体だが、外部連携や将来的なSPA採用に備えてJSON API（REST）を一部提供する設計とする。
### バックグラウンドジョブ
- 添付ファイル最適化、全文検索インデックス更新、通知配信。

## 4. データモデル（概要）
- users(id, name, email, role, created_at)
- articles(id, title, body, author_id, status(published/draft), created_at, updated_at)
- article_versions(id, article_id, body, author_id, created_at)
- tags(id, name)
- article_tags(article_id, tag_id)
- comments(id, article_id, author_id, body, parent_id, created_at)
- attachments(id, article_id, filename, url, content_type, size)
- audit_logs(id, user_id, action, target_type, target_id, timestamp)

## 5. 主要API（サンプル）
- POST /api/auth/login — SSO / トークン発行
- GET /api/articles — 記事一覧（フィルタ・ページネーション）
- POST /api/articles — 記事作成
- GET /api/articles/{id} — 記事取得（権限チェック）
- PUT /api/articles/{id} — 記事更新
- DELETE /api/articles/{id} — 記事削除（管理者/権限）
- GET /api/search?q= — 検索API（検索エンジン経由）
- POST /api/articles/{id}/comments — コメント追加

## 6. 認証・認可
- SSO連携でシングルサインオンを実現。
- APIはJWTを利用して認可を行う。
- RBACで細かな権限を管理（管理者/編集者/閲覧者）。

## 7. セキュリティ設計
- TLS必須（HTTP Strict Transport Security）
- 入力検証と出力エスケープでXSS対策
- CSRF対策（同一サイトトークン）
- 添付ファイルはウイルススキャン、拡張子・MIMEチェック
- 監査ログは読み取り不可の別ストレージへ保管

## 8. 運用・デプロイ
- コンテナ化（Docker）、Kubernetesでの運用を推奨
- CI/CD: プルリク→テスト→ステージ→本番デプロイ
- 監視: Prometheus + Grafana、エラートラッキングにSentry
- バックアップ: DBスナップショットとオブジェクトストレージのレプリケーション

## 9. 性能・スケーリング
- 読み取り中心の負荷想定でキャッシュ（Redis）を利用
- 検索は専用クラスタで分離

## 10. 拡張案（将来的対応）
- AIを使った関連記事推薦・要約
- ドキュメントの自動タグ付与

## 11. 次のアクション
1. API仕様の詳細化（OpenAPI定義作成）
2. DBスキーマをDDLで定義
3. 主要画面のワイヤーフレーム作成

## 12. MySQLでの採用可否と注意点
### 結論
- Laravel + MySQL の組み合わせは問題なく構築可能です。小〜中規模の社内ナレッジ用途では十分に対応できます。

### 注意点と推奨設定
- 文字コード: `utf8mb4`、照合順序: `utf8mb4_general_ci` または `utf8mb4_unicode_ci` を使用する（絵文字対応含む）。
- ストレージエンジン: `InnoDB` を利用してトランザクション・外部キーを有効にする。
- 接続設定: Laravel側で適切な接続プール・タイムアウトを設定する（DB接続数に注意）。
- バックアップ/リカバリ: 定期的なスナップショットとバイナリログの保管を計画する。

### 日本語全文検索の考慮
- MySQLの`FULLTEXT`は英語などの語切れには有効ですが、日本語の形態素解析が必要なケースでは検索精度が低下します。
- 推奨: 日本語全文検索要件がある場合は、Elasticsearch/OpenSearch等の専用検索エンジンを導入する（インデックス分離によるスケーリング性向上）。
- 代替案: MySQL 8 の n-gram トークナイザや、形態素解析（MeCabやKuromoji）を組み合わせた外部前処理でも対応可能だが、実装と運用コストを考慮する。

### スケーリングと運用
- 読み取り負荷が高まった場合はリードレプリカで水平スケールを行う。
- 書き込みが多い場合はCQRSパターンや分割（シャーディング）を検討する。

### Laravel固有の運用ポイント
- マイグレーション: `Schema::create`で`charset`/`collation`を明示する。
- バッチ処理: キュー（Redis）とワーカーを使い非同期処理へオフロードする。
- ファイル添付: DBではなくオブジェクトストレージ（S3互換）に保存し、メタ情報だけDBに保持する。

### 推奨（短いチェックリスト）
- `utf8mb4` の使用確認
- `InnoDB` をデフォルトエンジンに設定
- 日本語全文検索要件があるかを早期に確定する
- 検索要件が強ければ Elasticsearch/OpenSearch 導入を計画する

