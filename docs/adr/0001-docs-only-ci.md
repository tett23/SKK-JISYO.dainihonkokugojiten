# ADR 0001: 文書だけの変更で CI のビルドとテストを省く

Status: proposed

## 文脈

文書だけの更新でも文書と ADR・記録を検査する。
ビルドとテストの入力に変化がない更新では、ビルドとテストを省く。

## 調査した事項

既定ブランチのコミット `6dc8889b89` にある [`.github/workflows/ci.yml`](../../.github/workflows/ci.yml) を確認した。
`check`、`build` のビルドやテストには、文書だけの変更を判定して省く条件がないか、標準の文書を除外できない場合がある。
docs/accuracy/ にある判定結果は辞書の処理に関わるため対象外とする。

## 実装すること

変更パスを分類し、ビルド・テストの入力に当たらない文書だけの更新で `check`、`build` のビルドとテストを省く。
対象は README・CONTRIBUTING と、確認した `docs/` の文書である。コード、テスト入力、設定、依存のロック、workflow を含む更新では実行する。
PR は merge-base、既存ブランチへの push は直前のコミットを基準にする。差分を判定できない場合は実行する。
文書を検査し、ADR と記録の変更不可を検査するジョブも設定する。 必須チェックの名前と既存の実行イベントを保つ。

## 実装しないこと

リリース専用 workflow の実行条件や成果物を変えること。

## 不変条件

- I1: 文書だけと確かめられた変更では、文書・記録の検査を継続し、対象のビルドとテストを省く。
- I2: コード、ビルド・テスト入力、設定または workflow の変更があれば、既存のビルドとテストを実行する。

## 受けいれ条件

- A1: 既に CI が対象にしている PR とブランチの push で、文書だけかを判定する。
- A2: コード混在、ビルド入力の文書、改名、差分取得不能でビルドとテストを実行する。

## テスト設計

- I1、A1: README、CONTRIBUTING、調査文書だけを変えた差分で、分類とジョブ条件を確かめる。
- I2、A2: コードと文書の同時変更、ビルド入力、改名、比較元を取得できない差分で、既存の検査が動く条件を確かめる。

## トレードオフ

パスを判定する前処理が増える。
判定の根拠を確認できない場合はビルドとテストを実行する。

## 参考文献

- [dotfiles ADR 0138](https://github.com/tett23/dotfiles/blob/master/docs/adr/0138-docs-layout-ci-rule-wording.md)
- [GitHub Actions の workflow 構文](https://docs.github.com/en/actions/reference/workflows-and-actions/workflow-syntax)
