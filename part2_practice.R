# 심평원 청구자료로 배우는 R
# 2부. 데이터 다루기 1: 파이프, select, filter, mutate
# 읽기용 교재: part2_book.html
#
# 사용법
# - 교재를 읽으며 이 스크립트를 위에서부터 차례로 실행한다.
# - Ctrl + Enter: 커서가 있는 줄(이어진 한 덩어리) 실행
# - 실행 결과를 교재 설명과 비교해 보고, 숫자를 바꿔 다시 실행해 보자.
# - 제목 옆 번호는 교재의 절 번호다. Ctrl + Shift + O 로 목차를 볼 수 있다.


# 2부를 시작하며 ====================================================

## 준비: 패키지와 데이터 ----
library(tidyverse)
library(readxl)

excel_path <- "data/hira_erd_practice.xlsx"
t200 <- read_excel(excel_path, sheet = "T200")
t300 <- read_excel(excel_path, sheet = "T300")
t400 <- read_excel(excel_path, sheet = "T400")
t530 <- read_excel(excel_path, sheet = "T530")


# 5 파이프 %>% ===================================================

## 5.1 여러 단계를 거치는 분석 ----
head(select(t200, MID, JID, PAT_AGE), 3)

step1 <- select(t200, MID, JID, PAT_AGE)
head(step1, 3)

t200 %>%
  select(MID, JID, PAT_AGE) %>%
  head(3)

## 5.2 %>%를 읽는 법 ----

## 5.3 줄 바꿈 규칙 ----
# [예시] 교재에서 보여주기만 하는 코드다. 필요할 때 주석을 풀고 실행한다.
# # 좋은 예: 줄 끝에 %>%
# t200 %>%
#   select(MID, JID, PAT_AGE) %>%
#   head(3)

# [오류 체험] 일부러 오류를 내는 코드다. 실행해서 오류 메시지를 읽어 보자.
# 나쁜 예: 줄 앞에 %>%
t200
  %>% select(MID, JID, PAT_AGE)

## 5.4 결과를 저장하려면 <- ----
t200_small <- t200 %>%
  select(MID, JID, PAT_AGE)

t200_small


# 6 열 고르기: select() ===========================================

## 6.1 왜 열을 고르는가 ----

## 6.2 이름으로 고르기 ----
t200 %>%
  select(MID, JID, PAT_AGE, RVD_RPE_TAMT_AMT)

## 6.3 범위로, 빼는 것으로 고르기 ----
# MID부터 PAT_AGE까지 연속된 열
t200 %>% select(MID:PAT_AGE) %>% head(3)

# 빼고 싶은 열 앞에 -
t200 %>% select(-YID, -FOM_TP_CD, -RECU_TO_DD) %>% head(3)

## 6.4 이름의 규칙으로 고르기 ----
t200 %>% select(MID, ends_with("_CD")) %>% head(3)
t200 %>% select(MID, starts_with("RECU")) %>% head(3)
t200 %>% select(MID, contains("AMT")) %>% head(3)

t200 %>% select(JID, PAT_AGE, everything()) %>% head(3)

## 6.5 열 이름 바꾸기: rename() ----
t200 %>%
  rename(age = PAT_AGE, total_amt = RVD_RPE_TAMT_AMT) %>%
  head(3)

t200 %>%
  select(MID, JID, age = PAT_AGE, total_amt = RVD_RPE_TAMT_AMT) %>%
  head(3)


# 7 행 고르기: filter() ===========================================

## 7.1 연구 대상자를 고르는 일 ----

## 7.2 조건 하나로 고르기 ----
t200 %>%
  filter(PAT_AGE >= 60)

## 7.3 비교 연산자 ----

## 7.4 =와 ==는 다르다 ----
# [오류 체험] 일부러 오류를 내는 코드다. 실행해서 오류 메시지를 읽어 보자.
t200 %>% filter(PAT_AGE = 55)

## 7.5 문자 코드는 따옴표로 ----
t200 %>%
  filter(SEX_TP_CD == "2") %>%
  select(MID, JID, SEX_TP_CD, PAT_AGE)

t200 %>% filter(FOM_TP_CD == "031") %>% nrow()
t200 %>% filter(FOM_TP_CD == 31) %>% nrow()

