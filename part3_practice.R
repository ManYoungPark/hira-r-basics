# 심평원 청구자료로 배우는 R
# 3부. 데이터 다루기 2: 정렬과 세기, 요약, 테이블 연결
# 읽기용 교재: part3_book.html
#
# 사용법
# - 교재를 읽으며 이 스크립트를 위에서부터 차례로 실행한다.
# - Ctrl + Enter: 커서가 있는 줄(이어진 한 덩어리) 실행
# - 실행 결과를 교재 설명과 비교해 보고, 숫자를 바꿔 다시 실행해 보자.
# - 제목 옆 번호는 교재의 절 번호다. Ctrl + Shift + O 로 목차를 볼 수 있다.


# 3부를 시작하며 ====================================================

## 준비: 패키지와 데이터 ----
library(tidyverse)
library(readxl)

excel_path <- "data/hira_erd_practice.xlsx"
t200 <- read_excel(excel_path, sheet = "T200")
t300 <- read_excel(excel_path, sheet = "T300")
t400 <- read_excel(excel_path, sheet = "T400")
t530 <- read_excel(excel_path, sheet = "T530")


# 9 정렬, 중복 제거, 세기 =============================================

## 9.1 정렬하기: arrange() ----
t200 %>%
  select(MID, JID, PAT_AGE, RVD_RPE_TAMT_AMT) %>%
  arrange(PAT_AGE)

t200 %>%
  select(MID, JID, RVD_RPE_TAMT_AMT) %>%
  arrange(desc(RVD_RPE_TAMT_AMT)) %>%
  head(3)

t200 %>%
  select(JID, MID, RECU_FR_DD) %>%
  arrange(JID, RECU_FR_DD)

## 9.2 중복 없애기: distinct() ----
t200 %>% distinct(JID)

t200 %>% distinct(JID, SEX_TP_CD, PAT_AGE)

## 9.3 사람마다 첫 진료 찾기 ----
first_claim <- t200 %>%
  arrange(JID, RECU_FR_DD) %>%
  distinct(JID, .keep_all = TRUE)

first_claim %>% select(JID, MID, RECU_FR_DD, PAT_AGE)

## 9.4 세기: count() ----
t200 %>% count(JID)

t300 %>% count(DIV_CD, sort = TRUE, name = "n_row")

t200 %>%
  count(JID, name = "n_claim") %>%
  count(n_claim, name = "n_patient")


# 10 묶어서 요약하기: group_by()와 summarise() ========================

## 10.1 전체를 한 줄로 요약하기 ----
t200 %>%
  summarise(
    n_claim   = n(),
    n_patient = n_distinct(JID),
    total_amt = sum(RVD_RPE_TAMT_AMT),
    mean_amt  = mean(RVD_RPE_TAMT_AMT)
  )

## 10.2 묶어서 요약하기 ----
patient <- t200 %>%
  group_by(JID) %>%
  summarise(
    n_claim    = n(),
    total_amt  = sum(RVD_RPE_TAMT_AMT),
    first_date = min(ymd(RECU_FR_DD)),
    last_date  = max(ymd(RECU_FR_DD))
  )

patient

## 10.3 분석 단위를 의식하자 ----
t200 %>%
  group_by(SEX_TP_CD) %>%
  summarise(
    n_claim   = n(),
    n_patient = n_distinct(JID),
    mean_amt  = mean(RVD_RPE_TAMT_AMT)
  )

t200 %>%
  group_by(JID, SEX_TP_CD) %>%
  summarise(total_amt = sum(RVD_RPE_TAMT_AMT), .groups = "drop") %>%
  group_by(SEX_TP_CD) %>%
  summarise(
    n_patient      = n(),
    mean_per_person = mean(total_amt)
  )

## 10.4 묶은 채로 새 열 만들기: group_by()와 mutate() ----
visit <- t200 %>%
  select(JID, MID, RECU_FR_DD) %>%
  mutate(recu_date = ymd(RECU_FR_DD)) %>%
  arrange(JID, recu_date) %>%
  group_by(JID) %>%
  mutate(
    visit_no = row_number(),
    n_visit  = n(),
    gap_days = as.numeric(recu_date - lag(recu_date))
  ) %>%
  ungroup()

visit

## 10.5 묶은 채로 행 고르기: group_by()와 filter() ----
t200 %>%
  group_by(JID) %>%
  filter(n() >= 2) %>%
  ungroup() %>%
  select(JID, MID, RECU_FR_DD)

