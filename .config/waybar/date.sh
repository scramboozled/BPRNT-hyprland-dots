#!/bin/bash

# Get current date
month=$(date +%-m)  # 1-12 without leading zero
day=$(date +%-d)
weekday=$(date +%u)

# Month in Kanji
kanji_months=(零 一 二 三 四 五 六 七 八 九 十 十一 十二)
kanji_days=(零 一 二 三 四 五 六 七 八 九 十 十一 十二 十三 十四 十五 十六 十七 十八 十九 二十 二十一 二十二 二十三 二十四 二十五 二十六 二十七 二十八 二十九 三十 三十一)
kanji_weekdays=(月 火 水 木 金 土 日)

# Output: e.g. "九月 九日(月)"
echo "${kanji_months[$month]}月 ${kanji_days[$day]}日（${kanji_weekdays[$weekday - 1]}）"
