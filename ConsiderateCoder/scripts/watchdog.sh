#!/bin/bash
# watchdog.sh — 対象ディレクトリへの書き込み沈黙を検知して STALLED を 1 行発報する
#
# usage: watchdog.sh <dir>[,<dir>...] [threshold_sec=1200] [interval_sec=60] [life_sec=1740]
#        複数ディレクトリはカンマ区切り（マルチリポ委任で単一の監視を張るため）
#
# /outsource の bg 起動（Phase 3b）で Monitor から張る死活監視の決定論部:
#   Monitor(command: "bash <plugin>/scripts/watchdog.sh <書き込む dir> 1200 60", timeout_ms: 1800000)
# 各 stdout 行が Monitor のイベントとして親（communicator）を起こす。出す行は次の三つだけ:
#   STALLED   沈黙が閾値に達した（1 行出して exit）
#   SLOW_SCAN 1 回の走査が interval より長かった（1 回だけ。監視は続く）
#   ENDED     寿命が尽きた（1 行出して exit。委任が続いていれば張り直す）
#
# 設計メモ:
# - 沈黙の起点は「監視開始時刻」と「最終書き込み mtime」の新しい方を取る。
#   監視開始前からの古い mtime に初回ループで即発報する偽陽性を防ぐ。
# - STALLED はエージェントの死を意味しない（読み取り・思考中はファイルが動かない）。
#   受け手は TaskOutput で生死を実測してから静観／蘇生を判断する（二段判定）。
# - 閾値既定 1200 秒（20 分）: worker の初動（検分・思考）は 15 分を超えうる。
# - 除外は -prune で降下ごと止める。`-not -path` は出力を落とすだけで走査は行うため、
#   node_modules を持つリポ（TypeScript 等）では find が interval を超えて詰まる
#   （2026-07-26 マルチリポ CI 導入での実測: 同一 5 リポで -not-path 版 60s 超 → -prune 版 約 2s）。
# - 寿命の既定 1740 秒（29 分）は Monitor の上限 30 分の内側。Windows の Git Bash では、Monitor の時間切れも
#   TaskStop もこの bash の木を止めないので、自分で終わらないと張り直すたびに見張りが重なる
#   （実測: 30 分ごとに張り直した 13 時間で bash 52 本・find 26 本が残った）。
# - 走査が interval より長いのは、重みやデータを抱えた大きな木を見ている印。見張る dir を worker が書く所に
#   絞る（実測: 大きな作業木の全体は 1 回の find に数分、書く所の 4 dir は 0.4 秒）。
usage() { echo "usage: watchdog.sh <dir>[,<dir>...] [threshold_sec=1200] [interval_sec=60] [life_sec=1740]: $1" >&2; exit 2; }
DIRS_ARG="${1:-}"
[ -n "$DIRS_ARG" ] || usage "no dir"
THRESH="${2:-1200}"
INT="${3:-60}"
LIFE="${4:-1740}"
for v in "THRESH=$THRESH" "INT=$INT" "LIFE=$LIFE"; do
  [[ ${v#*=} =~ ^[0-9]+$ ]] || usage "${v%%=*} is ${v#*=}, want whole seconds"
done
IFS=',' read -r -a DIRS <<< "$DIRS_ARG"
START=$(date +%s)
WARNED=
while [ $(($(date +%s) - START)) -lt "$LIFE" ]; do
  T0=$(date +%s)
  LAST=$(find "${DIRS[@]}" \( -name node_modules -o -name .git \) -prune -o -type f -printf "%T@\n" 2>/dev/null | sort -rn | head -1)
  NOW=$(date +%s)
  if [ -z "$WARNED" ] && [ $((NOW - T0)) -gt "$INT" ]; then
    echo "SLOW_SCAN one scan took $((NOW - T0))s, over the ${INT}s interval: watch only the dirs the workers write"
    WARNED=1
  fi
  LAST=${LAST%.*}
  BASE=$START
  if [ -n "$LAST" ] && [ "$LAST" -gt "$BASE" ]; then
    BASE=$LAST
  fi
  SILENT=$((NOW - BASE))
  if [ "$SILENT" -ge "$THRESH" ]; then
    echo "STALLED silent=${SILENT}s last_write_epoch=${LAST:-none}"
    exit 0
  fi
  LEFT=$((START + LIFE - NOW))
  [ "$LEFT" -gt 0 ] || break
  sleep $((LEFT < INT ? LEFT : INT))
done
echo "ENDED after $(($(date +%s) - START))s without a stall (life ${LIFE}s): re-arm if the delegation still runs"