## 10.6 다 쓰면 ungroup() ----
t200 %>% group_by(JID) %>% head(3)

## 10.7 상세 테이블을 명세서 단위로 요약하기 ----
t300_mid <- t300 %>%
  group_by(MID) %>%
  summarise(n_item = n(), sum300 = sum(AMT))

t300_mid


# 11 테이블 연결하기: join ===========================================

## 11.1 왜 연결하는가 ----

## 11.2 연결하기 전에 키를 확인한다 ----
c(t200_행 = nrow(t200), t200_MID = n_distinct(t200$MID))
c(t530_행 = nrow(t530), t530_MID = n_distinct(t530$MID))

## 11.3 left_join(): 왼쪽 표를 기준으로 붙인다 ----
claim <- t200 %>% select(MID, JID, PAT_AGE)

claim_rx <- claim %>%
  left_join(t530, by = c("MID", "JID"))

nrow(claim)
nrow(claim_rx)
claim_rx %>% select(MID, JID, PAT_AGE, DIV_CD, AMT)

## 11.4 키는 빠짐없이 쓴다 ----
claim %>%
  left_join(t530, by = "MID") %>%
  names()

## 11.5 네 가지 join ----
c(
  left  = nrow(left_join(claim, t530, by = c("MID", "JID"))),
  inner = nrow(inner_join(claim, t530, by = c("MID", "JID"))),
  semi  = nrow(semi_join(claim, t530, by = c("MID", "JID"))),
  anti  = nrow(anti_join(claim, t530, by = c("MID", "JID")))
)

# 원외처방이 하나도 없는 명세서
claim %>% anti_join(t530, by = c("MID", "JID"))

## 11.6 상세 테이블끼리 바로 붙이면 안 된다 ----
detail_both <- t300 %>%
  select(MID, DIV_CD300 = DIV_CD, AMT300 = AMT) %>%
  inner_join(
    t530 %>% select(MID, DIV_CD530 = DIV_CD, AMT530 = AMT),
    by = "MID"
  )

nrow(detail_both)
detail_both %>% filter(MID == "1001")

# 1001번 명세서의 진료 금액 합계
t300 %>% filter(MID == "1001") %>% summarise(true_sum = sum(AMT))
detail_both %>% filter(MID == "1001") %>% summarise(wrong_sum = sum(AMT300))

## 11.7 올바른 방법: 요약한 뒤 연결한다 ----
t530_mid <- t530 %>%
  group_by(MID) %>%
  summarise(n_rx = n(), sum530 = sum(AMT))

claim_cost <- t200 %>%
  select(MID, JID, total_amt = RVD_RPE_TAMT_AMT) %>%
  left_join(t300_mid, by = "MID") %>%
  left_join(t530_mid, by = "MID")

nrow(claim_cost)
claim_cost

claim_cost %>%
  mutate(
    n_rx   = ifelse(is.na(n_rx), 0, n_rx),
    sum530 = ifelse(is.na(sum530), 0, sum530)
  ) %>%
  head(4)

## 11.8 키를 잘못 고르면 ----
t200 %>%
  select(MID, JID) %>%
  left_join(t400 %>% select(JID, SICK_CD), by = "JID") %>%
  nrow()

## 11.9 연결할 때마다 확인할 것 ----

# 모아 보기: 환자 단위 분석 자료 ==========================================

# 1. 환자별 요약 (첫 진료 기준 정보 포함)
pat <- t200 %>%
  arrange(JID, RECU_FR_DD) %>%
  group_by(JID) %>%
  summarise(
    sex        = first(SEX_TP_CD),
    age        = first(PAT_AGE),
    index_date = ymd(first(RECU_FR_DD)),
    n_claim    = n(),
    total_amt  = sum(RVD_RPE_TAMT_AMT)
  )

# 2. 원외처방을 받은 적 있는 환자 목록
rx_patient <- t530 %>%
  distinct(JID) %>%
  mutate(any_rx = 1)

# 3. 연결하고, 처방이 없는 환자는 0
pat <- pat %>%
  left_join(rx_patient, by = "JID") %>%
  mutate(any_rx = ifelse(is.na(any_rx), 0, any_rx))

pat

nrow(pat) == n_distinct(t200$JID)
sum(pat$total_amt) == sum(t200$RVD_RPE_TAMT_AMT)

## 연습문제 ----
# 문제는 교재를 보고, 풀이를 아래에 써서 실행한다.




## 다음 부에서는 ----