## 7.6 조건 여러 개: 그리고, 또는 ----
t200 %>%
  filter(SEX_TP_CD == "2", PAT_AGE >= 60) %>%
  select(MID, JID, SEX_TP_CD, PAT_AGE)

t200 %>%
  filter(PAT_AGE < 40 | PAT_AGE >= 70) %>%
  select(MID, JID, PAT_AGE)

## 7.7 목록에 있는가: %in% ----
target_jid <- c("501", "504")

t200 %>%
  filter(JID %in% target_jid) %>%
  select(MID, JID, PAT_AGE)

## 7.8 범위 안에 있는가: between() ----
t200 %>%
  filter(between(PAT_AGE, 40, 60)) %>%
  select(MID, PAT_AGE)

## 7.9 글자의 일부로 고르기: grepl() ----
t300 %>%
  filter(grepl("^RX", DIV_CD))

## 7.10 걸러낼 때마다 행 수를 센다 ----
step0 <- t200
step1 <- step0 %>% filter(FOM_TP_CD == "031")
step2 <- step1 %>% filter(PAT_AGE >= 40)

c(전체 = nrow(step0), 외래 = nrow(step1), 만40세이상 = nrow(step2))
c(전체 = n_distinct(step0$JID), 외래 = n_distinct(step1$JID), 만40세이상 = n_distinct(step2$JID))


# 8 새 열 만들기: mutate() =========================================

## 8.1 원자료는 분석에 바로 쓸 수 없다 ----

## 8.2 계산해서 새 열 만들기 ----
t200 %>%
  select(MID, RVD_RPE_TAMT_AMT) %>%
  mutate(amt_1000 = RVD_RPE_TAMT_AMT / 1000) %>%
  head(3)

## 8.3 문자를 날짜로: ymd() ----
t200_date <- t200 %>%
  select(MID, PAT_AGE, RECU_FR_DD, RECU_TO_DD) %>%
  mutate(
    recu_date  = ymd(RECU_FR_DD),
    recu_month = month(recu_date),
    recu_days  = as.numeric(ymd(RECU_TO_DD) - ymd(RECU_FR_DD)) + 1
  )

t200_date

## 8.4 두 갈래로 나누기: ifelse() ----
t200 %>%
  select(MID, SEX_TP_CD) %>%
  mutate(sex = ifelse(SEX_TP_CD == "1", "남", "여")) %>%
  head(5)

## 8.5 여러 갈래로 나누기: case_when() ----
t200 %>%
  select(MID, PAT_AGE) %>%
  mutate(age_group = case_when(
    PAT_AGE < 40 ~ "40세 미만",
    PAT_AGE < 60 ~ "40-59세",
    TRUE         ~ "60세 이상"
  ))

t200 %>%
  select(MID, PAT_AGE) %>%
  mutate(age_group = case_when(
    PAT_AGE < 60 ~ "40-59세",
    PAT_AGE < 40 ~ "40세 미만",
    TRUE         ~ "60세 이상"
  )) %>%
  count(age_group)

## 8.6 자료형 바꾸기 ----
t200 %>%
  select(MID, PAT_AGE) %>%
  mutate(
    PAT_AGE = as.character(PAT_AGE),
    MID     = as.numeric(MID)
  ) %>%
  head(3)


# 이어 붙이기: 분석용 데이터 만들기 =========================================

claim_40 <- t200 %>%
  filter(FOM_TP_CD == "031", PAT_AGE >= 40) %>%
  select(MID, JID, SEX_TP_CD, PAT_AGE, RECU_FR_DD, total_amt = RVD_RPE_TAMT_AMT) %>%
  mutate(
    sex        = ifelse(SEX_TP_CD == "1", "남", "여"),
    age_group  = case_when(
      PAT_AGE < 60 ~ "40-59세",
      TRUE         ~ "60세 이상"
    ),
    recu_date  = ymd(RECU_FR_DD),
    recu_month = month(recu_date)
  ) %>%
  select(-SEX_TP_CD, -RECU_FR_DD)

claim_40

dim(claim_40)
n_distinct(claim_40$JID)
count(claim_40, sex, age_group)

## 연습문제 ----
# 문제는 교재를 보고, 풀이를 아래에 써서 실행한다.




## 다음 장에서는 ----
