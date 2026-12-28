# dry_route を Cloud Run に載せる手順

Render 版はそのまま残し、同じコードを Google Cloud の Cloud Run でも動かす。
ブラウザの Cloud Shell を使うので、手元の PC に `gcloud` や Docker は不要。

## 準備（最初の1回）
1. [Google Cloud コンソール](https://console.cloud.google.com/) にログインする。
2. プロジェクトを作る（または既存のものを選ぶ）。お試し枠の請求アカウントが結び付いていることを確認する。
3. 画面右上の `>_` アイコンで Cloud Shell を開く。
4. 次を実行する（`プロジェクトID` は自分のものに置き換える）。

```bash
gcloud config set project プロジェクトID
gcloud services enable run.googleapis.com cloudbuild.googleapis.com artifactregistry.googleapis.com
```

5. ビルドに使う既定のサービスアカウントに、Cloud Run のビルド用の役割を付ける。
   新しいプロジェクトではこれがないと、デプロイが `storage.objects.get` の 403 で失敗する。

```bash
PROJECT_ID=$(gcloud config get-value project)
PROJECT_NUMBER=$(gcloud projects describe "$PROJECT_ID" --format='value(projectNumber)')
gcloud projects add-iam-policy-binding "$PROJECT_ID" \
  --member="serviceAccount:${PROJECT_NUMBER}-compute@developer.gserviceaccount.com" \
  --role=roles/run.builder
```

反映に1〜2分かかることがある。

## 公開
```bash
git clone https://github.com/masauehr/dry_route.git
cd dry_route
gcloud run deploy dry-route --source . --region asia-northeast1 \
  --allow-unauthenticated --max-instances 1 --memory 512Mi
```

- 保存先（Artifact Registry のリポジトリ）を作るか聞かれたら `Y`。
- 完了すると `Service URL` が表示される。これが公開 URL。
- `--allow-unauthenticated`: 誰でも開ける（Render 版と同じ扱い）。
- `--max-instances 1`: アクセスが急増しても1台より増やさない（費用と、OSRM デモサーバーへの負荷を抑える）。

## 更新
```bash
cd dry_route && git pull
```
のあと、上の `gcloud run deploy` をもう一度実行する。

## 公開中の環境
- この公開先は **Google Cloud（Cloud Run）**。Render ではない（Render版 <https://dry-route.onrender.com> は別に残る）。
- URL: <https://dry-route-1006853881069.asia-northeast1.run.app>
- プロジェクト `uehr-lab`、リージョン `asia-northeast1`、サービス名 `dry-route`
- 2026-12-28 に初回デプロイ。画面・`/api/frames`・`/api/route`（徒歩の2点）の応答を確認。

## 停止・削除
```bash
gcloud run services delete dry-route --region asia-northeast1
```

ビルドで作られたコンテナ画像は Artifact Registry に残り、保存量に応じて課金対象になる。
不要ならコンソールの Artifact Registry で削除する。

## 費用の注意
- お試し中は、費用が発生してもクレジットから引かれる。
- 期限後も使い続けるには有料アカウントへの切り替えが必要。予算アラートは通知だけで、停止はしない。
