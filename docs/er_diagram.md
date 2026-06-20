# ER図（Mermaid）

以下は現在作成済みマイグレーションに基づくER図（Mermaid形式）です。

```mermaid
erDiagram
    USERS {
        BIGINT id PK
        VARCHAR name
        VARCHAR email
    }

    ARTICLES {
        BIGINT id PK
        VARCHAR title
        LONGTEXT body
        BIGINT author_id FK
        VARCHAR status
        TIMESTAMP created_at
        TIMESTAMP updated_at
    }

    ARTICLE_VERSIONS {
        BIGINT id PK
        BIGINT article_id FK
        LONGTEXT body
        BIGINT author_id FK
        TIMESTAMP created_at
    }

    TAGS {
        BIGINT id PK
        VARCHAR name
    }

    ARTICLE_TAG {
        BIGINT article_id FK
        BIGINT tag_id FK
    }

    COMMENTS {
        BIGINT id PK
        BIGINT article_id FK
        BIGINT author_id FK
        BIGINT parent_id FK
        TEXT body
        TIMESTAMP created_at
    }

    ATTACHMENTS {
        BIGINT id PK
        BIGINT article_id FK
        VARCHAR filename
        VARCHAR url
        VARCHAR content_type
        BIGINT size
    }

    AUDIT_LOGS {
        BIGINT id PK
        BIGINT user_id FK
        VARCHAR action
        VARCHAR target_type
        BIGINT target_id
        JSON metadata
        TIMESTAMP created_at
    }

    USERS ||--o{ ARTICLES : "author"
    USERS ||--o{ ARTICLE_VERSIONS : "author"
    ARTICLES ||--o{ ARTICLE_VERSIONS : "has"
    ARTICLES ||--o{ COMMENTS : "has"
    USERS ||--o{ COMMENTS : "author"
    COMMENTS ||--o{ COMMENTS : "parent"
    ARTICLES ||--o{ ATTACHMENTS : "has"
    ARTICLES }o--o{ TAGS : "tagged"
    USERS ||--o{ AUDIT_LOGS : "performs"
    ARTICLES ||--o{ ARTICLE_TAG : "relation"
    TAGS ||--o{ ARTICLE_TAG : "relation"

    %% pivot relation visual helper
    ARTICLE_TAG }o--o{ ARTICLES : ""
    ARTICLE_TAG }o--o{ TAGS : ""
```

説明: `users` は Laravel のデフォルトテーブル想定です。ER図はマイグレーションに定義した外部キーと関係を反映しています。
